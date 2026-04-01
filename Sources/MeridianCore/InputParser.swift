import Foundation

public enum InputResult: Sendable {
    case search(query: String)
    case convert(time: Date, sourceZone: AvailableZone)
}

public struct InputParser {
    private static let timePattern = #/(\d{1,2})(?::(\d{2}))?\s*(am|pm|AM|PM)?/#

    public static func parse(_ input: String) -> InputResult {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return .search(query: "") }

        guard let match = trimmed.firstMatch(of: timePattern) else {
            return .search(query: trimmed)
        }

        var hour = Int(match.output.1) ?? 0
        let minute = match.output.2.flatMap { Int($0) } ?? 0
        let period = match.output.3.map { String($0).lowercased() }

        if let p = period {
            if p == "pm" && hour != 12 { hour += 12 }
            if p == "am" && hour == 12 { hour = 0 }
        }

        guard (0...23).contains(hour) && (0...59).contains(minute) else {
            return .search(query: trimmed)
        }

        var remaining = trimmed
        if let range = trimmed.range(of: String(match.output.0)) {
            remaining = String(trimmed[..<range.lowerBound] + trimmed[range.upperBound...])
        }
        remaining = remaining.trimmingCharacters(in: .whitespaces)

        let zone: AvailableZone?
        if remaining.isEmpty {
            zone = nil
        } else {
            let q = remaining.lowercased()
            zone = allAvailableZones.first {
                $0.label.lowercased().contains(q) ||
                $0.city.lowercased().contains(q) ||
                $0.id.lowercased().contains(q)
            }
        }

        guard let sourceZone = zone else {
            return .search(query: trimmed)
        }

        var cal = Calendar.current
        cal.timeZone = sourceZone.timeZone
        let now = Date()
        var components = cal.dateComponents([.year, .month, .day], from: now)
        components.hour = hour
        components.minute = minute
        components.second = 0

        guard let date = cal.date(from: components) else {
            return .search(query: trimmed)
        }

        return .convert(time: date, sourceZone: sourceZone)
    }
}
