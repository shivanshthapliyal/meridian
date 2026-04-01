import SwiftUI
import MeridianCore

// MARK: - DST Badge

struct DSTBadge: View {
    let zone: AvailableZone
    let date: Date

    var body: some View {
        let isDST = zone.isDST(at: date)
        let days = zone.daysUntilDSTChange(from: date)

        if isDST || (days != nil && days! <= 7) {
            HStack(spacing: 2) {
                if isDST {
                    Text("DST")
                        .font(.system(size: 7, weight: .black, design: .rounded))
                        .foregroundStyle(.orange)
                }
                if let d = days, d <= 7 {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(.yellow)
                    Text("\(d)d")
                        .font(.system(size: 7, weight: .semibold))
                        .foregroundStyle(.yellow)
                }
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .glassEffect(.regular.tint(.orange.opacity(0.3)))
        }
    }
}
