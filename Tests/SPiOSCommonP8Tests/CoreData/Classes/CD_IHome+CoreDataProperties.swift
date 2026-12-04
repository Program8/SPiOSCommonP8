//
//  CD_IHome+CoreDataProperties.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 04/12/26.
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
    @NSManaged public var relationshipFeatures: NSSet?

}

// MARK: Generated accessors for relationshipFeatures
extension CD_IHome {

    @objc(addRelationshipFeaturesObject:)
    @NSManaged public func addToRelationshipFeatures(_ value: CD_IHomeFeatures)

    @objc(removeRelationshipFeaturesObject:)
    @NSManaged public func removeFromRelationshipFeatures(_ value: CD_IHomeFeatures)

    @objc(addRelationshipFeatures:)
    @NSManaged public func addToRelationshipFeatures(_ values: NSSet)

    @objc(removeRelationshipFeatures:)
    @NSManaged public func removeFromRelationshipFeatures(_ values: NSSet)

}
