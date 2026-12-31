#!/bin/bash
set -eu
cd "$(dirname "$0")"
xcodegen generate && xcodebuild -quiet -scheme Pulse -destination "platform=macOS,arch=arm64" -derivedDataPath build/menu CODE_SIGN_ENTITLEMENTS= CODE_SIGN_IDENTITY=- build SWIFT_ACTIVE_COMPILATION_CONDITIONS=LOCAL_MENU
open build/menu/Build/Products/Debug/Pulse.app
