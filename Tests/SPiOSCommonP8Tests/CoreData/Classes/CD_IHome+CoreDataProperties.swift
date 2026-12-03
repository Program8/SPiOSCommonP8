//
//  CD_IHome+CoreDataProperties.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 02/12/26.
//
//

public import Foundation
public import CoreData


public typealias CD_IHomeCoreDataPropertiesSet = NSSet

extension CD_IHome {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CD_IHome> {
        return NSFetchRequest<CD_IHome>(entityName: "CD_IHome")
    }

    @NSManaged public var mAge: Date?
    @NSManaged public var mFirstName: String?
    @NSManaged public var mLastName_Optional: String?
    @NSManaged public var mNickName_Transient: String?
    @NSManaged public var mNo: Int64
    @NSManaged public var features: NSSet?

}

// MARK: Generated accessors for features
extension CD_IHome {

    @objc(addFeaturesObject:)
    @NSManaged public func addToFeatures(_ value: CD_IHomeFeatures)

    @objc(removeFeaturesObject:)
    @NSManaged public func removeFromFeatures(_ value: CD_IHomeFeatures)

    @objc(addFeatures:)
    @NSManaged public func addToFeatures(_ values: NSSet)

    @objc(removeFeatures:)
    @NSManaged public func removeFromFeatures(_ values: NSSet)

}
