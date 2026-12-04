# Device verification plan — build e2e4546+ (2026-12-04)

One inspector at a time. Close the app when done.

## Pre-flight (do before touching the device)

1. `adb devices` returns the target. If a foreign app is in the foreground,
   **wait** for it to close — closure is the hand-off signal. Never kill a
   background service you do not own, especially a location/presence service.
2. Install: `adb install -r app-debug.apk`
3. Prepare fixtures on the device before launch:
   - **Warm-lit product**: white shirt / paper under a tungsten bulb.
   - **Top-lit face**: portrait, forehead bright, eyes shadowed.
   - **Label**: Arabic + Latin text on packaging.
   - **Angled document**: paper on a desk, shot off-axis.
   - **Soft photo**: slight motion blur, dim room.

## What each tool must prove

### 1. Brighten face (`EditOp.faceBrighten`, YuNet)
- **Pass**: face brightens, background unchanged, no visible circle edge.
- **Refusal**: a product-only photo returns "No face was found in this photo."
  This is the *correct* answer, not a bug.
- **Watch for**: whole-image brightening (detector found nothing but code
  proceeded anyway), or a hard circular seam (falloff radius too small).
- Evidence: before/after screenshots.

### 2. White balance (`EditOp.autoWhiteBalance`)
- Warm-lit fixture must lose the yellow cast.
- A saturated red dress must return "colours already look correct" — the
  saturation gate working, not a failure.

### 3. Read label (`EditOp.readLabel`, PP-OCRv5)
- Arabic + Latin must both come out. If Arabic is mojibake, the dictionary
  index mapping is off.
- Evidence: screenshot of the text result + the `.txt` via `adb pull`.

### 4. Straighten / Fix angle (M-LSD)
- Angled document must straighten; the fence-post case must NOT rotate a
  quarter turn.

### 5. Quality (NIMA ×2)
- Score must be plausible (1–10). A deliberately terrible photo must score low.

### 6. Auto frame (UniSal)
- Subject must stay in frame; a uniform/busy frame must refuse rather than crop.

### 7. Deblur / Low light (NAFNet), Upscale (EDSR / ESRGAN)
- Tile seams must be invisible. Check a flat wall region.

## Evidence to collect

- `adb exec-out screencap -p > shot_N.png` per operation
- `adb logcat -d | findstr -i "productchat fatal exception"` after each run
- Pull outputs: `adb pull /sdcard/Android/data/<pkg>/files/...`

## Close-out

`adb shell am force-stop <package>` — this is the hand-off for the next
inspector. Do this even if the run failed.
