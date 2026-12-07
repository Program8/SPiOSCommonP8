//
//  CDEmployee+FWEntityKey+Desc.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 15/11/26.
//

import CoreData
import SPiOSCommonP8

extension CDEmployee: FWCDEntity {
    public static var entityName: String { "CDEmployee" }

    public enum AttributeKeys: String, CaseIterable, FWEntityKey {
        case mAge
        case mFirstName
        case mLastName_Optional
        case mNickName_Transient
        case mNo

        public var keyPath: String {
            switch self {
            case .mAge: return #keyPath(CDEmployee.mAge)
            case .mFirstName: return #keyPath(CDEmployee.mFirstName)
            case .mLastName_Optional: return #keyPath(CDEmployee.mLastName_Optional)
            case .mNickName_Transient: return #keyPath(CDEmployee.mNickName_Transient)
            case .mNo: return #keyPath(CDEmployee.mNo)
            }
        }
    }

    /// Relationship-only keys accepted by `prefetchingRelationships(_:)`.
    /// Attribute keys such as `mFirstName` intentionally do not appear here.
    public enum RelationshipKeys: String, CaseIterable, FWEntityKey {
        case department

        public var keyPath: String {
            switch self {
            case .department: return #keyPath(CDEmployee.department)
            }
        }
    }
}

extension CDEmployee {

    public override var description: String {
        let na = "N/A"
        let ageText = mAge?.formatted(date: .abbreviated, time: .omitted) ?? na
        let firstNameText = mFirstName ?? na
        let lastNameText = mLastName_Optional ?? na
        let nickNameText = mNickName_Transient ?? na
        let departmentText = department?.name ?? na

        return "mNo=\(mNo), mAge=\(ageText), mFirstName=\(firstNameText), mLastName_Optional=\(lastNameText), mNickName_Transient=\(nickNameText), department=\(departmentText)"
    }
}
