//
//  CD_IHomeFeatures+CoreDataProperties.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 02/12/26.
//
//

public import Foundation
public import CoreData


public typealias CD_IHomeFeaturesCoreDataPropertiesSet = NSSet

extension CD_IHomeFeatures {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CD_IHomeFeatures> {
        return NSFetchRequest<CD_IHomeFeatures>(entityName: "CD_IHomeFeatures")
    }

    @NSManaged public var feattureName: String?
    @NSManaged public var relationshipHome: CD_IHome?

}
