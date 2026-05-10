import SwiftUI
import Charts

struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    @State private var showAIChat = false

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: AppSpacing.card) {
                    periodSelector

                    totalExpenseCard

                    aiAnalysisSection

                    categoryPieChart
                }
                .padding(.horizontal, AppSpacing.page)
                .padding(.top, 8)
                .id("top")
            }
            .background(Color.appBackground)
            .navigationTitle("统计")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.loadStatistics()
                DispatchQueue.main.async {
                    proxy.scrollTo("top", anchor: .top)
                }
            }
            .onChange(of: viewModel.selectedPeriod) { _, _ in
                viewModel.loadStatistics()
            }
        }
        .sheet(isPresented: $showAIChat) {
            AIAnalysisChatView()
        }
    }

    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(BudgetPeriod.allCases) { period in
                Button(action: { viewModel.selectedPeriod = period }) {
                    Text(period.rawValue)
                        .font(.system(size: 15, weight: viewModel.selectedPeriod == period ? .bold : .regular))
                        .foregroundColor(viewModel.selectedPeriod == period ? .white : Color.appTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.selectedPeriod == period
                                ? AnyShapeStyle(Color.appPrimary)
                                : AnyShapeStyle(Color.appSurface)
                        )
                        .cornerRadius(viewModel.selectedPeriod == period ? 20 : 0)
                }
            }
        }
        .background(Color.appSurface)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private var totalExpenseCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("收支总览 💰")
                        .font(AppFont.title2)
                        .foregroundColor(Color.appText)
                    Spacer()
                }

                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("支出")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color.appTextSecondary)
                        Text(viewModel.formattedTotalExpense)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.appPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Divider()
                        .background(Color.appBorder)

                    VStack(alignment: .center, spacing: 4) {
                        Text("收入")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color.appTextSecondary)
                        Text(viewModel.formattedTotalIncome)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.appSuccess)
                    }
                    .frame(maxWidth: .infinity)

                    Divider()
                        .background(Color.appBorder)

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("净额")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color.appTextSecondary)
                        Text(viewModel.formattedNetAmount)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(viewModel.netAmount >= 0 ? Color.appSuccess : Color.appDanger)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .frame(height: 56)
            }
        }
    }

    private var categoryPieChart: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("分类占比 🍩")
                    .font(AppFont.title2)
                    .foregroundColor(Color.appText)

                if viewModel.categoryBreakdown.isEmpty {
                    emptyChartView(message: "暂无支出数据")
                } else {
                    HStack(spacing: 20) {
                        Chart(viewModel.categoryBreakdown, id: \.name) { item in
                            SectorMark(
                                angle: .value("金额", item.amount),
                                innerRadius: .ratio(0.55),
                                angularInset: 2
                            )
                            .foregroundStyle(Color(hex: viewModel.categoryMap[item.name]?.colorHex ?? "6B7280"))
                        }
                        .frame(width: 120, height: 120)

                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(viewModel.categoryBreakdown.prefix(5), id: \.name) { item in
                                let category = viewModel.categoryMap[item.name]
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(Color(hex: category?.colorHex ?? "6B7280"))
                                        .frame(width: 8, height: 8)
                                    Text("\(category?.emoji ?? "📌") \(item.name)")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color.appText)
                                        .lineLimit(1)
                                    Spacer(minLength: 4)
                                    Text("\(Int(item.percentage))%")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color.appTextSecondary)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private var aiAnalysisSection: some View {
        Button(action: { showAIChat = true }) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.appPrimary.opacity(0.12))
                            .frame(width: 56, height: 56)
                        Text("🦉")
                            .font(.system(size: 32))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("消费洞察")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color.appText)
                        Text("解读你的消费数据")
                            .font(.system(size: 14))
                            .foregroundColor(Color.appTextSecondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.appTextTertiary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        aiQuickPromptTag("📖 近7天分析")
                        aiQuickPromptTag("🔖 本月总结")
                        aiQuickPromptTag("🌿 省钱建议")
                        aiQuickPromptTag("☕ 餐饮分析")
                    }
                }
            }
            .padding(20)
            .background(Color.appSurface)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.appPrimary.opacity(0.15), lineWidth: 1)
            )
            .shadow(color: AppShadow.cardColor, radius: AppShadow.cardRadius, y: AppShadow.cardY)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private func aiQuickPromptTag(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(Color.appPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.appPrimary.opacity(0.08))
            .cornerRadius(16)
    }

    private func emptyChartView(message: String) -> some View {
        VStack(spacing: 8) {
            Text("📊")
                .font(.system(size: 36))
            Text(message)
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct StatisticsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            StatisticsView()
        }
    }
}
