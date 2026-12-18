# Round 5 — emulator matrix verdicts

Run `50241699800` on commit `7e08bb4`. 8 groups × 26 tool runs, all green,
all artifacts real app captures.

Round 4's matrix (`50231159054`) reported green while never launching the
app: the harness still used `PKG=com.productchat.studio`, a package that has
never existed. Every `am start` failed, every capture was the launcher, and
the script exited 0 regardless. That run's evidence was discarded. `7e08bb4`
fixed the id, added a post-install package readback guard, and made any
`-NO-HOME` capture fail its group.

## What each tool actually produced

`pixels` is the fraction of the frame that changed by more than 8/255 per
channel. A low number is not automatically a defect — see the note column.

| tool | out | pixels | note |
|---|---|---|---|
| auto_frame | 752×752 | 72.1% | crops to square, subject centred |
| enhance | 2378×3600 | 1.9% | 2× upscale then restore (NAFNet) |
| portrait_blur | 1400×960 | 21.0% | depth-guided background blur |
| publish | 1189×1800 | 0.0% | **by design** — JPEG re-encode, max diff 13 |
| white_balance | 1400×933 | 18.9% | neutralises cast |
| backdrop | 1189×1800 | 73.1% | opaque composite, centre std 68.2 |
| remove_bg | 1189×1800 | 71.3% | real matte, 65.6% clear |
| fix_angle | 846×1213 | 76.2% | perspective corrected, aspect un-stretched |
| straighten | 1415×1940 | 62.5% | `+corrected` output |
| brighten_face | 1050×1400 | 5.3% | spatial-weight blend only |
| face_light | 1050×1400 | 7.2% | portrait relight |
| person_cutout | 1050×1400 | 64.4% | MODNet matte, 64.3% clear |
| extend | 819×1024 | 35.4% | padded canvas + inpaint |
| quality | 1189×1800 | 0.0% | **by design** — scores in `EditResult.metadata`, not the file |
| read_label | .txt | — | 895 chars of real OCR |
| relight | 1189×1800 | 96.8% | depth-conditioned |
| searchable | 1350×1800 | 0.0% | **by design** — pixels unchanged, text in PNG `iTXt` (verified, 1301 B) |
| deblur | 1400×931 | 24.4% | NAFNet + 2 passes + unsharp |
| low_light | 1400×933 | 97.9% | |
| shadow | 1189×1800 | 0.3% | **by design** — alpha-carried; RGB max diff 252 at the contact edge |
| upscale_crisp | 1188×1800 | 10.8% | 4.0× from 297×450 |
| upscale_true | 1188×1800 | 5.3% | 4.0× from 297×450 |
| erase_text | 1350×1800 | 32.8% | LaMa-style inpaint |
| tap_to_select | 1189×1800 | 0.0% | **by design** — alpha-only edit; TL alpha 0, centre 255 |

## The four zero-pixel tools

`publish`, `quality`, `searchable`, `shadow` and `tap_to_select` all report
~0% pixel change. None of them is a silent no-op:

- **publish** writes a JPEG. Max absolute channel diff is 13, i.e. re-encode
  noise, and the container changed.
- **searchable** writes the recognised text into a PNG `iTXt` chunk
  (`Description`, 1301 bytes). Confirmed by reading the chunk directly.
- **quality** re-encodes the photo and returns NIMA scores on
  `EditResult.metadata`. `quality_engine.dart` explains that the scores
  deliberately travel on the result rather than in the file.
- **shadow** and **tap_to_select** carry the edit in the alpha channel only.

These are legitimate. A pixel-diff gate alone would have called all five
failures, which is why `tool/qa_pairs.py` special-cases each one.

## Gate added this round

`qa_pairs.py` had no rule for a cut-out that separates nothing. It now fails
`remove_bg`, `person_cutout` and `tap_to_select` when ≥98% of the result is
opaque and under 1% is clear — the same band as `alphaIsUncut()` in
`lib/services/output_paths.dart`.

Verified three ways:

| case | result |
|---|---|
| synthetic uncut matte (fully opaque RGBA) | FAIL — `uncut matte: subject never separated` |
| real U2Net matte from this run (65.9% clear) | PASS |
| opaque `enhance` result (legitimately 100% opaque) | PASS — not a cut-out op |

Against the live evidence set: `0 FAIL, 1 WARN` (the WARN is `publish`, whose
subtle diff is the JPEG re-encode documented above).

## Still open

- **D1 on device.** The emulator proves the fix compiles and that a real
  matte is produced when packs are present. It does not exercise the
  just-in-time install path, because the CI sweep stages
  `ci-models/` onto the device before any feature runs. The empty-model-state
  path still needs one pass on the phone.
- **Model state cannot be cleared from adb** on the Play build:
  `pm clear` is refused (not our package as shell) and `run-as` is
  unavailable on a release-signed install. The path must be driven through
  the in-app model screen.
