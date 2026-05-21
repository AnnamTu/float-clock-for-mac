import AppKit
import Combine
import FloatClockCore

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var settings: ClockSettings
    @Published private(set) var countdown: CountdownState = .idle
    @Published private(set) var display: ClockDisplay

    private let settingsStore: SettingsStore
    private var timer: Timer?

    init(settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
        let loaded = settingsStore.load()
        settings = loaded
        display = ClockDisplay.make(now: Date(), countdown: .idle)
    }

    var textNSColor: NSColor {
        NSColor(rgbaColor: settings.textColor)
    }

    var backgroundNSColor: NSColor {
        NSColor(rgbaColor: settings.backgroundColor)
    }

    func start() {
        updateDisplay(now: Date())
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        settingsStore.save(settings)
    }

    func startCountdown(minutes: Int) {
        let sanitized = min(max(minutes, 1), 600)
        setCountdownMinutes(sanitized)
        countdown = .running(endDate: Date().addingTimeInterval(TimeInterval(sanitized * 60)))
        updateDisplay(now: Date())
    }

    func stopCountdown() {
        countdown = .idle
        updateDisplay(now: Date())
    }

    func setTextColor(_ color: NSColor) {
        updateSettings { settings in
            settings.textColor = color.rgbaColor
        }
    }

    func setBackgroundColor(_ color: NSColor) {
        updateSettings { settings in
            settings.backgroundColor = color.rgbaColor
        }
    }

    func setBackgroundOpacity(_ opacity: Double) {
        updateSettings { settings in
            settings.backgroundOpacity = min(max(opacity, 0.2), 1)
        }
    }

    func setCountdownMinutes(_ minutes: Int) {
        updateSettings { settings in
            settings.countdownMinutes = min(max(minutes, 1), 600)
        }
    }

    func setPanelOrigin(x: Double, y: Double) {
        updateSettings { settings in
            settings.panelOrigin = PanelOrigin(x: x, y: y)
        }
    }

    func clearPanelOrigin() {
        updateSettings { settings in
            settings.panelOrigin = nil
        }
    }

    private func tick() {
        let now = Date()
        if case .running(let endDate) = countdown, endDate <= now {
            countdown = .finished(finishedAt: now)
        }
        updateDisplay(now: now)
    }

    private func updateDisplay(now: Date) {
        display = ClockDisplay.make(now: now, countdown: countdown)
    }

    private func updateSettings(_ transform: (inout ClockSettings) -> Void) {
        var next = settings
        transform(&next)
        settings = next
        settingsStore.save(next)
    }
}
