import Foundation
import CoreData

@objc(ExpenseEntity)
public class ExpenseEntity: NSManagedObject, Identifiable {}

extension ExpenseEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ExpenseEntity> {
        return NSFetchRequest<ExpenseEntity>(entityName: "ExpenseEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var userId: String
    @NSManaged public var category: String
    @NSManaged public var amount: Double
    @NSManaged public var note: String
    @NSManaged public var date: Date
    @NSManaged public var isIncome: Bool
    @NSManaged public var currencyCode: String
    @NSManaged public var inputMethod: String
    @NSManaged public var rawText: String
    @NSManaged public var imageUrl: URL?
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
}

extension ExpenseEntity {
    var expenseCategory: ExpenseCategory? {
        get { ExpenseCategory(rawValue: category) }
        set { category = newValue?.rawValue ?? "其他" }
    }

    var categoryEmoji: String {
        let service = CategoryService()
        return service.fetchCategory(name: category)?.emoji ?? "📌"
    }

    var categoryColorHex: String {
        let service = CategoryService()
        return service.fetchCategory(name: category)?.colorHex ?? "6B7280"
    }

    var formattedAmount: String {
        if isIncome {
            return "+¥\(String(format: "%.2f", amount))"
        } else {
            return "-¥\(String(format: "%.2f", amount))"
        }
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            formatter.dateFormat = "M月d日"
            return formatter.string(from: date)
        }
    }
}
