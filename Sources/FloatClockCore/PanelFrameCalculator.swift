import Foundation

public struct PanelFrame: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

public enum PanelFrameCalculator {
    public static func resizedFrame(
        from frame: PanelFrame,
        targetWidth: Double,
        targetHeight: Double
    ) -> PanelFrame? {
        guard abs(frame.width - targetWidth) > 0.5 || abs(frame.height - targetHeight) > 0.5 else {
            return nil
        }

        let top = frame.y + frame.height
        return PanelFrame(
            x: frame.x,
            y: top - targetHeight,
            width: targetWidth,
            height: targetHeight
        )
    }
}
