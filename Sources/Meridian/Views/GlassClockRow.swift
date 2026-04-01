import SwiftUI
import AppKit
import MeridianCore

// MARK: - Glass Clock Row

struct GlassClockRow: View {
    let zone: AvailableZone
    let date: Date
    let use24Hour: Bool
    var isSelected: Bool = false
    var onDelete: (() -> Void)? = nil
    var onSetMenuBar: (() -> Void)? = nil

    @State private var showCopyFeedback = false
    @State private var swipeOffset: CGFloat = 0
    @State private var isSwipeOpen = false

    private let swipeThreshold: CGFloat = -50
    private let swipeActionWidth: CGFloat = 138

    private var hour: Int { component("HH") }
    private var minute: Int { component("mm") }
    private var second: Int { component("ss") }
    private var isDaytime: Bool { hour >= 6 && hour < 20 }

    private func component(_ format: String) -> Int {
        let f = DateFormatter()
        f.dateFormat = format
        f.timeZone = zone.timeZone
        return Int(f.string(from: date)) ?? 0
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = use24Hour ? "HH:mm" : "h:mm"
        f.timeZone = zone.timeZone
        return f.string(from: date)
    }

    private var ampm: String {
        guard !use24Hour else { return "" }
        let f = DateFormatter()
        f.dateFormat = "a"
        f.timeZone = zone.timeZone
        return f.string(from: date)
    }

    private var secondsStr: String {
        let f = DateFormatter()
        f.dateFormat = "ss"
        f.timeZone = zone.timeZone
        return f.string(from: date)
    }

    private var dayRelation: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        let localStr = f.string(from: Date())
        f.timeZone = zone.timeZone
        let zoneStr = f.string(from: date)
        if localStr == zoneStr { return "Today" }
        let cal = Calendar.current
        let f2 = DateFormatter()
        f2.dateFormat = "yyyy-MM-dd"
        if let y = cal.date(byAdding: .day, value: -1, to: Date()),
           zoneStr == f2.string(from: y) { return "Yesterday" }
        if let t = cal.date(byAdding: .day, value: 1, to: Date()),
           zoneStr == f2.string(from: t) { return "Tomorrow" }
        let df = DateFormatter()
        df.dateFormat = "EEE, MMM d"
        df.timeZone = zone.timeZone
        return df.string(from: date)
    }

    private var timeDiff: String {
        let local = TimeZone.current.secondsFromGMT(for: date)
        let remote = zone.timeZone.secondsFromGMT(for: date)
        let diff = Double(remote - local) / 3600.0
        if diff == 0 { return "Local" }
        let sign = diff > 0 ? "+" : ""
        if diff == diff.rounded() { return "\(sign)\(Int(diff))h" }
        return String(format: "%@%.1fh", sign, diff)
    }

    private var utcOffset: String {
        let s = zone.timeZone.secondsFromGMT(for: date)
        let h = s / 3600, m = abs(s % 3600) / 60
        if m == 0 { return "UTC\(h >= 0 ? "+" : "")\(h)" }
        return String(format: "UTC%@%d:%02d", h >= 0 ? "+" : "-", abs(h), m)
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .trailing) {
            // Swipe action buttons — only render when actively swiping
            if swipeOffset < -5 {
                swipeActions
            }

            // Main row content
            rowContent
                .offset(x: swipeOffset)
                .gesture(
                    DragGesture(minimumDistance: 15)
                        .onChanged { value in
                            let translation = value.translation.width
                            if isSwipeOpen {
                                swipeOffset = min(0, -swipeActionWidth + translation)
                            } else {
                                swipeOffset = min(0, translation)
                            }
                        }
                        .onEnded { _ in
                            withAnimation(.spring(duration: 0.25)) {
                                if swipeOffset < swipeThreshold {
                                    swipeOffset = -swipeActionWidth
                                    isSwipeOpen = true
                                } else {
                                    swipeOffset = 0
                                    isSwipeOpen = false
                                }
                            }
                        }
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Swipe Actions

    private var swipeActions: some View {
        GlassEffectContainer(spacing: 2) {
            HStack(spacing: 2) {
                Spacer()

                swipeButton(
                    icon: "doc.on.doc",
                    label: "Copy",
                    tint: .blue
                ) {
                    copyTime()
                    closeSwipe()
                }

                swipeButton(
                    icon: "menubar.rectangle",
                    label: "Menu Bar",
                    tint: .orange
                ) {
                    onSetMenuBar?()
                    closeSwipe()
                }

                swipeButton(
                    icon: "trash",
                    label: "Delete",
                    tint: .red
                ) {
                    onDelete?()
                    closeSwipe()
                }
            }
        }
        .transition(.opacity.combined(with: .move(edge: .trailing)))
    }

    private func swipeButton(
        icon: String,
        label: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(label)
                    .font(.system(size: 8, weight: .medium))
            }
            .frame(width: 44, height: 48)
            .contentShape(Rectangle())
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .glassEffect(.regular.tint(tint.opacity(0.6)), in: .rect(cornerRadius: 10))
    }

    // MARK: - Row Content

    private var rowContent: some View {
        GlassEffectContainer {
            HStack(spacing: 10) {
                GlassAnalogClock(
                    hour: hour,
                    minute: minute,
                    second: second,
                    isDaytime: isDaytime
                )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(zone.flagEmoji)
                            .font(.system(size: 13))
                        Text(zone.label)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                        Text(timeDiff)
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundStyle(timeDiff == "Local" ? .green : .secondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .glassEffect(
                                .regular.tint(
                                    timeDiff == "Local"
                                        ? .green.opacity(0.25)
                                        : .clear
                                ),
                                in: .capsule
                            )
                    }

                    HStack(spacing: 3) {
                        Text(zone.city)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.secondary)
                        Text("\u{00B7}")
                            .font(.system(size: 9))
                            .foregroundStyle(.quaternary)
                        Text(utcOffset)
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundStyle(.secondary)
                        DSTBadge(zone: zone, date: date)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 1) {
                        Text(timeString)
                            .font(.system(size: 20, weight: .ultraLight, design: .rounded))
                            .fixedSize()
                        if !use24Hour {
                            Text(ampm)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.secondary)
                                .fixedSize()
                        }
                    }
                    HStack(spacing: 4) {
                        Text(":\(secondsStr)")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundStyle(.tertiary)
                        Text(dayRelation)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .glassEffect(
            .regular.tint(isDaytime ? .blue.opacity(0.06) : .indigo.opacity(0.1)),
            in: .rect(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.accentColor, lineWidth: 1.5)
                .opacity(isSelected ? 1 : 0)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.green, lineWidth: 2)
                .opacity(showCopyFeedback ? 1 : 0)
        )
        .overlay(
            Group {
                if showCopyFeedback {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.green)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if isSwipeOpen {
                closeSwipe()
            } else {
                copyTime()
            }
        }
        .onDisappear {
            swipeOffset = 0
            isSwipeOpen = false
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(zone.city), \(timeString) \(ampm), \(isDaytime ? "daytime" : "nighttime"), \(dayRelation)")
        .accessibilityHint("Click to copy. Swipe left for more options.")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Actions

    private func copyTime() {
        let text = MeridianCore.TimeFormatter.formatSingle(
            zone: zone, date: date, use24Hour: use24Hour
        )
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)

        withAnimation(.easeInOut(duration: 0.2)) {
            showCopyFeedback = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showCopyFeedback = false
            }
        }
    }

    private func closeSwipe() {
        withAnimation(.spring(duration: 0.25)) {
            swipeOffset = 0
            isSwipeOpen = false
        }
    }
}
