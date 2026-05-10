import Foundation

struct Budget: Identifiable {
    let id: UUID
    var amount: Double
    var period: BudgetPeriod
    var startDate: Date
    var alertThreshold: Double
    var isAlertEnabled: Bool

    init(
        id: UUID = UUID(),
        amount: Double = 3000,
        period: BudgetPeriod = .monthly,
        startDate: Date = Date(),
        alertThreshold: Double = 0.8,
        isAlertEnabled: Bool = true
    ) {
        self.id = id
        self.amount = amount
        self.period = period
        self.startDate = startDate
        self.alertThreshold = alertThreshold
        self.isAlertEnabled = isAlertEnabled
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

    func isOverBudget(spent: Double) -> Bool {
        spent > amount
    }

    func shouldAlert(spent: Double) -> Bool {
        isAlertEnabled && progress(spent: spent) >= alertThreshold
    }

    static let defaultBudget = Budget()
}

enum BudgetPeriod: String, CaseIterable, Identifiable {
    case weekly = "每周"
    case monthly = "每月"
    case yearly = "每年"

    var id: String { rawValue }

    var calendarComponent: Calendar.Component {
        switch self {
        case .weekly: return .weekOfYear
        case .monthly: return .month
        case .yearly: return .year
        }
    }

    func startDate(from date: Date = Date()) -> Date {
        let calendar = Calendar.current
        switch self {
        case .weekly:
            return calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date))!
        case .monthly:
            return calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        case .yearly:
            return calendar.date(from: calendar.dateComponents([.year], from: date))!
        }
    }

    func endDate(from date: Date = Date()) -> Date {
        let calendar = Calendar.current
        let start = startDate(from: date)
        return calendar.date(byAdding: calendarComponent, value: 1, to: start)!
    }
}
