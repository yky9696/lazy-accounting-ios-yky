import Foundation
import Combine
import CoreData

@MainActor
class BudgetViewModel: ObservableObject {
    @Published var budget: Budget = .defaultBudget
    @Published var monthlySpent: Double = 0
    @Published var isOverBudget = false
    @Published var shouldAlert = false

    private let expenseService: ExpenseService
    private let stack: CoreDataStack

    nonisolated init(
        expenseService: ExpenseService = ExpenseService(),
        stack: CoreDataStack = .shared
    ) {
        self.expenseService = expenseService
        self.stack = stack
    }

    var progress: Double {
        budget.progress(spent: monthlySpent)
    }

    var remaining: Double {
        budget.remaining(spent: monthlySpent)
    }

    var formattedBudget: String {
        budget.formattedAmount
    }

    var formattedSpent: String {
        "¥\(String(format: "%.2f", monthlySpent))"
    }

    var formattedRemaining: String {
        "¥\(String(format: "%.2f", remaining))"
    }

    var progressPercent: Int {
        Int(progress * 100)
    }

    func loadBudget() {
        let budgets = stack.fetch(
            BudgetEntity.self,
            sortDescriptors: [NSSortDescriptor(key: "createdAt", ascending: false)],
            limit: 1
        )

        if let entity = budgets.first {
            budget = Budget(
                id: entity.id,
                amount: entity.amount,
                period: entity.budgetPeriod ?? .monthly,
                startDate: entity.startDate,
                alertThreshold: entity.alertThreshold,
                isAlertEnabled: entity.isAlertEnabled
            )
        }

        monthlySpent = expenseService.monthlyExpense()
        isOverBudget = budget.isOverBudget(spent: monthlySpent)
        shouldAlert = budget.shouldAlert(spent: monthlySpent)
    }

    func updateBudget(amount: Double, period: BudgetPeriod, alertThreshold: Double, isAlertEnabled: Bool) {
        let budgets = stack.fetch(BudgetEntity.self, limit: 1)

        if let entity = budgets.first {
            entity.amount = amount
            entity.period = period.rawValue
            entity.alertThreshold = alertThreshold
            entity.isAlertEnabled = isAlertEnabled
            entity.updatedAt = Date()
        } else {
            let entity = BudgetEntity(context: stack.viewContext)
            entity.id = UUID()
            entity.amount = amount
            entity.period = period.rawValue
            entity.startDate = Date()
            entity.alertThreshold = alertThreshold
            entity.isAlertEnabled = isAlertEnabled
            entity.createdAt = Date()
            entity.updatedAt = Date()
        }

        stack.saveContext()
        budget = Budget(amount: amount, period: period, alertThreshold: alertThreshold, isAlertEnabled: isAlertEnabled)
        loadBudget()
    }
}
