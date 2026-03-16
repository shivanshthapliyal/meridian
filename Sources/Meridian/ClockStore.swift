import Foundation
import SwiftUI
import ServiceManagement

// MARK: - Timezone Model

struct AvailableZone: Identifiable, Hashable {
    let id: String
    let label: String
    let city: String
    let flag: String

    var timeZone: TimeZone { TimeZone(identifier: id)! }

    var flagEmoji: String {
        if flag == "UTC" || flag == "GMT" { return "🌐" }
        return flag.unicodeScalars.map {
            String(UnicodeScalar(127397 + $0.value)!)
        }.joined()
    }

    func isDST(at date: Date = Date()) -> Bool {
        timeZone.isDaylightSavingTime(for: date)
    }

    func nextDSTTransition(after date: Date = Date()) -> Date? {
        timeZone.nextDaylightSavingTimeTransition(after: date)
    }

    func daysUntilDSTChange(from date: Date = Date()) -> Int? {
        guard let next = nextDSTTransition(after: date) else { return nil }
        let days = Calendar.current.dateComponents([.day], from: date, to: next).day ?? 999
        return days <= 30 ? days : nil
    }
}

// MARK: - Timezone Database

let allAvailableZones: [AvailableZone] = [
    // Middle East
    AvailableZone(id: "Asia/Jerusalem", label: "Israel", city: "Jerusalem", flag: "IL"),
    AvailableZone(id: "Asia/Dubai", label: "Dubai", city: "Dubai", flag: "AE"),
    AvailableZone(id: "Asia/Riyadh", label: "Saudi Arabia", city: "Riyadh", flag: "SA"),
    AvailableZone(id: "Asia/Qatar", label: "Qatar", city: "Doha", flag: "QA"),
    AvailableZone(id: "Asia/Baghdad", label: "Iraq", city: "Baghdad", flag: "IQ"),
    AvailableZone(id: "Asia/Tehran", label: "Iran", city: "Tehran", flag: "IR"),
    AvailableZone(id: "Europe/Istanbul", label: "Turkey", city: "Istanbul", flag: "TR"),

    // South Asia
    AvailableZone(id: "Asia/Kolkata", label: "India", city: "Mumbai", flag: "IN"),
    AvailableZone(id: "Asia/Karachi", label: "Pakistan", city: "Karachi", flag: "PK"),
    AvailableZone(id: "Asia/Dhaka", label: "Bangladesh", city: "Dhaka", flag: "BD"),
    AvailableZone(id: "Asia/Colombo", label: "Sri Lanka", city: "Colombo", flag: "LK"),
    AvailableZone(id: "Asia/Kathmandu", label: "Nepal", city: "Kathmandu", flag: "NP"),

    // East Asia
    AvailableZone(id: "Asia/Shanghai", label: "China", city: "Shanghai", flag: "CN"),
    AvailableZone(id: "Asia/Tokyo", label: "Japan", city: "Tokyo", flag: "JP"),
    AvailableZone(id: "Asia/Seoul", label: "South Korea", city: "Seoul", flag: "KR"),
    AvailableZone(id: "Asia/Hong_Kong", label: "Hong Kong", city: "Hong Kong", flag: "HK"),
    AvailableZone(id: "Asia/Singapore", label: "Singapore", city: "Singapore", flag: "SG"),
    AvailableZone(id: "Asia/Taipei", label: "Taiwan", city: "Taipei", flag: "TW"),
    AvailableZone(id: "Asia/Bangkok", label: "Thailand", city: "Bangkok", flag: "TH"),
    AvailableZone(id: "Asia/Kuala_Lumpur", label: "Malaysia", city: "Kuala Lumpur", flag: "MY"),
    AvailableZone(id: "Asia/Jakarta", label: "Indonesia", city: "Jakarta", flag: "ID"),
    AvailableZone(id: "Asia/Manila", label: "Philippines", city: "Manila", flag: "PH"),

    // Europe
    AvailableZone(id: "Europe/London", label: "United Kingdom", city: "London", flag: "GB"),
    AvailableZone(id: "Europe/Paris", label: "France", city: "Paris", flag: "FR"),
    AvailableZone(id: "Europe/Berlin", label: "Germany", city: "Berlin", flag: "DE"),
    AvailableZone(id: "Europe/Amsterdam", label: "Netherlands", city: "Amsterdam", flag: "NL"),
    AvailableZone(id: "Europe/Stockholm", label: "Sweden", city: "Stockholm", flag: "SE"),
    AvailableZone(id: "Europe/Helsinki", label: "Finland", city: "Helsinki", flag: "FI"),
    AvailableZone(id: "Europe/Oslo", label: "Norway", city: "Oslo", flag: "NO"),
    AvailableZone(id: "Europe/Copenhagen", label: "Denmark", city: "Copenhagen", flag: "DK"),
    AvailableZone(id: "Europe/Zurich", label: "Switzerland", city: "Zurich", flag: "CH"),
    AvailableZone(id: "Europe/Rome", label: "Italy", city: "Rome", flag: "IT"),
    AvailableZone(id: "Europe/Madrid", label: "Spain", city: "Madrid", flag: "ES"),
    AvailableZone(id: "Europe/Lisbon", label: "Portugal", city: "Lisbon", flag: "PT"),
    AvailableZone(id: "Europe/Warsaw", label: "Poland", city: "Warsaw", flag: "PL"),
    AvailableZone(id: "Europe/Athens", label: "Greece", city: "Athens", flag: "GR"),
    AvailableZone(id: "Europe/Bucharest", label: "Romania", city: "Bucharest", flag: "RO"),
    AvailableZone(id: "Europe/Moscow", label: "Russia", city: "Moscow", flag: "RU"),
    AvailableZone(id: "Europe/Kiev", label: "Ukraine", city: "Kyiv", flag: "UA"),
    AvailableZone(id: "Europe/Dublin", label: "Ireland", city: "Dublin", flag: "IE"),

    // Americas
    AvailableZone(id: "America/New_York", label: "USA East", city: "New York", flag: "US"),
    AvailableZone(id: "America/Chicago", label: "USA Central", city: "Chicago", flag: "US"),
    AvailableZone(id: "America/Denver", label: "USA Mountain", city: "Denver", flag: "US"),
    AvailableZone(id: "America/Los_Angeles", label: "USA West", city: "Los Angeles", flag: "US"),
    AvailableZone(id: "America/Anchorage", label: "USA Alaska", city: "Anchorage", flag: "US"),
    AvailableZone(id: "Pacific/Honolulu", label: "USA Hawaii", city: "Honolulu", flag: "US"),
    AvailableZone(id: "America/Toronto", label: "Canada East", city: "Toronto", flag: "CA"),
    AvailableZone(id: "America/Vancouver", label: "Canada West", city: "Vancouver", flag: "CA"),
    AvailableZone(id: "America/Mexico_City", label: "Mexico", city: "Mexico City", flag: "MX"),
    AvailableZone(id: "America/Sao_Paulo", label: "Brazil", city: "Sao Paulo", flag: "BR"),
    AvailableZone(id: "America/Argentina/Buenos_Aires", label: "Argentina", city: "Buenos Aires", flag: "AR"),
    AvailableZone(id: "America/Santiago", label: "Chile", city: "Santiago", flag: "CL"),
    AvailableZone(id: "America/Bogota", label: "Colombia", city: "Bogota", flag: "CO"),
    AvailableZone(id: "America/Lima", label: "Peru", city: "Lima", flag: "PE"),

    // Africa
    AvailableZone(id: "Africa/Cairo", label: "Egypt", city: "Cairo", flag: "EG"),
    AvailableZone(id: "Africa/Johannesburg", label: "South Africa", city: "Johannesburg", flag: "ZA"),
    AvailableZone(id: "Africa/Lagos", label: "Nigeria", city: "Lagos", flag: "NG"),
    AvailableZone(id: "Africa/Nairobi", label: "Kenya", city: "Nairobi", flag: "KE"),
    AvailableZone(id: "Africa/Casablanca", label: "Morocco", city: "Casablanca", flag: "MA"),

    // Oceania
    AvailableZone(id: "Australia/Sydney", label: "Australia East", city: "Sydney", flag: "AU"),
    AvailableZone(id: "Australia/Perth", label: "Australia West", city: "Perth", flag: "AU"),
    AvailableZone(id: "Pacific/Auckland", label: "New Zealand", city: "Auckland", flag: "NZ"),

    // Special
    AvailableZone(id: "UTC", label: "UTC", city: "Coordinated", flag: "UTC"),
    AvailableZone(id: "GMT", label: "GMT", city: "Greenwich", flag: "GMT"),
]

// MARK: - Persistent Store

class ClockStore: ObservableObject {
    @Published var selectedZoneIds: [String] {
        didSet { save() }
    }
    @Published var offsetHours: Double = 0
    @Published var showAddSheet = false
    @Published var use24Hour: Bool {
        didSet { UserDefaults.standard.set(use24Hour, forKey: "use24Hour") }
    }
    @Published var sliderStep: Double {
        didSet { UserDefaults.standard.set(sliderStep, forKey: "sliderStep") }
    }
    @Published var menuBarZoneId: String? {
        didSet { UserDefaults.standard.set(menuBarZoneId, forKey: "menuBarZoneId") }
    }
    @Published var isPinned: Bool = false

    static let stepOptions: [(label: String, value: Double)] = [
        ("5 min", 5.0 / 60.0),
        ("15 min", 0.25),
        ("30 min", 0.5),
        ("1 hour", 1.0),
    ]

    private static let defaultIds = [
        "America/New_York", "UTC", "Asia/Dubai", "Asia/Kolkata"
    ]

    var selectedZones: [AvailableZone] {
        selectedZoneIds.compactMap { id in
            allAvailableZones.first { $0.id == id }
        }
    }

    var menuBarZone: AvailableZone? {
        guard let id = menuBarZoneId else { return nil }
        return allAvailableZones.first { $0.id == id }
    }

    init() {
        let saved = UserDefaults.standard.stringArray(forKey: "selectedZoneIds")
        self.selectedZoneIds = saved ?? Self.defaultIds
        self.use24Hour = UserDefaults.standard.bool(forKey: "use24Hour")
        let savedStep = UserDefaults.standard.double(forKey: "sliderStep")
        self.sliderStep = savedStep > 0 ? savedStep : 0.25
        self.menuBarZoneId = UserDefaults.standard.string(forKey: "menuBarZoneId")
    }

    func save() {
        UserDefaults.standard.set(selectedZoneIds, forKey: "selectedZoneIds")
    }

    func addZone(_ zone: AvailableZone) {
        guard !selectedZoneIds.contains(zone.id) else { return }
        selectedZoneIds.append(zone.id)
    }

    func removeZone(at offsets: IndexSet) {
        selectedZoneIds.remove(atOffsets: offsets)
    }

    func moveZone(from source: IndexSet, to destination: Int) {
        selectedZoneIds.move(fromOffsets: source, toOffset: destination)
    }

    func removeZoneById(_ id: String) {
        selectedZoneIds.removeAll { $0 == id }
    }

    func resetToDefaults() {
        selectedZoneIds = Self.defaultIds
    }

    // MARK: - Launch at Login

    var isLaunchAtLoginEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
            objectWillChange.send()
        } catch {
            // User may need to allow in System Settings
        }
    }
}
