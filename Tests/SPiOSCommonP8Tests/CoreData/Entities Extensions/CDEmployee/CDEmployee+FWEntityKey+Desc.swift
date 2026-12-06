//
//  CDEmployee+FWEntityKey+Desc.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 15/11/26.
//

import CoreData
import SPiOSCommonP8

extension CDEmployee: FWEntityKeysProvider {
    public enum FWEntityKeys: String, CaseIterable, FWEntityKey {
        case mAge
        case mFirstName
        case mLastName_Optional
        case mNickName_Transient
        case mNo
        case department

        public var keyPath: String {
            switch self {
            case .mAge: return #keyPath(CDEmployee.mAge)
            case .mFirstName: return #keyPath(CDEmployee.mFirstName)
            case .mLastName_Optional: return #keyPath(CDEmployee.mLastName_Optional)
            case .mNickName_Transient: return #keyPath(CDEmployee.mNickName_Transient)
            case .mNo: return #keyPath(CDEmployee.mNo)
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
