//
//  EFWCDManager+Read+Write.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 13/11/26.
//

import Foundation
import CoreData

public extension FWCDManager {
    
    func context(for type: ContextType) -> NSManagedObjectContext {
        switch type {
        case .viewContext:
            return container.viewContext
        case .backgroundContext:
            return container.newBackgroundContext()
        }
    }
    func fetch<T: NSManagedObject>(for request: NSFetchRequest<T>, context: NSManagedObjectContext) throws -> [T] {
        return try context.fetch(request)
    }
    func fetchDictionary(
        for request: NSFetchRequest<NSDictionary>,
        context: NSManagedObjectContext
    ) throws -> [[String: Any]] {
        let results = try context.fetch(request)
        return results.compactMap { $0 as? [String: Any] }
    }
    func save(context:NSManagedObjectContext)throws{
        if context.hasChanges {
            try context.save()
        }
    }
}
