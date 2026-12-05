//
//  CD+Root+Setup.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 05/12/26.
//
import Testing
import SPiOSCommonP8
extension CDRootTest.Setup:FWTypeName {
    @Test
    func one() {
        print("Order > \(typeName) 1")
    }
    @Test
    func two() {
        print("Order > \(typeName) 2")
    }
}
