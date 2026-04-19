import SwiftUI

struct ProgressBar: View {
    let value: Double
    @State private var pulse = false
    
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.primarySoft.opacity(0.7), AppTheme.accentSoft.opacity(0.45)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.primary, AppTheme.accent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: proxy.size.width * min(max(value, 0), 1))

                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 16, height: 16)
                    .shadow(color: AppTheme.accent.opacity(0.25), radius: pulse ? 10 : 4)
                    .offset(x: max((proxy.size.width * min(max(value, 0), 1)) - 12, 0))
                    .opacity(value > 0 ? 1 : 0)
                    .scaleEffect(pulse ? 1.04 : 0.94)
            }
        }
        .frame(height: 12)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
