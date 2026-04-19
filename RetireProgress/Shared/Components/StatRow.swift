import SwiftUI

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(AppTheme.mutedText)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}
