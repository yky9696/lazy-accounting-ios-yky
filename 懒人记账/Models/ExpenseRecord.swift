import Foundation

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case food = "餐饮"
    case transport = "交通"
    case shopping = "购物"
    case entertainment = "娱乐"
    case communication = "通讯"
    case housing = "住房"
    case health = "医疗"
    case education = "教育"
    case salary = "工资"
    case bonus = "奖金"
    case other = "其他"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .food: return "🍜"
        case .transport: return "🛵"
        case .shopping: return "🛍️"
        case .entertainment: return "🎬"
        case .communication: return "📡"
        case .housing: return "🏡"
        case .health: return "💊"
        case .education: return "🎓"
        case .salary: return "🤑"
        case .bonus: return "🎁"
        case .other: return "📌"
        }
    }

    var colorHex: String {
        switch self {
        case .food: return "EC4899"
        case .transport: return "8B5CF6"
        case .shopping: return "F9A8D4"
        case .entertainment: return "8B5CF6"
        case .communication: return "9F1239"
        case .housing: return "F59E0B"
        case .health: return "10B981"
        case .education: return "3B82F6"
        case .salary: return "10B981"
        case .bonus: return "F59E0B"
        case .other: return "6B7280"
        }
    }

    var isIncome: Bool {
        switch self {
        case .salary, .bonus: return true
        default: return false
        }
    }
}

struct ExpenseRecord: Identifiable {
    let id = UUID()
    let category: ExpenseCategory
    let amount: Double
    let note: String
    let date: Date
    let isIncome: Bool

    var formattedAmount: String {
        if isIncome {
            return "+¥\(String(format: "%.2f", amount))"
        } else {
            return "-¥\(String(format: "%.2f", amount))"
        }
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: date)
    }

    static let sampleRecords: [ExpenseRecord] = [
        ExpenseRecord(category: .food, amount: 32.0, note: "午餐 - 公司食堂", date: Date(), isIncome: false),
        ExpenseRecord(category: .transport, amount: 18.5, note: "打车", date: Date().addingTimeInterval(-3600), isIncome: false),
        ExpenseRecord(category: .shopping, amount: 78.0, note: "超市 - 水果零食", date: Date().addingTimeInterval(-7200), isIncome: false),
        ExpenseRecord(category: .food, amount: 28.0, note: "咖啡", date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!, isIncome: false),
        ExpenseRecord(category: .communication, amount: 50.0, note: "话费充值", date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!, isIncome: false),
        ExpenseRecord(category: .entertainment, amount: 68.0, note: "电影票", date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!, isIncome: false),
        ExpenseRecord(category: .salary, amount: 12000.0, note: "4月工资", date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!, isIncome: true),
    ]
}
