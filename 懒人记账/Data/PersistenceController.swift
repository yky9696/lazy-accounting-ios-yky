import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "ExpenseTracker")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    func newBackgroundContext() -> NSManagedObjectContext {
        container.newBackgroundContext()
    }

    func save() {
        let context = viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            let nsError = error as NSError
            print("Core Data save error: \(nsError), \(nsError.userInfo)")
        }
    }

    func delete(_ object: NSManagedObject) {
        viewContext.delete(object)
        save()
    }

    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.viewContext

        let now = Date()
        let categories: [(String, String, Double, String)] = [
            ("餐饮", "🍜", 32.0, "午餐 - 公司食堂"),
            ("交通", "🛵", 18.5, "打车"),
            ("购物", "🛍️", 78.0, "超市 - 水果零食"),
            ("娱乐", "🎬", 68.0, "电影票"),
            ("工资", "🤑", 12000.0, "4月工资"),
        ]

        for (index, (cat, _, amount, note)) in categories.enumerated() {
            let record = ExpenseEntity(context: context)
            record.id = UUID()
            record.category = cat
            record.amount = amount
            record.note = note
            record.date = Calendar.current.date(byAdding: .hour, value: -index * 2, to: now) ?? now
            record.isIncome = cat == "工资"
            record.currencyCode = "CNY"
            record.createdAt = now
        }

        do {
            try context.save()
        } catch {
            let nsError = error as NSError
            print("Preview data error: \(nsError), \(nsError.userInfo)")
        }

        return controller
    }()
}
