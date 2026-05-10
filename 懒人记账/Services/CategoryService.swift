import Foundation
import CoreData
import Combine

class CategoryService: ObservableObject {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    func initializeDefaultsIfNeeded() {
        let existingCount = stack.count(CategoryEntity.self)
        guard existingCount == 0 else { return }

        let defaults: [(String, String, String, Bool, Int16)] = [
            ("餐饮", "🍜", "EC4899", false, 0),
            ("交通", "🛵", "8B5CF6", false, 1),
            ("购物", "🛍️", "F9A8D4", false, 2),
            ("娱乐", "🎬", "8B5CF6", false, 3),
            ("通讯", "📡", "9F1239", false, 4),
            ("住房", "🏡", "F59E0B", false, 5),
            ("医疗", "💊", "10B981", false, 6),
            ("教育", "🎓", "3B82F6", false, 7),
            ("工资", "🤑", "10B981", true, 8),
            ("奖金", "🎁", "F59E0B", true, 9),
            ("其他", "📌", "6B7280", false, 10),
        ]

        let context = stack.viewContext
        for (name, emoji, colorHex, isIncome, sortOrder) in defaults {
            let entity = CategoryEntity(context: context)
            entity.id = UUID()
            entity.name = name
            entity.emoji = emoji
            entity.colorHex = colorHex
            entity.isIncome = isIncome
            entity.isDefault = true
            entity.sortOrder = sortOrder
            entity.createdAt = Date()
        }
        stack.saveContext()
    }

    func fetchAll() -> [CategoryEntity] {
        stack.fetch(
            CategoryEntity.self,
            sortDescriptors: [NSSortDescriptor(key: "sortOrder", ascending: true)]
        )
    }

    func fetchExpenseCategories() -> [CategoryEntity] {
        let predicate = NSPredicate(format: "isIncome == NO")
        return stack.fetch(
            CategoryEntity.self,
            predicate: predicate,
            sortDescriptors: [NSSortDescriptor(key: "sortOrder", ascending: true)]
        )
    }

    func fetchIncomeCategories() -> [CategoryEntity] {
        let predicate = NSPredicate(format: "isIncome == YES")
        return stack.fetch(
            CategoryEntity.self,
            predicate: predicate,
            sortDescriptors: [NSSortDescriptor(key: "sortOrder", ascending: true)]
        )
    }

    func create(name: String, emoji: String, colorHex: String, isIncome: Bool) -> CategoryEntity {
        let context = stack.viewContext
        let entity = CategoryEntity(context: context)
        entity.id = UUID()
        entity.name = name
        entity.emoji = emoji
        entity.colorHex = colorHex
        entity.isIncome = isIncome
        entity.isDefault = false
        entity.sortOrder = Int16(stack.count(CategoryEntity.self))
        entity.createdAt = Date()
        stack.saveContext()
        return entity
    }

    func delete(_ entity: CategoryEntity) {
        guard !entity.isDefault else { return }
        stack.delete(entity)
    }

    func fetchCategory(name: String) -> CategoryEntity? {
        let predicate = NSPredicate(format: "name == %@", name)
        return stack.fetch(CategoryEntity.self, predicate: predicate, sortDescriptors: [], limit: 1).first
    }

    func count() -> Int {
        stack.count(CategoryEntity.self)
    }
}
