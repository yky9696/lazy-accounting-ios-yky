import SwiftUI
import CoreData
import Combine

struct CategoryManagementView: View {
    @StateObject private var viewModel = CategoryManagementViewModel()
    @State private var showAddSheet = false
    @State private var newCategoryName = ""
    @State private var newCategoryEmoji = "📌"
    @State private var newCategoryColor = "6B7280"
    @State private var newCategoryIsIncome = false
    @State private var showEmojiPicker = false

    private let colorOptions = [
        "EC4899", "8B5CF6", "F9A8D4", "9F1239", "F59E0B",
        "10B981", "3B82F6", "6B7280", "EF4444", "14B8A6",
        "F97316", "6366F1", "84CC16", "E11D48", "0891B2"
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.card) {
                expenseCategoriesSection

                incomeCategoriesSection
            }
            .padding(.horizontal, AppSpacing.page)
            .padding(.top, 8)
        }
        .background(Color.appBackground)
        .navigationTitle("分类管理")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddSheet = true }) {
                    Image(systemName: "plus")
                        .foregroundColor(Color.appPrimary)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            addCategorySheet
        }
        .onAppear {
            viewModel.loadCategories()
        }
    }

    private var expenseCategoriesSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("支出分类")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)

                ForEach(viewModel.expenseCategories, id: \.id) { category in
                    categoryRow(category)
                }
            }
        }
    }

    private var incomeCategoriesSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("收入分类")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)

                ForEach(viewModel.incomeCategories, id: \.id) { category in
                    categoryRow(category)
                }
            }
        }
    }

    private func categoryRow(_ category: CategoryEntity) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: category.colorHex).opacity(0.15))
                    .frame(width: 44, height: 44)
                Text(category.emoji)
                    .font(.system(size: 24))
            }

            Text(category.name)
                .font(AppFont.body)
                .foregroundColor(Color.appText)

            Spacer()

            if category.isDefault {
                Text("默认")
                    .font(.system(size: 11))
                    .foregroundColor(Color.appTextSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.appSecondary.opacity(0.15))
                    .cornerRadius(8)
            } else {
                Button(action: {
                    viewModel.deleteCategory(category)
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(Color.appDanger)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var addCategorySheet: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("分类名称")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    TextField("例如：零食", text: $newCategoryName)
                        .font(.system(size: 16))
                        .foregroundColor(Color.appText)
                        .padding(12)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.appPrimary.opacity(0.2), lineWidth: 1.5)
                        )
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("图标")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(emojiOptions, id: \.self) { emoji in
                                Button(action: { newCategoryEmoji = emoji }) {
                                    ZStack {
                                        Circle()
                                            .fill(newCategoryEmoji == emoji ? Color.appPrimary.opacity(0.2) : Color.appSecondary.opacity(0.1))
                                            .frame(width: 44, height: 44)
                                        Text(emoji)
                                            .font(.system(size: 24))
                                    }
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("颜色")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(colorOptions, id: \.self) { hex in
                                Button(action: { newCategoryColor = hex }) {
                                    ZStack {
                                        Circle()
                                            .fill(Color(hex: hex))
                                            .frame(width: 36, height: 36)
                                        if newCategoryColor == hex {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("类型")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    HStack(spacing: 12) {
                        Button(action: { newCategoryIsIncome = false }) {
                            Text("支出")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(!newCategoryIsIncome ? .white : Color.appText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    !newCategoryIsIncome
                                        ? AnyShapeStyle(Color.appPrimary)
                                        : AnyShapeStyle(Color.appSecondary.opacity(0.15))
                                )
                                .cornerRadius(16)
                        }
                        Button(action: { newCategoryIsIncome = true }) {
                            Text("收入")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(newCategoryIsIncome ? .white : Color.appText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    newCategoryIsIncome
                                        ? AnyShapeStyle(Color.appPrimary)
                                        : AnyShapeStyle(Color.appSecondary.opacity(0.15))
                                )
                                .cornerRadius(16)
                        }
                    }
                }

                Spacer()

                Button(action: addCategory) {
                    Text("添加分类")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Color.appPrimary
                        )
                        .cornerRadius(24)
                }
                .disabled(newCategoryName.isEmpty)
            }
            .padding(24)
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { showAddSheet = false }
                        .foregroundColor(Color.appPrimary)
                }
            }
        }
    }

    private let emojiOptions = [
        "📌", "🍔", "🍕", "🍣", "🧋", "☕", "🍰", "🥗",
        "🚗", "🚌", "🚇", "✈️", "🚲", "🛵", "🏠", "💊",
        "📚", "🎮", "🎬", "🎵", "📱", "💻", "👕", "👟",
        "🎁", "💰", "💎", "🛍️", "🐾", "🌈", "⚽", "🎯"
    ]

    private func addCategory() {
        guard !newCategoryName.isEmpty else { return }
        viewModel.addCategory(
            name: newCategoryName,
            emoji: newCategoryEmoji,
            colorHex: newCategoryColor,
            isIncome: newCategoryIsIncome
        )
        newCategoryName = ""
        newCategoryEmoji = "📌"
        newCategoryColor = "6B7280"
        newCategoryIsIncome = false
        showAddSheet = false
    }
}

@MainActor
class CategoryManagementViewModel: ObservableObject {
    @Published var expenseCategories: [CategoryEntity] = []
    @Published var incomeCategories: [CategoryEntity] = []

    private let categoryService = CategoryService()

    nonisolated init() {
    }

    func loadCategories() {
        expenseCategories = categoryService.fetchExpenseCategories()
        incomeCategories = categoryService.fetchIncomeCategories()
    }

    func addCategory(name: String, emoji: String, colorHex: String, isIncome: Bool) {
        _ = categoryService.create(name: name, emoji: emoji, colorHex: colorHex, isIncome: isIncome)
        loadCategories()
    }

    func deleteCategory(_ category: CategoryEntity) {
        categoryService.delete(category)
        loadCategories()
    }
}
