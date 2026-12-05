//
//  EFWCDManager+Error.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 30/11/26.
//

import Foundation

extension FWCDManager {
    public enum Error: LocalizedError {
        case managerDeallocated

        public var errorDescription: String? {
            switch self {
            case .managerDeallocated:
                return "FWCDManager was deallocated before persistent stores finished loading."
            }
        }
    }
}
