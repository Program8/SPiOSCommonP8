//
//  NSPersistentContainerBuilderTests.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 02/12/26.
//

import CoreData
import Testing
@testable import SPiOSCommonP8

@Suite("NSPersistentContaine Builder")
struct NSPersistentContainerBuilderTests{
    let modelName="CD-Model 123"
    @Test
    func modelFileInApp()throws{
        let builder = NSPersistentContainerBuilder(modelName: modelName, fileLocation: .app)
        let container = try builder.build()
    }
}
