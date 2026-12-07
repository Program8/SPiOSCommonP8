//
//  CDDepartment+FWEntityKey+Desc.swift
//  MasterSkills
//
//  Created by Vijay Sachan on 05/12/26.
//

import CoreData
import SPiOSCommonP8

extension CDDepartment: FWCDEntity {
    public static var entityName: String { "CDDepartment" }

    public enum AttributeKeys: String, CaseIterable, FWEntityKey {
        case name
        case city

        public var keyPath: String {
            switch self {
            case .name: return #keyPath(CDDepartment.name)
            case .city: return #keyPath(CDDepartment.city)
            }
        }
    }

    public enum RelationshipKeys: String, CaseIterable, FWEntityKey {
        case employees

        public var keyPath: String {
            switch self {
            case .employees: return #keyPath(CDDepartment.employees)
            }
        }
    }
}

extension CDDepartment {

    public override var description: String {
        let na = "N/A"
        let departmentName = name ?? na
        let employeeNames: String
        if let employeeSet = employees as? Set<CDEmployee>, !employeeSet.isEmpty {
            employeeNames = employeeSet
                .map { employee in
                    let first = employee.mFirstName ?? na
                    let last = employee.mLastName_Optional ?? na
                    return "\(first) \(last)".trimmingCharacters(in: .whitespaces)
                }
                .joined(separator: ", ")
        } else {
            employeeNames = na
        }

        return "name=\(departmentName), employees=\(employeeNames)"
    }
}
