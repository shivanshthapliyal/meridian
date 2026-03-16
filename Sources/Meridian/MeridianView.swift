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
            Circle()
                .fill(.ultraThinMaterial)

            ForEach(0..<12, id: \.self) { i in
                Capsule()
                    .fill(i % 3 == 0
                        ? Color.primary.opacity(0.6)
                        : Color.primary.opacity(0.25))
                    .frame(
                        width: i % 3 == 0 ? 2 : 1,
                        height: i % 3 == 0 ? 5 : 3
                    )
                    .offset(y: -18)
                    .rotationEffect(.degrees(Double(i) * 30))
            }

            RoundedRectangle(cornerRadius: 1)
                .fill(Color.primary.opacity(0.8))
                .frame(width: 2.5, height: 13)
                .offset(y: -6.5)
                .rotationEffect(.degrees(hourAngle))
                .shadow(color: .black.opacity(0.2), radius: 1, y: 1)

            RoundedRectangle(cornerRadius: 0.5)
                .fill(Color.primary.opacity(0.65))
                .frame(width: 1.8, height: 16)
                .offset(y: -8)
                .rotationEffect(.degrees(minuteAngle))
                .shadow(color: .black.opacity(0.15), radius: 1, y: 1)

            Rectangle()
                .fill(Color.red)
                .frame(width: 0.7, height: 18)
                .offset(y: -9)
                .rotationEffect(.degrees(secondAngle))

            Circle()
                .fill(Color.red)
                .frame(width: 3, height: 3)
                .shadow(color: .red.opacity(0.4), radius: 2)
        }
        .frame(width: 44, height: 44)
        .glassEffect(.regular.tint(
            isDaytime ? .orange.opacity(0.15) : .indigo.opacity(0.25)
        ))
    }
}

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

// MARK: - Main View

struct MeridianView: View {
    @ObservedObject var store: ClockStore
    @State private var currentTime = Date()
    @State private var isEditing = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var adjustedDate: Date {
        currentTime.addingTimeInterval(store.offsetHours * 3600)
    }

    var body: some View {
        VStack(spacing: 0) {
            headerView

            if store.selectedZones.isEmpty {
                emptyState
            } else if isEditing {
                editList
            } else {
                clockList
            }

            sliderSection
            footerView
        }
        .frame(width: 400)
        .onReceive(timer) { currentTime = $0 }
        .sheet(isPresented: $store.showAddSheet) {
            AddZoneSheet(store: store)
        }
    }

    // MARK: - Header

    private var headerView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text("Meridian")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .lineLimit(1)

                Spacer()

                Button(action: { store.isPinned.toggle() }) {
                    Image(systemName: store.isPinned ? "pin.fill" : "pin.slash")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(store.isPinned ? Color.accentColor : .secondary)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.glass)
                .help(store.isPinned ? "Unpin" : "Pin open")

                Button(action: {
                    withAnimation(.spring(duration: 0.3)) { isEditing.toggle() }
                }) {
                    Image(systemName: isEditing ? "checkmark" : "pencil")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(isEditing ? .green : .secondary)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.glass)
                .help(isEditing ? "Done" : "Edit")

                Button(action: { store.showAddSheet = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.glass)
                .help("Add timezone")
            }

            HStack {
                Text(currentDateString)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                if store.offsetHours != 0 {
                    Text(offsetLabel)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .glassEffect(.regular.tint(.orange.opacity(0.3)))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 10)
    }

    // MARK: - Clock List

    private var clockList: some View {
        ScrollView {
            VStack(spacing: 8) {
                ForEach(store.selectedZones) { zone in
                    GlassClockRow(
                        zone: zone,
                        date: adjustedDate,
                        use24Hour: store.use24Hour
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
        .frame(maxHeight: 380)
    }

    // MARK: - Edit List

    private var editList: some View {
        List {
            ForEach(store.selectedZones) { zone in
                HStack(spacing: 12) {
                    Image(systemName: "line.3.horizontal")
                        .foregroundStyle(.tertiary)
                        .font(.system(size: 12))

                    Text(zone.flagEmoji).font(.system(size: 18))

                    VStack(alignment: .leading, spacing: 1) {
                        Text(zone.label)
                            .font(.system(size: 13, weight: .medium))
                        Text(zone.city)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button(action: { store.removeZoneById(zone.id) }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundStyle(.red)
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 4)
            }
            .onMove { store.moveZone(from: $0, to: $1) }
        }
        .listStyle(.plain)
        .frame(maxHeight: 380)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "globe.desk")
                .font(.system(size: 36))
                .foregroundStyle(.tertiary)
            Text("No timezones added")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
            Button("Add Timezone") { store.showAddSheet = true }
                .buttonStyle(.glass)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 180)
    }

    // MARK: - Slider

    private var sliderSection: some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                Text("-12h")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.tertiary)
                Slider(
                    value: $store.offsetHours,
                    in: -12...12,
                    step: store.sliderStep
                )
                .controlSize(.small)
                Text("+12h")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }

            HStack(spacing: 6) {
                if store.offsetHours != 0 {
                    Button(action: {
                        withAnimation(.spring(duration: 0.25)) {
                            store.offsetHours = 0
                        }
                    }) {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 8, weight: .bold))
                            Text("Reset")
                                .font(.system(size: 10, weight: .semibold))
                        }
                    }
                    .buttonStyle(.glass)
                }
                Spacer()
                Text(stepLabel)
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(.quaternary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var stepLabel: String {
        ClockStore.stepOptions
            .first { abs(store.sliderStep - $0.value) < 0.001 }
            .map { "step: \($0.label)" } ?? ""
    }

    // MARK: - Footer

    private var footerView: some View {
        HStack(spacing: 10) {
            Button(action: { store.use24Hour.toggle() }) {
                Text(store.use24Hour ? "24h" : "12h")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .frame(width: 36, height: 22)
            }
            .buttonStyle(.glass)
            .help("Toggle format")

            Spacer()

            Text("right-click icon for settings")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.quaternary)

            Spacer()

            Button(action: { NSApplication.shared.terminate(nil) }) {
                Image(systemName: "power")
                    .font(.system(size: 10, weight: .semibold))
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.glass)
            .help("Quit")
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .padding(.top, 2)
    }

    // MARK: - Helpers

    private var currentDateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d, yyyy"
        return f.string(from: adjustedDate)
    }

    private var offsetLabel: String {
        let totalMinutes = Int(round(store.offsetHours * 60))
        let sign = totalMinutes >= 0 ? "+" : "-"
        let absMin = abs(totalMinutes)
        let h = absMin / 60, m = absMin % 60
        if m == 0 { return "\(sign)\(h)h" }
        if h == 0 { return "\(sign)\(m)m" }
        return "\(sign)\(h)h \(m)m"
    }
}

// MARK: - Glass Clock Row

struct GlassClockRow: View {
    let zone: AvailableZone
    let date: Date
    let use24Hour: Bool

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

    var body: some View {
        HStack(spacing: 12) {
            GlassAnalogClock(
                hour: hour,
                minute: minute,
                second: second,
                isDaytime: isDaytime
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Text(zone.flagEmoji)
                        .font(.system(size: 14))
                    Text(zone.label)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                    Text(timeDiff)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(timeDiff == "Local" ? .green : .secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .glassEffect(.regular.tint(
                            timeDiff == "Local"
                                ? .green.opacity(0.2)
                                : .clear
                        ))
                }

                HStack(spacing: 4) {
                    Text(zone.city)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text("·")
                        .foregroundStyle(.quaternary)
                    Text(utcOffset)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                    DSTBadge(zone: zone, date: date)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(timeString)
                        .font(.system(size: 24, weight: .ultraLight, design: .rounded))
                    VStack(alignment: .leading, spacing: 0) {
                        if !use24Hour {
                            Text(ampm)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                        Text(":\(secondsStr)")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundStyle(.tertiary)
                    }
                }
                Text(dayRelation)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .glassEffect(.regular.tint(
            isDaytime ? .blue.opacity(0.05) : .indigo.opacity(0.08)
        ))
    }
}

// MARK: - Add Zone Sheet

struct AddZoneSheet: View {
    @ObservedObject var store: ClockStore
    @State private var searchText = ""
    @Environment(\.dismiss) var dismiss

    private var filteredZones: [AvailableZone] {
        let available = allAvailableZones.filter {
            !store.selectedZoneIds.contains($0.id)
        }
        if searchText.isEmpty { return available }
        let q = searchText.lowercased()
        return available.filter {
            $0.label.lowercased().contains(q) ||
            $0.city.lowercased().contains(q) ||
            $0.id.lowercased().contains(q)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Add Timezone")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(.glass)
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.tertiary)
                    .font(.system(size: 12))
                TextField("Search country or city...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
            .padding(.horizontal, 18)
            .padding(.bottom, 10)

            Divider().opacity(0.3)

            if filteredZones.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "globe")
                        .font(.system(size: 28))
                        .foregroundStyle(.quaternary)
                    Text("No matching timezones")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(filteredZones) { zone in
                    Button(action: { store.addZone(zone) }) {
                        HStack(spacing: 12) {
                            Text(zone.flagEmoji).font(.system(size: 18))
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 4) {
                                    Text(zone.label)
                                        .font(.system(size: 13, weight: .medium))
                                    if zone.isDST() {
                                        Text("DST")
                                            .font(.system(
                                                size: 8,
                                                weight: .black,
                                                design: .rounded
                                            ))
                                            .foregroundStyle(.orange)
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 1)
                                            .glassEffect(
                                                .regular.tint(.orange.opacity(0.3))
                                            )
                                    }
                                }
                                Text("\(zone.city) · \(utcOffsetFor(zone))")
                                    .font(.system(size: 10))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.tint)
                                .font(.system(size: 16))
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
            }
        }
        .frame(width: 360, height: 420)
    }

    private func utcOffsetFor(_ zone: AvailableZone) -> String {
        let s = zone.timeZone.secondsFromGMT(for: Date())
        let h = s / 3600, m = abs(s % 3600) / 60
        if m == 0 { return "UTC\(h >= 0 ? "+" : "")\(h)" }
        return String(format: "UTC%@%d:%02d", h >= 0 ? "+" : "-", abs(h), m)
    }
}
