import SwiftUI
import MeridianCore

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
                                Text("\(zone.city) \u{00B7} \(utcOffsetFor(zone))")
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
