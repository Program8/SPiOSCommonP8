//
//  CD+Root+Read.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 05/12/26.
//
import Testing
import SPiOSCommonP8
import CoreData
extension CDRootTest.Read: FWTypeName {
    @Test
    func one() {
        print("Order > \(typeName) 1")
    }
    @Test
    func two() {
        print("Order > \(typeName) 2")
    }
    @Test
    func readEmployeeName() async throws{
//        let cdManager=try await CDTestManager.shared.cdManagerWithSetupDeleteAndInsert
//        let fetchRequestBuilder = FWFetchRequestBuilder(fetchRequest: CDEmployee.fetchRequest(),propertiesToFetch: [.mAge])
//        let fetchRequest=fetchRequestBuilder.build()
//        print("Predicate Format :  \(fetchRequest.predicate?.debugDescription ?? N_A)")
//        let ctx=cdManager.context(for: .backgroundContext)
//        let result=try cdManager.fetch(for:fetchRequest, context:ctx)
//        print(result.compactMap{$0.mFirstName})
    }
    /**
    `NSFetchRequestResult` = `dictionaryResultType` (NSDictionary)
     Fetch Relationship object (Read few attributes only)
    //══════════════════════════════════════
     */
    @Test
    func fetchEmployeeAndDepartmentNames() async throws {
        let cdManager = try await CDTestManager.shared.cdManagerWithSetupDeleteAndInsert
        let context = cdManager.context(for: .backgroundContext)
        let fetchRequestBuilder = FWFetchRequestBuilder<CDEmployee>()

        // Attributes
        let mFirstName = CDEmployee.AttributeKeys.mFirstName
        let mLastName_Optional = CDEmployee.AttributeKeys.mLastName_Optional

        // Relationship
        let departmentNameKey = FWRelationshipEntityAttributeKey<CDEmployee, CDDepartment>(
            relationship: .department,
            attribute: .name
        )

        let request = fetchRequestBuilder.buildDictionaryRequest(
            propertiesToFetch: [mFirstName, mLastName_Optional],
            relationshipAttributesToFetch: [.init(departmentNameKey)]
        )

        let rows = try cdManager.fetchDictionary(for: request, context: context)
        let tupleArray = rows.map { dict in
            let first = dict.fwCDValue(for: mFirstName, as: String.self)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            var inferredLast:String? = dict.fwCDValue(for: mLastName_Optional)
            inferredLast = inferredLast?.trimmingCharacters(in: .whitespacesAndNewlines)
                
            let fullName = [first, inferredLast ?? ""].filter { !$0.isEmpty }.joined(separator: " ")

            let departmentName = dict.fwCDValue(
                for: departmentNameKey,
                as: String.self,
                default: "N/A"
            )

            return (
                employeeName: fullName.isEmpty ? "N/A" : fullName,
                departmentName: departmentName
            )
        }

        for (employeeName, departmentName) in tupleArray.shuffled() {
            print("\t\(employeeName) ---- \(departmentName)")
        }
    }
}

