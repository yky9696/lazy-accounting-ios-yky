import Foundation
import Combine

@MainActor
class StatisticsViewModel: ObservableObject {
    @Published var selectedPeriod: BudgetPeriod = .monthly
    @Published var totalExpense: Double = 0
    @Published var totalIncome: Double = 0
    @Published var categoryBreakdown: [(name: String, amount: Double, percentage: Double)] = []
    @Published var dailyTrend: [(day: String, amount: Double)] = []
    @Published var categoryMap: [String: CategoryEntity] = [:]

    private let expenseService: ExpenseService
    private let categoryService = CategoryService()

    nonisolated init(expenseService: ExpenseService = ExpenseService()) {
        self.expenseService = expenseService
    }

    func loadStatistics() {
        let (start, end) = dateRange()

        totalExpense = expenseService.totalExpense(from: start, to: end)
        totalIncome = expenseService.totalIncome(from: start, to: end)

        loadCategoryMap()
        loadCategoryBreakdown(from: start, to: end)
        loadDailyTrend(from: start, to: end)
    }

    private func loadCategoryMap() {
        let categories = categoryService.fetchAll()
        categoryMap = Dictionary(uniqueKeysWithValues: categories.map { ($0.name, $0) })
    }

    private func dateRange() -> (Date, Date) {
        let start = selectedPeriod.startDate()
        let end = selectedPeriod.endDate()
        return (start, end)
    }

    private func loadCategoryBreakdown(from start: Date, to end: Date) {
        let summary = expenseService.categorySummary(from: start, to: end)
        let total = summary.reduce(0) { $0 + $1.amount }

        categoryBreakdown = summary.map { name, amount in
            let percentage = total > 0 ? (amount / total) * 100 : 0
            return (name: name, amount: amount, percentage: percentage)
        }
    }

    private func loadDailyTrend(from start: Date, to end: Date) {
        let records = expenseService.fetchByDateRange(from: start, to: end).filter { !$0.isIncome }
        let calendar = Calendar.current

        let startDay = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end)

        var dailyAmounts: [Date: Double] = [:]
        var currentDate = startDay

        while currentDate <= endDay {
            dailyAmounts[currentDate] = 0
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }

        for record in records {
            let dayStart = calendar.startOfDay(for: record.date)
            dailyAmounts[dayStart, default: 0] += record.amount
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"

        dailyTrend = dailyAmounts.sorted { $0.key < $1.key }.map { date, amount in
            (day: formatter.string(from: date), amount: amount)
        }
    }

    var formattedTotalExpense: String {
        "¥\(String(format: "%.2f", totalExpense))"
    }

    var formattedTotalIncome: String {
        "¥\(String(format: "%.2f", totalIncome))"
    }

    var netAmount: Double {
        totalIncome - totalExpense
    }

    var formattedNetAmount: String {
        netAmount >= 0
            ? "+¥\(String(format: "%.2f", netAmount))"
            : "-¥\(String(format: "%.2f", abs(netAmount)))"
    }
}
