import Foundation

public struct RGBAColor: Codable, Equatable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    public static let white = RGBAColor(red: 1, green: 1, blue: 1, alpha: 1)
    public static let black = RGBAColor(red: 0, green: 0, blue: 0, alpha: 1)
}

public struct PanelOrigin: Codable, Equatable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public struct ClockSettings: Codable, Equatable, Sendable {
    public var textColor: RGBAColor
    public var backgroundColor: RGBAColor
    public var backgroundOpacity: Double
    public var panelOrigin: PanelOrigin?
    public var countdownMinutes: Int
    public var clockPrecision: ClockPrecision

    public init(
        textColor: RGBAColor,
        backgroundColor: RGBAColor,
        backgroundOpacity: Double,
        panelOrigin: PanelOrigin?,
        countdownMinutes: Int,
        clockPrecision: ClockPrecision = .minute
    ) {
        self.textColor = textColor
        self.backgroundColor = backgroundColor
        self.backgroundOpacity = backgroundOpacity
        self.panelOrigin = panelOrigin
        self.countdownMinutes = countdownMinutes
        self.clockPrecision = clockPrecision
    }

    public static let `default` = ClockSettings(
        textColor: .white,
        backgroundColor: .black,
        backgroundOpacity: 0.72,
        panelOrigin: nil,
        countdownMinutes: 25,
        clockPrecision: .minute
    )

    private enum CodingKeys: String, CodingKey {
        case textColor
        case backgroundColor
        case backgroundOpacity
        case panelOrigin
        case countdownMinutes
        case clockPrecision
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        textColor = try container.decode(RGBAColor.self, forKey: .textColor)
        backgroundColor = try container.decode(RGBAColor.self, forKey: .backgroundColor)
        backgroundOpacity = try container.decode(Double.self, forKey: .backgroundOpacity)
        panelOrigin = try container.decodeIfPresent(PanelOrigin.self, forKey: .panelOrigin)
        countdownMinutes = try container.decode(Int.self, forKey: .countdownMinutes)
        clockPrecision = try container.decodeIfPresent(ClockPrecision.self, forKey: .clockPrecision) ?? .minute
    }
}
