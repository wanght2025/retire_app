import SwiftUI

struct ProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(AppTheme.primarySoft)
                Capsule()
                    .fill(AppTheme.primary)
                    .frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 12)
    }
}
