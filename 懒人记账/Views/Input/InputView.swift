import SwiftUI
import PhotosUI
import CoreData

enum InputMethod: String, CaseIterable {
    case voice = "语音"
    case photo = "拍照"
    case chat = "对话"

    var emoji: String {
        switch self {
        case .voice: return "🎙️"
        case .photo: return "📸"
        case .chat: return "💬"
        }
    }

    var gradient: [Color] {
        switch self {
        case .voice: return [Color.appPrimary, Color.appSecondary]
        case .photo: return [Color.appPrimary, Color.appSecondary]
        case .chat: return [Color.appSecondary, Color.appPrimary]
        }
    }
}

struct ParsedExpense: Identifiable {
    let id = UUID()
    var amount: Double
    var categoryName: String
    var categoryEmoji: String
    var categoryColorHex: String
    var note: String
    var date: Date
    var isIncome: Bool
}

struct InputView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var selectedTab: Int
    
    init(selectedTab: Binding<Int> = .constant(-1)) {
        _selectedTab = selectedTab
    }
    @StateObject private var speechService = SpeechService.shared
    @StateObject private var ocrService = OCRService.shared
    @StateObject private var expenseViewModel = ExpenseViewModel()
    @StateObject private var categoryService = CategoryService()
    @State private var selectedMethod: InputMethod = .voice
    @State private var expenseCategories: [CategoryEntity] = []
    @State private var incomeCategories: [CategoryEntity] = []
    @State private var isRecording = false
    @State private var recognizedText = ""
    @State private var chatInput = ""
    @State private var chatMessages: [ChatMessage] = [ChatMessage(text: "嗨～告诉我你花了什么钱？🤗", isUser: false)]
    @State private var parsedExpenses: [ParsedExpense] = []
    @State private var showEditSheet = false
    @State private var editingExpenseIndex: Int?
    @State private var showDeleteConfirm = false
    @State private var deleteIndex: Int?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var savedExpenseIds: Set<UUID> = []
    @State private var showImagePicker = false
    @State private var showPhotoSourceSheet = false
    @State private var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary

    struct ChatMessage: Identifiable {
        let id = UUID()
        let text: String
        let isUser: Bool
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    inputMethodTabs

                    inputArea

                    if !parsedExpenses.isEmpty {
                        expensesList
                    }

                    if isProcessing {
                        VStack(spacing: 12) {
                            ProgressView()
                                .tint(Color.appPrimary)
                                .scaleEffect(1.2)
                            Text("🦉 正在分析...")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.appPrimary)
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity)
                        .background(Color.appSurface)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
                    }

                    if let error = errorMessage {
                        Text(error)
                            .font(AppFont.caption)
                            .foregroundColor(Color.appDanger)
                            .padding(.horizontal, 4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                expenseViewModel.ensureSearchSetup()
                loadCategories()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { 
                        if selectedTab >= 0 {
                            selectedTab = 0
                        } else {
                            dismiss()
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("返回")
                        }
                        .foregroundColor(Color.appPrimary)
                    }
                }
            }
            .sheet(isPresented: $showEditSheet) {
                if let index = editingExpenseIndex, index < parsedExpenses.count {
                    EditExpenseSheet(expense: $parsedExpenses[index])
                }
            }
            .alert("确认删除？", isPresented: $showDeleteConfirm) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    if let index = deleteIndex {
                        parsedExpenses.remove(at: index)
                    }
                }
            } message: {
                Text("删除后这条记录将不会保存")
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task { await handlePhotoSelection(newItem) }
            }
            .onChange(of: speechService.recognizedText) { _, newText in
                recognizedText = newText
            }
        }
    }

    private var inputMethodTabs: some View {
        HStack(spacing: 8) {
            ForEach(InputMethod.allCases, id: \.self) { method in
                Button(action: { selectedMethod = method }) {
                    VStack(spacing: 6) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(LinearGradient(colors: method.gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 44, height: 44)
                            Text(method.emoji)
                                .font(.system(size: 24))
                        }
                        Text(method.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color.appText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(selectedMethod == method ? Color.appPrimary : Color.clear, lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }

    @ViewBuilder
    private var inputArea: some View {
        switch selectedMethod {
        case .voice:
            voiceInputArea
        case .photo:
            photoInputArea
        case .chat:
            chatInputArea
        }
    }

    private var voiceInputArea: some View {
        AppCard {
            VStack(spacing: 16) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(
                            Color.appPrimary
                        )
                        .frame(width: 80, height: 80)
                        .shadow(color: Color.appPrimary.opacity(0.35), radius: 12, y: 6)
                    Text(isRecording ? "🎙️" : "🦦")
                        .font(.system(size: 36))
                }
                .scaleEffect(isRecording ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.15), value: isRecording)
                .onLongPressGesture(minimumDuration: 0.01, pressing: { pressing in
                    if pressing {
                        startRecording()
                    } else {
                        stopRecording()
                    }
                }, perform: {})

                Text(recognizedText.isEmpty ? "按住说话" : recognizedText)
                    .font(AppFont.body)
                    .foregroundColor(Color.appTextSecondary)

                Spacer()

                Text("试试说：\"今天午餐花了32块，打车18块，咖啡28块\"")
                    .font(.system(size: 13))
                    .foregroundColor(Color.appTextSecondary.opacity(0.6))
            }
            .frame(minHeight: 160)
        }
    }

    private var photoInputArea: some View {
        AppCard {
            VStack(spacing: 16) {
                Button(action: {
                    showPhotoSourceSheet = true
                }) {
                    VStack(spacing: 8) {
                        Text("📸")
                            .font(.system(size: 36))
                        Text("点击拍照或从相册选取")
                            .font(AppFont.body)
                            .foregroundColor(Color.appTextSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .background(Color.appPrimary.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                            .foregroundColor(Color.appPrimary.opacity(0.3))
                    )
                    .cornerRadius(16)
                }

                if let image = selectedImage {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .cornerRadius(12)

                        Button(action: {
                            selectedImage = nil
                            parsedExpenses = []
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color.appDanger)
                                .background(Color.white.clipShape(Circle()))
                        }
                        .offset(x: 8, y: -8)
                    }
                }

                Text("支持小票、账单、菜单等图片识别")
                    .font(.system(size: 13))
                    .foregroundColor(Color.appTextSecondary.opacity(0.6))
            }
        }
        .confirmationDialog("选择照片来源", isPresented: $showPhotoSourceSheet, titleVisibility: .visible) {
            Button("拍照") {
                imagePickerSource = .camera
                showImagePicker = true
            }
            Button("从相册选择") {
                imagePickerSource = .photoLibrary
                showImagePicker = true
            }
            Button("取消", role: .cancel) {}
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(sourceType: imagePickerSource, selectedImage: $selectedImage)
        }
        .onChange(of: selectedImage) { _, newImage in
            if let image = newImage {
                Task {
                    await handleSelectedImage(image)
                }
            }
        }
    }

    private var chatInputArea: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(chatMessages) { msg in
                                HStack {
                                    if msg.isUser { Spacer() }
                                    Text(msg.text)
                                        .font(AppFont.caption)
                                        .foregroundColor(.black)
                                        .padding(12)
                                        .background(
                                            msg.isUser
                                                ? AnyShapeStyle(Color.appPrimary)
                                                : AnyShapeStyle(Color.appPrimary.opacity(0.1))
                                        )
                                        .cornerRadius(18)
                                        .padding(msg.isUser ? .leading : .trailing, 40)
                                    if !msg.isUser { Spacer() }
                                }
                                .id(msg.id)
                            }
                        }
                    }
                    .frame(maxHeight: 200)
                }

                HStack(spacing: 8) {
                    TextField("跟我说说...", text: $chatInput)
                        .textFieldStyle(PlainTextFieldStyle())
                        .foregroundColor(.black)
                        .padding(12)
                        .background(Color.appBackground)
                        .cornerRadius(24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.appPrimary.opacity(0.2), lineWidth: 1.5)
                        )
                        .onSubmit { sendChat() }

                    Button(action: sendChat) {
                        ZStack {
                            Circle()
                                .fill(Color.appPrimary)
                                .frame(width: 44, height: 44)
                            Text("➡️")
                                .font(.system(size: 20))
                        }
                    }
                }
            }
        }
    }

    private var expensesList: some View {
        VStack(spacing: 12) {
            HStack {
                let unsavedCount = parsedExpenses.filter { !savedExpenseIds.contains($0.id) }.count
                Text("识别结果 (共\(parsedExpenses.count)笔，待保存\(unsavedCount)笔)")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.appText)
                Spacer()
                Button(action: saveAllRecords) {
                    Text(unsavedCount > 0 ? "保存\(unsavedCount)笔" : "已全部保存")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            unsavedCount > 0
                                ? Color.appPrimary
                                : Color.appBorder
                        )
                        .cornerRadius(20)
                }
                .disabled(unsavedCount == 0)
            }

            ForEach(Array(parsedExpenses.enumerated()), id: \.element.id) { index, expense in
                expensePreviewCard(expense: expense, index: index)
            }
        }
    }

    private func expensePreviewCard(expense: ParsedExpense, index: Int) -> some View {
        let isSaved = savedExpenseIds.contains(expense.id)

        return AppCard {
            VStack(spacing: 0) {
                HStack {
                    HStack(spacing: 6) {
                        Text("第\(index + 1)笔")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isSaved ? Color.appSuccess : Color.appPrimary)
                        if isSaved {
                            Text("已保存")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.appSuccess)
                                .cornerRadius(10)
                        }
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        if !isSaved {
                            Button(action: {
                                saveSingleRecord(expense)
                            }) {
                                Text("✓ 保存")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(Color.appPrimary)
                                    .cornerRadius(20)
                            }
                            Button(action: {
                                editingExpenseIndex = index
                                showEditSheet = true
                            }) {
                                Text("✎ 修改")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color.appPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(Color.appPrimary.opacity(0.1))
                                    .cornerRadius(20)
                            }
                        }
                        Button(action: {
                            deleteIndex = index
                            showDeleteConfirm = true
                        }) {
                            Text("🗑️ 删除")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color.appDanger)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Color.appDanger.opacity(0.1))
                                .cornerRadius(20)
                        }
                    }
                }
                .padding(.bottom, 12)

                previewField(label: "金额", value: "¥\(String(format: "%.2f", expense.amount))", isAmount: true)
                previewField(label: "分类", value: "\(expense.categoryEmoji) \(expense.categoryName)")
                previewField(label: "类型", value: expense.isIncome ? "收入" : "支出")
                previewField(label: "备注", value: expense.note)
                previewField(label: "日期", value: formatDate(expense.date))
            }
        }
    }

    private func previewField(label: String, value: String, isAmount: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
            Spacer()
            Text(value)
                .font(.system(size: isAmount ? 22 : 17, weight: .semibold))
                .foregroundColor(isAmount ? Color.appPrimary : Color.appText)
        }
        .padding(.vertical, 10)
        .overlay(Divider().background(Color.appSecondary.opacity(0.3)), alignment: .bottom)
    }

    private func startRecording() {
        Task {
            let authorized = await speechService.requestAuthorizationAsync()
            if authorized {
                do {
                    try speechService.startRecording()
                    await MainActor.run {
                        isRecording = true
                        recognizedText = ""
                    }
                } catch {
                    await MainActor.run {
                        errorMessage = error.localizedDescription
                    }
                }
            } else {
                await MainActor.run {
                    errorMessage = "请在设置中开启语音识别和麦克风权限"
                }
            }
        }
    }

    private func stopRecording() {
        speechService.stopRecording()
        isRecording = false
        if !recognizedText.isEmpty {
            parseText(recognizedText)
        }
    }

    private func handleSelectedImage(_ image: UIImage) async {
        await MainActor.run {
            isProcessing = true
        }

        do {
            let result = try await ocrService.recognizeAndParse(from: image)
            await MainActor.run {
                isProcessing = false
                if let amount = result.amount, amount > 0 {
                    let isIncome = result.isIncome ?? false
                    let catName: String
                    let catEmoji: String
                    let catColorHex: String
                    if let cat = findCategory(name: result.category ?? "", isIncome: isIncome) {
                        catName = cat.name; catEmoji = cat.emoji; catColorHex = cat.colorHex
                    } else {
                        let d = defaultCategoryInfo(isIncome: isIncome)
                        catName = d.name; catEmoji = d.emoji; catColorHex = d.colorHex
                    }
                    parsedExpenses = [ParsedExpense(
                        amount: amount,
                        categoryName: catName,
                        categoryEmoji: catEmoji,
                        categoryColorHex: catColorHex,
                        note: result.note ?? "拍照识别",
                        date: Date(),
                        isIncome: isIncome
                    )]
                } else {
                    errorMessage = "未能识别出金额，请手动输入"
                }
            }
        } catch {
            await MainActor.run {
                isProcessing = false
                errorMessage = error.localizedDescription
            }
        }
    }

    private func handlePhotoSelection(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data) {
            await MainActor.run {
                selectedImage = image
            }
            await handleSelectedImage(image)
        }
    }

    private func sendChat() {
        guard !chatInput.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let text = chatInput
        chatMessages.append(ChatMessage(text: text, isUser: true))
        chatInput = ""

        Task {
            do {
                let results = try await AIService.shared.parseExpenses(from: text)
                await MainActor.run {
                    chatMessages.append(ChatMessage(text: "好的，我帮你记下了～ 📝", isUser: false))
                    let newExpenses = results.compactMap { result -> ParsedExpense? in
                        guard let amount = result.amount, amount > 0 else { return nil }
                        let isIncome = result.isIncome ?? false
                        let catName: String
                        let catEmoji: String
                        let catColorHex: String
                        if let cat = findCategory(name: result.category ?? "", isIncome: isIncome) {
                            catName = cat.name; catEmoji = cat.emoji; catColorHex = cat.colorHex
                        } else {
                            let d = defaultCategoryInfo(isIncome: isIncome)
                            catName = d.name; catEmoji = d.emoji; catColorHex = d.colorHex
                        }
                        return ParsedExpense(
                            amount: amount,
                            categoryName: catName,
                            categoryEmoji: catEmoji,
                            categoryColorHex: catColorHex,
                            note: result.note ?? text,
                            date: Date(),
                            isIncome: isIncome
                        )
                    }
                    if !newExpenses.isEmpty {
                        parsedExpenses.append(contentsOf: newExpenses)
                    }
                }
            } catch {
                await MainActor.run {
                    chatMessages.append(ChatMessage(text: "抱歉，解析失败了 😢 请再试一次", isUser: false))
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func parseText(_ text: String) {
        isProcessing = true
        errorMessage = nil

        Task {
            do {
                let results = try await AIService.shared.parseExpenses(from: text)
                await MainActor.run {
                    isProcessing = false
                    let newExpenses = results.compactMap { result -> ParsedExpense? in
                        guard let amount = result.amount, amount > 0 else { return nil }
                        let isIncome = result.isIncome ?? false
                        let catName: String
                        let catEmoji: String
                        let catColorHex: String
                        if let cat = findCategory(name: result.category ?? "", isIncome: isIncome) {
                            catName = cat.name; catEmoji = cat.emoji; catColorHex = cat.colorHex
                        } else {
                            let d = defaultCategoryInfo(isIncome: isIncome)
                            catName = d.name; catEmoji = d.emoji; catColorHex = d.colorHex
                        }
                        return ParsedExpense(
                            amount: amount,
                            categoryName: catName,
                            categoryEmoji: catEmoji,
                            categoryColorHex: catColorHex,
                            note: result.note ?? text,
                            date: Date(),
                            isIncome: isIncome
                        )
                    }
                    if !newExpenses.isEmpty {
                        parsedExpenses = newExpenses
                    } else {
                        errorMessage = "未能识别出消费记录，请尝试重新描述"
                    }
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "今天 HH:mm"
        return formatter.string(from: date)
    }

    private func loadCategories() {
        expenseCategories = categoryService.fetchExpenseCategories()
        incomeCategories = categoryService.fetchIncomeCategories()
    }

    private func findCategory(name: String, isIncome: Bool) -> CategoryEntity? {
        let list = isIncome ? incomeCategories : expenseCategories
        if let exact = list.first(where: { $0.name == name }) {
            return exact
        }
        return list.first(where: { name.contains($0.name) || $0.name.contains(name) })
    }

    private struct DefaultCategoryInfo {
        let name: String
        let emoji: String
        let colorHex: String
    }

    private func defaultCategoryInfo(isIncome: Bool) -> DefaultCategoryInfo {
        let list = isIncome ? incomeCategories : expenseCategories
        if let first = list.first {
            return DefaultCategoryInfo(name: first.name, emoji: first.emoji, colorHex: first.colorHex)
        }
        return DefaultCategoryInfo(
            name: isIncome ? "工资" : "其他",
            emoji: isIncome ? "🤑" : "📌",
            colorHex: isIncome ? "10B981" : "6B7280"
        )
    }

    private func saveSingleRecord(_ expense: ParsedExpense) {
        if savedExpenseIds.contains(expense.id) {
            errorMessage = "该记录已保存"
            return
        }

        expenseViewModel.addRecord(
            categoryName: expense.categoryName,
            amount: expense.amount,
            note: expense.note,
            date: expense.date,
            isIncome: expense.isIncome,
            inputMethod: selectedMethod.rawValue.lowercased(),
            rawText: recognizedText.isEmpty ? chatInput : recognizedText
        )
        savedExpenseIds.insert(expense.id)
        errorMessage = nil
    }

    private func saveAllRecords() {
        let unsavedExpenses = parsedExpenses.filter { !savedExpenseIds.contains($0.id) }

        if unsavedExpenses.isEmpty {
            if parsedExpenses.isEmpty {
                errorMessage = "没有可保存的记录"
            } else {
                errorMessage = "所有记录已保存，无需重复保存"
            }
            return
        }

        for expense in unsavedExpenses {
            expenseViewModel.addRecord(
                categoryName: expense.categoryName,
                amount: expense.amount,
                note: expense.note,
                date: expense.date,
                isIncome: expense.isIncome,
                inputMethod: selectedMethod.rawValue.lowercased(),
                rawText: recognizedText.isEmpty ? chatInput : recognizedText
            )
            savedExpenseIds.insert(expense.id)
        }

        dismiss()
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    var sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct EditExpenseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var expense: ParsedExpense
    @State private var editAmount: String = ""
    @State private var editCategoryName: String = ""
    @State private var editCategoryEmoji: String = ""
    @State private var editCategoryColorHex: String = ""
    @State private var editNote: String = ""
    @State private var editIsIncome: Bool = false
    @StateObject private var categoryService = CategoryService()
    @State private var expenseCategories: [CategoryEntity] = []
    @State private var incomeCategories: [CategoryEntity] = []

    private var currentCategories: [CategoryEntity] {
        editIsIncome ? incomeCategories : expenseCategories
    }

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("✎ 修改记录")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)

                editField(label: "金额") {
                    TextField("金额", text: $editAmount)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }

                editField(label: "分类") {
                    Picker("分类", selection: $editCategoryName) {
                        ForEach(currentCategories, id: \.id) { cat in
                            Text("\(cat.emoji) \(cat.name)").tag(cat.name)
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: editCategoryName) { _, newValue in
                        if let cat = currentCategories.first(where: { $0.name == newValue }) {
                            editCategoryEmoji = cat.emoji
                            editCategoryColorHex = cat.colorHex
                        }
                    }
                }

                editField(label: "类型") {
                    Picker("类型", selection: $editIsIncome) {
                        Text("支出").tag(false)
                        Text("收入").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                editField(label: "备注") {
                    TextField("备注", text: $editNote)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }

                Spacer()

                HStack(spacing: 10) {
                    Button(action: { dismiss() }) {
                        Text("取消")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.appTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.appBorder)
                            .cornerRadius(20)
                    }

                    Button(action: saveChanges) {
                        Text("保存修改")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.appPrimary)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(24)
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                expenseCategories = categoryService.fetchExpenseCategories()
                incomeCategories = categoryService.fetchIncomeCategories()
                editAmount = String(format: "%.2f", expense.amount)
                editCategoryName = expense.categoryName
                editCategoryEmoji = expense.categoryEmoji
                editCategoryColorHex = expense.categoryColorHex
                editNote = expense.note
                editIsIncome = expense.isIncome
            }
        }
    }

    private func editField<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.appTextSecondary)
            content()
        }
    }

    private func saveChanges() {
        if let newAmount = Double(editAmount) {
            expense.amount = newAmount
            expense.categoryName = editCategoryName
            expense.categoryEmoji = editCategoryEmoji
            expense.categoryColorHex = editCategoryColorHex
            expense.note = editNote
            expense.isIncome = editIsIncome
        }
        dismiss()
    }
}
