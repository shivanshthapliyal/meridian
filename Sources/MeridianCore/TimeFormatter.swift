import Foundation

public struct TimeFormatter {
    public static func formatSingle(zone: AvailableZone, date: Date, use24Hour: Bool) -> String {
        let f = DateFormatter()
        f.timeZone = zone.timeZone
        f.dateFormat = use24Hour ? "HH:mm" : "h:mm a"
        let timeStr = f.string(from: date)
        let abbr = zone.timeZone.abbreviation(for: date) ?? ""
        f.dateFormat = "MMM d"
        let dateStr = f.string(from: date)
        return "\(zone.flagEmoji) \(zone.city): \(timeStr) \(abbr) (\(dateStr))"
    }

    public static func formatAll(zones: [AvailableZone], date: Date, use24Hour: Bool) -> String {
        zones.map { formatSingle(zone: $0, date: date, use24Hour: use24Hour) }
            .joined(separator: "\n")
    }
}
