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

PKG=com.productchat.aiphotostudio
OUT="${OUT_DIR:-ci-out}"
MODELS_DIR="${MODELS_DIR:-ci-models}"
FIXTURES_DIR="${FIXTURES_DIR:-ci-fixtures}"
PIC=/sdcard/Pictures/pcm
mkdir -p "$OUT"

# Optional comma-separated tag filter (workflow_dispatch `only` input), so a
# single failed feature can be re-run without re-driving the whole sweep.
ONLY="${ONLY:-}"
wanted() {
  [ -z "$ONLY" ] && return 0
  case ",$ONLY," in *",$1,"*) return 0 ;; esac
  return 1
}

say() { echo "[ci] $*"; }

snap() { adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null || true; }
dump() {
  # Delete the previous dump first: on the physical device uiautomator
  # intermittently fails and leaves the old /sdcard/ui.xml in place, and a
  # stale dump once made ensure_home chase an Editor screen that was no
  # longer there. Retry once when the result is missing/empty.
  rm -f "$OUT/$1.xml"
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb shell cat /sdcard/ui.xml > "$OUT/$1.xml" 2>/dev/null || true
  if [ ! -s "$OUT/$1.xml" ]; then
    sleep 2
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
    adb shell cat /sdcard/ui.xml > "$OUT/$1.xml" 2>/dev/null || true
  fi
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
    if y1 < 400 or not (150 <= w <= 340) or not (150 <= h <= 340):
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

# Every image file the app wrote since the mark: the input copy the picker
# made and the result the operation wrote next to it. A marker file is touched
# before each feature and `find -newer` is used instead of guessing at
# subdirectories - the picker and the ops do not agree on a directory name, and
# an earlier `ls cache` attempt silently listed the data dir root instead of
# cache (adb flattens argv, so `sh -c 'ls cache'` ran plain `ls`).
mark_outputs() {
  adb shell "run-as $PKG sh -c 'touch files/.ci_mark'" < /dev/null 2>/dev/null || true
}

pull_new() {
  local tag="$1" f n=0
  mkdir -p "$OUT/$tag"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in
      ./files/models/*|./files/.ci_mark) continue ;;
      *.png|*.jpg|*.jpeg|*.webp|*.txt) ;;
      *) continue ;;
    esac
    adb exec-out run-as "$PKG" cat "$f" < /dev/null > "$OUT/$tag/$(basename "$f")" 2>/dev/null || true
    n=$((n + 1))
  done < <(adb shell "run-as $PKG sh -c 'find . -type f -newer files/.ci_mark'" 2>/dev/null | tr -d '\r' | sort)
  say "  $tag: $n image file(s) written"
}

# Recent logcat for this feature. The Dart side logs nothing, but the native
# LiteRT/ONNX bridges and Flutter's error reporting do - when an operation
# fails without writing an output this is the only evidence of why.
grab_log() {
  # No pid filter: a native crash or LMK kill logs under the dying pid, which
  # pidof can no longer name by the time this runs. The exit-info dump states
  # the death reason (signal vs low-memory) directly.
  adb shell logcat -d -t 2000 < /dev/null > "$OUT/$1.logcat.txt" 2>/dev/null || true
  adb shell dumpsys activity exit-info "$PKG" < /dev/null > "$OUT/$1.exitinfo.txt" 2>/dev/null || true
}

# The launcher ANR dialog is not the app, and reads as a dead screen otherwise.
dismiss_dialogs() {
  local i
  for i in 1 2 3 4; do
    dump _dialog
    if grep -q "isn't responding" "$OUT/_dialog.xml" 2>/dev/null \
       || grep -q 'text="Wait"' "$OUT/_dialog.xml" 2>/dev/null; then
      say "  dismissing a system dialog"
      # First strike: Wait. A launcher that ANRs again immediately is
      # frozen, not busy - Close app kills and restarts it fresh, which
      # is the only thing that worked when the dialog regenerated across
      # a whole job (portrait+adjust groups, Dec 2026: every tool
      # NO-HOME behind a regenerated launcher ANR).
      if [ "$i" -ge 2 ] && grep -q 'text="Close app"' "$OUT/_dialog.xml" 2>/dev/null; then
        tap_desc "$OUT/_dialog.xml" "Close app" || adb shell input keyevent 4 || true
      else
        tap_desc "$OUT/_dialog.xml" "Wait" || adb shell input keyevent 4 || true
      fi
      sleep 6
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
  grep -qE 'providers.media.module|photopicker' "$OUT/_overlay.xml" 2>/dev/null && return 0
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

# Foreground package, or empty when it cannot be read.
foreground_pkg() {
  adb shell dumpsys activity activities < /dev/null 2>/dev/null \
    | grep -m1 'topResumedActivity' \
    | sed -n 's/.* \([a-zA-Z0-9_.]*\)\/\..*/\1/p' | tr -d '\r'
}

# One-inspector rule (AGENTS.md): the physical phone is shared. If a foreign
# app is in the foreground, wait until it closes (launcher in foreground =
# free). On the CI emulator the foreground at boot is the launcher, so this
# returns immediately. Polls are capped; past the cap we proceed with a loud
# warning rather than timing out a CI job - the cap is 2h by default, far
# beyond any legitimate wait.
wait_device_free() {
  local polls="${DEVICE_WAIT_POLLS:-480}" i pkg
  for i in $(seq 1 "$polls"); do
    pkg=$(foreground_pkg)
    case "$pkg" in
      ""|*"launcher"*|*"Launcher"*|"$PKG")
        [ -n "$pkg" ] && say "device free (foreground: ${pkg:-unknown})"
        return 0 ;;
    esac
    i=1; [ "$i" -eq 1 ] && say "device busy with $pkg - waiting for it to close"
    sleep 15
  done
  say "WARNING: device still busy after ${polls} polls; proceeding anyway"
}

# Hand-off: close our app and return to the launcher so the next inspector
# sees a free device. Runs at the end of every sweep, pass or fail.
handoff_close() {
  adb shell am force-stop "$PKG" >/dev/null 2>&1 < /dev/null || true
  adb shell input keyevent 3 < /dev/null || true   # HOME
  sleep 3
  say "app closed; device handed off (foreground: $(foreground_pkg))"
}

# Restart to a known state: onboarding is already seen, so this lands on home.
go_home() {
  dismiss_overlays
  adb shell input keyevent 4 < /dev/null || true
  adb shell am force-stop "$PKG" >/dev/null 2>&1 < /dev/null || true
  adb shell input keyevent 4 < /dev/null || true
  adb shell am start -n "$PKG/.MainActivity" -f 0x10008000 >/dev/null 2>&1 < /dev/null || true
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
  for i in 1 2 3 4 5 6 7 8 9 10; do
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
    if grep -q 'content-desc="Editor"' "$OUT/_state.xml" 2>/dev/null; then
      # Relaunch restored the editor (saved task state on the physical
      # device). Use the editor's own Back button - the system BACK key
      # exits the app to the launcher instead.
      tap_desc "$OUT/_state.xml" "Back" || adb shell input keyevent 4 < /dev/null || true
      sleep 3
      continue
    fi
    if grep -q 'com.android.launcher' "$OUT/_state.xml" 2>/dev/null; then
      adb shell am start -n "$PKG/.MainActivity" -f 0x10008000 >/dev/null 2>&1 < /dev/null || true
      sleep 8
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
# A tile found with its centre below y=1330 sits under the floating bottom
# nav pill (top edge ~1414 on the 1604px screen): tapping there hits the pill
# or a nav icon instead of the tile - this is what sent "Upscale true" to the
# Batch tab and "Upscale crisp" to Settings. Nudge the list up and look again.
open_tile() {
  local tag="$1" label="$2" i xy
  for i in 0 1 2 3 4 5 6 7; do
    dump "$tag-home-$i"
    if xy=$(where_desc "$OUT/$tag-home-$i.xml" "$label" 2>/dev/null) && [ -n "$xy" ]; then
      local ty
      ty=$(echo "$xy" | awk '{print $2}')
      if [ "$ty" -lt 1330 ]; then
        say "  tapped '$label' (scroll $i, y=$ty)"
        # shellcheck disable=SC2086
        adb shell input tap $xy
        return 0
      fi
      say "  '$label' at y=$ty is under the nav pill; nudging up"
      adb shell input swipe 360 1100 360 780 300 < /dev/null
      sleep 2
      continue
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
  local keep="$1"
  adb shell "rm -f $PIC/*.png $PIC/*.jpg $PIC/*.jpeg" >/dev/null 2>&1 < /dev/null || true
  adb shell content delete --uri content://media/external/images/media \
    --where "relative_path like 'Pictures/pcm%'" >/dev/null 2>&1 < /dev/null || true
  adb push "$FIXTURES_DIR/$keep" "$PIC/$keep" >/dev/null 2>&1 || true
  # MediaStore takes DATE_TAKEN from the file mtime, and adb push preserves
  # the source mtime - a fixture pushed from an old checkout sorts deep in
  # the grid on a real gallery. Touch it to now so it is the newest photo,
  # which also makes its picker caption ("Photo taken on ...") predictable:
  # match that caption instead of trusting grid position.
  adb shell touch "$PIC/$keep" < /dev/null || true
  # API 34 still honours the scan intent from the shell uid, and the volume scan
  # is the belt to that brace: the picker reads MediaStore, and MediaProvider
  # indexes on its own schedule.
  adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE \
    -d "file://$PIC/$keep" >/dev/null 2>&1 < /dev/null || true
  adb shell content call --uri content://media/ --method scan_volume \
    --arg external_primary >/dev/null 2>&1 < /dev/null || true
  sleep 3
  # Caption the picker will show for this fixture, e.g. "Dec 9, 2026 20:37".
  # Derived from the touched file's own mtime, not the wall clock after the
  # scan: at a minute boundary the two disagree, the match misses, and the
  # first-cell fallback on a real gallery selects a stranger's photo (seen on
  # the physical device - portrait blur ran on a personal screenshot).
  local epoch mon day hh mm names stat_t
  names=(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)
  epoch=$(adb shell stat -c %Y "$PIC/$keep" < /dev/null 2>/dev/null | tr -d '\r')
  if [ -n "${epoch:-}" ]; then
    stat_t=$(date -d "@$epoch" "+%m %d %H %M %Y" 2>/dev/null || true)
    read -r mon day hh mm yyyy <<< "$stat_t"
    if [ -n "${mon:-}" ]; then
      printf '%s %s, %s %s:%s\n' "${names[$((10#$mon - 1))]}" "$((10#$day))" "$yyyy" "$hh" "$mm" > "$OUT/.fixture_when"
    fi
  fi
}

pick() {
  local tag="$1" fixture="$2" xy i needle=""
  # Wait for the picker window itself. A fixed sleep after the tile tap races
  # the picker opening; a dump taken too early shows the home screen, and the
  # old name match then tapped "ProductChat Studio" (needle "product").
  for i in 1 2 3 4 5 6 7 8; do
    dump "$tag-picker"
    grep -qE 'providers.media.module|photopicker' "$OUT/$tag-picker.xml" 2>/dev/null && break
    sleep 2
  done
  snap "$tag-picker"
  [ -f "$OUT/.fixture_when" ] && needle=$(cat "$OUT/.fixture_when")
  if [ -n "$needle" ] && xy=$(where_desc "$OUT/$tag-picker.xml" "$needle"); then
    say "  picker: timestamp match ($needle)"
    # shellcheck disable=SC2086
    adb shell input tap $xy
  elif xy=$(where_first_tile "$OUT/$tag-picker.xml"); then
    say "  picker: first cell"
    # shellcheck disable=SC2086
    adb shell input tap $xy
  else
    say "  picker: nothing selectable"
    return 1
  fi
  # Some OEM pickers (ColorOS-over-AOSP photopicker) are multi-select: tapping
  # a cell only checks it and waits for Done. Single-select pickers close on
  # tap and this dump shows the app instead - no Done, no tap, no harm.
  sleep 2
  dump "$tag-picker2"
  if grep -qE 'providers.media.module|photopicker' "$OUT/$tag-picker2.xml" 2>/dev/null \
     && grep -q '"Done"' "$OUT/$tag-picker2.xml" 2>/dev/null; then
    say "  picker: confirming with Done"
    tap_desc "$OUT/$tag-picker2.xml" "Done" || true
  fi
  return 0
}

# Poll until a label is on screen. Used to wait for a result instead of a fixed
# sleep: the emulator's speed varies by model and by first-run initialisation,
# and a fixed sleep either wastes minutes or captures a spinner.
wait_label() {
  local tag="$1" needle="$2" limit="${3:-120}" i=0
  while [ "$i" -lt "$limit" ]; do
    dump "$tag-wait"
    if where_desc "$OUT/$tag-wait.xml" "$needle" >/dev/null 2>&1; then
      say "  '$needle' appeared after ${i}s"
      return 0
    fi
    sleep 3
    i=$((i + 3))
  done
  say "  '$needle' not seen within ${limit}s"
  return 1
}

# The editor is what every operation lands on, and it is recognisable by the
# Done button. Anything else at the deadline is captured as-is for triage.
# Early exit: if the home screen is back and the "Working..." dialog is gone,
# the operation already ended (usually with an error snackbar) - waiting out
# the full ceiling just burns minutes. Two consecutive such polls are required
# so the brief moment between the picker closing and the dialog appearing does
# not count.
wait_result() {
  local tag="$1" limit="${2:-120}" i=0 streak=0
  while [ "$i" -lt "$limit" ]; do
    dump "$tag-wait"
    if where_desc "$OUT/$tag-wait.xml" "Done" >/dev/null 2>&1 \
       && where_desc "$OUT/$tag-wait.xml" "Reset" >/dev/null 2>&1; then
      # Both: the picker's own Done bar (multi-select OEM pickers) has no
      # Reset; the editor has both. Done alone false-positived on the phone.
      say "  editor appeared after ${i}s"
      return 0
    fi
    if { grep -q 'content-desc="Quick Actions"' "$OUT/$tag-wait.xml" 2>/dev/null \
       || grep -q 'content-desc="Model packs"' "$OUT/$tag-wait.xml" 2>/dev/null; } \
       && ! grep -q 'Working' "$OUT/$tag-wait.xml" 2>/dev/null; then
      streak=$((streak + 1))
      if [ "$streak" -ge 2 ]; then
        say "  back home without editor after ${i}s (operation ended)"
        return 1
      fi
    else
      streak=0
    fi
    sleep 3
    i=$((i + 3))
  done
  say "  editor not seen within ${limit}s"
  return 1
}

# Like where_desc, but only matches a node that is actually enabled. Used to
# tell "the Apply button exists" from "the Apply button will do something",
# which is the difference between a tap that runs the operation and a tap that
# is silently ignored while a model is still loading.
where_desc_enabled() {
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
    if 'enabled="true"' not in tag:
        continue
    b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', tag)
    if b:
        x1, y1, x2, y2 = (int(v) for v in b.groups())
        print((x1 + x2) // 2, (y1 + y2) // 2)
        sys.exit(0)
sys.exit(1)
PY
}

wait_enabled() {
  local tag="$1" needle="$2" limit="${3:-120}" i=0
  while [ "$i" -lt "$limit" ]; do
    dump "$tag-wait"
    if where_desc_enabled "$OUT/$tag-wait.xml" "$needle" >/dev/null 2>&1; then
      say "  '$needle' enabled after ${i}s"
      return 0
    fi
    sleep 3
    i=$((i + 3))
  done
  say "  '$needle' never became enabled (${limit}s)"
  return 1
}

# ------------------------------------------------------------------------
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done' < /dev/null
say "booted"

# One-inspector rule: never start on a device another session is driving.
wait_device_free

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

# The harness drives the app by package name. If that name is wrong every
# subsequent `am start` fails silently, `ensure_home` times out, each feature
# records its own `-NO-HOME` capture, and the sweep still exits 0 - measured
# Dec 2026: PKG was com.productchat.studio while the app installs as
# com.productchat.aiphotostudio, so an entire 8-group matrix went green having
# opened nothing.
#
# Read the id off the installed APK instead of trusting the constant, and fail
# loudly on a mismatch before any feature runs.
installed_pkg=$(adb shell pm list packages 2>/dev/null < /dev/null \
  | tr -d '\r' | sed 's/^package://' | grep -F 'productchat' | head -1)
if [ -z "$installed_pkg" ]; then
  say "FAIL: no productchat package installed by $apk"
  exit 1
fi
if [ "$installed_pkg" != "$PKG" ]; then
  say "FAIL: harness drives '$PKG' but the APK installs as '$installed_pkg'"
  exit 1
fi
say "package confirmed: $PKG"

if [ "${STAGE_MODELS:-1}" = "0" ]; then
  # Deliberately empty model directory: this is the state a released build
  # actually ships in (0 of 19 packs), and it is the only way to exercise the
  # just-in-time install in OperationGate from CI. Staging is skipped rather
  # than deleted afterwards so the app's own download path is the one under
  # test, and nothing can be satisfied from a pushed file.
  say "STAGE_MODELS=0: starting with no model packs, install path will be exercised"
elif [ ! -d "$MODELS_DIR" ]; then
  say "FAIL: MODELS_DIR '$MODELS_DIR' does not exist but STAGE_MODELS=${STAGE_MODELS:-1}"
  exit 1
elif [ -z "$(ls -A "$MODELS_DIR" 2>/dev/null)" ]; then
  # A silent skip here is how an empty ci-models directory (the matrix
  # `stage_models == '0'` condition bug) let every group run with 0 models
  # downloaded into the app while the log claimed nothing was wrong. Only the
  # explicit STAGE_MODELS=0 group may start empty.
  say "FAIL: MODELS_DIR '$MODELS_DIR' is empty (set STAGE_MODELS=0 only for the empty group)"
  exit 1
else
  expected=$(ls -A "$MODELS_DIR" 2>/dev/null | wc -l | tr -d ' ')
  adb shell rm -rf /data/local/tmp/mm < /dev/null 2>/dev/null || true
  adb shell mkdir -p /data/local/tmp/mm < /dev/null
  adb push "$MODELS_DIR"/. /data/local/tmp/mm/ </dev/null >/dev/null 2>&1 || true
  # /data/local/tmp is 0711 shell:shell: the app uid can traverse it but cannot
  # LIST it, so a `cp /data/local/tmp/mm/*` from run-as fails on the glob. Make
  # the staging dir world-readable and the copy works.
  adb shell chmod -R a+rX /data/local/tmp/mm < /dev/null || true
  adb shell "run-as $PKG sh -c 'mkdir -p files/models && cp -f /data/local/tmp/mm/* files/models/'" < /dev/null || true
  staged=$(adb shell ls /data/local/tmp/mm 2>/dev/null < /dev/null | tr -d '\r' | wc -l | tr -d ' ')
  in_app=$(adb shell run-as "$PKG" ls files/models 2>/dev/null < /dev/null | tr -d '\r' | wc -l | tr -d ' ')
  say "models on stage: $staged, in app: $in_app (source $expected)"
  if [ "$staged" -lt "$expected" ] || [ "$in_app" -lt "$expected" ]; then
    say "FAIL: model staging incomplete (source $expected, on device $staged, in app $in_app)"
    exit 1
  fi
fi

if [ "${STAGE_MODELS:-1}" = "0" ]; then
  # Prove the app really starts empty, so a green run cannot be explained by a
  # leftover pack from an earlier install -r on this AVD image.
  adb shell "run-as $PKG sh -c 'rm -rf files/models'" < /dev/null 2>/dev/null || true
  present=$(adb shell run-as "$PKG" ls files/models 2>/dev/null < /dev/null | wc -l)
  say "model files present after clean: $present (expected 0)"
  if [ "$present" -ne 0 ]; then
    say "FAIL: could not clear the model directory, install path would not be tested"
    exit 1
  fi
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

# Continuous filtered native log. A per-feature `logcat -d` at the end of a
# 300s wait only sees the last seconds of a very noisy ring buffer - the
# BiRefNet failure line aged out twice this way. Capturing the channels'
# own tags from here to the end of the sweep keeps every failure line.
adb logcat -c < /dev/null >/dev/null 2>&1 || true
adb logcat -s BiRefNetChannel:V LitertChannel:V MODNetChannel:V MIGanChannel:V MagicTouchChannel:V SeikaChannel:V AndroidRuntime:E flutter:V \
  < /dev/null > "$OUT/native.logcat.txt" 2>/dev/null &
LOGCAT_PID=$!
say "native log capture started (host pid $LOGCAT_PID)"

# --- feature sweep ------------------------------------------------------
# tag|tile label|fixture|maximum seconds to wait for the editor
# (these are ceilings, not sleeps: wait_result polls and returns as soon as the
# editor appears, so a generous number costs nothing on success and only buys a
# slow model the time it needs on the CPU emulator)
SWEEP="
remove_bg|Remove BG|product.png|90
enhance|Enhance|product.png|120
portrait_blur|Portrait blur|busyportrait.png|120
auto_frame|Auto frame|corner.png|90
shadow|Shadow|cutout.png|120
relight|Relight|product.png|150
white_balance|White balance|dark.png|60
brighten_face|Brighten face|person.png|90
straighten|Straighten|tilted.png|90
fix_angle|Fix angle|persp.png|90
deblur|Deblur|blur.png|600
low_light|Low light|dark.png|90
upscale_true|Upscale true|small.png|240
upscale_crisp|Upscale crisp|small.png|240
read_label|Read label|text_label.png|90
erase_text|Erase text|text_label.png|300
searchable|Searchable image|text_label.png|150
person_cutout|Person cut-out|person.png|240
face_light|Face light|person.png|240
quality|Quality|product.png|90
"

mapfile -t ROWS < <(printf '%s\n' "$SWEEP" | grep -v '^[[:space:]]*$')
say "sweeping ${#ROWS[@]} features"
for row in "${ROWS[@]}"; do
  IFS='|' read -r tag label fixture secs <<< "$row"
  wanted "$tag" || continue
  say "=== $tag ($label) ==="
  # Stage before the picker opens: the picker reads MediaStore once, so a file
  # scanned after it is on screen would not appear in the grid.
  stage_fixture "$fixture"
  go_home
  if ! ensure_home; then snap "$tag-NO-HOME"; continue; fi
  mark_outputs
  if ! open_tile "$tag" "$label"; then
    snap "$tag-NOT-FOUND"
    continue
  fi
  sleep 5
  if ! pick "$tag" "$fixture"; then
    snap "$tag-NO-PICK"
    continue
  fi
  if wait_result "$tag" "$secs"; then
    dismiss_dialogs
    snap "$tag-result"
    dump "$tag-result"
  else
    # The operation never reached the editor. Capturing this as
    # `$tag-result.png` is how three tools reported success while the app sat
    # on the home screen: the gate counts `*-result.png` as driven, so a
    # screenshot of the tool grid was indistinguishable from a finished edit.
    # A distinct name keeps the triage image without claiming a result.
    dismiss_dialogs
    snap "$tag-NO-RESULT"
    dump "$tag-NO-RESULT"
  fi
  pull_new "$tag"
  grab_log "$tag"
done

# --- route-based tools ---------------------------------------------------
# These do not run straight from the picker callback: each opens its own screen
# and needs one or two more taps before the operation starts. Same capture
# contract otherwise.
route_step() {
  local tag="$1" label="$2" fixture="$3" kind="$4" secs="$5"
  wanted "$tag" || return 0
  say "=== $tag ($label) ==="
  stage_fixture "$fixture"
  go_home
  if ! ensure_home; then snap "$tag-NO-HOME"; return 0; fi
  mark_outputs
  if ! open_tile "$tag" "$label"; then snap "$tag-NOT-FOUND"; return 0; fi
  sleep 5
  if ! pick "$tag" "$fixture"; then snap "$tag-NO-PICK"; return 0; fi
  sleep 4

  case "$kind" in
    tapselect)
      # Point at the product, wait for Apply to come alive, then run it.
      adb shell input tap 360 800 < /dev/null || true
      sleep 3
      wait_enabled "$tag-op" "Apply" 15 || true
      dump "$tag-op"; tap_desc "$OUT/$tag-op.xml" "Apply" || true
      ;;
    backdrop)
      # The cut-out runs as the screen opens; Apply is dead until it lands.
      # (MODNet since the tier fix: BiRefNet peaks ~6GB PSS and was LMK-killed
      # on this emulator - see backdrop_screen.dart and the exit-info dumps.)
      wait_enabled "$tag-op" "Apply" "$secs" || true
      dump "$tag-op"; tap_desc "$OUT/$tag-op.xml" "Charcoal" || true
      sleep 1
      dump "$tag-op2"; tap_desc "$OUT/$tag-op2.xml" "Apply" || true
      ;;
    publish)
      wait_label "$tag-op" "Prepare the image" 60 || true
      dump "$tag-op"; tap_desc "$OUT/$tag-op.xml" "Prepare the image" || true
      sleep 6
      ;;
    extend)
      wait_label "$tag-op" "Portrait 4:5" 60 || true
      dump "$tag-op"; tap_desc "$OUT/$tag-op.xml" "Portrait 4:5" || true
      sleep 2
      wait_enabled "$tag-op2" "Apply" 15 || true
      dump "$tag-op2"; tap_desc "$OUT/$tag-op2.xml" "Apply" || true
      ;;
  esac

  # publish verifies in place; the verdict and its button sit below the fold
  # of its ListView and are absent from the semantics dump until scrolled to.
  if [ "$kind" = publish ]; then
    adb shell input swipe 360 1200 360 500 300 < /dev/null || true
    sleep 2
    if wait_label "$tag-final" "Open in editor" "$secs"; then
      dismiss_dialogs
      snap "$tag-result"
      dump "$tag-result"
    else
      dismiss_dialogs
      snap "$tag-NO-RESULT"
      dump "$tag-NO-RESULT"
    fi
  else
    # Same rule as the straight sweep: no editor means no result, and the
    # triage capture must not be able to pass itself off as one.
    if wait_result "$tag" "$secs"; then
      dismiss_dialogs
      snap "$tag-result"
      dump "$tag-result"
    else
      dismiss_dialogs
      snap "$tag-NO-RESULT"
      dump "$tag-NO-RESULT"
    fi
  fi
  pull_new "$tag"
  grab_log "$tag"
}

route_step tap_to_select "Tap to select" product.png tapselect 180
route_step backdrop "Replace background" product.png backdrop 300
route_step publish "Prepare for sale" product.png publish 150
route_step extend "Extend canvas" product.png extend 150

kill "$LOGCAT_PID" 2>/dev/null || true
wait "$LOGCAT_PID" 2>/dev/null || true

handoff_close

# A sweep that drove nothing is not a pass.
#
# Every feature above reports its own failure as a capture (`-NO-HOME`,
# `-NO-PICK`, `-NOT-FOUND`), and `wait_result ... || true` keeps the loop going so
# one bad tool does not hide the rest. The cost of that tolerance was measured Dec
# 2026: a whole 8-group matrix went green while every single capture was the
# launcher, because the app never got past onboarding and the script still exited
# 0. The matrix looked like proof and was not.
#
# The rule is now: at least one feature per group must have reached its result
# screen, AND no capture may be `-NO-HOME`.
#
# `-NO-HOME` is singled out because it never means "this tool is weak" - it
# means the app was not on screen at all when the run started, which is a
# harness or launch failure. `-NO-PICK` and `-NOT-FOUND` are reported but
# tolerated: a relabelled tile or a fixture the picker did not scan is a real
# gap in that one tool's evidence, not a reason to throw away the other six.
DRIVEN=0
for f in "$OUT"/*-result.png; do
  [ -e "$f" ] || continue
  case "$(basename "$f")" in *-result.png) DRIVEN=$((DRIVEN + 1));; esac
done

NOHOME=0
for f in "$OUT"/*-NO-HOME.png; do
  [ -e "$f" ] || continue
  NOHOME=$((NOHOME + 1))
  say "  never opened: $(basename "$f" .png)"
done
for f in "$OUT"/*-NO-PICK.png "$OUT"/*-NOT-FOUND.png; do
  [ -e "$f" ] || continue
  say "  not driven:   $(basename "$f" .png)"
done

# An operation that was picked but never reached the editor. This is the third
# outcome and the one that was invisible: it is not "the tool is weak" (no
# output to judge) and not "the harness failed" (the app ran, the tile opened,
# the photo was chosen) - the run simply never finished. Counted and reported
# per group so a group cannot look green on the strength of the others.
NORESULT=0
for f in "$OUT"/*-NO-RESULT.png; do
  [ -e "$f" ] || continue
  NORESULT=$((NORESULT + 1))
  say "  no result:    $(basename "$f" -NO-RESULT.png)"
done

if [ "$NOHOME" -gt 0 ]; then
  say "FAIL: $NOHOME feature(s) never had the app on screen - harness drove nothing"
  exit 1
fi
if [ "$NORESULT" -gt 0 ]; then
  say "FAIL: $NORESULT feature(s) never reached a result screen"
  exit 1
fi
if [ "$DRIVEN" -eq 0 ]; then
  say "FAIL: no feature reached a result screen - nothing was verified"
  exit 1
fi
say "sweep complete: $DRIVEN feature result screen(s) captured"

# --- Free-tier assertions ------------------------------------------------
# The billing bypass is OFF in this build, so the operation had to spend one of
# the monthly allowance and the file it produced had to be branded. Without
# these two checks the group proves only that Remove BG still runs - which is
# what every other group already proves on the Pro path.
if [ "${FREE_TIER:-0}" = "1" ]; then
  FAILED=0

  # `_settle` deletes the raw output once the watermark replaced it, so the
  # only picture a Free user is left with carries the suffix. A build that
  # skipped the branding leaves a plain output file here.
  branded=$(find "$OUT" -type f -name '*_free_watermarked_*' 2>/dev/null | head -3)
  if [ -z "$branded" ]; then
    say "FAIL(free): no watermarked output was written - the Free tier was not charged or not branded"
    FAILED=1
  else
    for f in $branded; do say "  branded output: $(basename "$f")"; done
  fi

  # The allowance is the other half of the Free contract. It is stored by
  # shared_preferences as `flutter.free_quota_used`; a zero after a successful
  # operation means the operation was free, which is exactly the bug the bypass
  # used to hide.
  prefs=$(adb shell run-as "$PKG" cat shared_prefs/FlutterSharedPreferences.xml 2>/dev/null < /dev/null | tr -d '\r')
  used=$(printf '%s' "$prefs" | sed -n 's/.*name="flutter\.free_quota_used" value="\([0-9]*\)".*/\1/p' | head -1)
  say "  free_quota_used after sweep: ${used:-unreadable}"
  if [ -z "${used:-}" ]; then
    say "FAIL(free): could not read the allowance, so the charge is unproven"
    FAILED=1
  elif [ "$used" -lt 1 ]; then
    say "FAIL(free): the allowance is untouched - a Free operation was not charged"
    FAILED=1
  fi

  if [ "$FAILED" -ne 0 ]; then exit 1; fi
  say "free tier verified: branded output and a spent allowance"
fi
# NOTE: this workflow needs the repo PUBLIC (or paid Actions minutes) - a private repo on the free plan fails every job at billing before starting.
# tap_to_select now unzips via a manual LFH walk (see MagicTouchChannel) - this run verifies it end-to-end.
# person_cutout compositing moved to a background isolate (ANR fix) - this run verifies it.
# Retry of the portrait ANR isolate build (previous attempt hit Maven Central 429).
# brighten_faces pixel lift moved to a background isolate (ANR fix) - this run verifies it.
# straighten sign + MODNet degenerate-alpha fallback - this run verifies both.
# Repo public again for Actions minutes while the straighten/alpha-fallback verification runs.
# fast tier now runs U2Netp first (MODNet degenerate on products) - this run verifies the chain.
# U2Netp fast-tier integration build - verifies alpha fallback chain end-to-end.
# Weak-items round 2: natural-condition fixtures (real motion blur, night
# market, busy-background portrait, seated woman with visible limbs) and a
# U2Netp-produced cutout.png for shadow - verifies restore/text/adjust groups
# plus the re-fixtured portrait tools. portrait_blur now runs on the busy
# portrait, white_balance on the mixed-light night market.
# Retry: previous matrix build died on Maven Central 429 (kotlin-stdlib pom), not code.
# Phone-verification build: weak-items set reruns on the physical ARM phone last (deblur CPU-retry + tiled erase + MODNet person chain).
# Deblur now runs ONNX NAFNet tiles (~4-5s/tile on the emulator CPU):
# the 150s editor ceiling cut it before the result was written, so the
# ceiling is 420s. A lone in-flight scratch tile may appear in the pull;
# treat *_sharp_* as the real output.
# Retry: matrix build hit Maven 429 again (kotlin-stdlib pom via portal fallback).
# Retry: run16 build died on dependency fetch (429 window).
