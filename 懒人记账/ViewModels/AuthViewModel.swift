import Foundation
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: AppUser?
    @Published var isSendingCode: Bool = false
    @Published var isLoggingIn: Bool = false
    @Published var errorMessage: String?

    @Published var phoneNumber: String = ""
    @Published var verificationCode: String = ""
    @Published var codeSent: Bool = false
    @Published var countdown: Int = 0
    @Published var simulatorCode: String?

    private let authService: AuthService
    private var cancellables = Set<AnyCancellable>()
    private var timer: Timer?

    nonisolated init(authService: AuthService = .shared) {
        self.authService = authService
    }

    private var isSetup = false

    func setupSubscriptions() {
        guard !isSetup else { return }
        isSetup = true
        self.authService.useLocalAuth = true

        self.authService.$currentUser
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
            }
            .store(in: &cancellables)
    }

    var isValidPhone: Bool {
        phoneNumber.count == 11 && phoneNumber.hasPrefix("1")
    }

    var isValidCode: Bool {
        verificationCode.count == 6
    }

    func sendCode() {
        guard isValidPhone else {
            errorMessage = "请输入正确的手机号"
            return
        }

        isSendingCode = true
        errorMessage = nil

        Task {
            do {
                try await authService.sendVerificationCode(to: phoneNumber)
                await MainActor.run {
                    isSendingCode = false
                    codeSent = true
                    startCountdown()
                    simulatorCode = authService.localVerificationCode
                }
            } catch {
                await MainActor.run {
                    isSendingCode = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    func loginWithPhone() {
        guard isValidPhone, isValidCode else {
            errorMessage = "请输入正确的手机号和验证码"
            return
        }

        isLoggingIn = true
        errorMessage = nil

        Task {
            do {
                _ = try await authService.loginWithPhone(phone: phoneNumber, code: verificationCode)
                await MainActor.run {
                    isLoggingIn = false
                    resetForm()
                }
            } catch {
                await MainActor.run {
                    isLoggingIn = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    func logout() {
        try? authService.logout()
    }

    private func startCountdown() {
        countdown = 60
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.countdown -= 1
                if self.countdown <= 0 {
                    self.timer?.invalidate()
                    self.timer = nil
                }
            }
        }
    }

    private func resetForm() {
        phoneNumber = ""
        verificationCode = ""
        codeSent = false
        countdown = 0
        timer?.invalidate()
        timer = nil
        simulatorCode = nil
    }
}
