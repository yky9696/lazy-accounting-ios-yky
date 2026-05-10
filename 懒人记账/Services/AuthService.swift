import Foundation
import Combine
import UIKit
import FirebaseCore

enum AuthError: LocalizedError {
    case invalidPhone
    case invalidCode
    case verificationExpired
    case networkError(String)
    case cancelled
    case timeout
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidPhone: return "手机号格式不正确"
        case .invalidCode: return "验证码错误"
        case .verificationExpired: return "验证码已过期，请重新获取"
        case .networkError(let msg): return msg
        case .cancelled: return "已取消"
        case .timeout: return "请求超时，请检查网络后重试"
        case .unknown(let msg): return msg
        }
    }
}

protocol AuthServiceProtocol {
    var currentUser: AppUser? { get }
    var isAuthenticated: Bool { get }
    var authStatePublisher: AnyPublisher<Bool, Never> { get }

    func logout() throws
    func updateProfile(nickname: String?, avatarURL: String?) async throws
}

@MainActor
class AuthService: ObservableObject, AuthServiceProtocol {
    static let shared: AuthService = {
        let instance = AuthService()
        return instance
    }()

    @Published var currentUser: AppUser?
    let authStatePublisher: AnyPublisher<Bool, Never>

    private let userDefaults = UserDefaults.standard
    private let userKey = "cached_app_user"
    private var authSubject = PassthroughSubject<Bool, Never>()

    var localVerificationCode: String?
    var useLocalAuth: Bool = false

    var isAuthenticated: Bool {
        true
    }

    nonisolated private init() {
        authStatePublisher = authSubject.eraseToAnyPublisher()
    }
    
    func loadCachedUser() {
        if let data = userDefaults.data(forKey: userKey),
           let user = try? JSONDecoder().decode(AppUser.self, from: data) {
            currentUser = user
            authSubject.send(true)
        }
    }

    private func cacheUser(_ user: AppUser) {
        if let data = try? JSONEncoder().encode(user) {
            userDefaults.set(data, forKey: userKey)
        }
    }

    private func clearCachedUser() {
        userDefaults.removeObject(forKey: userKey)
    }

    func logout() throws {
        currentUser = nil
        clearCachedUser()
        authSubject.send(false)
        ExpenseService().invalidateCache()
    }

    func sendVerificationCode(to phone: String) async throws {
        // 登录功能已移除，此方法不再使用
    }

    func loginWithPhone(phone: String, code: String) async throws -> AppUser {
        // 登录功能已移除，此方法不再使用
        guard let user = currentUser else {
            throw AuthError.unknown("登录功能已关闭")
        }
        return user
    }

    func updateProfile(nickname: String?, avatarURL: String?) async throws {
        guard var user = currentUser else { return }
        if let nickname { user.nickname = nickname }
        if let avatarURL { user.avatarURL = avatarURL }
        user.updatedAt = Date()

        self.currentUser = user
        self.cacheUser(user)
    }
}
