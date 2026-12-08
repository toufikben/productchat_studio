#!/usr/bin/env bash
# Drives the debug app on a CI Android emulator and captures evidence.
#
# Why an emulator at all: the physical test device is shared and not always
# reachable, and every "verified" claim in this repo needs a captured artifact
# behind it. This script is the artifact producer when the phone is not.
#
# The emulator is resized to the exact geometry of the physical device
# (720x1604 px at 320 dpi = 360x802 dp) so the coordinate map recorded on the
# phone transfers unchanged. If the status/nav bars inset differently the taps
# will be off; the dumps captured here are the source of truth, not this file.
set -uo pipefail

PKG=com.productchat.studio
OUT="${OUT_DIR:-ci-out}"
mkdir -p "$OUT"

say() { echo "[ci] $*"; }

snap() { adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null || true; }
dump() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb shell cat /sdcard/ui.xml > "$OUT/$1.xml" 2>/dev/null || true
}
tap() { adb shell input tap "$1" "$2"; sleep "${3:-2}"; }

adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done'
say "booted"

# Exact geometry of the physical device.
adb shell wm size 720x1604
adb shell wm density 320
adb shell settings put global window_animation_scale 0 || true
adb shell settings put global transition_animation_scale 0 || true
adb shell settings put global animator_duration_scale 0 || true
sleep 3

apk=$(ls ./*.apk 2>/dev/null | head -1)
if [ -z "$apk" ]; then
  say "no APK found in $(pwd)"; exit 1
fi
say "installing $apk"
adb install -r -g "$apk" || { say "install failed"; exit 1; }

adb shell am start -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 15

say "onboarding: launch"
snap 01-onboarding-launch
dump 01-onboarding-launch

# Walk the five onboarding pages. Bottom-right is the primary button
# (next on pages 1-4, start on page 5).
for i in 1 2 3 4; do
  say "onboarding: next $i"
  tap 360 1414 4
  snap "02-onboarding-page$((i+1))"
done
dump 02-onboarding-page5

say "onboarding: start"
tap 433 1414 12
snap 03-home
dump 03-home

say "done"
