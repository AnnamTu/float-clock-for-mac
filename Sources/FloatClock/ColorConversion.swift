import AppKit
import FloatClockCore
import SwiftUI

extension NSColor {
    convenience init(rgbaColor: RGBAColor) {
        self.init(
            calibratedRed: rgbaColor.red,
            green: rgbaColor.green,
            blue: rgbaColor.blue,
            alpha: rgbaColor.alpha
        )
    }

    var rgbaColor: RGBAColor {
        let color = usingColorSpace(.deviceRGB) ?? self
        return RGBAColor(
            red: Double(color.redComponent),
            green: Double(color.greenComponent),
            blue: Double(color.blueComponent),
            alpha: Double(color.alphaComponent)
        )
    }
}

extension Binding where Value == Color {
    @MainActor
    static func nsColor(
        get: @escaping @MainActor () -> NSColor,
        set: @escaping @MainActor (NSColor) -> Void
    ) -> Binding<Color> {
        Binding<Color>(
            get: {
                Color(nsColor: get())
            },
            set: { color in
                set(NSColor(color))
            }
        )
    }
}
