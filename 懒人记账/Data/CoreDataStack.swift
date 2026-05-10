import CoreData

class CoreDataStack {
    static let shared = CoreDataStack()

    private let persistenceController: PersistenceController

    var viewContext: NSManagedObjectContext {
        persistenceController.viewContext
    }

    private init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }

    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        let context = persistenceController.newBackgroundContext()
        context.perform {
            block(context)
        }
    }

    func fetch<T: NSManagedObject>(
        _ type: T.Type,
        predicate: NSPredicate? = nil,
        sortDescriptors: [NSSortDescriptor] = [],
        limit: Int? = nil
    ) -> [T] {
        let request = T.fetchRequest() as! NSFetchRequest<T>
        request.predicate = predicate
        request.sortDescriptors = sortDescriptors
        if let limit { request.fetchLimit = limit }

        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch error: \(error)")
            return []
        }
    }

    func count<T: NSManagedObject>(
        _ type: T.Type,
        predicate: NSPredicate? = nil
    ) -> Int {
        let request = T.fetchRequest() as! NSFetchRequest<T>
        request.predicate = predicate

        do {
            return try viewContext.count(for: request)
        } catch {
            print("Count error: \(error)")
            return 0
        }
    }

    func sum(
        entity: String,
        attribute: String,
        predicate: NSPredicate? = nil
    ) -> Double {
        let request = NSFetchRequest<NSDictionary>(entityName: entity)
        request.predicate = predicate
        request.resultType = .dictionaryResultType

        let sumExpression = NSExpressionDescription()
        sumExpression.name = "sum"
        sumExpression.expression = NSExpression(forFunction: "sum:", arguments: [NSExpression(forKeyPath: attribute)])
        sumExpression.expressionResultType = .doubleAttributeType

        request.propertiesToFetch = [sumExpression]

        do {
            let results = try viewContext.fetch(request)
            return (results.first?["sum"] as? Double) ?? 0
        } catch {
            print("Sum error: \(error)")
            return 0
        }
    }

    func saveContext() {
        persistenceController.save()
    }

    func batchInsert(records: [(category: String, amount: Double, note: String, date: Date, isIncome: Bool)]) -> Int {
        let context = persistenceController.newBackgroundContext()
        var inserted = 0

        context.performAndWait {
            for record in records {
                let entity = ExpenseEntity(context: context)
                entity.id = UUID()
                entity.category = record.category
                entity.amount = record.amount
                entity.note = record.note
                entity.date = record.date
                entity.isIncome = record.isIncome
                entity.currencyCode = "CNY"
                entity.inputMethod = "batch"
                entity.rawText = ""
                entity.createdAt = Date()
                entity.updatedAt = Date()
                inserted += 1
            }

            do {
                try context.save()
            } catch {
                print("Batch insert error: \(error)")
            }
        }

        return inserted
    }

    func batchDelete(predicate: NSPredicate, entityName: String) -> Int {
        let fetchRequest: NSFetchRequest<any NSFetchRequestResult> = NSFetchRequest(entityName: entityName)
        fetchRequest.predicate = predicate
        let request = NSBatchDeleteRequest(fetchRequest: fetchRequest)

        do {
            let result = try viewContext.execute(request) as? NSBatchDeleteResult
            return result?.result as? Int ?? 0
        } catch {
            print("Batch delete error: \(error)")
            return 0
        }
    }

    func delete(_ object: NSManagedObject) {
        viewContext.delete(object)
        saveContext()
    }
}
