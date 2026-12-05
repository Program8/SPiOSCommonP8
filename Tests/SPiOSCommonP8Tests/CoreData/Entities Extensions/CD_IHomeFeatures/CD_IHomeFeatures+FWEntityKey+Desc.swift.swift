//
//  ECD_IHomeFeatures+FWEntityKey+Desc.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 05/12/26.
//

import CoreData
import SPiOSCommonP8

extension CD_IHomeFeatures: FWEntityKeysProvider {
    public enum FWEntityKeys: String, CaseIterable, FWEntityKey {
        case featureName
        case relationshipHome

        public var keyPath: String {
            switch self {
            case .featureName: return #keyPath(CD_IHomeFeatures.featureName)
            case .relationshipHome: return #keyPath(CD_IHomeFeatures.relationshipHome)
            }
        }
    }
}

extension CD_IHomeFeatures {

    public override var description: String {
        let na = "N/A"
        let featureNameText = featureName ?? na
//        let homeText = relationshipHome?.description ?? na

        return "featureName=\(featureNameText)"
    }
}
