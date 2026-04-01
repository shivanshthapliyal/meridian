import SwiftUI
import AppKit
import MeridianCore

// MARK: - Main View

struct MeridianView: View {
    @ObservedObject var store: ClockStore
    @State private var currentTime = Date()
    @State private var isEditing = false
    @State private var selectedRowIndex: Int? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasSeenV2Tips") private var hasSeenV2Tips = false
    @State private var showTips = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var adjustedDate: Date {
        currentTime.addingTimeInterval(store.offsetHours * 3600)
    }

    private var visibleZoneIds: [String] {
        var ids: [String] = []
        if store.groups.isEmpty {
            ids = store.selectedZoneIds
        } else {
            for group in store.groups {
                let zones = store.zonesForGroup(group)
                if !zones.isEmpty && !group.isCollapsed {
                    ids.append(contentsOf: zones.map { $0.id })
                }
            }
            ids.append(contentsOf: store.ungroupedZoneIds)
        }
        return ids
    }

    private func zoneForId(_ id: String) -> AvailableZone? {
        allAvailableZones.first { $0.id == id }
    }

    private var listMaxHeight: CGFloat {
        let perRow: CGFloat = 64
        let maxVisibleRows = 5
        return min(CGFloat(store.selectedZones.count) * perRow, CGFloat(maxVisibleRows) * perRow)
    }

    var body: some View {
        ZStack {
            if !hasCompletedOnboarding {
                OnboardingView(
                    store: store,
                    isComplete: $hasCompletedOnboarding
                )
                .onChange(of: hasCompletedOnboarding) { _, completed in
                    if completed && !hasSeenV2Tips {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            withAnimation(.spring(duration: 0.3)) {
                                showTips = true
                            }
                            hasSeenV2Tips = true
                        }
                    }
                }
            } else {
                mainContent

                if showTips {
                    QuickTipsOverlay(isVisible: $showTips)
                        .transition(.opacity)
                }
            }
        }
        .onAppear {
            if hasCompletedOnboarding && !hasSeenV2Tips {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.spring(duration: 0.3)) {
                        showTips = true
                    }
                    hasSeenV2Tips = true
                }
            }
        }
    }

    // MARK: - Main Content

    private var mainContent: some View {
        VStack(spacing: 0) {
            headerView

            if store.showSearchBar {
                QuickInputBar(
                    store: store,
                    date: adjustedDate,
                    isVisible: $store.showSearchBar
                )
            }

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
        .scaleEffect(hasAppeared || reduceMotion ? 1.0 : 0.95)
        .opacity(hasAppeared || reduceMotion ? 1.0 : 0.0)
        .onAppear {
            guard !reduceMotion else {
                hasAppeared = true
                return
            }
            withAnimation(.spring(duration: 0.35, bounce: 0.2)) {
                hasAppeared = true
            }
        }
        .focusable()
        .focusEffectDisabled()
        .onKeyPress(.upArrow, phases: .down) { _ in
            let ids = visibleZoneIds
            guard !ids.isEmpty else { return .ignored }
            if let current = selectedRowIndex {
                selectedRowIndex = max(current - 1, 0)
            } else {
                selectedRowIndex = ids.count - 1
            }
            return .handled
        }
        .onKeyPress(.downArrow, phases: .down) { _ in
            let ids = visibleZoneIds
            guard !ids.isEmpty else { return .ignored }
            if let current = selectedRowIndex {
                selectedRowIndex = min(current + 1, ids.count - 1)
            } else {
                selectedRowIndex = 0
            }
            return .handled
        }
        .onKeyPress(.escape, phases: .down) { _ in
            if selectedRowIndex != nil {
                selectedRowIndex = nil
                return .handled
            }
            return .ignored
        }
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
                .accessibilityLabel(store.isPinned ? "Unpin window" : "Pin window open")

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
                .accessibilityLabel(isEditing ? "Done editing" : "Edit timezones")

                Button(action: { store.showAddSheet = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.glass)
                .help("Add timezone")
                .accessibilityLabel("Add timezone")
            }

            HStack {
                Text(currentDateString)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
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
                if store.groups.isEmpty {
                    // Flat list when no groups exist
                    ForEach(Array(store.selectedZones.enumerated()), id: \.element.id) { index, zone in
                        GlassClockRow(
                            zone: zone,
                            date: adjustedDate,
                            use24Hour: store.use24Hour,
                            isSelected: visibleZoneIds.firstIndex(of: zone.id) == selectedRowIndex,
                            onDelete: { store.removeZoneById(zone.id) },
                            onSetMenuBar: { store.menuBarZoneId = zone.id }
                        )
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(
                            reduceMotion ? nil : .spring(duration: 0.3).delay(Double(index) * 0.05),
                            value: store.selectedZoneIds
                        )
                    }
                } else {
                    // Grouped layout
                    ForEach(store.groups) { group in
                        let zones = store.zonesForGroup(group)
                        if !zones.isEmpty {
                            ZoneGroupHeader(
                                group: group,
                                zoneCount: zones.count,
                                onToggle: { store.toggleGroupCollapsed(group.id) },
                                onRename: { name, emoji in
                                    store.renameGroup(group.id, name: name, emoji: emoji)
                                }
                            )

                            if !group.isCollapsed {
                                ForEach(zones) { zone in
                                    GlassClockRow(
                                        zone: zone,
                                        date: adjustedDate,
                                        use24Hour: store.use24Hour,
                                        isSelected: visibleZoneIds.firstIndex(of: zone.id) == selectedRowIndex,
                                        onDelete: { store.removeZoneById(zone.id) },
                                        onSetMenuBar: { store.menuBarZoneId = zone.id }
                                    )
                                    .padding(.leading, 8)
                                }
                            }
                        }
                    }

                    // Ungrouped zones
                    let ungrouped = store.ungroupedZones
                    if !ungrouped.isEmpty {
                        if !store.groups.isEmpty {
                            HStack(spacing: 6) {
                                Text("Other")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 4)
                        }

                        ForEach(ungrouped) { zone in
                            GlassClockRow(
                                zone: zone,
                                date: adjustedDate,
                                use24Hour: store.use24Hour,
                                isSelected: visibleZoneIds.firstIndex(of: zone.id) == selectedRowIndex,
                                onDelete: { store.removeZoneById(zone.id) },
                                onSetMenuBar: { store.menuBarZoneId = zone.id }
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
        .frame(maxHeight: listMaxHeight)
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
        .frame(maxHeight: listMaxHeight)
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
        HStack(spacing: 6) {
            Text(store.offsetHours != 0 ? offsetLabel : "Now")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(store.offsetHours != 0 ? .orange : .green)
                .fixedSize()
                .frame(minWidth: 30, alignment: .leading)

            Slider(
                value: $store.offsetHours,
                in: -12...12,
                step: store.sliderStep
            )
            .controlSize(.mini)
            .tint(store.offsetHours == 0 ? .secondary : .orange)
            .accessibilityLabel("Time offset")
            .accessibilityValue(offsetLabel.isEmpty ? "0 hours" : offsetLabel)

            Button(action: {
                withAnimation(.spring(duration: 0.25)) {
                    store.offsetHours = 0
                }
            }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 18, height: 18)
            }
            .buttonStyle(.plain)
            .help("Reset to now")
            .opacity(store.offsetHours != 0 ? 1 : 0)
            .disabled(store.offsetHours == 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }

    // MARK: - Footer

    @State private var showSettingsMenu = false

    private var footerView: some View {
        HStack(spacing: 8) {
            Button(action: { store.use24Hour.toggle() }) {
                Text(store.use24Hour ? "24h" : "12h")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .frame(width: 36, height: 22)
            }
            .buttonStyle(.glass)
            .help("Toggle time format")

            // Step picker
            GlassEffectContainer(spacing: 1) {
                HStack(spacing: 2) {
                    ForEach(ClockStore.stepOptions, id: \.value) { option in
                        let isActive = abs(store.sliderStep - option.value) < 0.001
                        Button(action: { store.sliderStep = option.value }) {
                            Text(option.label)
                                .font(.system(size: 7, weight: .semibold, design: .monospaced))
                                .foregroundStyle(isActive ? .primary : .quaternary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 3)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(
                            isActive
                                ? .regular.tint(.accentColor.opacity(0.2))
                                : .identity,
                            in: .capsule
                        )
                    }
                }
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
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
