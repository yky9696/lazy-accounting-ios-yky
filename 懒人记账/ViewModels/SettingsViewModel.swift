import Foundation
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var monthlyBudget: Double = 3000
    @Published var isAlertEnabled = true
    @Published var alertThreshold: Double = 0.8
    @Published var selectedCurrency: Currency = .defaultCurrency
    @Published var categoryCount: Int = 0

    @Published var selectedAIModel: AIModel = .glm4Flash
    @Published var apiKeyInput: String = ""
    @Published var isAPIKeyConfigured: Bool = false
    @Published var isTestingAPI: Bool = false
    @Published var apiKeyTestResult: APIKeyTestResult?

    private let budgetViewModel: BudgetViewModel
    private let categoryService: CategoryService
    private let aiService: AIService
    private var cancellables = Set<AnyCancellable>()

    enum APIKeyTestResult {
        case success
        case failure(String)
    }

    nonisolated init(
        budgetViewModel: BudgetViewModel = BudgetViewModel(),
        categoryService: CategoryService = CategoryService(),
        aiService: AIService = .shared
    ) {
        self.budgetViewModel = budgetViewModel
        self.categoryService = categoryService
        self.aiService = aiService
    }

    private var isSetup = false

    private func setupSubscriptions() {
        guard !isSetup else { return }
        isSetup = true

        aiService.$selectedModel
            .receive(on: DispatchQueue.main)
            .sink { [weak self] model in
                self?.selectedAIModel = model
                self?.refreshAPIKeyState()
            }
            .store(in: &cancellables)
    }

    func loadSettings() {
        setupSubscriptions()
        budgetViewModel.loadBudget()
        monthlyBudget = budgetViewModel.budget.amount
        isAlertEnabled = budgetViewModel.budget.isAlertEnabled
        alertThreshold = budgetViewModel.budget.alertThreshold
        categoryCount = categoryService.count()

        selectedAIModel = aiService.selectedModel
        refreshAPIKeyState()
    }

    private func refreshAPIKeyState() {
        isAPIKeyConfigured = aiService.isAPIKeyConfigured
        if isAPIKeyConfigured {
            apiKeyInput = maskKey(aiService.apiKey)
        } else {
            apiKeyInput = ""
        }
        apiKeyTestResult = nil
    }

    func initializeCategories() {
        categoryService.initializeDefaultsIfNeeded()
        categoryCount = categoryService.count()
    }

    func selectCurrency(_ currency: Currency) {
        selectedCurrency = currency
    }

    var formattedBudget: String {
        "¥\(String(format: "%.0f", monthlyBudget))"
    }

    func saveBudget() {
        budgetViewModel.updateBudget(
            amount: monthlyBudget,
            period: .monthly,
            alertThreshold: alertThreshold,
            isAlertEnabled: isAlertEnabled
        )
    }

    func selectAIModel(_ model: AIModel) {
        aiService.selectModel(model)
        selectedAIModel = model
        refreshAPIKeyState()
    }

    func saveAPIKey() {
        let trimmed = apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != maskKey(aiService.apiKey) else { return }
        aiService.saveAPIKey(trimmed)
        refreshAPIKeyState()
    }

    func deleteAPIKey() {
        aiService.saveAPIKey("")
        refreshAPIKeyState()
    }

    func testAPIKey() {
        isTestingAPI = true
        apiKeyTestResult = nil

        Task {
            do {
                let success = try await aiService.testAPIKey()
                await MainActor.run {
                    isTestingAPI = false
                    apiKeyTestResult = success ? .success : .failure("连接失败，请检查 API Key")
                }
            } catch {
                await MainActor.run {
                    isTestingAPI = false
                    apiKeyTestResult = .failure(error.localizedDescription)
                }
            }
        }
    }

    func isAPIKeyConfigured(for model: AIModel) -> Bool {
        aiService.isAPIKeyConfigured(for: model)
    }

    private func maskKey(_ key: String) -> String {
        guard key.count > 8 else { return String(repeating: "•", count: key.count) }
        let prefix = String(key.prefix(4))
        let suffix = String(key.suffix(4))
        return "\(prefix)\(String(repeating: "•", count: key.count - 8))\(suffix)"
    }
}
