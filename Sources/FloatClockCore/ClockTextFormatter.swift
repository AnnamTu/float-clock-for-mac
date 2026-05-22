import Foundation

public enum ClockPrecision: String, Codable, Equatable, Sendable, CaseIterable, Identifiable {
    case minute
    case second
    case millisecond

    public var id: String { rawValue }
}

public enum ClockTextFormatter {
    public static func clockText(
        for date: Date,
        precision: ClockPrecision = .minute,
        calendar: Calendar = .current
    ) -> String {
        let components = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        let second = components.second ?? 0
        let millisecond = min(999, Int((Double(components.nanosecond ?? 0) / 1_000_000).rounded()))

        switch precision {
        case .minute:
            return String(format: "%02d:%02d", hour, minute)
        case .second:
            return String(format: "%02d:%02d:%02d", hour, minute, second)
        case .millisecond:
            return String(format: "%02d:%02d:%02d.%03d", hour, minute, second, millisecond)
        }
    }

    public static func remainingText(seconds: Int) -> String {
        let clamped = max(0, seconds)
        let hours = clamped / 3_600
        let minutes = (clamped % 3_600) / 60
        let seconds = clamped % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%02d:%02d", minutes, seconds)
    }
}
