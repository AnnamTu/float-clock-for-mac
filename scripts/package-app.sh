#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT_DIR/.build/app/FloatClock.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

cd "$ROOT_DIR"
swift build -c release --product FloatClock

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

cp "$ROOT_DIR/.build/release/FloatClock" "$MACOS_DIR/FloatClock"
cp "$ROOT_DIR/Config/Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$ROOT_DIR/Config/PrivacyInfo.xcprivacy" "$RESOURCES_DIR/PrivacyInfo.xcprivacy"

chmod +x "$MACOS_DIR/FloatClock"

if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - --entitlements "$ROOT_DIR/Config/FloatClock.entitlements" "$APP_DIR"
fi

echo "$APP_DIR"
