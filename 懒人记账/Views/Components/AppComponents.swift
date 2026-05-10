import SwiftUI

struct AppCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(AppSpacing.internal)
            .background(Color.appSurface)
            .cornerRadius(AppRadius.large)
            .shadow(color: AppShadow.cardColor, radius: AppShadow.cardRadius, y: AppShadow.cardY)
    }
}

struct ActionButton: View {
    let icon: String
    var iconEmoji: Bool = false
    var iconColor: Color = Color.appPrimary
    var iconGradient: [Color] = []
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.element) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.icon)
                        .fill(
                            iconGradient.count >= 2
                                ? AnyShapeStyle(LinearGradient(colors: iconGradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                                : AnyShapeStyle(iconColor.opacity(0.12))
                        )
                        .frame(width: 48, height: 48)
                    if iconEmoji {
                        Text(icon)
                            .font(.system(size: 26))
                    } else {
                        Image(systemName: icon)
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(iconColor)
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFont.body)
                        .foregroundColor(Color.appText)
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(AppFont.caption)
                            .foregroundColor(Color.appTextSecondary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.appTextTertiary)
            }
            .padding(AppSpacing.internal)
            .background(Color.appSurface)
            .cornerRadius(AppRadius.large)
            .shadow(color: AppShadow.cardColor, radius: AppShadow.cardRadius, y: AppShadow.cardY)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct ProgressBar: View {
    let progress: Double
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.appBorder)
                    .frame(height: 8)
                RoundedRectangle(cornerRadius: 4)
                    .fill(color)
                    .frame(width: geometry.size.width * min(progress, 1.0), height: 8)
            }
        }
        .frame(height: 8)
    }
}
