#!/usr/bin/env bash
# Drives the debug app on a CI Android emulator and captures before/after pairs.
#
# Why an emulator at all: the physical test device is shared and not always
# reachable, and every "verified" claim in this repo needs a captured artifact
# behind it. This script is the artifact producer when the phone is not.
#
# The emulator is resized to the exact geometry of the physical device
# (720x1604 px at 320 dpi = 360x802 dp), so a capture here is comparable with
# the phone ones. Taps are addressed by semantics label, not by pixel: Flutter
# publishes every label as `content-desc` and uiautomator sees it, so a tile
# found by name survives a font-size or inset change that would move a
# hard-coded coordinate.
#
# Every step also writes a UI dump and a screenshot, so a failed run is
# debuggable from the artifact without another 20-minute round trip.
#
# Two emulator-specific hazards this handles, both learned the hard way:
#  * the headless Pixel launcher ANRs ("Pixel Launcher isn't responding") and
#    the dialog steals focus, so a dump taken afterwards shows the dialog and
#    not the app. `dismiss_dialogs` clears it before any state is read;
#  * `adb` reads stdin, so a `while read` loop fed from a pipe loses every line
#    after the first `adb` call. The sweep is read into an array first.
set -uo pipefail

PKG=com.productchat.studio
OUT="${OUT_DIR:-ci-out}"
MODELS_DIR="${MODELS_DIR:-ci-models}"
FIXTURES_DIR="${FIXTURES_DIR:-ci-fixtures}"
PIC=/sdcard/Pictures/pcm
mkdir -p "$OUT"
MARK=$(mktemp)

say() { echo "[ci] $*"; }

snap() { adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null || true; }
dump() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb shell cat /sdcard/ui.xml > "$OUT/$1.xml" 2>/dev/null || true
}
tap() { adb shell input tap "$1" "$2"; sleep "${3:-2}"; }

# Centre of the first node whose content-desc or text contains $2. Prints
# nothing and returns nonzero when the label is not on screen. Both fields are
# searched because Flutter publishes labels as `content-desc` while a platform
# dialog publishes them as `text`.
where_desc() {
  local xml="$1" needle="$2"
  [ -f "$xml" ] || return 1
  python3 - "$xml" "$needle" <<'PY'
import re, sys
xml, needle = sys.argv[1], sys.argv[2].lower()
s = open(xml, encoding='utf-8', errors='replace').read()
for tag in re.findall(r'<node[^>]*>', s):
    vals = []
    for field in ('content-desc', 'text'):
        m = re.search(field + r'="([^"]*)"', tag)
        if m:
            vals.append(m.group(1))
    if needle not in ' '.join(vals).lower():
        continue
    b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', tag)
    if b:
        x1, y1, x2, y2 = (int(v) for v in b.groups())
        print((x1 + x2) // 2, (y1 + y2) // 2)
        sys.exit(0)
sys.exit(1)
PY
}

tap_desc() {
  local xml="$1" needle="$2" xy
  xy=$(where_desc "$xml" "$needle") || return 1
  [ -n "$xy" ] || return 1
  # shellcheck disable=SC2086
  adb shell input tap $xy
  return 0
}

# The picker's grid items do not carry the filename in `content-desc` on API
# 34, so the item is addressed by position: the topmost leftmost clickable,
# roughly square node below the toolbar. Requires the wanted fixture to be the
# most recently scanned file, so it is the first grid cell.
where_first_tile() {
  local xml="$1"
  [ -f "$xml" ] || return 1
  python3 - "$xml" <<'PY'
import re, sys
s = open(sys.argv[1], encoding='utf-8', errors='replace').read()
best = None
for tag in re.findall(r'<node[^>]*>', s):
    if 'clickable="true"' not in tag:
        continue
    b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', tag)
    if not b:
        continue
    x1, y1, x2, y2 = (int(v) for v in b.groups())
    w, h = x2 - x1, y2 - y1
    if y1 < 700 or not (150 <= w <= 340) or not (150 <= h <= 340):
        continue
    if max(w, h) > 1.2 * min(w, h):
        continue
    if best is None or (y1, x1) < (best[1], best[0]):
        best = ((x1 + x2) // 2, (y1 + y2) // 2)
if best:
    print(*best); sys.exit(0)
sys.exit(1)
PY
}

# Directory listing of the app's cache, minus the non-uuid `data` entry.
cache_dirs() {
  adb shell run-as "$PKG" sh -c 'ls cache 2>/dev/null' 2>/dev/null | tr -d '\r' | grep -v '^data$' | sort
}

# Copy every cache dir that appeared since $MARK into $OUT/$1/.
pull_new() {
  local tag="$1" d f n
  n=0
  while read -r d; do
    [ -n "$d" ] || continue
    grep -qx "$d" "$MARK" && continue
    mkdir -p "$OUT/$tag"
    for f in $(adb shell run-as "$PKG" ls "cache/$d" 2>/dev/null < /dev/null | tr -d '\r'); do
      adb exec-out run-as "$PKG" cat "cache/$d/$f" < /dev/null > "$OUT/$tag/$f" 2>/dev/null || true
      n=$((n + 1))
    done
    say "  $tag <- cache/$d ($(ls "$OUT/$tag" 2>/dev/null | wc -l) files total)"
  done < <(cache_dirs)
  [ "$n" -gt 0 ] || say "  $tag: no new cache dir"
}

# The launcher ANR dialog is not the app, and reads as a dead screen otherwise.
dismiss_dialogs() {
  local i
  for i in 1 2 3 4; do
    dump _dialog
    if grep -q "isn't responding" "$OUT/_dialog.xml" 2>/dev/null \
       || grep -q 'text="Wait"' "$OUT/_dialog.xml" 2>/dev/null; then
      say "  dismissing a system dialog"
      tap_desc "$OUT/_dialog.xml" "Wait" || adb shell input keyevent 4 || true
      sleep 4
      continue
    fi
    return 0
  done
}

# True while some other top-level window (photo picker, overflow popup, ANR
# dialog) is in front of the app. Taps land on it, not on the app, so it must
# be dismissed before the app can be driven.
picker_open() {
  dump "_overlay"
  grep -q 'providers.media.module' "$OUT/_overlay.xml" 2>/dev/null && return 0
  grep -q "isn't responding" "$OUT/_overlay.xml" 2>/dev/null && return 0
  return 1
}

# Send BACK until no overlay is left, capped so we never loop forever.
dismiss_overlays() {
  local i
  for i in 1 2 3 4; do
    dismiss_dialogs
    picker_open || return 0
    say "  dismissing a picker/popup overlay"
    adb shell input keyevent 4 < /dev/null || true
    sleep 2
  done
}

# Restart to a known state: onboarding is already seen, so this lands on home.
go_home() {
  dismiss_overlays
  adb shell input keyevent 4 < /dev/null || true
  adb shell am force-stop "$PKG" >/dev/null 2>&1 < /dev/null || true
  adb shell input keyevent 4 < /dev/null || true
  adb shell am start -n "$PKG/.MainActivity" >/dev/null 2>&1 < /dev/null || true
  sleep 10
}

# Walk the five onboarding pages once, by label where the label exists and by
# the measured button position where it does not.
walk_onboarding() {
  local i
  for i in 1 2 3 4; do
    dump "_onboarding$i"
    tap_desc "$OUT/_onboarding$i.xml" "Next" || tap 360 1414 4
    sleep 3
  done
  dump _onboarding5
  tap_desc "$OUT/_onboarding5.xml" "Start creating" || tap 433 1414 10
  sleep 8
}

# Block until the home screen is actually on top.
ensure_home() {
  local i
  for i in 1 2 3 4 5 6; do
    dismiss_dialogs
    dump _state
    if grep -q 'content-desc="Quick Actions"' "$OUT/_state.xml" 2>/dev/null; then
      return 0
    fi
    if grep -q 'content-desc="Start creating"' "$OUT/_state.xml" 2>/dev/null \
       || grep -q 'content-desc="Next"' "$OUT/_state.xml" 2>/dev/null; then
      walk_onboarding
      continue
    fi
    if grep -q 'providers.media.module' "$OUT/_state.xml" 2>/dev/null; then
      adb shell input keyevent 4 < /dev/null || true
      sleep 2
      continue
    fi
    sleep 5
  done
  say "  home never appeared"
  return 1
}

# Scroll the home list looking for a tile label, tapping it once found.
open_tile() {
  local tag="$1" label="$2" i
  for i in 0 1 2 3 4; do
    dump "$tag-home-$i"
    if tap_desc "$OUT/$tag-home-$i.xml" "$label"; then
      say "  tapped '$label' (scroll $i)"
      return 0
    fi
    adb shell input swipe 360 1200 360 600 300 < /dev/null
    sleep 2
  done
  say "  '$label' not found"
  return 1
}

# Put ONLY $1 on the device, so whatever the picker shows is the fixture.
# (The "Recent" grid orders by the MediaStore's own date_added, which a
# re-push does not refresh, so "make it newest" does not reliably put it first.)
stage_fixture() {
  local keep="$1" f
  for f in product.png corner.png text_label.png; do
    adb shell rm -f "$PIC/$f" >/dev/null 2>&1 < /dev/null || true
  done
  adb shell content delete --uri content://media/external/images/media \
    --where "relative_path like 'Pictures/pcm%'" >/dev/null 2>&1 < /dev/null || true
  adb push "$FIXTURES_DIR/$keep" "$PIC/$keep" >/dev/null 2>&1 || true
  # API 34 still honours the scan intent from the shell uid, and the volume scan
  # is the belt to that brace: the picker reads MediaStore, and MediaProvider
  # indexes on its own schedule.
  adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE \
    -d "file://$PIC/$keep" >/dev/null 2>&1 < /dev/null || true
  adb shell content call --uri content://media/ --method scan_volume \
    --arg external_primary >/dev/null 2>&1 < /dev/null || true
  sleep 3
}

pick() {
  local tag="$1" fixture="$2" xy
  snap "$tag-picker"
  dump "$tag-picker"
  if xy=$(where_desc "$OUT/$tag-picker.xml" "${fixture%.png}"); then
    say "  picker: name match"
    # shellcheck disable=SC2086
    adb shell input tap $xy
    return 0
  fi
  if xy=$(where_first_tile "$OUT/$tag-picker.xml"); then
    say "  picker: first cell"
    # shellcheck disable=SC2086
    adb shell input tap $xy
    return 0
  fi
  say "  picker: nothing selectable"
  return 1
}

# ------------------------------------------------------------------------
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done' < /dev/null
say "booted"

adb shell wm size 720x1604 < /dev/null
adb shell wm density 320 < /dev/null
for s in window_animation_scale transition_animation_scale animator_duration_scale; do
  adb shell settings put global "$s" 0 < /dev/null || true
done
adb shell settings put global anr_show_background 0 < /dev/null || true
# The launcher itself is the thing that ANRs; let it settle before first use.
sleep 15
dismiss_dialogs

apk=$(ls ./*.apk 2>/dev/null | head -1)
[ -n "$apk" ] || { say "no APK in $(pwd)"; exit 1; }
say "installing $apk"
adb install -r -g "$apk" || { say "install failed"; exit 1; }

if [ -d "$MODELS_DIR" ] && [ -n "$(ls -A "$MODELS_DIR" 2>/dev/null)" ]; then
  adb shell mkdir -p /data/local/tmp/mm < /dev/null
  adb push "$MODELS_DIR"/. /data/local/tmp/mm/ </dev/null >/dev/null 2>&1 || true
  adb shell run-as "$PKG" sh -c 'mkdir -p files/models && cp /data/local/tmp/mm/* files/models/' < /dev/null
  say "models in app: $(adb shell run-as "$PKG" ls files/models 2>/dev/null < /dev/null | wc -l)"
fi

adb shell mkdir -p "$PIC" < /dev/null
for f in "$FIXTURES_DIR"/*.png; do
  [ -e "$f" ] || continue
  adb push "$f" "$PIC/" </dev/null >/dev/null 2>&1 || true
  adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE \
    -d "file://$PIC/$(basename "$f")" >/dev/null 2>&1 < /dev/null || true
done
sleep 3
say "fixtures: $(adb shell ls "$PIC" 2>/dev/null < /dev/null | tr -d '\r' | tr '\n' ' ')"

# --- first run: onboarding, then home -----------------------------------
go_home
if ensure_home; then
  say "onboarding done, home reached"
else
  say "WARNING: home not reached on first run"
fi
snap 00-home
dump 00-home

# --- feature sweep ------------------------------------------------------
# tag|tile label|fixture|seconds to allow the model
SWEEP="
remove_bg|Remove BG|product.png|30
enhance|Enhance|product.png|40
portrait_blur|Portrait blur|product.png|40
auto_frame|Auto frame|corner.png|30
shadow|Shadow|product.png|40
relight|Relight|product.png|40
white_balance|White balance|product.png|20
brighten_face|Brighten face|product.png|30
straighten|Straighten|product.png|25
fix_angle|Fix angle|product.png|25
deblur|Deblur|product.png|45
low_light|Low light|product.png|25
upscale_true|Upscale true|product.png|60
upscale_crisp|Upscale crisp|product.png|60
read_label|Read label|text_label.png|30
erase_text|Erase text|text_label.png|45
searchable|Searchable image|text_label.png|35
person_cutout|Person cut-out|product.png|45
face_light|Face light|product.png|30
quality|Quality|product.png|30
"

mapfile -t ROWS < <(printf '%s\n' "$SWEEP" | grep -v '^[[:space:]]*$')
say "sweeping ${#ROWS[@]} features"
for row in "${ROWS[@]}"; do
  IFS='|' read -r tag label fixture secs <<< "$row"
  say "=== $tag ($label) ==="
  # Stage before the picker opens: the picker reads MediaStore once, so a file
  # scanned after it is on screen would not appear in the grid.
  stage_fixture "$fixture"
  go_home
  if ! ensure_home; then snap "$tag-NO-HOME"; continue; fi
  cache_dirs > "$MARK"
  if ! open_tile "$tag" "$label"; then
    snap "$tag-NOT-FOUND"
    continue
  fi
  sleep 5
  if ! pick "$tag" "$fixture"; then
    snap "$tag-NO-PICK"
    continue
  fi
  sleep "$secs"
  dismiss_dialogs
  snap "$tag-result"
  dump "$tag-result"
  pull_new "$tag"
done

say "sweep complete"
