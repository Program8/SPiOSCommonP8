//
//  ECD_IHome+Insert.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 23/11/26.
//

internal import CoreData
import Foundation

extension CD_IHome {
    enum SeedError: LocalizedError {
        case invalidTSVFormat
        case invalidDate(String)
        case invalidNumber(String)

        var errorDescription: String? {
            switch self {
            case .invalidTSVFormat:
                return "Invalid TSV format: expected header row and 5 tab-separated columns per row."
            case .invalidDate(let value):
                return "Invalid ISO-8601 date string for mAge: '\(value)'."
            case .invalidNumber(let value):
                return "Invalid Int64 value for mNo: '\(value)'."
            }
        }
    }

    static let sampleTSV = """
    mNo\tmAge\tmFirstName\tmLastName_Optional\tmNickName_Transient
    1\t2002-11-23\tAarav\tSharma\tAvi
    2\t1995-11-23\tPriya\tPatel\tPihu
    3\t1998-11-23\tRohan\tVerma\tRonny
    4\t1991-11-23\tAnanya\tNair\tAnnie
    5\t2004-11-23\tKabir\tMehta\tKabbu
    6\t1997-11-23\tSneha\tIyer\tSnehu
    7\t1986-11-23\tVikram\tRao\tVicky
    8\t1999-11-23\tMeera\tKulkarni\tMira
    9\t1993-11-23\tArjun\tDesai\tAJ
    10\t2000-11-23\tDiya\tKapoor\tDidi
    """

    private struct ParsedHomeRecord {
        let mNo: Int64
        let mAge: Date
        let mFirstName: String
        let mLastNameOptional: String?
        let mNickNameTransient: String?
    }

    private static func parseRecords(from tsv: String) throws -> [ParsedHomeRecord] {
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
            guard columns.count == 5 else {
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

            return ParsedHomeRecord(
                mNo: mNo,
                mAge: ageDate,
                mFirstName: firstName ?? "",
                mLastNameOptional: lastNameOptional,
                mNickNameTransient: nickNameTransient
            )
        }
    }

    /// Parses TSV data and inserts `CD_IHome` records into the given context.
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

            for record in records {
                let home = CD_IHome(context: context)
                home.mNo = record.mNo
                home.mAge = record.mAge
                home.mFirstName = record.mFirstName
                home.mLastName_Optional = record.mLastNameOptional
                home.mNickName_Transient = record.mNickNameTransient
                insertedIDs.append(home.objectID)
            }

            if shouldSave && context.hasChanges {
                try context.save()
            }

            return insertedIDs
        }
    }
}
