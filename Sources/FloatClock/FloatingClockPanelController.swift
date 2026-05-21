import AppKit
import Combine
import SwiftUI

@MainActor
final class FloatingClockPanelController: NSObject, NSWindowDelegate {
    private let model: AppModel
    private let panel: FloatingClockPanel
    private var cancellables: Set<AnyCancellable> = []

    init(model: AppModel) {
        self.model = model
        panel = FloatingClockPanel(
            contentRect: NSRect(x: 0, y: 0, width: 190, height: 86),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        super.init()

        configurePanel()
        installContent()
        restorePosition()

        model.$display
            .sink { [weak self] _ in
                self?.resizeToFit()
            }
            .store(in: &cancellables)
    }

    func show() {
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
    }

    var isVisible: Bool {
        panel.isVisible
    }

    func toggleVisibility() {
        if panel.isVisible {
            hide()
        } else {
            show()
        }
    }

    func resetPosition() {
        model.clearPanelOrigin()
        placeNearTopRight()
        saveCurrentPosition()
    }

    func saveCurrentPosition() {
        model.setPanelOrigin(x: panel.frame.origin.x, y: panel.frame.origin.y)
    }

    func windowDidMove(_ notification: Notification) {
        saveCurrentPosition()
    }

    private func configurePanel() {
        panel.delegate = self
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.canHide = false
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
    }

    private func installContent() {
        panel.contentView = DraggableHostingView(rootView: ClockPanelView(model: model))
    }

    private func restorePosition() {
        if let origin = model.settings.panelOrigin {
            panel.setFrameOrigin(NSPoint(x: origin.x, y: origin.y))
        } else {
            placeNearTopRight()
        }
    }

    private func placeNearTopRight() {
        let visibleFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1_440, height: 900)
        let size = panel.frame.size
        let origin = NSPoint(
            x: visibleFrame.maxX - size.width - 32,
            y: visibleFrame.maxY - size.height - 48
        )
        panel.setFrameOrigin(origin)
    }

    private func resizeToFit() {
        let targetWidth: CGFloat = model.display.isCountdown ? 206 : 164
        let targetHeight: CGFloat = 82
        var frame = panel.frame
        frame.size = NSSize(width: targetWidth, height: targetHeight)
        panel.setFrame(frame, display: true)
    }
}

final class FloatingClockPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class DraggableHostingView<Content: View>: NSHostingView<Content> {
    override var mouseDownCanMoveWindow: Bool { true }
}
