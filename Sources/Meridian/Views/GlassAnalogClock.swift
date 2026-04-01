import SwiftUI

// MARK: - Glass Analog Clock

struct GlassAnalogClock: View {
    let hour: Int
    let minute: Int
    let second: Int
    let isDaytime: Bool

    private var hourAngle: Double {
        (Double(hour % 12) + Double(minute) / 60.0) * 30.0
    }
    private var minuteAngle: Double { Double(minute) * 6.0 }
    private var secondAngle: Double { Double(second) * 6.0 }

    var body: some View {
        ZStack {
            // Tick marks
            ForEach(0..<12, id: \.self) { i in
                Capsule()
                    .fill(i % 3 == 0
                        ? Color.primary.opacity(0.6)
                        : Color.primary.opacity(0.25))
                    .frame(
                        width: i % 3 == 0 ? 1.5 : 0.8,
                        height: i % 3 == 0 ? 4 : 2.5
                    )
                    .offset(y: -14)
                    .rotationEffect(.degrees(Double(i) * 30))
            }

            // Hour hand
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.primary.opacity(0.8))
                .frame(width: 2, height: 10)
                .offset(y: -5)
                .rotationEffect(.degrees(hourAngle))
                .shadow(color: .black.opacity(0.2), radius: 1, y: 1)

            // Minute hand
            RoundedRectangle(cornerRadius: 0.5)
                .fill(Color.primary.opacity(0.65))
                .frame(width: 1.5, height: 13)
                .offset(y: -6.5)
                .rotationEffect(.degrees(minuteAngle))
                .shadow(color: .black.opacity(0.15), radius: 1, y: 1)

            // Second hand
            Rectangle()
                .fill(Color.red)
                .frame(width: 0.6, height: 14)
                .offset(y: -7)
                .rotationEffect(.degrees(secondAngle))

            // Center dot
            Circle()
                .fill(Color.red)
                .frame(width: 2.5, height: 2.5)
                .shadow(color: .red.opacity(0.4), radius: 1.5)
        }
        .frame(width: 36, height: 36)
        .glassEffect(
            .regular.tint(isDaytime ? .orange.opacity(0.15) : .indigo.opacity(0.25)),
            in: .circle
        )
    }
}
