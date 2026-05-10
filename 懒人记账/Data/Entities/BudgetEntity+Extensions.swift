import Foundation
import CoreData

@objc(BudgetEntity)
public class BudgetEntity: NSManagedObject, Identifiable {}

extension BudgetEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<BudgetEntity> {
        return NSFetchRequest<BudgetEntity>(entityName: "BudgetEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var amount: Double
    @NSManaged public var period: String
    @NSManaged public var startDate: Date
    @NSManaged public var alertThreshold: Double
    @NSManaged public var isAlertEnabled: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
}

extension BudgetEntity {
    var budgetPeriod: BudgetPeriod? {
        get { BudgetPeriod(rawValue: period) }
        set { period = newValue?.rawValue ?? "每月" }
    }

    var formattedAmount: String {
        "¥\(String(format: "%.0f", amount))"
    }

    func progress(spent: Double) -> Double {
        guard amount > 0 else { return 0 }
        return spent / amount
    }

    func remaining(spent: Double) -> Double {
        amount - spent
    }
}
