//
//  NSPersistentContainerBuilderTests.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 02/12/26.
//

import CoreData
import XCTest
@testable import SPiOSCommonP8

final class NSPersistentContainerBuilderTests: XCTestCase {

    private var tempDirectoryURL: URL!

    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("NSPersistentContainerBuilderTests_\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
    }

    override func tearDown() {
        if let tempDirectoryURL {
            try? FileManager.default.removeItem(at: tempDirectoryURL)
        }
        tempDirectoryURL = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeInMemoryModel(entityName: String = "TestEntity") -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = entityName
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)

        let idAttribute = NSAttributeDescription()
        idAttribute.name = "identifier"
        idAttribute.type = .uuid
        idAttribute.isOptional = false

        entity.properties = [idAttribute]
        model.entities = [entity]
        return model
    }

    private func makeUniqueSQLiteURL(named prefix: String = "Store") -> URL {
        tempDirectoryURL.appendingPathComponent("\(prefix)_\(UUID().uuidString).sqlite")
    }

    // MARK: - Default Configuration Tests

    func test_build_defaultConfiguration_setsExpectedDefaults() throws {
        let model = makeInMemoryModel()
        let builder = NSPersistentContainerBuilder(modelName: "DefaultModel", fileLocation: .custom(model))

        let container = try builder.build()

        XCTAssertEqual(container.name, "DefaultModel")
        XCTAssertEqual(container.managedObjectModel, model)
        XCTAssertEqual(container.persistentStoreDescriptions.count, 1)

        let description = try XCTUnwrap(container.persistentStoreDescriptions.first)
        XCTAssertEqual(description.type, NSSQLiteStoreType)
        XCTAssertFalse(description.shouldAddStoreAsynchronously)
        XCTAssertTrue(description.shouldMigrateStoreAutomatically)
        XCTAssertTrue(description.shouldInferMappingModelAutomatically)
        XCTAssertFalse(description.isReadOnly)
        XCTAssertNil(description.cloudKitContainerOptions)
        XCTAssertEqual(description.options[NSSQLitePragmasOption] as? NSNumber, true as NSNumber)
        XCTAssertEqual(
            description.url,
            NSPersistentContainer.defaultDirectoryURL().appendingPathComponent("DefaultModel.sqlite")
        )
    }

    // MARK: - FileLocation & Model Loading Tests

    func test_build_customFileLocation_usesProvidedManagedObjectModelDirectly() throws {
        let customModel = makeInMemoryModel(entityName: "CustomEntity")
        let builder = NSPersistentContainerBuilder(
            modelName: "IgnoredModelName",
            fileLocation: .custom(customModel)
        )

        let container = try builder.build()

        XCTAssertEqual(container.managedObjectModel, customModel)
        XCTAssertNotNil(container.managedObjectModel.entitiesByName["CustomEntity"])
    }

    func test_build_swiftPackageFileLocation_nonExistentModel_throwsError() {
        let builder = NSPersistentContainerBuilder(
            modelName: "NonExistentPackageModel_\(UUID().uuidString)",
            fileLocation: .swiftPackage
        )

        XCTAssertThrowsError(try builder.build()) { error in
            XCTAssertFalse(error.localizedDescription.isEmpty)
        }
    }

    func test_build_appFileLocation_nonExistentModel_throwsError() {
        let builder = NSPersistentContainerBuilder(
            modelName: "NonExistentAppModel_\(UUID().uuidString)",
            fileLocation: .app
        )

        XCTAssertThrowsError(try builder.build()) { error in
            XCTAssertFalse(error.localizedDescription.isEmpty)
        }
    }

    // MARK: - Store Type & URL Tests

    func test_build_inMemoryStoreType_configuresInMemoryDescription() throws {
        let model = makeInMemoryModel()
        let builder = NSPersistentContainerBuilder(modelName: "InMemoryModel", fileLocation: .custom(model))
            .setStoreType(NSInMemoryStoreType)

        let container = try builder.build()
        let description = try XCTUnwrap(container.persistentStoreDescriptions.first)

        XCTAssertEqual(description.type, NSInMemoryStoreType)
        XCTAssertEqual(description.url, URL(fileURLWithPath: "/dev/null"))
    }

    func test_build_customStoreURL_overridesDefaultStoreURL() throws {
        let model = makeInMemoryModel()
        let customURL = makeUniqueSQLiteURL(named: "CustomPath")

        let builder = NSPersistentContainerBuilder(modelName: "URLModel", fileLocation: .custom(model))
            .setStoreURL(customURL)

        let container = try builder.build()
        let description = try XCTUnwrap(container.persistentStoreDescriptions.first)

        XCTAssertEqual(description.type, NSSQLiteStoreType)
        XCTAssertEqual(description.url, customURL)
    }

    // MARK: - Flags, WAL & CloudKit Tests

    func test_build_customFlags_appliesMigrationInferenceAsyncAndReadOnly() throws {
        let model = makeInMemoryModel()
        let builder = NSPersistentContainerBuilder(modelName: "FlagsModel", fileLocation: .custom(model))
            .setAutomaticMigration(false)
            .setInferMappingModel(false)
            .setAsynchronousLoading(true)
            .setReadOnly(true)

        let container = try builder.build()
        let description = try XCTUnwrap(container.persistentStoreDescriptions.first)

        XCTAssertFalse(description.shouldMigrateStoreAutomatically)
        XCTAssertFalse(description.shouldInferMappingModelAutomatically)
        XCTAssertTrue(description.shouldAddStoreAsynchronously)
        XCTAssertTrue(description.isReadOnly)
    }

    func test_build_walModeDisabled_omitsSQLitePragmaOption() throws {
        let model = makeInMemoryModel()
        let builder = NSPersistentContainerBuilder(modelName: "NoWALModel", fileLocation: .custom(model))
            .setWALMode(false)

        let container = try builder.build()
        let description = try XCTUnwrap(container.persistentStoreDescriptions.first)

        XCTAssertNil(description.options[NSSQLitePragmasOption])
    }

    func test_build_walModeEnabledWithInMemoryStore_doesNotSetSQLitePragmaOption() throws {
        let model = makeInMemoryModel()
        let builder = NSPersistentContainerBuilder(modelName: "InMemoryWALModel", fileLocation: .custom(model))
            .setStoreType(NSInMemoryStoreType)
            .setWALMode(true)

        let container = try builder.build()
        let description = try XCTUnwrap(container.persistentStoreDescriptions.first)

        XCTAssertNil(description.options[NSSQLitePragmasOption])
    }

    func test_build_cloudKitEnabled_returnsCloudKitContainerWithIdentifier() throws {
        let model = makeInMemoryModel()
        let containerID = "iCloud.com.example.SPiOSCommonP8"

        let builder = NSPersistentContainerBuilder(modelName: "CloudModel", fileLocation: .custom(model))
            .enableCloudKit(containerIdentifier: containerID)

        let container = try builder.build()
        let cloudKitContainer = try XCTUnwrap(container as? NSPersistentCloudKitContainer)
        let description = try XCTUnwrap(cloudKitContainer.persistentStoreDescriptions.first)

        XCTAssertEqual(description.cloudKitContainerOptions?.containerIdentifier, containerID)
    }

    // MARK: - Fluent Chaining & Reuse Tests

    func test_builderMethods_returnSameBuilderInstanceForFluentChaining() {
        let model = makeInMemoryModel()
        let builder = NSPersistentContainerBuilder(modelName: "ChainModel", fileLocation: .custom(model))

        let returned = builder
            .setStoreType(NSSQLiteStoreType)
            .setStoreURL(makeUniqueSQLiteURL())
            .setAutomaticMigration(true)
            .setInferMappingModel(true)
            .setAsynchronousLoading(false)
            .setWALMode(true)
            .setReadOnly(false)
            .enableCloudKit(containerIdentifier: "iCloud.com.example.Test")

        XCTAssertTrue(returned === builder)
    }
}
