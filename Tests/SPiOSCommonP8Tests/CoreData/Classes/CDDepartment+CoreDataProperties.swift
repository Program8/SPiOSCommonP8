//
//  CDDepartment+CoreDataProperties.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 07/12/26.
//
//

public import Foundation
public import CoreData


public typealias CDDepartmentCoreDataPropertiesSet = NSSet

extension CDDepartment {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDDepartment> {
        return NSFetchRequest<CDDepartment>(entityName: "CDDepartment")
    }

    @NSManaged public var name: String?
    @NSManaged public var city: String?
    @NSManaged public var employees: NSSet?

}

// MARK: Generated accessors for employees
extension CDDepartment {

    @objc(addEmployeesObject:)
    @NSManaged public func addToEmployees(_ value: CDEmployee)

    @objc(removeEmployeesObject:)
    @NSManaged public func removeFromEmployees(_ value: CDEmployee)

    @objc(addEmployees:)
    @NSManaged public func addToEmployees(_ values: NSSet)

    @objc(removeEmployees:)
    @NSManaged public func removeFromEmployees(_ values: NSSet)

}
