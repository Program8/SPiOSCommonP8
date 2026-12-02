import SPiOSCommonP8
internal import CoreData

class CDTestManager:Demoable, FWLoggerDelegate {
     let fwCDManager:FWCDManager
    func demo() {
        //        Task{
        //            do{
        //                try await flow1()
        //            }catch{
        //                self.mLogError(msg: error.localizedDescription)
        //            }
        //        }
    }
    init() async {
        //══════════════════════════════════════
        // MARK: - Setup
        //══════════════════════════════════════
        let builder=NSPersistentContainerBuilder(modelName: "CD-Model",fileLocation: .app)
        let container = try! builder.build()
        fwCDManager = try! await FWCDManager(container: container)
    }
    func mPrint(_ list:[CD_IHome]){
        self.mLogInfo(msg: "List count: \(list.count)")
        for item in list{
            print(item)
        }
    }
    @discardableResult
    public func flowRead(_ ctx: NSManagedObjectContext? = nil)async throws ->[CD_IHome]  {
        let context: NSManagedObjectContext = ctx ?? fwCDManager.context(for: .backgroundContext)
        let read={
            let list=try CD_IHome.mReadAllRecords(context: context)
            return list
        }
        let list = try read()
        mPrint(list)
        return list
    }
    public func flowInsert() async throws {
        //══════════════════════════════════════
        // MARK: - Context
        //══════════════════════════════════════
        let context = fwCDManager.context(for: .backgroundContext)
        let list = try await flowRead(context)
        //══════════════════════════════════════
        // MARK: - Create If Emoty
        //══════════════════════════════════════
        if list.isEmpty{
            let insertedObjectIDs = try  await CD_IHome.mInsertRecords(in: context)
            print("Inserted \(insertedObjectIDs.count) records.")
            _ = try await flowRead(context)
        }
    }
    public func flowReadWithPredicate(_ ctx: NSManagedObjectContext? = nil)async throws {
        let context: NSManagedObjectContext = ctx ?? fwCDManager.context(for: .backgroundContext)
        let list=try fwCDManager.fetch(for: fetchRequest1(), context: context)
        mPrint(list)
        
    }
}
//══════════════════════════════════════
// MARK: - Predicate
//══════════════════════════════════════

extension CDTestManager{
    func fetchRequest1() -> NSFetchRequest<CD_IHome> {
        let fRBuilder=FWFetchRequestBuilder(fetchRequest: CD_IHome.fetchRequest())
        let pBuilder=FWPredicateBuilder<CD_IHome>()
        let sdBuilder=FWSortDescriptorBuilder<CD_IHome>()
        
//        _ = try? pBuilder.q(key: .mFirstName, .equalTo, "Priya")
        
        
        sdBuilder.add(.mFirstName)
        
        fRBuilder.predicate(pBuilder.build())
        fRBuilder.sortDescriptors(sdBuilder.build())
        return fRBuilder.build()
    }
}
