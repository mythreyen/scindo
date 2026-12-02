#!/usr/bin/env bash
set -e

if [ -z "$DEVELOPER_DIR" ] && [ -d "/Applications/Xcode.app/Contents/Developer" ]; then
    export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
fi

echo "==> Terminating any running instance of VolumeDialApp..."
killall VolumeDialApp 2>/dev/null || true

echo "==> Checking for XcodeGen..."
if ! command -v xcodegen &> /dev/null; then
    echo "Installing xcodegen via Homebrew..."
    brew install xcodegen
fi

echo "==> Generating VolumeDialApp.xcodeproj..."
xcodegen generate

echo "==> Building VolumeDialApp (Debug)..."
xcodebuild -project VolumeDialApp.xcodeproj \
           -scheme VolumeDialApp \
           -configuration Debug \
           -derivedDataPath ./build \
           CODE_SIGN_IDENTITY="-" \
           CODE_SIGNING_REQUIRED=NO \
           CODE_SIGNING_ALLOWED=NO \
           build

APP_PATH="./build/Build/Products/Debug/VolumeDialApp.app"
RUST_SETTINGS_BIN="./scindo-settings-rs/target/release/scindo-settings"
if [ ! -x "$RUST_SETTINGS_BIN" ] && command -v cargo &> /dev/null; then
    echo "==> Building Rust scindo-settings UI..."
    (cd scindo-settings-rs && cargo build --release)
fi
if [ -x "$RUST_SETTINGS_BIN" ]; then
    echo "==> Bundling scindo-settings into $APP_PATH/Contents/MacOS/..."
    cp "$RUST_SETTINGS_BIN" "$APP_PATH/Contents/MacOS/scindo-settings"
    chmod +x "$APP_PATH/Contents/MacOS/scindo-settings"
fi

echo "==> Applying ad-hoc signature with CoreAudio entitlements..."
codesign --force --deep --sign - --entitlements Config/VolumeDialApp.entitlements "$APP_PATH"

echo "==> Ensuring previous instance is terminated before launching..."
killall VolumeDialApp 2>/dev/null || true

echo "==> Launching VolumeDialApp..."
open "$APP_PATH"
