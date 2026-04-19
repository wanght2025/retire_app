import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.95, green: 0.96, blue: 0.98)
    static let backgroundWarm = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let cardBackground = Color.white
    static let primary = Color(red: 0.06, green: 0.24, blue: 0.23)
    static let primarySoft = Color(red: 0.86, green: 0.93, blue: 0.91)
    static let accent = Color(red: 0.11, green: 0.46, blue: 0.43)
    static let accentSoft = Color(red: 0.85, green: 0.95, blue: 0.92)
    static let ink = Color(red: 0.10, green: 0.12, blue: 0.15)
    static let warning = Color(red: 0.84, green: 0.38, blue: 0.28)
    static let mutedText = Color(red: 0.43, green: 0.46, blue: 0.50)
    static let divider = Color(red: 0.89, green: 0.90, blue: 0.93)
    
    static let cornerRadius: CGFloat = 24
    static let cardShadow = Color.black.opacity(0.05)
    
    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.08, green: 0.23, blue: 0.24),
            Color(red: 0.13, green: 0.45, blue: 0.42),
            Color(red: 0.78, green: 0.90, blue: 0.86)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let pageGradient = LinearGradient(
        colors: [
            backgroundWarm,
            background,
            Color.white
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension View {
    func appCardStyle() -> some View {
        self
            .padding(20)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow, radius: 14, x: 0, y: 8)
    }

    func appGlassCardStyle() -> some View {
        self
            .padding(20)
            .background(.white.opacity(0.72))
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.65), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.07), radius: 20, x: 0, y: 10)
    }
}
