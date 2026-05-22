import AppKit
import Combine
import FloatClockCore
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
        let targetSize = targetPanelSize()
        let currentFrame = panel.frame
        let frame = PanelFrame(
            x: currentFrame.origin.x,
            y: currentFrame.origin.y,
            width: currentFrame.width,
            height: currentFrame.height
        )

        guard let resized = PanelFrameCalculator.resizedFrame(
            from: frame,
            targetWidth: targetSize.width,
            targetHeight: targetSize.height
        ) else {
            return
        }

        panel.setFrame(
            NSRect(x: resized.x, y: resized.y, width: resized.width, height: resized.height),
            display: true
        )
    }

    private func targetPanelSize() -> NSSize {
        if model.display.isCountdown {
            return NSSize(width: model.display.text.count > 5 ? 236 : 206, height: 82)
        }

        switch model.settings.clockPrecision {
        case .minute:
            return NSSize(width: 164, height: 82)
        case .second:
            return NSSize(width: 216, height: 82)
        case .millisecond:
            return NSSize(width: 270, height: 82)
        }
    }
}

final class FloatingClockPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class DraggableHostingView<Content: View>: NSHostingView<Content> {
    override var mouseDownCanMoveWindow: Bool { true }
}
