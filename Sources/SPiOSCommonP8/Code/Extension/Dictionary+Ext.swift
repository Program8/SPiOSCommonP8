//
//  Dictionary+Ext.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 08/12/26.
//
import CoreData
// Core Data
public extension Dictionary where Key == String, Value == Any {
    /// Reads a value for an `FWEntityKey` and returns it typed as `T?` (returns `nil` if missing or `NSNull`).
    ///
    /// ```swift
    ///
    /// let explicitFirstName = dict.fwCDValue(for: CDEmployee.AttributeKeys.mFirstName, as: String.self)
    /// let inferredFirstName: String? = dict.fwCDValue(for: CDEmployee.AttributeKeys.mFirstName)
    ///
    /// ```
    func fwCDValue<T>(
        for key: any FWEntityKey,
        as type: T.Type = T.self
    ) -> T? {
        guard let rawValue = self[key.keyPath], !(rawValue is NSNull) else {
            return nil
        }
        return rawValue as? T
    }

    /// Reads a value for a `FWRelationshipKeyPath` and returns it typed as `T?` (returns `nil` if missing or `NSNull`).
    func fwCDValue<Root: FWEntityRelationshipKeys, Target: FWEntityAttributeKeys, T>(
        for relationshipKeyPath: FWRelationshipEntityAttributeKey<Root, Target>,
        as type: T.Type = T.self
    ) -> T? {
        guard let rawValue = self[relationshipKeyPath.keyPath], !(rawValue is NSNull) else {
            return nil
        }
        return rawValue as? T
    }


    /// Reads a typed value for an `FWEntityKey`, returning `defaultValue` if missing or `NSNull`.
    func fwCDValue<T>(
        for key: any FWEntityKey,
        as type: T.Type = T.self,
        default defaultValue: @autoclosure () -> T
    ) -> T {
        self.fwCDValue(for: key, as: T.self) ?? defaultValue()
    }

    /// Reads a typed value for a `FWRelationshipKeyPath`, returning `defaultValue` if missing or `NSNull`.
    func fwCDValue<Root: FWEntityRelationshipKeys, Target: FWEntityAttributeKeys, T>(
        for relationshipKeyPath: FWRelationshipEntityAttributeKey<Root, Target>,
        as type: T.Type = T.self,
        default defaultValue: @autoclosure () -> T
    ) -> T {
        self.fwCDValue(for: relationshipKeyPath, as: T.self) ?? defaultValue()
    }
}
