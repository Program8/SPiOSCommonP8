//
//  CDEmployee+Insert.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 23/11/26.
//

import CoreData
import Foundation

extension CDEmployee {
    enum SeedError: LocalizedError {
        case invalidTSVFormat
        case invalidDate(String)
        case invalidNumber(String)

        var errorDescription: String? {
            switch self {
            case .invalidTSVFormat:
                return "Invalid TSV format: expected header row and 6 tab-separated columns per row."
            case .invalidDate(let value):
                return "Invalid ISO-8601 date string for mAge: '\(value)'."
            case .invalidNumber(let value):
                return "Invalid Int64 value for mNo: '\(value)'."
            }
        }
    }

    static let sampleTSV = """
    mNo\tmAge\tmFirstName\tmLastName_Optional\tmNickName_Transient\tdepartment
    6\t2000-11-23\tDiya\tKapoor\tDidi\tBiology
    5\t1993-11-23\tArjun\tDesai\tAJ\tChemistry
    9\t1999-11-23\tMeera\tKulkarni\tMira\tChemistry
    7\t2000-11-23\tÉva\tÖztürk\tBuddy\tCommerce
    10\t1995-11-23\tPriya\tPatel\tPihu\tCommerce
    2\t2000-11-25\taarav\tKapoor\tAaar\tComputer
    3\t2020-11-28\tÁarav\tMehta\tCool\tMath
    8\t2004-11-23\tKabir\tMehta\tKabbu\tMath
    1\t2002-11-23\tAarav\tSharma\tAvi\tPhysics
    4\t1991-11-23\tAnanya\tNair\tAnnie\tPhysics
    """

    private struct ParsedEmployeeRecord {
        let mNo: Int64
        let mAge: Date
        let mFirstName: String
        let mLastNameOptional: String?
        let mNickNameTransient: String?
        let departmentName: String?
    }

    private static func parseRecords(from tsv: String) throws -> [ParsedEmployeeRecord] {
        let lines = tsv
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard lines.count > 1 else {
            throw SeedError.invalidTSVFormat
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)

        return try lines.dropFirst().map { line in
            let columns = line.components(separatedBy: "\t")
            guard columns.count == 6 else {
                throw SeedError.invalidTSVFormat
            }

            guard let mNo = Int64(columns[0]) else {
                throw SeedError.invalidNumber(columns[0])
            }

            guard let ageDate = formatter.date(from: columns[1]) else {
                throw SeedError.invalidDate(columns[1])
            }

            let firstName = columns[2].isEmpty ? nil : columns[2]
            let lastNameOptional = columns[3].isEmpty ? nil : columns[3]
            let nickNameTransient = columns[4].isEmpty ? nil : columns[4]
            let departmentName = columns[5].isEmpty ? nil : columns[5]

            return ParsedEmployeeRecord(
                mNo: mNo,
                mAge: ageDate,
                mFirstName: firstName ?? "",
                mLastNameOptional: lastNameOptional,
                mNickNameTransient: nickNameTransient,
                departmentName: departmentName
            )
        }
    }

    private static func fetchOrCreateDepartment(
        named name: String,
        in context: NSManagedObjectContext,
        cache: inout [String: CDDepartment]
    ) throws -> CDDepartment {
        if let cached = cache[name] {
            return cached
        }

        let request = NSFetchRequest<CDDepartment>(entityName: "CDDepartment")
        request.predicate = NSPredicate(format: "name == %@", name)
        request.fetchLimit = 1

        if let existing = try context.fetch(request).first {
            cache[name] = existing
            return existing
        }

        let department = CDDepartment(context: context)
        department.name = name
        cache[name] = department
        return department
    }

    /// Parses TSV data and inserts `CDEmployee` records into the given context.
    @discardableResult
    static func mInsertRecords(
        from tsv: String = sampleTSV,
        in context: NSManagedObjectContext,
        shouldSave: Bool = true
    ) async throws -> [NSManagedObjectID] {
        let records = try parseRecords(from: tsv)

        return try await context.perform {
            var insertedIDs: [NSManagedObjectID] = []
            insertedIDs.reserveCapacity(records.count)
            var departmentCache: [String: CDDepartment] = [:]

            for record in records {
                let employee = CDEmployee(context: context)
                employee.mNo = record.mNo
                employee.mAge = record.mAge
                employee.mFirstName = record.mFirstName
                employee.mLastName_Optional = record.mLastNameOptional
                employee.mNickName_Transient = record.mNickNameTransient

                if let departmentName = record.departmentName {
                    employee.department = try fetchOrCreateDepartment(
                        named: departmentName,
                        in: context,
                        cache: &departmentCache
                    )
                }

                insertedIDs.append(employee.objectID)
            }

            if shouldSave && context.hasChanges {
                try context.save()
            }

            return insertedIDs
        }
    }
}
