import SwiftUI

// MARK: - Quick Tips Overlay

struct QuickTipsOverlay: View {
    @Binding var isVisible: Bool

    private let tips: [(shortcut: String, description: String)] = [
        ("\u{2318}\u{21E7}W", "Toggle Meridian from anywhere"),
        ("\u{2191}\u{2193}", "Navigate between zones"),
        ("Esc", "Clear search / deselect"),
        ("Click row", "Copy time to clipboard"),
        ("Swipe left", "Copy, set menu bar, or delete"),
        ("Right-click", "Settings and preferences"),
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { dismiss() }

            VStack(spacing: 16) {
                Text("Quick Tips")
                    .font(.system(size: 15, weight: .bold, design: .rounded))

                VStack(spacing: 8) {
                    ForEach(tips, id: \.shortcut) { tip in
                        HStack(spacing: 12) {
                            Text(tip.shortcut)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .frame(width: 70, alignment: .trailing)
                                .foregroundStyle(.primary)

                            Text(tip.description)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)

                            Spacer()
                        }
                    }
                }

                Button(action: { dismiss() }) {
                    Text("Got it")
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.glass)
            }
            .padding(24)
            .frame(width: 300)
            .glassEffect(.regular)
        }
    }

    private func dismiss() {
        withAnimation(.spring(duration: 0.2)) {
            isVisible = false
        }
    }
}
