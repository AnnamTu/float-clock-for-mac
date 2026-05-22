import Foundation

public enum CountdownState: Equatable, Codable, Sendable {
    case idle
    case running(endDate: Date)
    case finished(finishedAt: Date)
}

public struct ClockDisplay: Equatable, Sendable {
    public let text: String
    public let isCountdown: Bool
    public let isFinished: Bool

    public init(text: String, isCountdown: Bool, isFinished: Bool) {
        self.text = text
        self.isCountdown = isCountdown
        self.isFinished = isFinished
    }

    public static func make(
        now: Date,
        countdown: CountdownState,
        precision: ClockPrecision = .minute,
        calendar: Calendar = .current
    ) -> ClockDisplay {
        switch countdown {
        case .idle:
            return ClockDisplay(
                text: ClockTextFormatter.clockText(for: now, precision: precision, calendar: calendar),
                isCountdown: false,
                isFinished: false
            )

        case .running(let endDate):
            let remaining = Int(ceil(endDate.timeIntervalSince(now)))
            guard remaining > 0 else {
                return ClockDisplay(text: "00:00", isCountdown: true, isFinished: true)
            }
            return ClockDisplay(
                text: ClockTextFormatter.remainingText(seconds: remaining),
                isCountdown: true,
                isFinished: false
            )

        case .finished:
            return ClockDisplay(text: "00:00", isCountdown: true, isFinished: true)
        }
    }
}
