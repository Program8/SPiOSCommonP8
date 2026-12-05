//
//  ECD_IHome.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 15/11/26.
//

import CoreData
import SPiOSCommonP8

extension CD_IHome: FWEntityKeysProvider {
    public enum FWEntityKeys: String, CaseIterable, FWEntityKey {
        case mAge
        case mFirstName
        case mLastName_Optional
        case mNickName_Transient
        case mNo
        case features
        
        public var keyPath: String {
            switch self {
            case .mAge: return #keyPath(CD_IHome.mAge)
            case .mFirstName: return #keyPath(CD_IHome.mFirstName)
            case .mLastName_Optional: return #keyPath(CD_IHome.mLastName_Optional)
            case .mNickName_Transient: return #keyPath(CD_IHome.mNickName_Transient)
            case .mNo: return #keyPath(CD_IHome.mNo)
            case .features: return #keyPath(CD_IHome.relationshipFeatures)
            }
        }
    }
}
extension CD_IHome{
    
    public override var description: String{
        let na = "N/A"
        let ageText = mAge?.formatted(date: .abbreviated, time: .omitted) ?? na
        let firstNameText = mFirstName ?? na
        let lastNameText = mLastName_Optional ?? na
        let nickNameText = mNickName_Transient ?? na
        
        return "mNo=\(mNo), mAge=\(ageText), mFirstName=\(firstNameText), mLastName_Optional=\(lastNameText), mNickName_Transient=\(nickNameText)"
    }
}
