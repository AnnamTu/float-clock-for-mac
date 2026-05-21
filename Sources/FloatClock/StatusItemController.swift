import AppKit
import Combine

@MainActor
final class StatusItemController: NSObject {
    private let model: AppModel
    private let floatingPanelController: FloatingClockPanelController
    private let settingsPanelController: SettingsPanelController
    private let statusItem: NSStatusItem
    private var cancellables: Set<AnyCancellable> = []

    init(
        model: AppModel,
        floatingPanelController: FloatingClockPanelController,
        settingsPanelController: SettingsPanelController
    ) {
        self.model = model
        self.floatingPanelController = floatingPanelController
        self.settingsPanelController = settingsPanelController
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        super.init()

        configureButton()
        rebuildMenu()

        model.$display
            .sink { [weak self] display in
                self?.statusItem.button?.toolTip = display.text
            }
            .store(in: &cancellables)
    }

    private func configureButton() {
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "clock", accessibilityDescription: "FloatClock")
            button.image?.isTemplate = true
            button.toolTip = "FloatClock"
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        let visibilityTitle = floatingPanelController.isVisible ? "隐藏时钟" : "显示时钟"
        menu.addItem(NSMenuItem(title: visibilityTitle, action: #selector(toggleClock), keyEquivalent: ""))
        menu.addItem(.separator())

        for minutes in [5, 10, 25, 50] {
            let item = NSMenuItem(title: "开始 \(minutes) 分钟", action: #selector(startPresetCountdown(_:)), keyEquivalent: "")
            item.representedObject = minutes
            item.target = self
            menu.addItem(item)
        }

        menu.addItem(NSMenuItem(title: "自定义分钟...", action: #selector(startCustomCountdown), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "停止倒计时", action: #selector(stopCountdown), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "设置...", action: #selector(showSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "重置位置", action: #selector(resetPosition), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "退出 FloatClock", action: #selector(quit), keyEquivalent: "q"))

        for item in menu.items {
            if item.target == nil {
                item.target = self
            }
        }

        statusItem.menu = menu
    }

    @objc private func toggleClock() {
        floatingPanelController.toggleVisibility()
        rebuildMenu()
    }

    @objc private func startPresetCountdown(_ sender: NSMenuItem) {
        guard let minutes = sender.representedObject as? Int else {
            return
        }
        model.startCountdown(minutes: minutes)
        floatingPanelController.show()
        rebuildMenu()
    }

    @objc private func startCustomCountdown() {
        let alert = NSAlert()
        alert.messageText = "设置倒计时"
        alert.informativeText = "输入分钟数，范围 1 到 600。"
        alert.addButton(withTitle: "开始")
        alert.addButton(withTitle: "取消")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 160, height: 24))
        input.stringValue = "\(model.settings.countdownMinutes)"
        alert.accessoryView = input

        NSApp.activate(ignoringOtherApps: true)
        let response = alert.runModal()
        guard response == .alertFirstButtonReturn else {
            return
        }

        let minutes = Int(input.stringValue) ?? model.settings.countdownMinutes
        model.startCountdown(minutes: minutes)
        floatingPanelController.show()
    }

    @objc private func stopCountdown() {
        model.stopCountdown()
    }

    @objc private func showSettings() {
        settingsPanelController.show()
    }

    @objc private func resetPosition() {
        floatingPanelController.resetPosition()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
