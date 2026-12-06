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

## Regressions fixed on 2026-12-06 — these need proof, not a glance

Three defects made a model run and then throw its output away. Each one still
"worked" from the UI: a button returned, a file was written, no error appeared.
So the pass criteria below are about **what the pixels prove**, and each has a
deliberately chosen fixture where the broken behaviour and the fixed behaviour
look different.

### 8. Portrait blur must blur by distance, not by brightness

The bridge was returning the source photo instead of the depth map, so the
"depth" was the photo's red channel. On a bright subject against a bright
background the broken version and the fixed version both look blurred, which is
why this needs the right fixture.

- **Fixture**: a light object at the front, a dark object behind it, both
  against the same wall. Brightness and distance must disagree.
- **Pass**: the front object stays sharp and the wall behind it blurs, even
  where the wall is brighter than the object.
- **Fail (the old bug)**: the bright wall stays sharp and the darker object
  blurs, or sharpness follows brightness anywhere in the frame.
- **Also check**: `focusShift` positive must make **more** of the photo sharp.
  Before the fix the direction was inverted, so this is a one-glance test of the
  sign.
- Evidence: before/after of the same fixture; the blurred output pulled to the
  host so it can be inspected at full size.

### 9. Auto frame must actually move the crop

Under the old code the saliency map arrived as pure white, so the attention grid
was uniform and `computeFrame` returned the **centre** crop for every input.

- **Fixture**: a small object in the top-left corner of an otherwise empty
  frame, and a second photo with it in the bottom-right.
- **Pass**: the two crops differ, and each is centred on its object.
- **Fail (the old bug)**: both crops are identical, or both are the centre of
  the frame. This is the single clearest signal that saliency is being read.
- **Also check**: a uniform, featureless photo must **refuse** rather than crop
  - that is the documented correct answer.
- Evidence: both crops side by side; they must not be pixel-identical.

### 10. The dead artifact is gone

`hair_segmenter.tflite` was removed from the catalogue.

- **Pass**: Pack B totals 780KB less than before, and the Models screen lists no
  "Hair detail" entry.
- **Fail**: the entry is still listed, or the pack size is unchanged (a stale
  download index).
- Evidence: screenshot of the Models screen for Pack B.

### 11. Single-channel maps survive the bridge

This is the general form of 8 and 9, and it is worth one direct check because
the failure is silent by construction: the file is a valid PNG of the right
size.

- **Pass**: pull the intermediate map for any map-producing operation (depth,
  saliency) and confirm it is a **greyscale gradient**, not a copy of the photo
  and not a flat white/black field.
- **Fail**: the pulled map looks like the original photo - that means the map
  was composited onto the source instead of returned.
- Evidence: the pulled map image itself.

## Evidence to collect

- `adb exec-out screencap -p > shot_N.png` per operation
- `adb logcat -d | findstr -i "productchat fatal exception"` after each run
- Pull outputs: `adb pull /sdcard/Android/data/<pkg>/files/...`

## Close-out

`adb shell am force-stop <package>` — this is the hand-off for the next
inspector. Do this even if the run failed.
