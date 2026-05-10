import Foundation
import CoreData
import Combine

@MainActor
class ExpenseViewModel: ObservableObject {
    @Published var todayExpense: Double = 0
    @Published var monthlyExpense: Double = 0
    @Published var recentRecords: [ExpenseEntity] = []
    @Published var allRecords: [ExpenseEntity] = []
    @Published var searchResults: [ExpenseEntity] = []
    @Published var searchText = ""
    @Published var isLoading = false

    private let pageSize = 50
    private var currentPage = 0
    private var hasMorePages = true

    private let expenseService: ExpenseService
    private var cancellables = Set<AnyCancellable>()

    nonisolated init(expenseService: ExpenseService = ExpenseService()) {
        self.expenseService = expenseService
    }

    private var isSearchSetup = false

    func ensureSearchSetup() {
        guard !isSearchSetup else { return }
        isSearchSetup = true
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.performSearch(query: query)
            }
            .store(in: &cancellables)
    }

    func loadSummary() {
        todayExpense = expenseService.todayExpense()
        monthlyExpense = expenseService.monthlyExpense()
        recentRecords = expenseService.fetchRecent(limit: 5)
    }

    func loadAllRecords() {
        currentPage = 0
        hasMorePages = true
        let all = expenseService.fetchAll()
        allRecords = all
    }

    func loadMoreRecords() {
        guard hasMorePages else { return }
        currentPage += 1
        let all = expenseService.fetchAll()
        if all.count <= allRecords.count {
            hasMorePages = false
        }
        allRecords = all
    }

    func addRecord(
        categoryName: String,
        amount: Double,
        note: String,
        date: Date = Date(),
        isIncome: Bool = false,
        inputMethod: String = "manual",
        rawText: String = ""
    ) {
        _ = expenseService.create(
            categoryName: categoryName,
            amount: amount,
            note: note,
            date: date,
            isIncome: isIncome,
            inputMethod: inputMethod,
            rawText: rawText
        )
        loadSummary()
    }

    func updateRecord(
        _ entity: ExpenseEntity,
        categoryName: String? = nil,
        amount: Double? = nil,
        note: String? = nil,
        date: Date? = nil
    ) {
        expenseService.update(entity, categoryName: categoryName, amount: amount, note: note, date: date)
        loadSummary()
        loadAllRecords()
    }

    func deleteRecord(_ entity: ExpenseEntity) {
        expenseService.delete(entity)
        loadSummary()
        loadAllRecords()
    }

    private func performSearch(query: String) {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        searchResults = expenseService.search(query: query)
    }

    func recordsGroupedByDate(_ records: [ExpenseEntity]) -> [(String, [ExpenseEntity])] {
        let calendar = Calendar.current
        var groups: [String: [ExpenseEntity]] = [:]
        var order: [String] = []

        for record in records {
            let key: String
            if calendar.isDateInToday(record.date) {
                key = "今天"
            } else if calendar.isDateInYesterday(record.date) {
                key = "昨天"
            } else {
                key = record.formattedDate
            }

            if groups[key] == nil {
                order.append(key)
            }
            groups[key, default: []].append(record)
        }

        return order.compactMap { key in
            guard let records = groups[key] else { return nil }
            return (key, records)
        }
    }
}
