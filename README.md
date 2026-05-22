# FloatClock

FloatClock 是一个原生 macOS 悬浮时钟。应用隐藏 Dock 图标，通过菜单栏状态项管理颜色、位置和倒计时。

时钟精度默认为分钟，可在设置中改为显示秒或毫秒。

## 本机运行

```bash
swift run FloatClock
```

## 核心测试

```bash
swift run FloatClockCoreTestRunner
```

当前 Command Line Tools 环境缺少 XCTest 与 Testing 模块，所以项目使用 SwiftPM 可执行测试器验证核心行为。

## 生成本地 app

```bash
scripts/package-app.sh
open .build/app/FloatClock.app
```

脚本会复制 `Config/Info.plist`、`Config/PrivacyInfo.xcprivacy`，并使用 `Config/FloatClock.entitlements` 做 ad-hoc 签名。正式 Mac App Store 提交仍需完整 Xcode 与 Apple Developer 账号。

## 发布配置

- Bundle identifier: `com.annantu.floatclock`
- macOS deployment target: `14.0`
- Dock 图标隐藏: `LSUIElement=true`
- Sandbox: `com.apple.security.app-sandbox=true`
- Privacy manifest: UserDefaults reason `CA92.1`
