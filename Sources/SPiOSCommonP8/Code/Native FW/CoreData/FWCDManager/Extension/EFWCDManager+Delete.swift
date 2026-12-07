//
//  EFWCDManager+Delete.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 05/12/26.
//

import CoreData

extension FWCDManager{
    public struct DeleteAllSummary: Sendable {
        public let perEntityCounts: [String: Int]
        public var totalDeleted: Int {
            perEntityCounts.values.reduce(0, +)
        }

        public var formattedDescription: String {
            let lines = perEntityCounts
                .sorted { $0.key < $1.key }
                .map { "- \($0.key): \($0.value) rows deleted" }
            return """
            Deleted All Data Summary:
            \(lines.joined(separator: "\n"))
            Total Rows Deleted: \(totalDeleted)
            """
        }
    }
    /**
     1. This will delete records only when delete rule is satisfied else below type of error will occur
     "Caught error: Error Domain=NSCocoaErrorDomain Code=134060 "A Core Data error occurred." UserInfo={Reason=Delete rule is not supported for batch deletes, Relationship=CDDepartment.employees}"
     */
    @discardableResult
        public func deleteAllData() async throws -> DeleteAllSummary {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<DeleteAllSummary, Swift.Error>) in
                let entityNames = container.managedObjectModel.entities.compactMap { $0.name }
                guard !entityNames.isEmpty else {
                    continuation.resume(returning: DeleteAllSummary(perEntityCounts: [:]))
                    return
                }

                let viewContext = container.viewContext
                let context = container.newBackgroundContext()
                context.perform {
                    do {
                        var counts: [String: Int] = [:]
                        var deletedObjectIDs: [NSManagedObjectID] = []

                        for entityName in entityNames {
                            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)

                            let countRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
                            countRequest.resultType = .resultTypeCount
                            let countResult = try context.execute(countRequest) as? NSBatchDeleteResult
                            counts[entityName] = countResult?.result as? Int ?? 0

                            let idRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
                            let idBatchDelete = NSBatchDeleteRequest(fetchRequest: idRequest)
                            idBatchDelete.resultType = .resultTypeObjectIDs
                            let idResult = try context.execute(idBatchDelete) as? NSBatchDeleteResult
                            if let objectIDs = idResult?.result as? [NSManagedObjectID], !objectIDs.isEmpty {
                                deletedObjectIDs.append(contentsOf: objectIDs)
                            }
                        }

                        if !deletedObjectIDs.isEmpty {
                            NSManagedObjectContext.mergeChanges(
                                fromRemoteContextSave: [NSDeletedObjectsKey: deletedObjectIDs],
                                into: [viewContext]
                            )
                        }

                        let summary = DeleteAllSummary(perEntityCounts: counts)
                        continuation.resume(returning: summary)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            }
        }
}
