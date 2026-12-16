# Weak-items round 2 — verdicts (Dec 2026)

Method (same as round 1): GitHub Actions emulator matrix first
(`emulator-matrix.yml`, real photographs), fix root cause, re-verify,
replace the model only on measured evidence, physical phone last.
Natural-condition fixtures replaced locally-derived ones:
`blur.png` = real motion-blur light trails (Wikimedia DZ6 2612),
`dark.png` = night market (DFC 1946), `person.png` = seated tourist
woman with visible hands/arms/legs (A tourist woman portrait),
`busyportrait.png` = fishmonger on busy market background (CC0),
`cutout.png` = the app's own U2Netp output.

| Tool | Was | Verdict now | Evidence |
|---|---|---|---|
| shadow | FAIL (degenerate, invisible shadow) | **FIXED** | Geometry bug: deposits at `y+dy·f`, `dy=30px < span` ⇒ shadow could never land below the base. Now projected onto the ground plane (`bottomY + dy·span·f`). Matrix 49260732938: soft ground shadow renders; qa_pairs PASS (was FAIL). |
| deblur | subtle on mild synthetic blur | **FIXED (model runtime swap)** | Android LiteRT 2.4.1 explodes on dark HDR tiles (confetti mosaic) on GPU *and* CPU, ARM phone *and* x86_64 emulator, while the same weights are sane under desktop LiteRT (MAD 0.4–2.5) and the current phone build reproduces the Dec-12 low-contrast output byte-for-byte — content-triggered kernel numerics, no code regression. Deblur now runs the ONNX form of the same weights (ORT CPU fp32 kernels): verified sane on the night fixture on emulator (matrix 49373607773) and pixel-identical on the physical phone (MAD 0.0 vs emulator). Effect on the light-trail fixture is subtle (static scene already in focus; MAD vs input 0.36); on Gaussian-blur product photos the sharpening measured +62% gradient energy (Dec 12). MAD tile guard with source-tile fallback retained. |
| low_light | CPGA tile seams | **Improved** | Overlap 32→64px: seams mostly gone on night-market photo (matrix 49260732938). |
| erase_text | MI-GAN whole-frame smear | **Improved, still limited** | Tiled 512px native-res MI-GAN (desktop A/B + matrix 49268148008): plain areas clean blank; dense ruled tables still smudge (MI-GAN limit). LaMa tested (bands): cleaner tables but 208MB + ~68s/tile desktop CPU ⇒ rejected on size/runtime evidence. |
| person_cutout | selfie mask fades limbs/hands | **FIXED (model swap)** | MODNet (already in catalogue) now first, selfie fallback on degenerate alpha. Desktop A/B + emulator: hands/legs fully opaque (matrix 49260732938). |
| portrait_blur | subtle (flat bg fixture) | **Verified working** | On busy-background fishmonger: background blur obvious, face sharp. Fixture problem, not tool problem. |
| white_balance | WARN no-op on neutral fixture | **Verified working** | On mixed-light night market: changed share 0.09% → 15.6%, cast reduced. |
| brighten_face / face_light | subtle diffs | **Verified-subtle** | Sunny tourist face is already lit and small in frame; gains are small and correct (diff 3.3 / 1.6). No change. |
| auto_frame | left bias on corner fixture | **Known limitation, unchanged** | Crop follows saliency; cap can clip when subject touches frame edge in source. Left bias documented by-design on the synthetic corner fixture. |
| enhance | very subtle | **Weak by design** | 2× cubic + unsharp only; overlaps upscale tools. Kept as the fast tile; EDSR/RealESRGAN are the quality paths. |
| publish | WARN subtle | **By design** | Verdict in-place, pixels unchanged; file verified by harness scroll-to-verdict. |

Also fixed en route (found by this round, all verified on emulator):
- Maven Central 429 killing CI builds → Google mirror + build retry.
- `gpuOptions` set on CPU sessions made every LiteRT CPU compile for
  accurate-precision graphs throw (CPU fallback was silently broken).
- Harness NO-HOME losses (portrait/adjust groups): regenerating Pixel
  Launcher ANR dialog → dismiss now taps "Close app" on 2nd strike.

Phone (ARM) verification of the weak set completed last (build
1e06dd9 for eight tools; deblur on the ONNX build 2638b21): all nine
tools produced sane outputs on the physical device, and the staged
`_incoming` pairs for those tools are the phone captures. One
mid-run collision with another inspector's app (Rafiq, then KidGuard)
was handled per the one-inspector rule — our sweep stopped/withheld
taps and resumed only after the device was free; the other sessions
were not touched. Deblur's phone output was written before the first
collision and pulled afterwards (pixel-identical to the emulator
ONNX output, MAD 0.0).

## Round 3 (owner-requested improvements, Dec 2026)

Same method: emulator matrix first, phone last. Subject change:
`person.png` is now a schoolboy (CC BY-SA, Wikimedia) instead of
reusing the tourist woman for every people tool.

| Tool | Finding | Fix (improve, not replace — except where noted) | Verified |
|---|---|---|---|
| shadow | Ground shadow faint (band alpha 38.6/255) | Intensity 0.35→0.5, natural ground reach 0.06→0.085·height, softer penumbra. Band now 60.8, share>20 97.7% | Emulator + phone |
| brighten_face | Face lift +4/255 (double attenuation: gamma × amount again) AND bright spots from false YuNet boxes | Blend by weight only (gamma encodes amount), default 0.35→0.5; root cause of spots: `_decode` stride-window grouping misread head-major buffers → legacy garbage boxes. Head-major pattern now decoded explicitly (desktop: exactly 1 face, 0.863). Score filter kept as belt | Emulator: wall Δ0.0, face +11.7; phone: face +11.8, wall +0.0 |
| straighten | 8.8° fixture came out at −23.7° (worse) | Sign: pin copyRotate positive = clockwise (package source) → apply +corrected. Aspect: un-stretch direction now depends on dominant axis (`dominantVertical` on FrameGeometry) — vertical-dominant photos were over-rotated ~1/aspect². Residual after: −1.1° (phone, Hough interior) | Emulator + phone |
| deblur | ONNX 1-pass effect subtle (+0.8% gradient energy on night fixture) | Two passes + unsharp(0.5, r2) on assembled image: +43% gradient energy (emulator & phone identical metrics). Also fixed latent bug: image pkg `gaussianBlur` mutates in place, so `_unsharp` returned the blurred source (same bug in Enhance's sharpen — clone before blur in both) | Emulator + phone |

Also fixed en route: Maven 429 retry handling (mirror + build retry
already in place; one more 429 window needed a plain retry).

All 24 tools: qa_pairs 0 FAIL, 1 WARN (publish, by design).
Desktop delivery consolidated to `ProductChat-FINAL\` (old packages
deleted at owner request; other projects' folders untouched).

## Round 4 (owner: "same problem, no change" — Dec 2026)

The owner could not SEE effects on deblur/searchable/read_label/
enhance pairs. Each expectation made explicit and verified:

| Tool | What should happen (now verifiable in FINAL) | Round-4 state |
|---|---|---|
| deblur | Blurry photo → covered text/lines visibly crisper | Unsharp 0.5→1.0 on the 2-pass output: gradient energy +43% → **+81%** (night fixture, emulator & phone identical). Caveat: the fixture's dominant blur is light trails (motion smear) which no deblur can undo; on Gaussian-blur product photos the gain is +62%. Re-fetch of a natural blurry-text photo was blocked by Wikimedia 429 at the time |
| searchable | Pixels UNCHANGED; OCR text embedded INSIDE the PNG (iTXt Description) so the image is findable by text search | By design invisible — now provable: `embedded_text.txt` next to the pair (867 chars extracted from the phone output's own metadata chunk) |
| read_label | Pixels unchanged; OCR text shown in app + saved `.txt` | By design — now provable: `ocr_text.txt` (the app's own output file) sits beside the pair |
| shadow | Soft ground shadow under the product | Intensity 0.65, reach 0.11: ground band alpha 60.8 → **78.9**, share>20 98.3% (phone) |
| enhance | 2× size + sharpening | The clone fix (round 3) only now takes effect in this build: output is 2378×3600 with +9.5% centre gradient energy at native-equal scale (before: sharpening silently blurred). A 2× cubic upscale cannot invent detail — EDSR/RealESRGAN remain the quality paths |

Matrix text group now also covers read_label + searchable
(round 4). qa_pairs: 0 FAIL, 1 WARN (publish, by design).
