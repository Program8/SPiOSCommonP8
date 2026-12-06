//
//  CDEmployee+CoreDataProperties.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 06/12/26.
//
//

public import Foundation
public import CoreData


public typealias CDEmployeeCoreDataPropertiesSet = NSSet

extension CDEmployee {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDEmployee> {
        return NSFetchRequest<CDEmployee>(entityName: "CDEmployee")
    }

    @NSManaged public var mAge: Date?
    @NSManaged public var mFirstName: String?
    @NSManaged public var mLastName_Optional: String?
    @NSManaged public var mNickName_Transient: String?
    @NSManaged public var mNo: Int64
    @NSManaged public var department: CDDepartment?

}
