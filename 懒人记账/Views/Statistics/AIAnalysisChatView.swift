import SwiftUI
import Combine

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: ChatRole
    let content: String
    let timestamp: Date = Date()
}

enum ChatRole {
    case user
    case assistant
}

@MainActor
class AIChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText = ""
    @Published var isLoading = false
    
    private let expenseService = ExpenseService()
    private let aiService = AIService.shared
    
    func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isLoading else { return }
        
        inputText = ""
        addMessage(text, role: .user)
        
        Task {
            await generateAIResponse(to: text)
        }
    }
    
    func sendQuickPrompt(_ prompt: String) {
        addMessage(prompt, role: .user)
        
        Task {
            await generateAIResponse(to: prompt)
        }
    }
    
    private func addMessage(_ content: String, role: ChatRole) {
        messages.append(ChatMessage(role: role, content: content))
    }
    
    private func generateAIResponse(to userQuestion: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let analysisData = prepareAnalysisData(for: userQuestion)
            let prompt = buildPrompt(question: userQuestion, data: analysisData)
            
            let response = try await aiService.chat(prompt: prompt)
            addMessage(response, role: .assistant)
        } catch {
            addMessage("抱歉，分析出现了一些问题：\(error.localizedDescription)\n\n请检查 AI 模型和 API Key 是否已正确配置。", role: .assistant)
        }
    }
    
    private func prepareAnalysisData(for question: String) -> String {
        let calendar = Calendar.current
        let now = Date()
        
        var days = 7
        if question.contains("本月") || question.contains("这个月") {
            days = 30
        } else if question.contains("今天") || question.contains("今日") {
            days = 1
        } else if question.contains("昨天") {
            days = 2
        } else if question.contains("近30") || question.contains("30天") {
            days = 30
        }
        
        let start = calendar.date(byAdding: .day, value: -days, to: now)!
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))!
        
        let records = expenseService.fetchByDateRange(from: start, to: end)
        let totalExpense = expenseService.totalExpense(from: start, to: end)
        let totalIncome = expenseService.totalIncome(from: start, to: end)
        let categorySummary = expenseService.categorySummary(from: start, to: end)
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd"
        
        var data = "【消费数据概览】\n"
        data += "时间范围：\(dateFormatter.string(from: start)) - \(dateFormatter.string(from: now))\n"
        data += "总支出：¥\(String(format: "%.2f", totalExpense))\n"
        data += "总收入：¥\(String(format: "%.2f", totalIncome))\n"
        data += "净额：¥\(String(format: "%.2f", totalIncome - totalExpense))\n\n"
        
        if !categorySummary.isEmpty {
            data += "【分类汇总】\n"
            for item in categorySummary {
                data += "- \(item.name)：¥\(String(format: "%.2f", item.amount))\n"
            }
            data += "\n"
        }
        
        if !records.isEmpty {
            data += "【详细记录】\n"
            for record in records {
                let dateStr = dateFormatter.string(from: record.date)
                let type = record.isIncome ? "收入" : "支出"
                data += "- \(dateStr) | \(record.category) | \(type)¥\(String(format: "%.2f", record.amount)) | \(record.note)\n"
            }
        } else {
            data += "【详细记录】暂无记录\n"
        }
        
        return data
    }
    
    private func buildPrompt(question: String, data: String) -> String {
        return """
        你是一位专业的消费分析师，擅长帮助用户理解和优化个人财务状况。
        
        请根据以下用户的消费数据，回答用户的问题。回答要：
        1. 简洁明了，用中文回复
        2. 有数据支撑，引用具体金额和分类
        3. 给出实用的建议或洞察
        4. 语气友好、专业，像一位贴心的财务顾问
        5. 适当使用 emoji 让回复更生动
        6. 如果数据较少，可以给出记账建议
        
        \(data)
        
        用户问题：\(question)
        """
    }
}

struct AIAnalysisChatView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AIChatViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    messageList
                    
                    if viewModel.messages.isEmpty {
                        emptyChatView
                    }
                    
                    quickPromptBar
                    inputArea
                }
            }
            .navigationTitle("AI 消费分析师")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Text("关闭")
                            .foregroundColor(Color.appPrimary)
                    }
                }
            }
        }
    }
    
    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                    
                    if viewModel.isLoading {
                        loadingBubble
                            .id("loading")
                    }
                }
                .padding(.horizontal, AppSpacing.page)
                .padding(.top, 12)
                .padding(.bottom, 8)
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                scrollToBottom(proxy: proxy)
            }
            .onChange(of: viewModel.isLoading) { _, _ in
                scrollToBottom(proxy: proxy)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let last = viewModel.messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            } else if viewModel.isLoading {
                proxy.scrollTo("loading", anchor: .bottom)
            }
        }
    }
    
    private var emptyChatView: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("🦉")
                .font(.system(size: 56))
            Text("AI 消费分析师")
                .font(AppFont.title2)
                .foregroundColor(Color.appText)
            Text("告诉我你想了解什么，比如：\n\"分析一下我近7天的消费\"\n\"给我一些省钱建议\"")
                .font(AppFont.body)
                .foregroundColor(Color.appTextSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            Spacer()
        }
        .padding(.horizontal, AppSpacing.page)
    }
    
    private var quickPromptBar: some View {
        Group {
            if !viewModel.messages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        QuickPromptButton(title: "📖 近7天分析") {
                            viewModel.sendQuickPrompt("分析一下我近7天的消费情况")
                        }
                        QuickPromptButton(title: "🔖 本月总结") {
                            viewModel.sendQuickPrompt("帮我总结一下本月的消费情况")
                        }
                        QuickPromptButton(title: "🌿 省钱建议") {
                            viewModel.sendQuickPrompt("根据我的消费数据，给我一些省钱建议")
                        }
                        QuickPromptButton(title: "☕ 餐饮分析") {
                            viewModel.sendQuickPrompt("分析一下我在餐饮方面的消费")
                        }
                    }
                    .padding(.horizontal, AppSpacing.page)
                    .padding(.vertical, 8)
                }
            }
        }
    }
    
    private var inputArea: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.appSecondary.opacity(0.3))
            
            HStack(spacing: 10) {
                TextField("输入你想了解的问题...", text: $viewModel.inputText)
                    .font(AppFont.body)
                    .foregroundColor(.black)
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(20)
                
                Button(action: {
                    viewModel.sendMessage()
                }) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isLoading
                                ? AnyView(Color.appTextSecondary.opacity(0.3))
                                : AnyView(Color.appPrimary)
                        )
                        .clipShape(Circle())
                }
                .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isLoading)
            }
            .padding(.horizontal, AppSpacing.page)
            .padding(.vertical, 10)
            .background(Color.appBackground)
        }
    }
    
    private var loadingBubble: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(Color.appTextSecondary.opacity(0.5))
                        .frame(width: 6, height: 6)
                        .modifier(LoadingDotModifier(delay: Double(i) * 0.15))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
            
            Spacer()
        }
    }
}

struct LoadingDotModifier: ViewModifier {
    let delay: Double
    @State private var isAnimating = false
    
    func body(content: Content) -> some View {
        content
            .offset(y: isAnimating ? -3 : 3)
            .animation(
                Animation.easeInOut(duration: 0.4)
                    .repeatForever(autoreverses: true)
                    .delay(delay),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.role == .user {
                Spacer()
            }
            
            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(AppFont.body)
                    .foregroundColor(message.role == .user ? .white : Color.appText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        message.role == .user
                            ? AnyView(Color.appPrimary)
                            : AnyView(Color.white)
                    )
                    .cornerRadius(16, corners: message.role == .user ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight])
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
                
                Text(formattedTime(message.timestamp))
                    .font(.system(size: 11))
                    .foregroundColor(Color.appTextSecondary)
                    .padding(.horizontal, 4)
            }
            
            if message.role == .assistant {
                Spacer()
            }
        }
    }
    
    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

struct QuickPromptButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.appPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(16)
        }
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

struct AIAnalysisChatView_Previews: PreviewProvider {
    static var previews: some View {
        AIAnalysisChatView()
    }
}
