//
//  CD+Root+Read.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 05/12/26.
//
import Testing
import SPiOSCommonP8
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
        try await CDTestManager.shared.peformOperationWithSetupAndInsert{ cdManager in
            let fetchRequestBuilder = FWFetchRequestBuilder(fetchRequest: CDEmployee.fetchRequest(),propertiesToFetch: [.mFirstName])
            let result=try cdManager.fetch(for: fetchRequestBuilder.build(), context: cdManager.context(for: .backgroundContext))
            print(result.compactMap{$0.mFirstName})
//            print("Data deleted = \(await cdManager.deleteAllData().totalDeleted)")
        }
    }
}
