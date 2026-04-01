import Foundation

public struct ZoneGroup: Identifiable, Codable, Sendable {
    public var id: UUID
    public var name: String
    public var emoji: String
    public var zoneIds: [String]
    public var isCollapsed: Bool

    public init(id: UUID = UUID(), name: String, emoji: String, zoneIds: [String] = [], isCollapsed: Bool = false) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.zoneIds = zoneIds
        self.isCollapsed = isCollapsed
    }
}
