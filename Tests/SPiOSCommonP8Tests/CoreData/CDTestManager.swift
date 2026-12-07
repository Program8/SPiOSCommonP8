import SPiOSCommonP8
import CoreData

actor CDTestManager:FWLoggerDelegate{
    static let shared:CDTestManager = CDTestManager()
    /**
     Point 1: Using `Void` instead of `FWCDManager` because compile error occurs ❌ "Type 'FWCDManager' does not conform to the 'Sendable' protocol"
     Point 2: `FWCDManager`now conform to the 'Sendable' protocol but find out why `Point 1` error occurs
     */
    private var initializationTask: Task<Void, Error>?
    private var fwCDManager: FWCDManager!
    private init() {}
    var cdManagerWithSetupDeleteAndInsert: FWCDManager {
        get async throws {
            if let fwCDManager {
                return fwCDManager
            }
            
            if let task = initializationTask {
                try await task.value
                return fwCDManager
            }
            
            let task = Task {
                let manager = try await setup() // 1.
                try CDEmployee.deleteAllRecords(manager) // 2.
                try await insert(manager)// 3.
                fwCDManager = manager
                return Void()
            }
            
            initializationTask = task
            try await task.value
            return fwCDManager
        }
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
