import Foundation

struct Currency: Identifiable, Equatable {
    let id: String
    let code: String
    let name: String
    let symbol: String
    let flag: String
    var exchangeRate: Double

    static let defaultCurrency = Currency(
        id: "CNY",
        code: "CNY",
        name: "人民币",
        symbol: "¥",
        flag: "🇨🇳",
        exchangeRate: 1.0
    )

    func convert(amount: Double, to target: Currency) -> Double {
        guard target.exchangeRate > 0 else { return amount }
        let baseAmount = amount / exchangeRate
        return baseAmount * target.exchangeRate
    }

    func format(amount: Double) -> String {
        "\(symbol)\(String(format: "%.2f", amount))"
    }

    static let supportedCurrencies: [Currency] = [
        Currency(id: "CNY", code: "CNY", name: "人民币", symbol: "¥", flag: "🇨🇳", exchangeRate: 1.0),
        Currency(id: "USD", code: "USD", name: "美元", symbol: "$", flag: "🇺🇸", exchangeRate: 0.14),
        Currency(id: "EUR", code: "EUR", name: "欧元", symbol: "€", flag: "🇪🇺", exchangeRate: 0.13),
        Currency(id: "JPY", code: "JPY", name: "日元", symbol: "¥", flag: "🇯🇵", exchangeRate: 21.5),
        Currency(id: "GBP", code: "GBP", name: "英镑", symbol: "£", flag: "🇬🇧", exchangeRate: 0.11),
        Currency(id: "HKD", code: "HKD", name: "港币", symbol: "HK$", flag: "🇭🇰", exchangeRate: 1.09),
        Currency(id: "KRW", code: "KRW", name: "韩元", symbol: "₩", flag: "🇰🇷", exchangeRate: 192.0),
        Currency(id: "THB", code: "THB", name: "泰铢", symbol: "฿", flag: "🇹🇭", exchangeRate: 4.9),
    ]
}
