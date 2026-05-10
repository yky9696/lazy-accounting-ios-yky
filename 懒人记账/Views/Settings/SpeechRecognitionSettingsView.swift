import SwiftUI

struct SpeechRecognitionSettingsView: View {
    @AppStorage("speech_locale") private var speechLocale: String = "zh-CN"
    @State private var showPermissionAlert = false

    private let locales = [
        ("zh-CN", "🇨🇳", "中文（简体）"),
        ("zh-TW", "🇹🇼", "中文（繁体）"),
        ("en-US", "🇺🇸", "英语（美国）"),
        ("en-GB", "🇬🇧", "英语（英国）"),
        ("ja-JP", "🇯🇵", "日语"),
        ("ko-KR", "🇰🇷", "韩语"),
        ("fr-FR", "🇫🇷", "法语"),
        ("de-DE", "🇩🇪", "德语"),
        ("es-ES", "🇪🇸", "西班牙语")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.card) {
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("🎤 识别语言")
                            .font(AppFont.title2)
                            .foregroundColor(Color.appText)

                        ForEach(locales, id: \.0) { code, flag, name in
                            Button(action: {
                                speechLocale = code
                            }) {
                                HStack(spacing: 12) {
                                    Text(flag)
                                        .font(.system(size: 28))
                                    Text(name)
                                        .font(AppFont.body)
                                        .foregroundColor(Color.appText)
                                    Spacer()
                                    if speechLocale == code {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 22))
                                            .foregroundColor(Color.appPrimary)
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ℹ️ 使用说明")
                            .font(AppFont.title2)
                            .foregroundColor(Color.appText)

                        VStack(alignment: .leading, spacing: 8) {
                            tipRow(icon: "🎙️", text: "按住录音按钮开始语音输入")
                            tipRow(icon: "✋", text: "松开按钮结束录音")
                            tipRow(icon: "🧠", text: "系统会自动识别并解析消费记录")
                            tipRow(icon: "⚙️", text: "首次使用需要授权麦克风和语音识别权限")
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("🔐 权限管理")
                            .font(AppFont.title2)
                            .foregroundColor(Color.appText)

                        Button(action: {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            HStack {
                                Spacer()
                                Text("打开系统设置")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color.appPrimary)
                                Spacer()
                            }
                            .padding(.vertical, 14)
                            .background(Color.appPrimary.opacity(0.1))
                            .cornerRadius(20)
                        }
                    }
                }
            }
            .padding(.horizontal, AppSpacing.page)
            .padding(.top, 8)
        }
        .background(Color.appBackground)
        .navigationTitle("语音识别")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tipRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Text(icon)
                .font(.system(size: 18))
            Text(text)
                .font(AppFont.caption)
                .foregroundColor(Color.appTextSecondary)
            Spacer()
        }
    }
}
