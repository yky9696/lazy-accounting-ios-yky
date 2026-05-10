import Foundation
import Combine

struct ParsedExpenseResult: Codable {
    var amount: Double?
    var category: String?
    var note: String?
    var date: String?
    var isIncome: Bool?
}

enum AIModel: String, CaseIterable, Identifiable {
    case glm4Flash = "glm-4-flash"
    case glm4 = "glm-4"
    case deepseekChat = "deepseek-chat"
    case qwenTurbo = "qwen-turbo"
    case qwenPlus = "qwen-plus"
    case qwenMax = "qwen-max"
    case kimi = "moonshot-v1-8k"
    case kimi32k = "moonshot-v1-32k"
    case kimi128k = "moonshot-v1-128k"
    case ernie4 = "ernie-4.0-8k"
    case ernie35 = "ernie-3.5-8k"
    case spark35 = "generalv3.5"
    case doubaoPro = "doubao-pro-32k"
    case minimax = "abab6.5s-chat"
    case gpt4oMini = "gpt-4o-mini"
    case gpt4o = "gpt-4o"
    case claude35Haiku = "claude-3-5-haiku"
    case claude35Sonnet = "claude-3-5-sonnet"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .glm4Flash: return "GLM-4-Flash"
        case .glm4: return "GLM-4"
        case .deepseekChat: return "DeepSeek-Chat"
        case .qwenTurbo: return "通义千问-Turbo"
        case .qwenPlus: return "通义千问-Plus"
        case .qwenMax: return "通义千问-Max"
        case .kimi: return "Kimi-8K"
        case .kimi32k: return "Kimi-32K"
        case .kimi128k: return "Kimi-128K"
        case .ernie4: return "文心一言 4.0"
        case .ernie35: return "文心一言 3.5"
        case .spark35: return "讯飞星火 3.5"
        case .doubaoPro: return "豆包-Pro"
        case .minimax: return "MiniMax"
        case .gpt4oMini: return "GPT-4o-Mini"
        case .gpt4o: return "GPT-4o"
        case .claude35Haiku: return "Claude-3.5-Haiku"
        case .claude35Sonnet: return "Claude-3.5-Sonnet"
        }
    }

    var provider: String {
        switch self {
        case .glm4Flash, .glm4: return "智谱AI"
        case .deepseekChat: return "DeepSeek"
        case .qwenTurbo, .qwenPlus, .qwenMax: return "阿里云"
        case .kimi, .kimi32k, .kimi128k: return "月之暗面"
        case .ernie4, .ernie35: return "百度"
        case .spark35: return "讯飞"
        case .doubaoPro: return "字节跳动"
        case .minimax: return "MiniMax"
        case .gpt4oMini, .gpt4o: return "OpenAI"
        case .claude35Haiku, .claude35Sonnet: return "Anthropic"
        }
    }

    var region: String {
        switch self {
        case .glm4Flash, .glm4, .deepseekChat, .qwenTurbo, .qwenPlus, .qwenMax, .kimi, .kimi32k, .kimi128k, .ernie4, .ernie35, .spark35, .doubaoPro, .minimax:
            return "🇨🇳 国内"
        case .gpt4oMini, .gpt4o, .claude35Haiku, .claude35Sonnet:
            return "🌍 国外"
        }
    }

    var isFree: Bool {
        switch self {
        case .glm4Flash, .deepseekChat, .kimi, .doubaoPro: return true
        default: return false
        }
    }

    var baseURL: String {
        switch self {
        case .glm4Flash, .glm4:
            return "https://open.bigmodel.cn/api/paas/v4/chat/completions"
        case .deepseekChat:
            return "https://api.deepseek.com/chat/completions"
        case .qwenTurbo, .qwenPlus, .qwenMax:
            return "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions"
        case .kimi, .kimi32k, .kimi128k:
            return "https://api.moonshot.cn/v1/chat/completions"
        case .ernie4, .ernie35:
            return "https://aip.baidubce.com/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions"
        case .spark35:
            return "https://spark-api-open.xf-yun.com/v1/chat/completions"
        case .doubaoPro:
            return "https://ark.cn-beijing.volces.com/api/v3/chat/completions"
        case .minimax:
            return "https://api.minimax.chat/v1/text/chatcompletion_v2"
        case .gpt4oMini, .gpt4o:
            return "https://api.openai.com/v1/chat/completions"
        case .claude35Haiku, .claude35Sonnet:
            return "https://api.anthropic.com/v1/messages"
        }
    }

    var keychainKey: String {
        "AI_API_KEY_\(rawValue)"
    }

    var apiKeyGuide: [String] {
        switch self {
        case .glm4Flash, .glm4:
            return [
                "访问 open.bigmodel.cn 注册账号",
                "进入「API Keys」管理页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        case .deepseekChat:
            return [
                "访问 platform.deepseek.com 注册账号",
                "进入「API Keys」管理页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        case .qwenTurbo, .qwenPlus, .qwenMax:
            return [
                "访问 dashscope.console.aliyun.com 开通服务",
                "进入「API-KEY 管理」页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        case .kimi, .kimi32k, .kimi128k:
            return [
                "访问 platform.moonshot.cn 注册账号",
                "进入「API Key 管理」页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        case .ernie4, .ernie35:
            return [
                "访问 console.bce.baidu.com/qianfan 注册",
                "创建应用获取 API Key 和 Secret Key",
                "使用 API Key 作为密钥",
                "粘贴到上方输入框并保存"
            ]
        case .spark35:
            return [
                "访问 xinghuo.xfyun.cn 注册账号",
                "进入「API 服务」创建应用",
                "获取 APIPassword",
                "粘贴到上方输入框并保存"
            ]
        case .doubaoPro:
            return [
                "访问 console.volcengine.com/ark 注册",
                "创建推理接入点获取 Endpoint ID",
                "进入「API Key 管理」创建密钥",
                "粘贴 API Key 到上方输入框并保存"
            ]
        case .minimax:
            return [
                "访问 api.minimax.chat 注册账号",
                "进入「API Key 管理」页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        case .gpt4oMini, .gpt4o:
            return [
                "访问 platform.openai.com 注册账号",
                "进入「API Keys」管理页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        case .claude35Haiku, .claude35Sonnet:
            return [
                "访问 console.anthropic.com 注册账号",
                "进入「API Keys」管理页面",
                "创建新的 API Key 并复制",
                "粘贴到上方输入框并保存"
            ]
        }
    }

    var isAnthropic: Bool {
        switch self {
        case .claude35Haiku, .claude35Sonnet: return true
        default: return false
        }
    }
}

class AIService {
    static let shared = AIService()

    @Published private(set) var selectedModel: AIModel {
        didSet {
            UserDefaults.standard.set(selectedModel.rawValue, forKey: "selected_ai_model")
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "selected_ai_model") ?? "glm-4-flash"
        selectedModel = AIModel(rawValue: saved) ?? .glm4Flash
    }

    var apiKey: String {
        KeychainHelper.load(key: selectedModel.keychainKey) ?? ""
    }

    var isAPIKeyConfigured: Bool {
        !apiKey.isEmpty
    }

    func saveAPIKey(_ key: String, for model: AIModel? = nil) {
        let targetModel = model ?? selectedModel
        if key.isEmpty {
            _ = KeychainHelper.delete(key: targetModel.keychainKey)
        } else {
            _ = KeychainHelper.save(key: targetModel.keychainKey, value: key)
        }
    }

    func getAPIKey(for model: AIModel) -> String {
        KeychainHelper.load(key: model.keychainKey) ?? ""
    }

    func isAPIKeyConfigured(for model: AIModel) -> Bool {
        !getAPIKey(for: model).isEmpty
    }

    func selectModel(_ model: AIModel) {
        selectedModel = model
    }

    func testAPIKey() async throws -> Bool {
        guard !apiKey.isEmpty else { return false }

        if selectedModel.isAnthropic {
            return try await testAnthropicAPIKey()
        } else {
            return try await testOpenAICompatibleAPIKey()
        }
    }

    private func testOpenAICompatibleAPIKey() async throws -> Bool {
        let requestBody: [String: Any] = [
            "model": selectedModel.rawValue,
            "messages": [["role": "user", "content": "你好"]],
            "max_tokens": 10
        ]

        var request = URLRequest(url: URL(string: selectedModel.baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 10

        let (_, response) = try await URLSession.shared.data(for: request)
        return (response as? HTTPURLResponse)?.statusCode == 200
    }

    private func testAnthropicAPIKey() async throws -> Bool {
        let requestBody: [String: Any] = [
            "model": selectedModel.rawValue,
            "messages": [["role": "user", "content": "你好"]],
            "max_tokens": 10
        ]

        var request = URLRequest(url: URL(string: selectedModel.baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 10

        let (_, response) = try await URLSession.shared.data(for: request)
        return (response as? HTTPURLResponse)?.statusCode == 200
    }

    func parseExpenses(from text: String) async throws -> [ParsedExpenseResult] {
        guard !apiKey.isEmpty else {
            return try parseLocallyMultiple(from: text)
        }

        let prompt = """
        请从以下用户输入中提取所有消费/收入记录，返回JSON数组格式。

        每个元素包含：
        - amount: 金额（数字，中文数字如"六"转为6，"十"转为10，"十五"转为15）
        - category: 分类（餐饮/交通/购物/娱乐/通讯/住房/医疗/教育/工资/奖金/其他）
        - note: 备注说明（简短描述这笔消费的具体内容，例如"早饭吃的包子"、"打车去公司"、"超市买水果"）
        - date: 日期（如果提到）
        - isIncome: 是否为收入（true/false）

        重要规则：
        1. 如果文本中包含多笔消费，必须全部提取出来，每笔一个对象，返回数组
        2. 中文数字必须转换为阿拉伯数字：六→6，十→10，十五→15，二十→20，一百→100
        3. 分类必须准确：
           - 餐饮：早饭、中饭、晚饭、吃饭、外卖、奶茶、咖啡、零食、水果、超市买吃的、包子、黄焖鸡
           - 交通：打车、地铁、公交、高铁、火车、飞机、出租车、滴滴、交通费、地铁
           - 购物：买衣服、买鞋、买包、化妆品、淘宝、京东
           - 娱乐：电影、游戏、KTV、唱歌、旅游、门票
           - 通讯：话费、流量、手机费、宽带
           - 住房：房租、水电、物业
           - 医疗：看病、药、医院
           - 教育：学费、课程、培训、书
           - 工资/奖金：工资、奖金、薪水
        4. 备注(note)应该简洁描述这笔消费的具体内容，不要包含其他消费的信息
        5. 只返回JSON数组，不要其他内容，不要markdown代码块

        示例1：
        输入："我今天早饭吃了包子花了6块，打车去公司花了15块"
        输出：[{"amount":6,"category":"餐饮","note":"早饭吃的包子","isIncome":false},{"amount":15,"category":"交通","note":"打车去公司","isIncome":false}]

        示例2（中文数字）：
        输入："早饭吃了包子六中午吃了黄焖鸡地铁"
        输出：[{"amount":6,"category":"餐饮","note":"早饭吃了包子","isIncome":false},{"amount":15,"category":"餐饮","note":"中午吃了黄焖鸡","isIncome":false},{"amount":5,"category":"交通","note":"地铁","isIncome":false}]

        文本：\(text)
        """

        if selectedModel.isAnthropic {
            return try await callAnthropicAPI(prompt: prompt, fallbackText: text)
        } else {
            return try await callOpenAICompatibleAPI(prompt: prompt, fallbackText: text)
        }
    }

    private func callOpenAICompatibleAPI(prompt: String, fallbackText: String) async throws -> [ParsedExpenseResult] {
        let requestBody: [String: Any] = [
            "model": selectedModel.rawValue,
            "messages": [["role": "user", "content": prompt]],
            "temperature": 0.1,
            "max_tokens": 500
        ]

        var request = URLRequest(url: URL(string: selectedModel.baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 15

        let (data, _) = try await URLSession.shared.data(for: request)

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            return try parseLocallyMultiple(from: fallbackText)
        }

        return parseAIResponse(content, fallbackText: fallbackText)
    }

    private func callAnthropicAPI(prompt: String, fallbackText: String) async throws -> [ParsedExpenseResult] {
        let requestBody: [String: Any] = [
            "model": selectedModel.rawValue,
            "messages": [["role": "user", "content": prompt]],
            "temperature": 0.1,
            "max_tokens": 500
        ]

        var request = URLRequest(url: URL(string: selectedModel.baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 15

        let (data, _) = try await URLSession.shared.data(for: request)

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            return try parseLocallyMultiple(from: fallbackText)
        }

        return parseAIResponse(text, fallbackText: fallbackText)
    }

    private func parseAIResponse(_ content: String, fallbackText: String) -> [ParsedExpenseResult] {
        let cleaned = content.replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let arrayData = cleaned.data(using: .utf8),
           let array = try? JSONDecoder().decode([ParsedExpenseResult].self, from: arrayData) {
            return array
        }

        if let singleData = cleaned.data(using: .utf8),
           let single = try? JSONDecoder().decode(ParsedExpenseResult.self, from: singleData) {
            return [single]
        }

        return (try? parseLocallyMultiple(from: fallbackText)) ?? []
    }

    func parseLocallyMultiple(from text: String) throws -> [ParsedExpenseResult] {
        var results: [ParsedExpenseResult] = []

        let items = extractItemsWithAmounts(from: text)

        for item in items {
            if let result = parseSingleSentence(item) {
                results.append(result)
            }
        }

        if results.isEmpty {
            let result = parseSingleSentence(text) ?? ParsedExpenseResult(
                amount: nil,
                category: "其他",
                note: text,
                date: nil,
                isIncome: false
            )
            results.append(result)
        }

        return results
    }

    private func extractItemsWithAmounts(from text: String) -> [String] {
        var items: [String] = []

        let separators = CharacterSet(charactersIn: "，。；,;\n")
        let parts = text.components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        for part in parts {
            if containsAnyAmount(part) {
                let subItems = splitByAmountAndKeyword(part)
                items.append(contentsOf: subItems)
            }
        }

        if items.isEmpty {
            if containsAnyAmount(text) {
                return [text]
            }
            return []
        }

        return items
    }

    private func containsAnyAmount(_ text: String) -> Bool {
        let arabicPattern = "\\d+(?:\\.\\d+)?"
        let chinesePattern = "[零一二三四五六七八九十百千万亿]+"
        return text.range(of: arabicPattern, options: .regularExpression) != nil
            || text.range(of: chinesePattern, options: .regularExpression) != nil
    }

    private func splitByAmountAndKeyword(_ text: String) -> [String] {
        var items: [String] = []

        let combinedPattern = "(\\d+(?:\\.\\d+)?|[零一二三四五六七八九十百千万亿]+)"
        guard let amountRegex = try? NSRegularExpression(pattern: combinedPattern, options: []) else {
            return [text]
        }

        let amountMatches = amountRegex.matches(in: text, options: [], range: NSRange(text.startIndex..., in: text))

        if amountMatches.count <= 1 {
            return [text]
        }

        for (index, _) in amountMatches.enumerated() {
            let nextMatchStart: String.Index
            if index + 1 < amountMatches.count {
                nextMatchStart = Range(amountMatches[index + 1].range, in: text)?.lowerBound ?? text.endIndex
            } else {
                nextMatchStart = text.endIndex
            }

            var searchStart = text.startIndex
            if index > 0 {
                searchStart = Range(amountMatches[index - 1].range, in: text)?.upperBound ?? text.startIndex
            }

            let itemText = String(text[searchStart..<min(nextMatchStart, text.endIndex)])
                .trimmingCharacters(in: .whitespaces)

            if !itemText.isEmpty {
                items.append(itemText)
            }
        }

        return items.isEmpty ? [text] : items
    }

    private func parseSingleSentence(_ text: String) -> ParsedExpenseResult? {
        var result = ParsedExpenseResult()

        guard let amount = extractAmount(from: text) else {
            return nil
        }
        result.amount = amount

        let incomeKeywords = ["工资", "奖金", "收入", "报销", "退款", "红包"]
        result.isIncome = incomeKeywords.contains { text.contains($0) }

        let categoryKeywords: [(String, String)] = [
            ("交通", "打车|出租车|滴滴|地铁|公交|高铁|火车|飞机|骑车|交通费|车费|油费|停车费|过路费"),
            ("餐饮", "早饭|早餐|中饭|午饭|午餐|晚饭|晚餐|夜宵|吃|饭|外卖|奶茶|咖啡|火锅|烧烤|零食|水果|馒头|包子|黄焖鸡|下午茶|餐厅"),
            ("购物", "买衣服|买鞋|买包|化妆品|淘宝|京东|拼多多|超市买|购物"),
            ("娱乐", "电影|游戏|KTV|唱歌|旅游|门票|演出|剧本杀|密室"),
            ("通讯", "话费|流量|充值|手机费|宽带|电话费"),
            ("住房", "房租|水电|物业|维修|装修|房贷"),
            ("医疗", "看病|药|医院|体检|挂号|医药费"),
            ("教育", "学费|课程|培训|书|考试|教材"),
            ("工资", "工资|薪水|薪资|发工资"),
            ("奖金", "奖金|提成|年终|年终奖"),
        ]

        for (category, pattern) in categoryKeywords {
            if text.range(of: pattern, options: .regularExpression) != nil {
                result.category = category
                break
            }
        }

        if result.category == nil {
            result.category = "其他"
        }

        result.note = generateSmartNote(from: text, category: result.category ?? "其他")

        return result
    }

    private func extractAmount(from text: String) -> Double? {
        let arabicPattern = "([\\d.]+)"
        if let range = text.range(of: arabicPattern, options: .regularExpression),
           let amount = Double(text[range]) {
            return amount
        }

        let chinesePattern = "([零一二三四五六七八九十百千万亿]+)"
        if let range = text.range(of: chinesePattern, options: .regularExpression) {
            let chineseNum = String(text[range])
            if let amount = chineseNumberToDouble(chineseNum) {
                return amount
            }
        }

        return nil
    }

    private func chineseNumberToDouble(_ chinese: String) -> Double? {
        let chineseDigits: [Character: Double] = [
            "零": 0, "一": 1, "二": 2, "三": 3, "四": 4,
            "五": 5, "六": 6, "七": 7, "八": 8, "九": 9,
        ]
        let chineseUnits: [Character: Double] = [
            "十": 10, "百": 100, "千": 1000, "万": 10000, "亿": 100000000,
        ]

        var result: Double = 0
        var currentNumber: Double = 0
        var section: Double = 0
        var lastUnit: Double = 1

        for char in chinese {
            if let digit = chineseDigits[char] {
                currentNumber = digit
            } else if let unit = chineseUnits[char] {
                if unit >= 10000 {
                    section += currentNumber * lastUnit
                    result += section * unit
                    section = 0
                    currentNumber = 0
                    lastUnit = 1
                } else {
                    if currentNumber == 0 && (unit == 10 || unit == 100 || unit == 1000) {
                        currentNumber = 1
                    }
                    section += currentNumber * unit
                    currentNumber = 0
                    lastUnit = unit
                }
            }
        }

        result += section + currentNumber * lastUnit
        return result > 0 ? result : nil
    }

    private func generateSmartNote(from text: String, category: String?) -> String {
        var note = text
            .replacingOccurrences(of: "\\d+(?:\\.\\d+)?", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[零一二三四五六七八九十百千万亿]+", with: "", options: .regularExpression)

        let redundantWords = ["我今天", "我", "花了", "用了", "消费", "支出", "一共", "总共", "元", "块", "钱", "的"]
        for word in redundantWords {
            note = note.replacingOccurrences(of: word, with: "")
        }

        note = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if note.isEmpty {
            let verbs = ["吃", "买", "喝", "打", "坐", "骑", "看", "玩", "充", "交", "付"]
            for verb in verbs {
                if let range = text.range(of: verb) {
                    let start = range.lowerBound
                    let end = text.index(start, offsetBy: min(10, text.distance(from: start, to: text.endIndex)))
                    let snippet = String(text[start..<end])
                    if snippet.count > 1 {
                        return snippet
                    }
                }
            }
            return text
        }

        return note
    }

    func chatParse(messages: [String]) async throws -> [ParsedExpenseResult] {
        let combinedText = messages.joined(separator: " ")
        return try await parseExpenses(from: combinedText)
    }
    
    func chat(prompt: String, maxTokens: Int = 1500) async throws -> String {
        guard isAPIKeyConfigured else {
            throw NSError(domain: "AIError", code: -1, userInfo: [NSLocalizedDescriptionKey: "API Key 未配置，请前往设置中配置"])
        }
        
        let model = selectedModel
        
        var request = URLRequest(url: URL(string: model.baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        
        if model.isAnthropic {
            request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
            
            let requestBody: [String: Any] = [
                "model": model.rawValue,
                "messages": [["role": "user", "content": prompt]],
                "max_tokens": maxTokens
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } else {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            
            let requestBody: [String: Any] = [
                "model": model.rawValue,
                "messages": [["role": "user", "content": prompt]],
                "temperature": 0.7,
                "max_tokens": maxTokens
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "AIError", code: -1, userInfo: [NSLocalizedDescriptionKey: "网络请求失败"])
        }
        
        guard httpResponse.statusCode == 200 else {
            if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = errorJson["error"] as? [String: Any],
               let message = error["message"] as? String {
                throw NSError(domain: "AIError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: message])
            }
            throw NSError(domain: "AIError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "API 请求失败，状态码：\(httpResponse.statusCode)"])
        }
        
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        if model.isAnthropic {
            guard let content = json?["content"] as? [[String: Any]],
                  let text = content.first?["text"] as? String else {
                throw NSError(domain: "AIError", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法解析 AI 响应"])
            }
            return text
        } else {
            guard let choices = json?["choices"] as? [[String: Any]],
                  let message = choices.first?["message"] as? [String: Any],
                  let content = message["content"] as? String else {
                throw NSError(domain: "AIError", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法解析 AI 响应"])
            }
            return content
        }
    }
}
