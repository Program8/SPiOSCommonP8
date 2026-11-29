//
//  FWFetchRequestBuilder.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 29/11/26.
//

import CoreData
import Foundation

/// A fluent builder for constructing `NSFetchRequest` instances for Core Data entities
/// conforming to `EntityKeysProvider`.
public final class FWFetchRequestBuilder<Root: NSManagedObject & EntityKeysProvider> {

    private let fetchRequest: NSFetchRequest<Root>

    private var predicate: NSPredicate?
    private var sortDescriptors: [NSSortDescriptor] = []
    private var fetchLimit: Int?
    private var fetchOffset: Int?
    private var fetchBatchSize: Int?
    private var returnsObjectsAsFaults: Bool?
    private var includesPendingChanges: Bool?
    private var relationshipKeyPathsForPrefetching: [String]?
    private var resultType: NSFetchRequestResultType?

    public init(entityName: String) {
        self.fetchRequest = NSFetchRequest<Root>(entityName: entityName)
    }

    /// Initializes the builder with a raw fetch request auto-generated for the core data  entity,
    /// for example:
    /// ```swift
    /// @nonobjc public class func fetchRequest() -> NSFetchRequest<CoreDataEntity> {
    ///     return NSFetchRequest<CoreDataEntity>(entityName: "CoreDataEntity")
    /// }
    /// ```
    public init(fetchRequest: NSFetchRequest<Root>) {
        self.fetchRequest = fetchRequest
    }

    /// Resets all configured fetch options back to their defaults so the builder
    /// can be reused.
    @discardableResult
    public func reset() -> Self {
        predicate = nil
        sortDescriptors.removeAll()
        fetchLimit = nil
        fetchOffset = nil
        fetchBatchSize = nil
        returnsObjectsAsFaults = nil
        includesPendingChanges = nil
        relationshipKeyPathsForPrefetching = nil
        resultType = nil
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

    @discardableResult
    public func addSortDescriptor(_ descriptor: NSSortDescriptor) -> Self {
        self.sortDescriptors.append(descriptor)
        return self
    }

    @discardableResult
    public func addSortDescriptors(_ descriptors: [NSSortDescriptor]) -> Self {
        self.sortDescriptors.append(contentsOf: descriptors)
        return self
    }

    // MARK: - Pagination, Batching & Faulting

    @discardableResult
    public func fetchLimit(_ limit: Int?) -> Self {
        self.fetchLimit = limit
        return self
    }

    @discardableResult
    public func fetchOffset(_ offset: Int?) -> Self {
        self.fetchOffset = offset
        return self
    }

    @discardableResult
    public func fetchBatchSize(_ batchSize: Int?) -> Self {
        self.fetchBatchSize = batchSize
        return self
    }

    @discardableResult
    public func returnsObjectsAsFaults(_ enabled: Bool?) -> Self {
        self.returnsObjectsAsFaults = enabled
        return self
    }

    @discardableResult
    public func includesPendingChanges(_ enabled: Bool?) -> Self {
        self.includesPendingChanges = enabled
        return self
    }

    @discardableResult
    public func prefetchingRelationships(_ keys: [Root.EntityKeys]?) -> Self {
        self.relationshipKeyPathsForPrefetching = keys?.map(\.keyPath)
        return self
    }

    @discardableResult
    public func resultType(_ type: NSFetchRequestResultType?) -> Self {
        self.resultType = type
        return self
    }

    // MARK: - Build

    /// Applies the configured options onto the underlying `NSFetchRequest<Root>` and returns it.
    public func build() -> NSFetchRequest<Root> {
        fetchRequest.predicate = predicate
        fetchRequest.sortDescriptors = sortDescriptors.isEmpty ? nil : sortDescriptors
        fetchRequest.fetchLimit = fetchLimit ?? 0
        fetchRequest.fetchOffset = fetchOffset ?? 0
        fetchRequest.fetchBatchSize = fetchBatchSize ?? 0
        if let returnsObjectsAsFaults {
            fetchRequest.returnsObjectsAsFaults = returnsObjectsAsFaults
        }
        if let includesPendingChanges {
            fetchRequest.includesPendingChanges = includesPendingChanges
        }
        fetchRequest.relationshipKeyPathsForPrefetching = relationshipKeyPathsForPrefetching
        if let resultType {
            fetchRequest.resultType = resultType
        }
        return fetchRequest
    }
}
