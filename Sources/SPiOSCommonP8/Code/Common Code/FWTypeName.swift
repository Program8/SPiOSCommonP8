//
//  FWTypeName.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 05/12/26.
//


public protocol FWTypeName{
     var typeName:String{get}
}
public extension FWTypeName{
    var typeName:String{
        String(describing: Self.self)
    }
}
