import SwiftUI
import AppKit
import MeridianCore

// MARK: - Quick Input Bar

struct QuickInputBar: View {
    @ObservedObject var store: ClockStore
    let date: Date
    @Binding var isVisible: Bool
    @State private var inputText = ""
    @FocusState private var isFocused: Bool

    private var parseResult: InputResult {
        InputParser.parse(inputText)
    }

    private var searchResults: [AvailableZone] {
        switch parseResult {
        case .search(let query):
            guard !query.isEmpty else { return [] }
            let q = query.lowercased()
            return allAvailableZones.filter {
                !store.selectedZoneIds.contains($0.id) &&
                ($0.label.lowercased().contains(q) ||
                 $0.city.lowercased().contains(q) ||
                 $0.id.lowercased().contains(q))
            }.prefix(6).map { $0 }
        case .convert:
            return []
        }
    }

    private var conversionResults: [(zone: AvailableZone, text: String)] {
        switch parseResult {
        case .convert(let time, _):
            return store.selectedZones.map { zone in
                let text = MeridianCore.TimeFormatter.formatSingle(
                    zone: zone, date: time, use24Hour: store.use24Hour
                )
                return (zone: zone, text: text)
            }
        case .search:
            return []
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.tertiary)
                    .font(.system(size: 12))

                TextField("Search zones or convert time (e.g. 3pm PST)...", text: $inputText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .focused($isFocused)
                    .onSubmit {
                        // If there's exactly one search result, add it
                        if searchResults.count == 1 {
                            store.addZone(searchResults[0])
                            dismiss()
                        }
                    }

                if !inputText.isEmpty {
                    Button(action: { inputText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .glassEffect(.regular.tint(.secondary.opacity(0.05)), in: .rect(cornerRadius: 10))

            // Results
            if !searchResults.isEmpty {
                VStack(spacing: 2) {
                    ForEach(searchResults) { zone in
                        Button(action: {
                            store.addZone(zone)
                            dismiss()
                        }) {
                            HStack(spacing: 8) {
                                Text(zone.flagEmoji).font(.system(size: 14))
                                Text(zone.label)
                                    .font(.system(size: 12, weight: .medium))
                                Text(zone.city)
                                    .font(.system(size: 10))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.tint)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            if !conversionResults.isEmpty {
                VStack(spacing: 2) {
                    ForEach(conversionResults, id: \.zone.id) { result in
                        HStack(spacing: 8) {
                            Text(result.zone.flagEmoji).font(.system(size: 14))
                            Text(result.text)
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .lineLimit(1)
                            Spacer()
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                    }

                    Divider().opacity(0.3).padding(.vertical, 2)

                    Button(action: { copyAll() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 10))
                            Text("Copy All")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.glass)
                    .padding(.horizontal, 10)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .onAppear {
            isFocused = true
        }
        .onKeyPress(.escape) {
            dismiss()
            return .handled
        }
    }

    private func dismiss() {
        inputText = ""
    }

    private func copyAll() {
        let text = conversionResults.map { $0.text }.joined(separator: "\n")
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        dismiss()
    }
}
