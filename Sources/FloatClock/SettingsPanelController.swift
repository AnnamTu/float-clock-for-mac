import AppKit
import SwiftUI

@MainActor
final class SettingsPanelController {
    private let model: AppModel
    private var window: NSWindow?

    init(model: AppModel) {
        self.model = model
    }

    func show() {
        if window == nil {
            createWindow()
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    private func createWindow() {
        let hostingView = NSHostingView(rootView: SettingsView(model: model))
        let settingsWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 380),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        settingsWindow.title = "FloatClock 设置"
        settingsWindow.contentView = hostingView
        settingsWindow.isReleasedWhenClosed = false
        settingsWindow.center()
        settingsWindow.collectionBehavior = [.moveToActiveSpace]
        window = settingsWindow
    }
}
