import SwiftUI
import CoreData

struct HomeView: View {
    @EnvironmentObject var viewModel: ExpenseViewModel
    @StateObject private var budgetViewModel = BudgetViewModel()
    @State private var showInputPage = false
    @State private var showDeleteConfirm = false
    @State private var recordToDelete: ExpenseEntity? = nil
    
    // 批量删除相关状态
    @State private var isBatchMode = false
    @State private var selectedRecordIDs = Set<UUID>()
    @State private var showBatchDeleteConfirm = false

    private var budgetRemaining: Double {
        budgetViewModel.remaining
    }

    private var budgetProgress: Double {
        budgetViewModel.progress
    }

    var body: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: AppSpacing.card) {
                        appHeader

                        todaySummaryCard

                        addRecordButton

                        recentRecordsSection
                    }
                    .padding(.horizontal, AppSpacing.page)
                    .padding(.top, 8)
                    .id("top")
                }
                .background(Color.appBackground)
                
                if isBatchMode {
                    batchActionBar
                        .padding(.horizontal, AppSpacing.page)
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .fullScreenCover(isPresented: $showInputPage) {
                InputView()
                    .environment(\.managedObjectContext, viewContext)
            }
            .alert("确认删除？", isPresented: $showDeleteConfirm) {
                Button("取消", role: .cancel) { recordToDelete = nil }
                Button("删除", role: .destructive) {
                    if let record = recordToDelete {
                        viewModel.deleteRecord(record)
                        recordToDelete = nil
                    }
                }
            } message: {
                Text("删除后无法恢复")
            }
            .alert("确认批量删除？", isPresented: $showBatchDeleteConfirm) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    deleteSelectedRecords()
                }
            } message: {
                Text("确定删除选中的 \(selectedRecordIDs.count) 条记录吗？删除后无法恢复")
            }
            .onAppear {
                viewModel.ensureSearchSetup()
                viewModel.loadSummary()
                budgetViewModel.loadBudget()
                proxy.scrollTo("top", anchor: .top)
            }
        }
    }

    @Environment(\.managedObjectContext) private var viewContext

    private var appHeader: some View {
        HStack {
            Text("🦦")
                .font(.system(size: 36))
            Text("懒人记账")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.appText)
            Spacer()
        }
    }

    private var addRecordButton: some View {
        Button(action: { showInputPage = true }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.small)
                        .fill(Color.appPrimary.opacity(0.15))
                        .frame(width: 56, height: 56)
                    Text("➕")
                        .font(.system(size: 30))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("记一笔")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color.appText)
                    Text("语音·拍照·对话 随心记")
                        .font(AppFont.caption)
                        .foregroundColor(Color.appTextSecondary)
                }

                Spacer()
            }
            .padding(20)
            .background(Color.appSurface)
            .cornerRadius(AppRadius.large)
            .shadow(color: AppShadow.cardColor, radius: AppShadow.cardRadius, y: AppShadow.cardY)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var recentRecordsSection: some View {
        VStack(spacing: 0) {
            HStack {
                Text("最近记录")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)
                
                if isBatchMode {
                    Text("(\(selectedRecordIDs.count))")
                        .font(.system(size: 15))
                        .foregroundColor(Color.appTextSecondary)
                }
                
                Spacer()
                
                if !viewModel.recentRecords.isEmpty {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if isBatchMode {
                                isBatchMode = false
                                selectedRecordIDs.removeAll()
                            } else {
                                isBatchMode = true
                            }
                        }
                    }) {
                        Text(isBatchMode ? "完成" : "选择")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color.appPrimary)
                    }
                }
            }
            .padding(.bottom, 12)

            if viewModel.recentRecords.isEmpty {
                emptyRecentView
            } else {
                ForEach(viewModel.recentRecords) { record in
                    recentRecordRow(record)
                }
            }
        }
    }

    private var emptyRecentView: some View {
        VStack(spacing: 8) {
            Text("📝")
                .font(.system(size: 36))
            Text("还没有记录，快去记一笔吧～")
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    private func recentRecordRow(_ record: ExpenseEntity) -> some View {
        HStack(spacing: 12) {
            if isBatchMode {
                selectionIndicator(isSelected: selectedRecordIDs.contains(record.id))
                    .onTapGesture {
                        toggleSelection(for: record)
                    }
            }
            
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.icon)
                    .fill(Color(hex: record.categoryColorHex).opacity(0.12))
                    .frame(width: 44, height: 44)
                Text(record.categoryEmoji)
                    .font(.system(size: 22))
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

            Text(record.formattedAmount)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(record.isIncome ? Color.appSuccess : Color.appText)
        }
        .padding(12)
        .background(Color.appSurface)
        .cornerRadius(AppRadius.small)
        .shadow(color: AppShadow.cardColor, radius: 8, y: 2)
        .padding(.bottom, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            if isBatchMode {
                toggleSelection(for: record)
            }
        }
        .contextMenu {
            if !isBatchMode {
                Button(role: .destructive) {
                    recordToDelete = record
                    showDeleteConfirm = true
                } label: {
                    Label("删除", systemImage: "trash")
                }
            }
        }
    }
    
    private func selectionIndicator(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .stroke(isSelected ? Color.appPrimary : Color.appTextTertiary, lineWidth: 2)
                .frame(width: 22, height: 22)
            
            if isSelected {
                Circle()
                    .fill(Color.appPrimary)
                    .frame(width: 22, height: 22)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
    
    private var batchActionBar: some View {
        HStack(spacing: 16) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.15)) {
                    if selectedRecordIDs.count == viewModel.recentRecords.count {
                        selectedRecordIDs.removeAll()
                    } else {
                        selectedRecordIDs = Set(viewModel.recentRecords.compactMap { $0.id })
                    }
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: selectedRecordIDs.count == viewModel.recentRecords.count ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18))
                    Text(selectedRecordIDs.count == viewModel.recentRecords.count ? "取消全选" : "全选")
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundColor(Color.appPrimary)
            }
            
            Spacer()
            
            Button(action: {
                if !selectedRecordIDs.isEmpty {
                    showBatchDeleteConfirm = true
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "trash")
                        .font(.system(size: 16))
                    Text("删除(\(selectedRecordIDs.count))")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(selectedRecordIDs.isEmpty ? Color.appTextTertiary : Color.appDanger)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    selectedRecordIDs.isEmpty
                        ? Color.appBorder
                        : Color.appDanger.opacity(0.1)
                )
                .cornerRadius(AppRadius.button)
            }
            .disabled(selectedRecordIDs.isEmpty)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.large)
                .fill(Color.appSurface)
                .shadow(color: AppShadow.cardColor, radius: 12, y: 4)
        )
    }
    
    private func toggleSelection(for record: ExpenseEntity) {
        let id = record.id
        if selectedRecordIDs.contains(id) {
            selectedRecordIDs.remove(id)
        } else {
            selectedRecordIDs.insert(id)
        }
    }
    
    private func deleteSelectedRecords() {
        let recordsToDelete = viewModel.recentRecords.filter { record in
            selectedRecordIDs.contains(record.id)
        }
        
        for record in recordsToDelete {
            viewModel.deleteRecord(record)
        }
        
        selectedRecordIDs.removeAll()
        isBatchMode = false
    }

    private var todaySummaryCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("今日消费")
                        .font(AppFont.title2)
                        .foregroundColor(Color.appText)
                    Spacer()
                    Text("🍵")
                        .font(.system(size: 22))
                }

                Text("¥\(String(format: "%.2f", viewModel.todayExpense))")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(Color.appPrimary)

                Divider()
                    .background(Color.appBorder)

                VStack(alignment: .leading, spacing: 8) {
                    Text("本月预算")
                        .font(AppFont.caption)
                        .foregroundColor(Color.appTextSecondary)

                    HStack {
                        Text("¥\(Int(budgetViewModel.budget.amount)) · 剩余 \(budgetViewModel.formattedRemaining)")
                            .font(AppFont.body)
                            .foregroundColor(Color.appText)
                        Spacer()
                        Text("\(budgetViewModel.progressPercent)%")
                            .font(AppFont.caption)
                            .foregroundColor(Color.appPrimary)
                    }

                    ProgressBar(progress: budgetProgress, color: Color.appPrimary)
                }
            }
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(ExpenseViewModel())
    }
}
