import Foundation

struct AppUser: Codable, Identifiable {
    let id: String
    var nickname: String
    var avatarURL: String?
    var phone: String?
    var createdAt: Date
    var updatedAt: Date

    var displayPhone: String? {
        guard let phone, phone.count >= 7 else { return phone }
        let start = phone.index(phone.startIndex, offsetBy: 3)
        let end = phone.index(phone.startIndex, offsetBy: 7)
        return phone.replacingCharacters(in: start..<end, with: "****")
    }
}
