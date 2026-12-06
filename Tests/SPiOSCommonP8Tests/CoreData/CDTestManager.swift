import SPiOSCommonP8
import CoreData

actor CDTestManager:FWLoggerDelegate{
    static let shared:CDTestManager = CDTestManager()
    private var initializationTask: Task<Void, Error>? // Using `Void` instead of `FWCDManager` because compile error occurs ❌ "Type 'FWCDManager' does not conform to the 'Sendable' protocol"
    private var fwCDManager: FWCDManager!
    private init() {}
    var coreDataManagerWithSetupAndInsert: FWCDManager {
        get async throws {
            if let fwCDManager {
                return fwCDManager
            }
            
            if let task = initializationTask {
                try await task.value
                return fwCDManager
            }
            
            let task = Task {
                let manager = try await setup()
                try await insert(manager)
                fwCDManager = manager
                return Void()
            }
            
            initializationTask = task
            try await task.value
            return fwCDManager
        }
    }
    /**
     Implemented this method because we get compiler error , when we try to use below code from other classes
     let cdManager=try await CDTestManager.shared.setup() // ❌ Non-Sendable 'FWCDManager'-typed result can not be returned from actor-isolated instance method 'setup()' to nonisolated context
     or
     try await CDTestManager.shared.coreDataManagerWithSetupAndInsert // ❌ Non-Sendable type 'FWCDManager' of property 'coreDataManagerWithSetupAndInsert' cannot exit actor-isolated context
     */
    func peformOperationWithSetupAndInsert(_ action: (FWCDManager) throws -> Void) async throws {
        try action(try await coreDataManagerWithSetupAndInsert)
    }
    func setup() async throws -> FWCDManager{
        let builder=NSPersistentContainerBuilder(modelName: "CD-Model",fileLocation: .swiftPackage)
        let container = try builder.build()
        return try await FWCDManager(container: container)
    }
    func insert(_ fwCDManager: FWCDManager) async throws {
        let context = fwCDManager.context(for: .backgroundContext)
        let insertedObjectIDs = try  await CDEmployee.mInsertRecords(in: context)
        print("Inserted \(insertedObjectIDs.count) records.")
    }
    //
    //    @discardableResult
    //     func flowRead(_ ctx: NSManagedObjectContext? = nil)async throws ->[CD_IHome]  {
    //        let read={
    //            let list=try CD_IHome.mReadAllRecords(context: context)
    //            return list
    //        }
    //        let list = try read()
    //        mPrint(list)
    //        return list
    //    }
    func mPrint(_ list:[CDEmployee]){
        self.mLogInfo(msg: "List count: \(list.count)")
        for item in list{
            print(item)
        }
    }
}
