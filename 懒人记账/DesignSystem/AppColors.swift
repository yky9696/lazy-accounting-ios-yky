import SwiftUI

extension Color {
    // MARK: - 有机自然风配色
    static let appBackground = Color(hex: "faf7f2")
    static let appSurface = Color(hex: "ffffff")
    static let appPrimary = Color(hex: "d4763b")
    static let appSecondary = Color(hex: "e8a87c")
    static let appText = Color(hex: "3d2b1f")
    static let appTextSecondary = Color(hex: "a89080")
    static let appTextTertiary = Color(hex: "c4b8a8")
    static let appSuccess = Color(hex: "5a7c5a")
    static let appWarning = Color(hex: "d4a017")
    static let appDanger = Color(hex: "c0392b")
    static let appBorder = Color(hex: "ede8e0")
    static let appShadow = Color(hex: "3d2b1f").opacity(0.06)

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
