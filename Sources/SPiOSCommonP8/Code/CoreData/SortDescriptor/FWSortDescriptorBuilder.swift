//
//  FWSortDescriptorBuilder.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 29/11/26.
//

import CoreData
import Foundation

/// A fluent sort descriptor builder for Core Data fetch requests and KVC-compatible
/// collections, aligned with `FWPredicateBuilder`.
///
/// - Parameter Root: The Core Data entity class (`NSManagedObject` subclass) that
///   conforms to `EntityKeysProvider` so attribute references are type-checked via
///   `Root.EntityKeys` rather than raw `String` keys[cite: 4].
public final class FWSortDescriptorBuilder<Root: NSManagedObject & EntityKeysProvider> {

    /// Shorthand alias for `NSSortDescriptor`.
    public typealias SD = NSSortDescriptor

    private var sortDescriptors: [NSSortDescriptor] = []

    public init(_ sortDescriptors: [NSSortDescriptor] = []) {
        self.sortDescriptors = sortDescriptors
    }

    /// Clears all accumulated sort descriptors so the builder instance can be
    /// reused for a new query.
    @discardableResult
    public func reset() -> Self {
        sortDescriptors.removeAll()
        return self
    }

    /// Appends a sort descriptor using the attribute's default comparison selector.
    @discardableResult
    public func sort(_ key: Root.EntityKeys, ascending: Bool = true) -> Self {
        sortDescriptors.append(SD(key: key.keyPath, ascending: ascending))
        return self
    }

    /// Appends a sort descriptor with a custom Objective-C comparison selector.
    @discardableResult
    public func sort(
        _ key: Root.EntityKeys,
        ascending: Bool = true,
        selector: Selector?
    ) -> Self {
        sortDescriptors.append(SD(key: key.keyPath, ascending: ascending, selector: selector))
        return self
    }

    /// Appends a sort descriptor backed by a custom comparison closure.
    @discardableResult
    public func sort(
        _ key: Root.EntityKeys,
        ascending: Bool = true,
        comparator cmptr: @escaping Comparator
    ) -> Self {
        sortDescriptors.append(SD(key: key.keyPath, ascending: ascending, comparator: cmptr))
        return self
    }

    /// Appends an existing `NSSortDescriptor` directly.
    @discardableResult
    public func add(_ descriptor: NSSortDescriptor) -> Self {
        sortDescriptors.append(descriptor)
        return self
    }

    /// Appends a case-insensitive string sort (`caseInsensitiveCompare:`).
    @discardableResult
    public func sortCaseInsensitive(_ key: Root.EntityKeys, ascending: Bool = true) -> Self {
        sortDescriptors.append(
            SD(
                key: key.keyPath,
                ascending: ascending,
                selector: #selector(NSString.caseInsensitiveCompare(_:))
            )
        )
        return self
    }

    /// Appends a locale-aware, Finder-style string sort (`localizedStandardCompare:`).
    @discardableResult
    public func sortLocalizedStandard(_ key: Root.EntityKeys, ascending: Bool = true) -> Self {
        sortDescriptors.append(
            SD(
                key: key.keyPath,
                ascending: ascending,
                selector: #selector(NSString.localizedStandardCompare(_:))
            )
        )
        return self
    }

    /// Returns a new builder with each descriptor's sort direction reversed.
    public func reversed() -> FWSortDescriptorBuilder<Root> {
        let reversedItems = sortDescriptors.compactMap {
            $0.reversedSortDescriptor as? NSSortDescriptor
        }
        return FWSortDescriptorBuilder<Root>(reversedItems)
    }

    /// Finalizes and returns the ordered `[NSSortDescriptor]` array.
    public func build() -> [NSSortDescriptor] {
        sortDescriptors
    }
}

//══════════════════════════════════════
// MARK: - Ext 1 - Demo
//══════════════════════════════════════

private final class DemoSortUser: NSManagedObject, EntityKeysProvider {
    @NSManaged var name: String
    @NSManaged var age: Int

    enum EntityKeys: String, CaseIterable, EntityKey {
        case name
        case age

        var keyPath: String {
            switch self {
            case .name: return #keyPath(DemoSortUser.name)
            case .age: return #keyPath(DemoSortUser.age)
            }
        }
    }
}

extension FWSortDescriptorBuilder: Demoable {
    public func demo() {
        let builder = FWSortDescriptorBuilder<DemoSortUser>()

        let descriptors = builder
            .reset()
            .sortLocalizedStandard(.name, ascending: true)
            .sort(.age, ascending: false)
            .build()

        _ = descriptors
    }
}
