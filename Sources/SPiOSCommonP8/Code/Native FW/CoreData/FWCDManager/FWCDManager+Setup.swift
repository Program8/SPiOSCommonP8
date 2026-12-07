//
//  FWCDManager.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 08/11/26.
//

import CoreData
public enum ContextType{
    case viewContext,backgroundContext
}
public final class FWCDManager: FWLoggerDelegate,Sendable {
    
    let container: NSPersistentContainer

    /// Loads a persistent container configured via a container builder.
    public init(container: NSPersistentContainer)async throws {
        self.container = container
        try await loadPersistentStores()
    }
    private func loadPersistentStores()async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Swift.Error>) in
            container.loadPersistentStores { [weak self] persistentStoreDescription, error in
                guard let self = self else { continuation.resume(throwing: Error.managerDeallocated); return }
                
                if let error = error {
                    self.mLogError(msg: "Failed to load persistent store: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                    
                } else {
                    let description = persistentStoreDescription
                    // Check if persistent history tracking is enabled in options
                    let historyTrackingEnabled: String = {
                        if let trackingValue = description.options[NSPersistentHistoryTrackingKey] as? NSNumber {
                            return trackingValue.boolValue ? "Yes" : "No"
                        }
                        return "No"
                    }()
                    
                    // Get SQLite pragmas if available
                    let sqlitePragmas = description.options[NSSQLitePragmasOption] ?? ("None") as NSObject
                    
                    // Printing all details of persistentStoreDescription
                    self.mLogInfo(msg: """
                Persistent Store Loaded Successfully:
                - Type: \(description.type)
                - Configuration Name: \(description.configuration ?? "nil")
                - URL: \(description.url?.absoluteString ?? "nil")
                - Options: \(description.options)
                - Read-Only: \(description.isReadOnly)
                - SQLite Pragmas: \(sqlitePragmas)
                - History Tracking Enabled: \(historyTrackingEnabled)
                - Full Description: \(description)
                """)
                    continuation.resume(returning: ())
                }
            }
        }
    }
}
