#!/usr/bin/env bash
# One-command Android SDK + Gradle setup and APK build on a networked Linux host.
set -euo pipefail
cd "$(dirname "$0")/.."
export ANDROID_HOME="${ANDROID_HOME:-$HOME/.local/share/alzahra-android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export GRADLE_HOME="${GRADLE_HOME:-$HOME/.local/share/alzahra-gradle-8.9}"
mkdir -p "$ANDROID_HOME/cmdline-tools" "$(dirname "$GRADLE_HOME")"
command -v java >/dev/null || { echo 'Java 17 is required'; exit 2; }
command -v python3 >/dev/null || { echo 'Python 3 is required'; exit 2; }
command -v node >/dev/null || { echo 'Node.js is required for verification'; exit 2; }
command -v unzip >/dev/null || { echo 'unzip is required'; exit 2; }
command -v curl >/dev/null || { echo 'curl is required'; exit 2; }
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  echo 'Downloading Android command-line tools...'
  temp="$(mktemp -d)"; trap 'rm -rf "$temp"' EXIT
  curl --fail --location --retry 3 --connect-timeout 20 \
    'https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip' -o "$temp/android.zip"
  unzip -q "$temp/android.zip" -d "$temp"
  mv "$temp/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi
if [ ! -x "$GRADLE_HOME/bin/gradle" ]; then
  echo 'Downloading Gradle 8.9...'
  temp="$(mktemp -d)"; trap 'rm -rf "$temp"' EXIT
  curl --fail --location --retry 3 --connect-timeout 20 \
    'https://services.gradle.org/distributions/gradle-8.9-bin.zip' -o "$temp/gradle.zip"
  unzip -q "$temp/gradle.zip" -d "$temp"
  mv "$temp/gradle-8.9" "$GRADLE_HOME"
fi
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$GRADLE_HOME/bin:$PATH"
set +o pipefail
yes | sdkmanager --sdk_root="$ANDROID_HOME" --licenses >/dev/null
set -o pipefail
sdkmanager --sdk_root="$ANDROID_HOME" 'platforms;android-35' 'build-tools;35.0.0' 'platform-tools'
python3 tools/verify_project.py
"$GRADLE_HOME/bin/gradle" --no-daemon :app:assembleDebug
APK='app/build/outputs/apk/debug/app-debug.apk'
test -s "$APK"
sha256sum "$APK" | tee APK_SHA256.txt
"$ANDROID_HOME/build-tools/35.0.0/aapt" dump badging "$APK" | tee APK_METADATA.txt
grep -q "package: name='eg.alzahra.nursery'" APK_METADATA.txt
printf 'APK READY: %s\n' "$(realpath "$APK")"
