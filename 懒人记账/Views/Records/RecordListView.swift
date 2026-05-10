import SwiftUI
import CoreData

struct RecordListView: View {
    @EnvironmentObject var viewModel: ExpenseViewModel
    @State private var showSearch = false
    @State private var showEditSheet = false
    @State private var selectedRecord: ExpenseEntity?
    @State private var showDeleteConfirm = false
    @State private var recordToDelete: ExpenseEntity?
    @State private var selectedDate: Date = Date()
    @State private var isDateFilterOn: Bool = false
    @State private var showDatePicker: Bool = false

    var body: some View {
        ScrollViewReader { proxy in
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        searchBar

                        dateFilterBar

                        if filteredRecords.isEmpty {
                            emptyView
                        } else {
                            recordListContent
                        }
                    }
                    .id("top")
                }
            }
            .navigationTitle("记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { withAnimation { showSearch.toggle() } }) {
                        Text(showSearch ? "✕" : "🔍")
                            .font(.system(size: 18))
                            .foregroundColor(Color.appPrimary)
                    }
                }
            }
            .onAppear {
                viewModel.ensureSearchSetup()
                viewModel.loadAllRecords()
                DispatchQueue.main.async {
                    proxy.scrollTo("top", anchor: .top)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            if let record = selectedRecord {
                EditRecordSheet(record: record) {
                    viewModel.loadAllRecords()
                    viewModel.loadSummary()
                }
            }
        }
        .alert("确认删除？", isPresented: $showDeleteConfirm) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                if let record = recordToDelete {
                    viewModel.deleteRecord(record)
                    recordToDelete = nil
                }
            }
        } message: {
            Text("删除后无法恢复")
        }
    }

    private var filteredRecords: [ExpenseEntity] {
        let base = viewModel.searchText.isEmpty
            ? viewModel.allRecords
            : viewModel.searchResults

        guard isDateFilterOn else { return base }

        let calendar = Calendar.current
        return base.filter { calendar.isDate($0.date, inSameDayAs: selectedDate) }
    }

    private var dateFilterBar: some View {
        HStack(spacing: 10) {
            Button(action: {
                withAnimation { isDateFilterOn.toggle() }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: isDateFilterOn ? "calendar.badge.clock" : "calendar")
                        .font(.system(size: 14))
                    Text(isDateFilterOn ? formatDate(selectedDate) : "按日期筛选")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(isDateFilterOn ? .white : Color.appPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    isDateFilterOn
                        ? Color.appPrimary
                        : Color.appPrimary.opacity(0.1)
                )
                .cornerRadius(20)
            }

            if isDateFilterOn {
                Button(action: {
                    showDatePicker = true
                }) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.appPrimary)
                        .padding(8)
                        .background(Color.appPrimary.opacity(0.1))
                        .cornerRadius(16)
                }

                if !Calendar.current.isDateInToday(selectedDate) {
                    Button(action: {
                        withAnimation { selectedDate = Date() }
                    }) {
                        Text("今天")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.appPrimary)
                            .cornerRadius(16)
                    }
                }
            }

            Spacer()

            if isDateFilterOn {
                let count = filteredRecords.count
                let total = filteredRecords.filter { !$0.isIncome }.reduce(0) { $0 + $1.amount }
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(count)笔")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appText)
                    Text("-¥\(String(format: "%.2f", total))")
                        .font(.system(size: 12))
                        .foregroundColor(Color.appDanger)
                }
            }
        }
        .padding(.horizontal, AppSpacing.page)
        .padding(.vertical, 8)
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(selectedDate: $selectedDate)
                .presentationDetents([.height(350)])
                .presentationDragIndicator(.visible)
        }
    }

    private var searchBar: some View {
        Group {
            if showSearch {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color.appTextSecondary)
                    TextField("搜索记录...", text: $viewModel.searchText)
                        .font(AppFont.body)
                        .foregroundColor(Color.appText)
                }
                .padding(12)
                .background(Color.appSurface)
                .cornerRadius(24)
                .shadow(color: AppShadow.cardColor, radius: 8, y: 2)
                .padding(.horizontal, AppSpacing.page)
                .padding(.vertical, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("📋")
                .font(.system(size: 56))
            Text(isDateFilterOn ? "当天暂无记录" : "暂无记录")
                .font(AppFont.title2)
                .foregroundColor(Color.appText)
            Text(isDateFilterOn ? "换个日期看看～" : "快去记一笔吧～")
                .font(AppFont.body)
                .foregroundColor(Color.appTextSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }

    private var recordListContent: some View {
        LazyVStack(spacing: 8) {
            let grouped = viewModel.recordsGroupedByDate(filteredRecords)

            ForEach(grouped, id: \.0) { dateLabel, records in
                Section {
                    ForEach(records) { record in
                        recordRow(record)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    recordToDelete = record
                                    showDeleteConfirm = true
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }

                                Button {
                                    selectedRecord = record
                                    showEditSheet = true
                                } label: {
                                    Label("编辑", systemImage: "pencil")
                                }
                                .tint(Color.appPrimary)
                            }
                    }
                } header: {
                    HStack {
                        Text(dateLabel)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color.appTextSecondary)
                        Spacer()
                        let dayTotal = records.filter { !$0.isIncome }.reduce(0) { $0 + $1.amount }
                        if dayTotal > 0 {
                            Text("-¥\(String(format: "%.2f", dayTotal))")
                                .font(.system(size: 13))
                                .foregroundColor(Color.appTextSecondary)
                        }
                    }
                    .padding(.horizontal, AppSpacing.page)
                    .padding(.top, 12)
                    .padding(.bottom, 4)
                }
            }
        }
        .padding(.bottom, 20)
    }

    private func recordRow(_ record: ExpenseEntity) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.icon)
                    .fill(Color(hex: record.categoryColorHex).opacity(0.12))
                    .frame(width: 44, height: 44)
                Text(record.categoryEmoji)
                    .font(.system(size: 24))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(record.category)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.appText)
                Text(record.note)
                    .font(.system(size: 13))
                    .foregroundColor(Color.appTextSecondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(record.formattedAmount)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(record.isIncome ? Color.appSuccess : Color.appText)
                Text(record.formattedTime)
                    .font(.system(size: 12))
                    .foregroundColor(Color.appTextSecondary)
            }
        }
        .padding(14)
        .background(Color.appSurface)
        .cornerRadius(AppRadius.small)
        .shadow(color: AppShadow.cardColor, radius: 8, y: 2)
        .padding(.horizontal, AppSpacing.page)
        .contentShape(Rectangle())
        .onTapGesture {
            selectedRecord = record
            showEditSheet = true
        }
    }

    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "今天" }
        if calendar.isDateInYesterday(date) { return "昨天" }
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: date)
    }
}

struct EditRecordSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    let record: ExpenseEntity
    let onSaved: () -> Void

    @State private var amount: String = ""
    @State private var categoryName: String = ""
    @State private var note: String = ""
    @State private var isIncome: Bool = false
    @StateObject private var viewModel = ExpenseViewModel()
    @StateObject private var categoryService = CategoryService()
    @State private var expenseCategories: [CategoryEntity] = []
    @State private var incomeCategories: [CategoryEntity] = []

    private var currentCategories: [CategoryEntity] {
        isIncome ? incomeCategories : expenseCategories
    }

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                Text("编辑记录")
                    .font(AppFont.title)
                    .foregroundColor(Color.appText)

                editField(label: "金额") {
                    TextField("金额", text: $amount)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }

                editField(label: "分类") {
                    Picker("分类", selection: $categoryName) {
                        ForEach(currentCategories, id: \.id) { cat in
                            Text("\(cat.emoji) \(cat.name)").tag(cat.name)
                        }
                    }
                    .pickerStyle(.menu)
                }

                editField(label: "类型") {
                    Picker("类型", selection: $isIncome) {
                        Text("支出").tag(false)
                        Text("收入").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                editField(label: "备注") {
                    TextField("备注", text: $note)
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
                            .cornerRadius(AppRadius.button)
                    }

                    Button(action: saveChanges) {
                        Text("保存修改")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.appPrimary)
                            .cornerRadius(AppRadius.button)
                    }
                }
            }
            .padding(24)
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                amount = String(format: "%.2f", record.amount)
                expenseCategories = categoryService.fetchExpenseCategories()
                incomeCategories = categoryService.fetchIncomeCategories()
                categoryName = record.category
                note = record.note
                isIncome = record.isIncome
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
        if let newAmount = Double(amount) {
            viewModel.updateRecord(record, categoryName: categoryName, amount: newAmount, note: note)
        }
        onSaved()
        dismiss()
    }
}

struct DatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedDate: Date

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("取消") { dismiss() }
                    .foregroundColor(Color.appTextSecondary)
                    .font(.system(size: 16))

                Spacer()

                Text("选择日期")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.appText)

                Spacer()

                Button("确定") { dismiss() }
                    .foregroundColor(Color.appPrimary)
                    .font(.system(size: 16, weight: .semibold))
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Divider()
                .background(Color.appBorder)

            UIDatePickerWrapper(selectedDate: $selectedDate)
                .frame(height: 220)
                .padding(.vertical, 12)

            Spacer()
        }
        .background(Color.appBackground)
    }
}

struct UIDatePickerWrapper: UIViewRepresentable {
    @Binding var selectedDate: Date

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.locale = Locale(identifier: "zh_CN")
        picker.overrideUserInterfaceStyle = .light
        picker.setValue(UIColor.black, forKey: "textColor")
        picker.addTarget(context.coordinator, action: #selector(Coordinator.dateChanged(_:)), for: .valueChanged)
        return picker
    }

    func updateUIView(_ uiView: UIDatePicker, context: Context) {
        uiView.date = selectedDate
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject {
        let parent: UIDatePickerWrapper

        init(_ parent: UIDatePickerWrapper) {
            self.parent = parent
        }

        @objc func dateChanged(_ sender: UIDatePicker) {
            parent.selectedDate = sender.date
        }
    }
}

struct RecordListView_Previews: PreviewProvider {
    static var previews: some View {
        RecordListView()
            .environmentObject(ExpenseViewModel())
    }
}
