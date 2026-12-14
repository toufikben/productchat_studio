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
| deblur | subtle on mild synthetic blur | **Emulator-only garbage; phone/desktop sane** | Emulator x86_64 LiteRT returns confetti tiles (GPU SwiftShader *and* CPU). Same file/preprocessing: desktop ai-edge-litert MAD 0.4–2.5 (sane), physical ARM phone output sane (old pair). Classified ENVIRONMENT (LiteRT x86_64 kernel bug), not app code. Tile-sanity CPU-retry guard kept as safety. Final check on phone with natural blur fixture. |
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

Phone (ARM) verification of the weak set is the final step
(deblur natural-blur, tiled erase, MODNet person cut-out, shadow,
portrait_blur, low_light, white_balance, brighten_face, face_light) —
pending device availability at time of writing.
