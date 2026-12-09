#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ "$(uname -s)" != Darwin ]]; then echo "Build this app on macOS 13 or newer."; exit 1; fi
if ! xcode-select -p >/dev/null 2>&1; then echo 'Install Apple command line tools first: xcode-select --install'; exit 1; fi
swift build -c release
BIN=$(swift build -c release --show-bin-path)
APP="$PWD/Atmosphere.app"
mkdir -p "$APP/Contents/MacOS"
cp "$BIN/Atmosphere" "$APP/Contents/MacOS/Atmosphere"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleExecutable</key><string>Atmosphere</string><key>CFBundleIdentifier</key><string>local.atmosphere.studio</string><key>CFBundleName</key><string>Atmosphere</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>0.1</string><key>CFBundleVersion</key><string>1</string><key>LSMinimumSystemVersion</key><string>13.0</string><key>NSHighResolutionCapable</key><true/></dict></plist>
PLIST
codesign --force --sign - "$APP"
open "$APP"
