//
//  FWFetchRequestBuilder.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 29/11/26.
//

import CoreData
import Foundation

public protocol FWEntityKey {
    var keyPath: String { get }
}

public typealias FWCDEntity = FWEntityName & FWEntityAttributeKeys & FWEntityRelationshipKeys

public protocol FWEntityName {
    static var entityName: String { get }
}

public protocol FWEntityAttributeKeys {
    associatedtype AttributeKeys: RawRepresentable & FWEntityKey where AttributeKeys.RawValue == String
}

public protocol FWEntityRelationshipKeys {
    associatedtype RelationshipKeys: RawRepresentable & FWEntityKey where RelationshipKeys.RawValue == String
}
/// A typed key path to an attribute reached through a relationship.
/// We donot want to hardcode key like `employees.mFirstName` for`NSFetchRequestResult type NSDictionary`
/// Example: select an employee's first name through a department's `employees` relationship:
/// ```swift
/// let key = FWRelationshipEntityAttributeKey<CDDepartment, CDEmployee>(.employees, .mFirstName)
/// let request = FWFetchRequestBuilder<CDDepartment>().buildDictionaryRequest(
///     relationshipAttributesToFetch: [FWAnyRelationshipEntityAttributeKey(key)]
/// )
/// ```
public struct FWRelationshipEntityAttributeKey<Root: FWEntityRelationshipKeys, Target: FWEntityAttributeKeys>: FWEntityKey {
    public let keyPath: String

    public init(
        _ relationship: Root.RelationshipKeys,
        _ attribute: Target.AttributeKeys
    ) {
        self.keyPath = "\(relationship.keyPath).\(attribute.keyPath)"
    }
}
public struct FWAnyRelationshipEntityAttributeKey<Root: FWEntityRelationshipKeys> {
    public let keyPath: String

    public init<Target: FWEntityAttributeKeys>(
        _ relationshipKeyPath: FWRelationshipEntityAttributeKey<Root, Target>
    ) {
        self.keyPath = relationshipKeyPath.keyPath
    }
}

/// A fluent builder for constructing `NSFetchRequest` instances for Core Data entities
/// conforming to `FWEntityName`, `FWEntityAttributeKeys`, and `FWEntityRelationshipKeys`
/// across all `NSFetchRequestResultType` options.
public final class FWFetchRequestBuilder<Root: NSManagedObject & FWCDEntity> {
    
    private var predicate: NSPredicate?
    private var sortDescriptors: [NSSortDescriptor] = []
    private var fetchLimit: Int = 0 // The default value is 0 in NSFetchRequest
    private var fetchOffset: Int = 0 // The default value is 0 in NSFetchRequest
    private var fetchBatchSize: Int = 0 // The default value is 0 in NSFetchRequest
    private var returnsObjectsAsFaults: Bool = true // The default value is true in NSFetchRequest
    private var includesPendingChanges: Bool = true // The default value is true in NSFetchRequest

    /// Initializes the builder for a Core Data entity.
    public init() {}

    /// Resets all configured fetch options back to their defaults so the builder
    /// can be reused.
    @discardableResult
    public func reset() -> Self {
        predicate = nil
        sortDescriptors.removeAll()
        fetchLimit = 0
        fetchOffset = 0
        fetchBatchSize = 0
        returnsObjectsAsFaults = true
        includesPendingChanges = true
        return self
    }

    // MARK: - Filtering & Sorting

    @discardableResult
    public func predicate(_ predicate: NSPredicate?) -> Self {
        self.predicate = predicate
        return self
    }

    @discardableResult
    public func sortDescriptors(_ descriptors: [NSSortDescriptor]) -> Self {
        self.sortDescriptors = descriptors
        return self
    }

    // MARK: - Pagination, Batching & Faulting

    @discardableResult
    public func fetchLimit(_ limit: Int) -> Self {
        self.fetchLimit = limit
        return self
    }

    @discardableResult
    public func fetchOffset(_ offset: Int) -> Self {
        self.fetchOffset = offset
        return self
    }

    @discardableResult
    public func fetchBatchSize(_ batchSize: Int) -> Self {
        self.fetchBatchSize = batchSize
        return self
    }

    @discardableResult
    public func returnsObjectsAsFaults(_ enabled: Bool) -> Self {
        self.returnsObjectsAsFaults = enabled
        return self
    }

    @discardableResult
    public func includesPendingChanges(_ enabled: Bool) -> Self {
        self.includesPendingChanges = enabled
        return self
    }

    // MARK: - Build

    private func configureCommonOptions<Result: NSFetchRequestResult>(
        _ request: NSFetchRequest<Result>,
        resultType: NSFetchRequestResultType,
        propertiesToFetch: [Root.AttributeKeys]? = nil
    ) -> NSFetchRequest<Result> {
        request.predicate = predicate
        request.sortDescriptors = sortDescriptors.isEmpty ? nil : sortDescriptors
        request.fetchLimit = fetchLimit
        request.fetchOffset = fetchOffset
        request.fetchBatchSize = fetchBatchSize
        request.returnsObjectsAsFaults = returnsObjectsAsFaults
        request.includesPendingChanges = includesPendingChanges
        request.propertiesToFetch = propertiesToFetch?.map(\.keyPath)
        request.resultType = resultType
        return request
    }

    /// Builds an `NSFetchRequest<Root>` for `.managedObjectResultType`.
    ///
    /// - Parameter propertiesToFetch: Optional properties to populate initially on returned
    ///   `NSManagedObject` instances; accessing unrequested properties later triggers fault
    ///   fulfillment for those remaining attributes.
    /// - Parameter prefetchingRelationships: Relationship keys to prefetch with the request.
    public func buildManagedObjectRequest(
        propertiesToFetch: [Root.AttributeKeys]? = nil,
        prefetchingRelationships: [Root.RelationshipKeys]? = nil
    ) -> NSFetchRequest<Root> {
        let request = NSFetchRequest<Root>(entityName: Root.entityName)
        _ = configureCommonOptions(
            request,
            resultType: .managedObjectResultType,
            propertiesToFetch: propertiesToFetch
        )
        request.relationshipKeyPathsForPrefetching = prefetchingRelationships?.map(\.keyPath)
        return request
    }

    /// Builds an `NSFetchRequest<NSManagedObjectID>` for `.managedObjectIDResultType`.
    ///
    /// `propertiesToFetch` is not applicable here because object ID fetches return
    /// `NSManagedObjectID` identifiers rather than entity attributes or dictionaries.
    public func buildObjectIDRequest() -> NSFetchRequest<NSManagedObjectID> {
        let request = NSFetchRequest<NSManagedObjectID>(entityName: Root.entityName)
        return configureCommonOptions(
            request,
            resultType: .managedObjectIDResultType
        )
    }

    /// Builds an `NSFetchRequest<NSDictionary>` for `.dictionaryResultType`, returning each
    /// fetched record as a dictionary instead of a managed object.
    ///
    /// - Parameters:
    ///   - propertiesToFetch: Keys from `Root.AttributeKeys` controlling the dictionary
    ///   projection:
    ///   - **Specified keys:** Includes only those attributes or expressions as keys in each
    ///     returned `NSDictionary`.
    ///   - **`nil` or empty:** Does not restrict the dictionary keys upfront; Core Data may
    ///     return empty/minimal entries or fall back to its default projection behavior rather
    ///     than loading all attributes, so pass keys explicitly when projecting specific fields.
    ///   - relationshipAttributesToFetch: Attribute keys on related entities to include, wrapped
    ///     in `FWAnyRelationshipEntityAttributeKey` so different relationship target types can
    ///     be combined in one request.
    public func buildDictionaryRequest(
        propertiesToFetch: [Root.AttributeKeys]? = nil,
        relationshipAttributesToFetch: [FWAnyRelationshipEntityAttributeKey<Root>]? = nil
    ) -> NSFetchRequest<NSDictionary> {
        let request = NSFetchRequest<NSDictionary>(entityName: Root.entityName)
        _ = configureCommonOptions(
            request,
            resultType: .dictionaryResultType,
            propertiesToFetch: propertiesToFetch
        )

        if propertiesToFetch != nil || relationshipAttributesToFetch != nil {
            request.propertiesToFetch = (propertiesToFetch?.map(\.keyPath) ?? [])
                + (relationshipAttributesToFetch?.map(\.keyPath) ?? [])
        }
        return request
    }

    /// Builds an `NSFetchRequest<NSNumber>` for `.countResultType`.
    ///
    /// `propertiesToFetch` is not applicable here because count fetches return an `NSNumber`
    /// count rather than entity properties.
    public func buildCountRequest() -> NSFetchRequest<NSNumber> {
        let request = NSFetchRequest<NSNumber>(entityName: Root.entityName)
        return configureCommonOptions(
            request,
            resultType: .countResultType
        )
    }
}
