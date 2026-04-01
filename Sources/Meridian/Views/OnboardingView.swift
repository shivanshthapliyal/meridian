import SwiftUI
import MeridianCore

// MARK: - Onboarding View

struct OnboardingView: View {
    @ObservedObject var store: ClockStore
    @Binding var isComplete: Bool

    @State private var step = 0
    @State private var selectedIds: Set<String> = []

    private static let popularZones: [(id: String, city: String, flag: String)] = [
        ("America/New_York", "New York", "US"),
        ("America/Los_Angeles", "Los Angeles", "US"),
        ("America/Chicago", "Chicago", "US"),
        ("Europe/London", "London", "GB"),
        ("Europe/Paris", "Paris", "FR"),
        ("Europe/Berlin", "Berlin", "DE"),
        ("Asia/Tokyo", "Tokyo", "JP"),
        ("Asia/Shanghai", "Shanghai", "CN"),
        ("Asia/Dubai", "Dubai", "AE"),
        ("Asia/Kolkata", "Mumbai", "IN"),
        ("Asia/Singapore", "Singapore", "SG"),
        ("Australia/Sydney", "Sydney", "AU"),
        ("Pacific/Auckland", "Auckland", "NZ"),
        ("America/Sao_Paulo", "Sao Paulo", "BR"),
        ("America/Toronto", "Toronto", "CA"),
        ("Asia/Seoul", "Seoul", "KR"),
        ("Europe/Amsterdam", "Amsterdam", "NL"),
        ("Asia/Hong_Kong", "Hong Kong", "HK"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            if step == 0 {
                welcomeStep
            } else {
                pickZonesStep
            }
        }
        .frame(width: 400)
        .onAppear {
            // Auto-detect system timezone and pre-select it
            let systemId = TimeZone.current.identifier
            if allAvailableZones.contains(where: { $0.id == systemId }) {
                selectedIds.insert(systemId)
            }
        }
    }

    // MARK: - Step 0: Welcome

    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "globe.desk")
                .font(.system(size: 48))
                .foregroundStyle(.tint)

            Text("Welcome to Meridian")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Text("Your world clock, beautifully crafted\nwith Liquid Glass.")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            Button(action: {
                withAnimation(.spring(duration: 0.3)) {
                    step = 1
                }
            }) {
                Text("Get Started")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.glass)
            .padding(.horizontal, 40)
        }
        .padding(.vertical, 30)
        .transition(.move(edge: .leading).combined(with: .opacity))
    }

    // MARK: - Step 1: Pick Zones

    private var pickZonesStep: some View {
        VStack(spacing: 16) {
            Text("Pick your zones")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .padding(.top, 20)

            Text("Select at least 2 cities to get started")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)

            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ], spacing: 8) {
                    ForEach(Self.popularZones, id: \.id) { zone in
                        let isSelected = selectedIds.contains(zone.id)
                        Button(action: {
                            if isSelected {
                                selectedIds.remove(zone.id)
                            } else {
                                selectedIds.insert(zone.id)
                            }
                        }) {
                            VStack(spacing: 4) {
                                Text(flagEmoji(for: zone.flag))
                                    .font(.system(size: 20))
                                Text(zone.city)
                                    .font(.system(size: 10, weight: .semibold))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .glassEffect(.regular.tint(
                                isSelected ? .accentColor.opacity(0.3) : .clear
                            ))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.accentColor, lineWidth: isSelected ? 1.5 : 0)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .frame(maxHeight: 280)

            HStack {
                Text("\(selectedIds.count) selected")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                Button(action: { completeOnboarding() }) {
                    Text("Continue")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.glass)
                .disabled(selectedIds.count < 2)
                .opacity(selectedIds.count < 2 ? 0.5 : 1.0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .transition(.move(edge: .trailing).combined(with: .opacity))
    }

    // MARK: - Helpers

    private func flagEmoji(for flag: String) -> String {
        if flag == "UTC" || flag == "GMT" { return "\u{1F310}" }
        return flag.unicodeScalars.map {
            String(UnicodeScalar(127397 + $0.value)!)
        }.joined()
    }

    private func completeOnboarding() {
        store.selectedZoneIds = Array(selectedIds)
        isComplete = true
    }
}
