import AppKit
import FloatClockCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("FloatClock")
                .font(.title2.weight(.semibold))

            VStack(alignment: .leading, spacing: 12) {
                Picker(
                    "时钟精度",
                    selection: Binding(
                        get: { model.settings.clockPrecision },
                        set: { model.setClockPrecision($0) }
                    )
                ) {
                    Text("分钟").tag(ClockPrecision.minute)
                    Text("秒").tag(ClockPrecision.second)
                    Text("毫秒").tag(ClockPrecision.millisecond)
                }
                .pickerStyle(.segmented)

                ColorPicker(
                    "文字颜色",
                    selection: .nsColor(
                        get: { model.textNSColor },
                        set: { model.setTextColor($0) }
                    )
                )

                ColorPicker(
                    "背景颜色",
                    selection: .nsColor(
                        get: { model.backgroundNSColor },
                        set: { model.setBackgroundColor($0) }
                    )
                )

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("背景透明度")
                        Spacer()
                        Text("\(Int(model.settings.backgroundOpacity * 100))%")
                            .foregroundStyle(.secondary)
                    }
                    Slider(
                        value: Binding(
                            get: { model.settings.backgroundOpacity },
                            set: { model.setBackgroundOpacity($0) }
                        ),
                        in: 0.2...1
                    )
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Stepper(
                    value: Binding(
                        get: { model.settings.countdownMinutes },
                        set: { model.setCountdownMinutes($0) }
                    ),
                    in: 1...600
                ) {
                    Text("倒计时：\(model.settings.countdownMinutes) 分钟")
                }

                HStack {
                    Button("开始") {
                        model.startCountdown(minutes: model.settings.countdownMinutes)
                    }
                    .keyboardShortcut(.defaultAction)

                    Button("停止") {
                        model.stopCountdown()
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(width: 360, height: 380)
    }
}
