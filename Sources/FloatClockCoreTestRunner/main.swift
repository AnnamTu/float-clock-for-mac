import Foundation
import FloatClockCore

struct TestFailure: Error, CustomStringConvertible {
    let description: String
}

func expect(_ condition: @autoclosure () -> Bool, _ message: String) throws {
    if !condition() {
        throw TestFailure(description: message)
    }
}

func testClockTextUsesTwentyFourHourHoursAndMinutes() throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    let date = calendar.date(from: DateComponents(
        year: 2026,
        month: 5,
        day: 21,
        hour: 7,
        minute: 5,
        second: 9
    ))!

    try expect(
        ClockTextFormatter.clockText(for: date, calendar: calendar) == "07:05",
        "clock text should use 24-hour HH:mm format"
    )
}

func testRemainingTextUsesMinutesAndSecondsBelowOneHour() throws {
    try expect(
        ClockTextFormatter.remainingText(seconds: 3_599) == "59:59",
        "remaining text should use MM:SS below one hour"
    )
}

func testRemainingTextUsesHoursWhenAtLeastOneHour() throws {
    try expect(
        ClockTextFormatter.remainingText(seconds: 3_661) == "1:01:01",
        "remaining text should use H:MM:SS at one hour and above"
    )
}

func testCountdownRunningDisplayShowsRemainingTime() throws {
    let now = Date(timeIntervalSince1970: 100)
    let state = CountdownState.running(endDate: Date(timeIntervalSince1970: 165))

    let display = ClockDisplay.make(now: now, countdown: state)

    try expect(display.text == "01:05", "running countdown should show remaining time")
    try expect(display.isCountdown, "running countdown should mark countdown mode")
    try expect(!display.isFinished, "running countdown should not mark finished")
}

func testCountdownFinishedDisplayShowsZeroAndFinishedFlag() throws {
    let now = Date(timeIntervalSince1970: 200)
    let state = CountdownState.running(endDate: Date(timeIntervalSince1970: 199))

    let display = ClockDisplay.make(now: now, countdown: state)

    try expect(display.text == "00:00", "finished countdown should show zero")
    try expect(display.isCountdown, "finished countdown should mark countdown mode")
    try expect(display.isFinished, "finished countdown should mark finished")
}

func testSettingsRoundTripInUserDefaults() throws {
    let suiteName = "FloatClockTests-\(UUID().uuidString)"
    guard let defaults = UserDefaults(suiteName: suiteName) else {
        throw TestFailure(description: "unable to create test defaults")
    }
    defer {
        defaults.removePersistentDomain(forName: suiteName)
    }
    let store = SettingsStore(defaults: defaults)
    let settings = ClockSettings(
        textColor: RGBAColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1),
        backgroundColor: RGBAColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 0.9),
        backgroundOpacity: 0.72,
        panelOrigin: PanelOrigin(x: 111, y: 222),
        countdownMinutes: 42
    )

    store.save(settings)

    try expect(store.load() == settings, "settings should round-trip through UserDefaults")
}

func testDefaultSettingsAreUsableForFirstLaunch() throws {
    let suiteName = "FloatClockTests-\(UUID().uuidString)"
    guard let defaults = UserDefaults(suiteName: suiteName) else {
        throw TestFailure(description: "unable to create test defaults")
    }
    defer {
        defaults.removePersistentDomain(forName: suiteName)
    }
    let store = SettingsStore(defaults: defaults)

    let settings = store.load()

    try expect(settings.textColor == .white, "default text color should be white")
    try expect(settings.backgroundColor == .black, "default background color should be black")
    try expect(settings.backgroundOpacity == 0.72, "default opacity should be 0.72")
    try expect(settings.countdownMinutes == 25, "default countdown should be 25 minutes")
    try expect(settings.panelOrigin == nil, "first launch should not force a saved position")
}

let tests: [(String, () throws -> Void)] = [
    ("clock text uses 24-hour hours and minutes", testClockTextUsesTwentyFourHourHoursAndMinutes),
    ("remaining text uses minutes and seconds below one hour", testRemainingTextUsesMinutesAndSecondsBelowOneHour),
    ("remaining text uses hours when at least one hour", testRemainingTextUsesHoursWhenAtLeastOneHour),
    ("countdown running display shows remaining time", testCountdownRunningDisplayShowsRemainingTime),
    ("countdown finished display shows zero and finished flag", testCountdownFinishedDisplayShowsZeroAndFinishedFlag),
    ("settings round trip in UserDefaults", testSettingsRoundTripInUserDefaults),
    ("default settings are usable for first launch", testDefaultSettingsAreUsableForFirstLaunch)
]

var failures: [String] = []
for (name, test) in tests {
    do {
        try test()
        print("PASS \(name)")
    } catch {
        failures.append("FAIL \(name): \(error)")
    }
}

if !failures.isEmpty {
    for failure in failures {
        print(failure)
    }
    exit(1)
}

print("All FloatClockCore tests passed")
