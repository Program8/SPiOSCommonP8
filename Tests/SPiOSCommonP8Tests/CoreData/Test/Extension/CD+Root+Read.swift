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
        let cdManager=try await CDTestManager.shared.cdManagerWithSetupDeleteAndInsert
        let fetchRequestBuilder = FWFetchRequestBuilder(fetchRequest: CDEmployee.fetchRequest())
        let ctx=cdManager.context(for: .backgroundContext)
        let result=try cdManager.fetch(for: fetchRequestBuilder.build(), context:ctx)
        print(result.compactMap{$0.mFirstName})
    }
}
