import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @ObservedObject private var authService = AuthService.shared
    @State private var showBudgetSheet = false
    @State private var showCurrencyPicker = false
    @State private var showAboutSheet = false
    @State private var showAPIKeySheet = false
    @State private var showCategoryManagement = false
    @State private var showSpeechSettings = false

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: AppSpacing.card) {
                    userProfileCard

                    aiAssistantSection

                    budgetSection

                    preferenceSection

                    aboutSection
                }
                .padding(.horizontal, AppSpacing.page)
                .padding(.top, 8)
                .id("top")
            }
            .background(Color.appBackground)
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.loadSettings()
                viewModel.initializeCategories()
                DispatchQueue.main.async {
                    proxy.scrollTo("top", anchor: .top)
                }
            }
        }
        .sheet(isPresented: $showBudgetSheet) {
            BudgetSettingSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showCurrencyPicker) {
            CurrencyPickerSheet(selectedCurrency: $viewModel.selectedCurrency)
        }
        .sheet(isPresented: $showAboutSheet) {
            AboutSheet()
        }
        .sheet(isPresented: $showAPIKeySheet) {
            APIKeyConfigSheet(viewModel: viewModel)
        }
        .background(
            NavigationLink(
                destination: CategoryManagementView(),
                isActive: $showCategoryManagement,
                label: { EmptyView() }
            )
            .hidden()
        )
        .background(
            NavigationLink(
                destination: SpeechRecognitionSettingsView(),
                isActive: $showSpeechSettings,
                label: { EmptyView() }
            )
            .hidden()
        )
    }

    private var userProfileCard: some View {
        AppCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.appPrimary)
                        .frame(width: 56, height: 56)
                    Text("🦦")
                        .font(.system(size: 28))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("懒人记账")
                        .font(AppFont.title2)
                        .foregroundColor(Color.appText)
                    Text("让记账变得轻松有趣")
                        .font(AppFont.caption)
                        .foregroundColor(Color.appTextSecondary)
                }

                Spacer()
            }
        }
    }

    private var aiAssistantSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("🔮 智能助手")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)
                    .padding(.bottom, 16)

                settingsRow(
                    icon: "🔮",
                    title: "AI 模型与配置",
                    value: "\(viewModel.selectedAIModel.displayName) · \(viewModel.isAPIKeyConfigured ? "已配置" : "未配置")"
                ) {
                    showAPIKeySheet = true
                }

                Divider().background(Color.appBorder)

                settingsRow(
                    icon: "📖",
                    title: "解析模式",
                    value: viewModel.isAPIKeyConfigured ? "AI 增强" : "本地正则"
                ) {
                    showAPIKeySheet = true
                }

                if viewModel.isAPIKeyConfigured {
                    Divider().background(Color.appBorder)

                    Button(action: {
                        viewModel.testAPIKey()
                    }) {
                        HStack(spacing: 12) {
                            Text("🔗")
                                .font(.system(size: 22))
                            Text("测试连接")
                                .font(AppFont.body)
                                .foregroundColor(Color.appText)
                            Spacer()
                            if viewModel.isTestingAPI {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else if let result = viewModel.apiKeyTestResult {
                                switch result {
                                case .success:
                                    Text("连接成功 ✅")
                                        .font(AppFont.caption)
                                        .foregroundColor(Color.appSuccess)
                                case .failure:
                                    Text("连接失败 ❌")
                                        .font(AppFont.caption)
                                        .foregroundColor(Color.appDanger)
                                }
                            } else {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color.appTextSecondary.opacity(0.5))
                            }
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
        }
    }

    private var budgetSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("💰 预算管理")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)
                    .padding(.bottom, 16)

                settingsRow(icon: "🎯", title: "预算设置", value: "月度\(viewModel.formattedBudget) · \(viewModel.isAlertEnabled ? "提醒已开启" : "提醒已关闭")") {
                    showBudgetSheet = true
                }
            }
        }
    }

    private var preferenceSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("⚙️ 偏好设置")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)
                    .padding(.bottom, 16)

                settingsRow(icon: "💱", title: "货币单位", value: "\(viewModel.selectedCurrency.flag) \(viewModel.selectedCurrency.name)") {
                    showCurrencyPicker = true
                }

                Divider().background(Color.appBorder)

                settingsRow(icon: "🏷️", title: "分类管理", value: "\(viewModel.categoryCount) 个分类") {
                    showCategoryManagement = true
                }

                Divider().background(Color.appBorder)

                settingsRow(icon: "🎤", title: "语音识别", value: "中文") {
                    showSpeechSettings = true
                }
            }
        }
    }

    private var aboutSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("📱 关于")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)
                    .padding(.bottom, 16)

                settingsRow(icon: "ℹ️", title: "关于懒人记账", value: "v1.0.0") {
                    showAboutSheet = true
                }

                Divider().background(Color.appBorder)

                settingsRow(icon: "⭐", title: "给我们评分", value: "") {
                    if let url = URL(string: "https://apps.apple.com") {
                        UIApplication.shared.open(url)
                    }
                }

                Divider().background(Color.appBorder)

                settingsRow(icon: "🔒", title: "隐私政策", value: "") {
                }
            }
        }
    }

    private func settingsRow(icon: String, title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(icon)
                    .font(.system(size: 22))
                Text(title)
                    .font(AppFont.body)
                    .foregroundColor(Color.appText)
                Spacer()
                if !value.isEmpty {
                    Text(value)
                        .font(AppFont.caption)
                        .foregroundColor(Color.appTextSecondary)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.appTextSecondary.opacity(0.5))
            }
            .padding(.vertical, 12)
        }
    }
}

struct APIKeyConfigSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SettingsViewModel
    @State private var inputKey: String = ""
    @State private var isEditing: Bool = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    modelSelectorSection

                    apiKeySection

                    if viewModel.isAPIKeyConfigured {
                        testAndDeleteSection
                    }

                    guideSection

                    Spacer()
                }
                .padding(24)
            }
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(Color.appPrimary)
                }
            }
        }
    }

    private var modelSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🔮 选择 AI 模型")
                .font(AppFont.title)
                .foregroundColor(Color.appText)

            VStack(spacing: 8) {
                ForEach(AIModel.allCases) { model in
                    Button(action: {
                        viewModel.selectAIModel(model)
                        isEditing = false
                        inputKey = ""
                    }) {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(model.displayName)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Color.appText)
                                    Text(model.region)
                                        .font(.system(size: 11))
                                        .foregroundColor(Color.appTextSecondary)
                                    if model.isFree {
                                        Text("免费")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.appSuccess)
                                            .cornerRadius(8)
                                    }
                                }
                                Text("\(model.provider) · \(model.rawValue)")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.appTextSecondary)
                            }

                            Spacer()

                            if viewModel.selectedAIModel == model {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(Color.appPrimary)
                            } else if viewModel.isAPIKeyConfigured(for: model) {
                                Text("已配置")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(Color.appSuccess)
                            }
                        }
                        .padding(14)
                        .background(viewModel.selectedAIModel == model ? Color.appPrimary.opacity(0.08) : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(viewModel.selectedAIModel == model ? Color.appPrimary : Color.appBorder, lineWidth: viewModel.selectedAIModel == model ? 2 : 1)
                        )
                        .cornerRadius(14)
                    }
                }
            }
        }
    }

    private var apiKeySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("🔑 \(viewModel.selectedAIModel.displayName) API Key")
                .font(AppFont.title)
                .foregroundColor(Color.appText)

            Text("配置 API Key 后，记账将使用 AI 智能解析，支持更复杂的自然语言输入")
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 6) {
                Text("API Key")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.appTextSecondary)

                HStack(spacing: 8) {
                    if isEditing {
                        TextField("请输入 API Key", text: $inputKey)
                            .font(.system(size: 16, design: .monospaced))
                            .foregroundColor(Color.appText)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    } else {
                        Text(viewModel.isAPIKeyConfigured ? viewModel.apiKeyInput : "未配置")
                            .font(.system(size: 16, design: .monospaced))
                            .foregroundColor(viewModel.isAPIKeyConfigured ? Color.appText : Color.appTextSecondary)
                        Spacer()
                    }

                    Button(action: {
                        if isEditing {
                            if !inputKey.isEmpty {
                                viewModel.apiKeyInput = inputKey
                                viewModel.saveAPIKey()
                            }
                            isEditing = false
                        } else {
                            inputKey = ""
                            isEditing = true
                        }
                    }) {
                        Text(isEditing ? "保存" : (viewModel.isAPIKeyConfigured ? "修改" : "配置"))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Color.appPrimary
                            )
                            .cornerRadius(16)
                    }
                }
                .padding(16)
                .background(Color.appSurface)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appPrimary.opacity(0.2), lineWidth: 1.5)
                )
            }
        }
    }

    private var testAndDeleteSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                viewModel.testAPIKey()
            }) {
                HStack {
                    Spacer()
                    if viewModel.isTestingAPI {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Text("🔗 测试连接")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.appPrimary)
                    }
                    Spacer()
                }
                .padding(.vertical, 14)
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(20)
            }
            .disabled(viewModel.isTestingAPI)

            if let result = viewModel.apiKeyTestResult {
                HStack(spacing: 8) {
                    switch result {
                    case .success:
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color.appSuccess)
                        Text("连接成功！AI 智能解析已启用")
                            .font(AppFont.caption)
                            .foregroundColor(Color.appSuccess)
                    case .failure(let message):
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color.appDanger)
                        Text(message)
                            .font(AppFont.caption)
                            .foregroundColor(Color.appDanger)
                    }
                }
                .padding(.vertical, 8)
            }

            Button(action: {
                viewModel.deleteAPIKey()
                isEditing = false
                inputKey = ""
            }) {
                HStack {
                    Spacer()
                    Text("🗑️ 删除 API Key")
                        .font(.system(size: 14))
                        .foregroundColor(Color.appDanger)
                    Spacer()
                }
                .padding(.vertical, 12)
                .background(Color.appDanger.opacity(0.08))
                .cornerRadius(20)
            }
        }
    }

    private var guideSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("💡 如何获取 API Key？")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.appText)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(viewModel.selectedAIModel.apiKeyGuide.enumerated()), id: \.offset) { index, text in
                    stepRow(number: index + 1, text: text)
                }
            }

            if viewModel.selectedAIModel.isFree {
                Text("\(viewModel.selectedAIModel.displayName) 有免费额度，日常使用足够")
                    .font(AppFont.caption)
                    .foregroundColor(Color.appSuccess)
                    .padding(.top, 4)
            }
        }
        .padding(16)
        .background(Color.appPrimary.opacity(0.05))
        .cornerRadius(16)
    }

    private func stepRow(number: Int, text: String) -> some View {
        HStack(spacing: 10) {
            Text("\(number)")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(Color.appPrimary)
                .cornerRadius(11)
            Text(text)
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
        }
    }
}

struct BudgetSettingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SettingsViewModel
    @State private var budgetAmount: String = ""
    @State private var alertEnabled: Bool = true
    @State private var alertThreshold: Double = 0.8

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 24) {
                Text("💰 预算设置")
                    .font(AppFont.title)
                    .foregroundColor(Color.appText)

                VStack(alignment: .leading, spacing: 6) {
                    Text("月度预算")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    HStack(spacing: 4) {
                        Text("¥")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.appPrimary)
                        TextField("0", text: $budgetAmount)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color.appText)
                            .keyboardType(.decimalPad)
                    }
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.appPrimary.opacity(0.2), lineWidth: 1.5)
                    )
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("预算提醒")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    Toggle("超出阈值时提醒", isOn: $alertEnabled)
                        .tint(Color.appPrimary)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("提醒阈值: \(Int(alertThreshold * 100))%")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    Slider(value: $alertThreshold, in: 0.5...1.0, step: 0.05)
                        .tint(Color.appPrimary)
                }

                Spacer()

                Button(action: saveBudget) {
                    Text("💾 保存")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.appPrimary)
                        .cornerRadius(24)
                }
            }
            .padding(24)
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                budgetAmount = String(format: "%.0f", viewModel.monthlyBudget)
                alertEnabled = viewModel.isAlertEnabled
                alertThreshold = viewModel.alertThreshold
            }
        }
    }

    private func saveBudget() {
        if let amount = Double(budgetAmount) {
            viewModel.monthlyBudget = amount
        }
        viewModel.isAlertEnabled = alertEnabled
        viewModel.alertThreshold = alertThreshold
        viewModel.saveBudget()
        dismiss()
    }
}

struct CurrencyPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCurrency: Currency

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Currency.supportedCurrencies) { currency in
                        Button(action: {
                            selectedCurrency = currency
                            dismiss()
                        }) {
                            HStack(spacing: 12) {
                                Text(currency.flag)
                                    .font(.system(size: 28))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(currency.name)
                                        .font(AppFont.body)
                                        .foregroundColor(Color.appText)
                                    Text("\(currency.code) (\(currency.symbol))")
                                        .font(AppFont.caption)
                                        .foregroundColor(Color.appTextSecondary)
                                }
                                Spacer()
                                if currency.code == selectedCurrency.code {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(Color.appPrimary)
                                        .font(.system(size: 18, weight: .bold))
                                }
                            }
                            .padding(16)
                            .background(Color.appSurface)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(currency.code == selectedCurrency.code ? Color.appPrimary : Color.appBorder, lineWidth: currency.code == selectedCurrency.code ? 2 : 1)
                            )
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.appBackground)
            .navigationTitle("选择货币")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(Color.appPrimary)
                }
            }
        }
    }
}

struct AboutSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()

                Text("🦦")
                    .font(.system(size: 72))
                Text("懒人记账")
                    .font(AppFont.largeTitle)
                    .foregroundColor(Color.appText)
                Text("v1.0.0")
                    .font(AppFont.body)
                    .foregroundColor(Color.appTextSecondary)
                Text("让记账变得轻松有趣 ✨\n语音·拍照·对话·手写 随心记")
                    .font(AppFont.body)
                    .foregroundColor(Color.appTextSecondary)
                    .multilineTextAlignment(.center)

                Spacer()

                Button(action: { dismiss() }) {
                    Text("关闭")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.appPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.appPrimary.opacity(0.1))
                        .cornerRadius(20)
                }
                .padding(.bottom, 20)
            }
            .padding(24)
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            SettingsView()
        }
    }
}
