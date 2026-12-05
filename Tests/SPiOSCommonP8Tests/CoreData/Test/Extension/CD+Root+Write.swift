//
//  CD+Root+Write.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 05/12/26.
//
import Testing
import SPiOSCommonP8
extension CDRootTest.Write:FWTypeName {
    @Test
    func one() async {
        print("Order > \(typeName) 1 and sleeping for 2 secs" )
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 secs
    }
    @Test
    func two() {
        print("Order > \(typeName) 2")
    }
}
