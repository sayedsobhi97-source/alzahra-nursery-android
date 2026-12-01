#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for cmd in java node python3 gradle sdkmanager; do
  if ! command -v "$cmd" >/dev/null; then echo "MISSING TOOL: $cmd"; exit 2; fi
done
python3 tools/verify_project.py
sdkmanager 'platforms;android-35' 'build-tools;35.0.0'
gradle --no-daemon :app:assembleDebug
APK=app/build/outputs/apk/debug/app-debug.apk
test -s "$APK"
echo "BUILT: $APK"
sha256sum "$APK"
