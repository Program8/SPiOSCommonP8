//
//  CDEmployee+Delete.swift
//  SPiOSCommonP8
//
//  Created by Vijay Sachan on 07/12/26.
//
import SPiOSCommonP8
extension CDEmployee {
    static func deleteAllRecords(_ cdManager:FWCDManager) throws{
        let fetchRequestBuilder = FWFetchRequestBuilder(fetchRequest: CDEmployee.fetchRequest())
        let ctx=cdManager.context(for: .backgroundContext)
        var result=try cdManager.fetch(for: fetchRequestBuilder.build(), context:ctx)
        result=result.compactMap{
            //$0.department = nil
            $0.mNickName_Transient = "😆"
            ctx.delete($0)
            return $0
        }
        try ctx.save()
    }
}
