import Foundation

public struct SettingsStore {
    private let defaults: UserDefaults
    private let key: String

    public init(defaults: UserDefaults = .standard, key: String = "FloatClock.settings") {
        self.defaults = defaults
        self.key = key
    }

    public func load() -> ClockSettings {
        guard let data = defaults.data(forKey: key) else {
            return .default
        }

        do {
            return try JSONDecoder().decode(ClockSettings.self, from: data)
        } catch {
            return .default
        }
    }

    public func save(_ settings: ClockSettings) {
        guard let data = try? JSONEncoder().encode(settings) else {
            return
        }
        defaults.set(data, forKey: key)
    }
}
