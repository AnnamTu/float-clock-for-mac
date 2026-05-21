import AppKit
import FloatClockCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = AppModel(settingsStore: SettingsStore())
    private var floatingPanelController: FloatingClockPanelController?
    private var settingsPanelController: SettingsPanelController?
    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let panelController = FloatingClockPanelController(model: model)
        let settingsController = SettingsPanelController(model: model)
        let statusController = StatusItemController(
            model: model,
            floatingPanelController: panelController,
            settingsPanelController: settingsController
        )

        floatingPanelController = panelController
        settingsPanelController = settingsController
        statusItemController = statusController

        panelController.show()
        model.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        floatingPanelController?.saveCurrentPosition()
        model.stop()
    }
}
