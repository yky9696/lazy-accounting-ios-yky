import Foundation
import CoreData

@MainActor
class ExpenseService {
    private let stack: CoreDataStack
    private var cache: [String: Any] = [:]
    private var cacheTimestamp: [String: Date] = [:]
    private let cacheTTL: TimeInterval = 5.0

    nonisolated init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    private func cached<T>(_ key: String, compute: () -> T) -> T {
        let now = Date()
        if let timestamp = cacheTimestamp[key],
           now.timeIntervalSince(timestamp) < cacheTTL,
           let cachedValue = cache[key] as? T {
            return cachedValue
        }
        let value = compute()
        cache[key] = value
        cacheTimestamp[key] = now
        return value
    }

    func invalidateCache() {
        cache.removeAll()
        cacheTimestamp.removeAll()
    }

    var currentUserId: String {
        AuthService.shared.currentUser?.id ?? "anonymous"
    }

    private func userPredicate() -> NSPredicate {
        NSPredicate(format: "userId == %@", currentUserId)
    }

    private func userAndDatePredicate(from start: Date, to end: Date) -> NSPredicate {
        NSPredicate(format: "userId == %@ AND date >= %@ AND date < %@", currentUserId, start as NSDate, end as NSDate)
    }

    func create(
        categoryName: String,
        amount: Double,
        note: String,
        date: Date = Date(),
        isIncome: Bool = false,
        currencyCode: String = "CNY",
        inputMethod: String = "manual",
        rawText: String = "",
        imageUrl: URL? = nil
    ) -> ExpenseEntity {
        let context = stack.viewContext
        let entity = ExpenseEntity(context: context)
        entity.id = UUID()
        entity.userId = currentUserId
        entity.category = categoryName
        entity.amount = amount
        entity.note = note
        entity.date = date
        entity.isIncome = isIncome
        entity.currencyCode = currencyCode
        entity.inputMethod = inputMethod
        entity.rawText = rawText
        entity.imageUrl = imageUrl
        entity.createdAt = Date()
        entity.updatedAt = Date()
        stack.saveContext()
        invalidateCache()
        return entity
    }

    func fetchAll(
        predicate: NSPredicate? = nil,
        sortDescriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "date", ascending: false)]
    ) -> [ExpenseEntity] {
        let combinedPredicate: NSPredicate
        if let predicate {
            combinedPredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [userPredicate(), predicate])
        } else {
            combinedPredicate = userPredicate()
        }
        return stack.fetch(ExpenseEntity.self, predicate: combinedPredicate, sortDescriptors: sortDescriptors)
    }

    func fetchByDateRange(from start: Date, to end: Date) -> [ExpenseEntity] {
        return fetchAll(predicate: NSPredicate(format: "date >= %@ AND date < %@", start as NSDate, end as NSDate))
    }

    func fetchToday() -> [ExpenseEntity] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        return fetchByDateRange(from: start, to: end)
    }

    func fetchRecent(limit: Int = 5) -> [ExpenseEntity] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            userPredicate(),
            NSPredicate(format: "date >= %@ AND date < %@", start as NSDate, end as NSDate)
        ])
        
        return stack.fetch(
            ExpenseEntity.self,
            predicate: predicate,
            sortDescriptors: [NSSortDescriptor(key: "date", ascending: false)],
            limit: limit
        )
    }

    func totalExpense(from start: Date, to end: Date) -> Double {
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            userPredicate(),
            NSPredicate(format: "date >= %@ AND date < %@ AND isIncome == NO", start as NSDate, end as NSDate)
        ])
        return stack.sum(entity: "ExpenseEntity", attribute: "amount", predicate: predicate)
    }

    func totalIncome(from start: Date, to end: Date) -> Double {
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            userPredicate(),
            NSPredicate(format: "date >= %@ AND date < %@ AND isIncome == YES", start as NSDate, end as NSDate)
        ])
        return stack.sum(entity: "ExpenseEntity", attribute: "amount", predicate: predicate)
    }

    func todayExpense() -> Double {
        cached("todayExpense") {
            let calendar = Calendar.current
            let start = calendar.startOfDay(for: Date())
            let end = calendar.date(byAdding: .day, value: 1, to: start)!
            return totalExpense(from: start, to: end)
        }
    }

    func monthlyExpense() -> Double {
        cached("monthlyExpense") {
            let calendar = Calendar.current
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
            let end = calendar.date(byAdding: .month, value: 1, to: start)!
            return totalExpense(from: start, to: end)
        }
    }

    func categorySummary(from start: Date, to end: Date) -> [(name: String, amount: Double)] {
        let records = fetchByDateRange(from: start, to: end).filter { !$0.isIncome }
        var summary: [String: Double] = [:]
        for record in records {
            summary[record.category, default: 0] += record.amount
        }
        return summary
            .map { (name: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    func update(_ entity: ExpenseEntity, categoryName: String? = nil, amount: Double? = nil, note: String? = nil, date: Date? = nil) {
        if let categoryName { entity.category = categoryName }
        if let amount { entity.amount = amount }
        if let note { entity.note = note }
        if let date { entity.date = date }
        entity.updatedAt = Date()
        stack.saveContext()
        invalidateCache()
    }

    func delete(_ entity: ExpenseEntity) {
        stack.delete(entity)
        invalidateCache()
    }

    func search(query: String) -> [ExpenseEntity] {
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            userPredicate(),
            NSPredicate(format: "note CONTAINS[cd] %@ OR category CONTAINS[cd] %@", query, query)
        ])
        return stack.fetch(ExpenseEntity.self, predicate: predicate, sortDescriptors: [NSSortDescriptor(key: "date", ascending: false)])
    }
}
