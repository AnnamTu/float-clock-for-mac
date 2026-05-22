import SwiftUI

struct ClockPanelView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Text(model.display.text)
            .font(.system(size: fontSize, weight: .medium, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(Color(nsColor: model.textNSColor))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(minWidth: 152, minHeight: 72)
            .background(panelBackground)
            .overlay(panelStroke)
            .shadow(color: .black.opacity(0.22), radius: 18, x: 0, y: 10)
            .accessibilityLabel(model.display.isCountdown ? "倒计时" : "当前时间")
    }

    private var panelBackground: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(Color(nsColor: model.backgroundNSColor).opacity(model.settings.backgroundOpacity))
            .overlay {
                if model.display.isFinished {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.red.opacity(0.28))
                }
            }
    }

    private var panelStroke: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .stroke(Color.white.opacity(model.display.isFinished ? 0.45 : 0.18), lineWidth: 1)
    }

    private var fontSize: CGFloat {
        if model.display.isCountdown {
            return 38
        }

        switch model.settings.clockPrecision {
        case .minute:
            return 42
        case .second:
            return 38
        case .millisecond:
            return 30
        }
    }
}
