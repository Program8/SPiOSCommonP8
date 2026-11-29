//
//  FWSortDescriptorBuilder.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 29/11/26.
//

import CoreData
import Foundation

/// Sort direction passed to `FWSortDescriptorBuilder` methods.
public enum FWSortDirection {
    case ascending
    case descending

    public var isAscending: Bool {
        switch self {
        case .ascending:
            return true
        case .descending:
            return false
        }
    }
}

/// String/object comparison selector options for `NSSortDescriptor`.
public enum FWSortSelector {
    /// No custom selector (`nil`): uses the attribute's default comparison (`compare:`).
    /// For strings, default comparison is case-sensitive and diacritic-sensitive,
    /// and uppercase letters come before lowercase letters.
    case `default`

    /// Case-insensitive comparison (`#selector(NSString.caseInsensitiveCompare(_:))`):
    /// ignores uppercase vs. lowercase differences (`A` vs `a`), while keeping
    /// diacritic/accent distinctions.
    case caseInsensitive

    /// Localized standard comparison (`#selector(NSString.localizedStandardCompare(_:))`):
    /// user-locale-aware, case-insensitive, and natural/diacritic-friendly ordering
    /// (similar to Finder sorting).
    case localizedStandard

    public var selector: Selector? {
        switch self {
        case .default:
            return nil
        case .caseInsensitive:
            return #selector(NSString.caseInsensitiveCompare(_:))
        case .localizedStandard:
            return #selector(NSString.localizedStandardCompare(_:))
        }
    }
}

/// A fluent sort descriptor builder for Core Data fetch requests and KVC-compatible
/// collections, aligned with `FWPredicateBuilder`[cite: 4].
///
/// - Parameter Root: The Core Data entity class (`NSManagedObject` subclass) that
///   conforms to `EntityKeysProvider` so attribute references are type-checked via
///   `Root.EntityKeys` rather than raw `String` keys[cite: 4].
public final class FWSortDescriptorBuilder<Root: NSManagedObject & EntityKeysProvider> {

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

    /// Appends a single `NSSortDescriptor`.
    @discardableResult
    public func add(_ descriptor: NSSortDescriptor) -> Self {
        sortDescriptors.append(descriptor)
        return self
    }

    /// Appends multiple `NSSortDescriptor` instances.
    @discardableResult
    public func add(_ descriptors: [NSSortDescriptor]) -> Self {
        sortDescriptors.append(contentsOf: descriptors)
        return self
    }

    /// Appends variadic `NSSortDescriptor` instances.
    @discardableResult
    public func add(_ descriptors: NSSortDescriptor...) -> Self {
        sortDescriptors.append(contentsOf: descriptors)
        return self
    }

    /// Appends a sort descriptor for a typed entity key using `FWSortDirection` and `FWSortSelector`.
    @discardableResult
    public func add(
        _ key: Root.EntityKeys,
        direction: FWSortDirection = .ascending,
        selector: FWSortSelector = .default
    ) -> Self {
        sortDescriptors.append(
            NSSortDescriptor(
                key: key.keyPath,
                ascending: direction.isAscending,
                selector: selector.selector
            )
        )
        return self
    }

    /// Appends a sort descriptor for a typed entity key backed by a custom comparison closure.
    @discardableResult
    public func add(
        _ key: Root.EntityKeys,
        direction: FWSortDirection = .ascending,
        comparator cmptr: @escaping Comparator
    ) -> Self {
        sortDescriptors.append(
            NSSortDescriptor(
                key: key.keyPath,
                ascending: direction.isAscending,
                comparator: cmptr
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

        // Single & multi-key via typed keys + direction + selector
        let descriptors = builder
            .reset()
            .add(.name, direction: .ascending, selector: .localizedStandard)
            .add(.age, direction: .descending, selector: .default)
            .build()

        // Single or multiple NSSortDescriptor passed to `add`
        let extraDesc = NSSortDescriptor(key: DemoSortUser.EntityKeys.name.keyPath, ascending: false)
        let combined = FWSortDescriptorBuilder<DemoSortUser>()
            .add(extraDesc)
            .add(descriptors)
            .build()

        _ = combined
    }
}
