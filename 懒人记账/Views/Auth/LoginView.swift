import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(viewModel: AuthViewModel? = nil) {
        if let viewModel = viewModel {
            _viewModel = StateObject(wrappedValue: viewModel)
        } else {
            _viewModel = StateObject(wrappedValue: AuthViewModel())
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.appPrimary.opacity(0.05), Color.appPrimary.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    headerSection

                    phoneLoginSection

                    testModeHint

                    if let errorMessage = viewModel.errorMessage {
                        errorBanner(message: errorMessage)
                    }

                    Spacer(minLength: 40)

                    termsSection
                }
                .padding(.horizontal, 32)
                .padding(.top, 60)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.setupSubscriptions()
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.appPrimary, Color.appSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                Text("🦦")
                    .font(.system(size: 48))
            }

            Text("懒人记账")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.appText)

            Text("登录后数据云端同步，换机不丢失")
                .font(AppFont.body)
                .foregroundColor(Color.appTextSecondary)
        }
    }

    private var phoneLoginSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Text("+86")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.appText)
                    .frame(width: 44)

                Rectangle()
                    .fill(Color.appSecondary.opacity(0.3))
                    .frame(width: 1, height: 20)

                TextField("请输入手机号", text: $viewModel.phoneNumber)
                    .font(.system(size: 16))
                    .foregroundColor(Color.appText)
                    .keyboardType(.phonePad)
                    .onChange(of: viewModel.phoneNumber) { _, newValue in
                        if newValue.count > 11 {
                            viewModel.phoneNumber = String(newValue.prefix(11))
                        }
                    }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(viewModel.isValidPhone ? Color.appPrimary.opacity(0.3) : Color.clear, lineWidth: 1.5)
            )

            HStack(spacing: 12) {
                TextField("请输入验证码", text: $viewModel.verificationCode)
                    .font(.system(size: 16))
                    .foregroundColor(Color.appText)
                    .keyboardType(.numberPad)
                    .onChange(of: viewModel.verificationCode) { _, newValue in
                        if newValue.count > 6 {
                            viewModel.verificationCode = String(newValue.prefix(6))
                        }
                    }

                Button(action: {
                    viewModel.sendCode()
                }) {
                    if viewModel.isSendingCode {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color.appPrimary))
                            .scaleEffect(0.7)
                            .frame(width: 100)
                    } else {
                        Text(viewModel.countdown > 0 ? "\(viewModel.countdown)s" : "获取验证码")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(viewModel.countdown > 0 ? Color.appTextSecondary : Color.appPrimary)
                            .frame(width: 100)
                    }
                }
                .disabled(viewModel.isSendingCode || viewModel.countdown > 0 || !viewModel.isValidPhone)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(viewModel.isValidCode ? Color.appPrimary.opacity(0.3) : Color.clear, lineWidth: 1.5)
            )

            Button(action: {
                viewModel.loginWithPhone()
            }) {
                HStack {
                    if viewModel.isLoggingIn {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("📱 手机号登录")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        colors: viewModel.isValidPhone && viewModel.isValidCode
                            ? [Color.appPrimary, Color.appSecondary]
                            : [Color.appSecondary.opacity(0.5), Color.appSecondary.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(24)
            }
            .disabled(!viewModel.isValidPhone || !viewModel.isValidCode || viewModel.isLoggingIn)
        }
    }

    private var testModeHint: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(Color.appPrimary)
                Text("测试模式：验证码显示在下方")
                    .font(AppFont.caption)
                    .foregroundColor(Color.appTextSecondary)
            }

            if let code = viewModel.simulatorCode {
                HStack(spacing: 8) {
                    Text("验证码：")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.appTextSecondary)
                    Text(code)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.appPrimary)
                    Button(action: {
                        viewModel.verificationCode = code
                    }) {
                        Text("填入")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.appPrimary)
                            .cornerRadius(12)
                    }
                }
                .padding(10)
                .background(Color.appPrimary.opacity(0.08))
                .cornerRadius(10)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.appPrimary.opacity(0.06))
        .cornerRadius(12)
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color.appDanger)
            Text(message)
                .font(AppFont.caption)
                .foregroundColor(Color.appDanger)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.appDanger.opacity(0.08))
        .cornerRadius(12)
    }

    private var termsSection: some View {
        VStack(spacing: 8) {
            Text("登录即表示同意")
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
            HStack(spacing: 4) {
                Button(action: {}) {
                    Text("《用户协议》")
                        .font(AppFont.caption)
                        .foregroundColor(Color.appPrimary)
                }
                Text("和")
                    .font(AppFont.caption)
                    .foregroundColor(Color.appTextSecondary)
                Button(action: {}) {
                    Text("《隐私政策》")
                        .font(AppFont.caption)
                        .foregroundColor(Color.appPrimary)
                }
            }
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
