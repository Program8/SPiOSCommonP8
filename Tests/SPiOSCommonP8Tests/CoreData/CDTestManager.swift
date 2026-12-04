import SPiOSCommonP8
import CoreData

actor CDTestManager:FWLoggerDelegate {
    static let shared:CDTestManager = CDTestManager()
    private var initializationTask: Task<Void, Never>?
    private var fwCDManager: FWCDManager!
    private init() {}
    var coreDataManager: FWCDManager {
        get async {
            if let fwCDManager {
                return fwCDManager
            }

            if let task = initializationTask {
                await task.value
                return fwCDManager
            }

            let task = Task {
                let manager = await setup()
                try! await insert()
                fwCDManager = manager
                return Void()
            }

            initializationTask = task
            await task.value
            return fwCDManager
        }
    }
    private func setup() async -> FWCDManager{
        let builder=NSPersistentContainerBuilder(modelName: "CD-Model",fileLocation: .swiftPackage)
        let container = try! builder.build()
        return try! await FWCDManager(container: container)
    }
    private func insert() async throws {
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
    public func flowReadWithPredicate(_ ctx: NSManagedObjectContext? = nil)async throws {
        let context: NSManagedObjectContext = ctx ?? fwCDManager.context(for: .backgroundContext)
        let list=try fwCDManager.fetch(for: fetchRequest1(), context: context)
        mPrint(list)
        
    }
    func mPrint(_ list:[CD_IHome]){
        self.mLogInfo(msg: "List count: \(list.count)")
        for item in list{
            print(item)
        }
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
