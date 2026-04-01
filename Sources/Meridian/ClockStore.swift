import Foundation
import SwiftUI
import ServiceManagement
import MeridianCore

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
    @Published var showSearchBar: Bool {
        didSet { UserDefaults.standard.set(showSearchBar, forKey: "showSearchBar") }
    }
    @Published var groups: [ZoneGroup] = [] {
        didSet { saveGroups() }
    }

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

    // MARK: - Zone Group Computed Properties

    var ungroupedZoneIds: [String] {
        let groupedIds = Set(groups.flatMap { $0.zoneIds })
        return selectedZoneIds.filter { !groupedIds.contains($0) }
    }

    var ungroupedZones: [AvailableZone] {
        ungroupedZoneIds.compactMap { id in
            allAvailableZones.first { $0.id == id }
        }
    }

    func zonesForGroup(_ group: ZoneGroup) -> [AvailableZone] {
        group.zoneIds.compactMap { id in
            allAvailableZones.first { $0.id == id }
        }.filter { selectedZoneIds.contains($0.id) }
    }

    init() {
        let saved = UserDefaults.standard.stringArray(forKey: "selectedZoneIds")
        self.selectedZoneIds = saved ?? Self.defaultIds
        self.use24Hour = UserDefaults.standard.bool(forKey: "use24Hour")
        let savedStep = UserDefaults.standard.double(forKey: "sliderStep")
        self.sliderStep = savedStep > 0 ? savedStep : 0.25
        self.menuBarZoneId = UserDefaults.standard.string(forKey: "menuBarZoneId")
        // Default to true if never set
        if UserDefaults.standard.object(forKey: "showSearchBar") == nil {
            self.showSearchBar = true
        } else {
            self.showSearchBar = UserDefaults.standard.bool(forKey: "showSearchBar")
        }
        if let data = UserDefaults.standard.data(forKey: "zoneGroups"),
           let decoded = try? JSONDecoder().decode([ZoneGroup].self, from: data) {
            self.groups = decoded
        }
    }

    func save() {
        UserDefaults.standard.set(selectedZoneIds, forKey: "selectedZoneIds")
    }

    func saveGroups() {
        if let data = try? JSONEncoder().encode(groups) {
            UserDefaults.standard.set(data, forKey: "zoneGroups")
        }
    }

    // MARK: - Zone Group Methods

    func addGroup(name: String, emoji: String) {
        let group = ZoneGroup(name: name, emoji: emoji)
        groups.append(group)
    }

    func removeGroup(at offsets: IndexSet) {
        groups.remove(atOffsets: offsets)
    }

    func moveZoneToGroup(_ zoneId: String, groupId: UUID?) {
        // Remove from all groups first
        for i in groups.indices {
            groups[i].zoneIds.removeAll { $0 == zoneId }
        }
        // Add to target group if specified
        if let gid = groupId, let idx = groups.firstIndex(where: { $0.id == gid }) {
            groups[idx].zoneIds.append(zoneId)
        }
    }

    func toggleGroupCollapsed(_ groupId: UUID) {
        if let idx = groups.firstIndex(where: { $0.id == groupId }) {
            groups[idx].isCollapsed.toggle()
        }
    }

    func renameGroup(_ groupId: UUID, name: String, emoji: String) {
        if let idx = groups.firstIndex(where: { $0.id == groupId }) {
            groups[idx].name = name
            groups[idx].emoji = emoji
        }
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
