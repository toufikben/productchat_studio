# Device evidence — before / after

Every folder is one feature, checked on the physical device `IR7X5DJ7KZGEHMS8`.
Each holds the exact bytes the app read and the exact bytes it wrote, pulled from
the app's own cache with `adb exec-out … cat`, so they are the real artifacts and
not screenshots of them.

The ad video needs these pairs, so the naming is deliberately mechanical:

```
<feature>/
  meta.json     tool, model, artifact, verdict, measured numbers
  before.png    what went in
  after.png     what came out
```

`meta.json` carries the **tool** (the button the user pressed) and the **model**
(the artifact that did the work) separately, because the two are not the same
thing and a promo frame has to name the result, not the file.

The input fixtures are reused deliberately across features so a viewer can see
that the same photo produces different, correct results: `fixture_product.png` is
a product on a table for background removal and portrait blur, and
`fixture_corner.png` is the same idea with the subject jammed into the top-left
corner for auto frame. A crop that worked would be obvious on that one; a crop
that ignored saliency would be equally obvious.

| # | folder | tool | model | verdict |
|---|--------|------|-------|---------|
| 0 | `00_onboarding` | first-run walkthrough | none | **five pages + privacy page, device-verified** |
| 1 | `01_remove_bg` | Remove BG | MODNet | **real cut-out** |
| 2 | `02_portrait_blur` | Portrait blur | Depth-Anything-V2 small | **depth-aware** |
| 3 | `03_auto_frame` | Auto frame | UniSal | **regression found and fixed** |
| 4 | `04_remove_text` | Erase text | PP-OCRv5 det+rec → MI-GAN | **pass, polarity proven** |

`00_onboarding` is the exception to the before/after rule: it is a UI flow, not
an image operation, so it has screenshots of each page (English and Arabic)
rather than a pair. It is here because the reel opens with the intro, and the
privacy page is the product's whole differentiator from a cloud editor.

## What each pair proves

**`01_remove_bg`** — corners 0, centre 255, 88% of the frame transparent. A
threshold would have kept the corners; this found the subject. The RGB differs
from the input by 73.4 on average, so it is not a passthrough either.

**`02_portrait_blur`** — the depth map is the important artifact, not the blurred
image. It orders the scene by distance, not brightness: the far wall sits at
depth 0.106, the product at 0.451, the near table at 0.714. With the shipped
`keepAt` curve the product keeps 97.8% of its body detail and only its
silhouette softens, while the far wall is fully blurred.

**Warning on this pair's `after.png`.** The first on-device capture predates the
focus-curve fix (`45cc136`) and shows the *old, inverted* behaviour: the product
itself is blurred. That historical capture is kept as
`after_STALE_pre_fix_curve.png` because it is the evidence of the defect. The
`after.png` in this folder is an **offline reproduction** of the shipped
`DepthEngine` math with the real depth model, not a device screenshot; `meta.json`
records this under `provenance`. A device re-capture is required before this pair
goes into a promo. `meta.json` also records a real fragility: the measured product
sits only 0.001 inside the sharp boundary, so a slightly different GPU depth map
could blur it - which is exactly what the stale capture shows.

**`03_auto_frame`** — this one keeps the *failure* too, because it is the
clearest evidence the checks are real. The graph had localised the subject
correctly all along (peak at fraction 0.211,0.180 against a subject at
0.200,0.167) and the app was throwing that away: `after_BUGGY_auto_mode.png` is a
900x900 centre crop of a 900x1200 photo with the subject untouched in the corner.
The fix is one enum case; the measured difference is in `meta.json`, and
`test/frame_engine_test.dart` now pins both readings so it cannot regress.

The fixed `after.png` here is also an **offline reproduction** of the shipped
`FrameEngine` crop against the real UniSal model, not a device capture: the crop
moves from a 900x900 centre crop to a 364x364 box at (27,47) that contains the
subject. Its pre-aspect box (x=39 y=47 340x364) matches the 342x366 recorded
earlier to within 2px, which is what makes the reproduction trustworthy. A device
re-capture is still required for the final reel.

**`00_onboarding`** — five pages, each answering one question a new user asks,
with page five as the dedicated privacy argument: four claims specific enough to
check (no image leaves the device, no account, no selling data, delete anything)
and a link to the full policy. Verified on the `fe97e7c` build: the walkthrough
runs once, "start creating" lands on the home screen, and it does not reappear
after a relaunch. Arabic is right-to-left and mirrors the dot indicator. Three
defects were found and fixed while capturing it, all recorded in `meta.json`: the
action row overflowed at 360dp, the settings free-tier sentence stayed English
under Arabic, and the pages were top-pinned leaving a dead third of the screen.

## Pending pairs

The remaining features need the phone reconnected. They are listed here so the
recording session can be planned as one pass rather than discovered one at a
time; the models for each are already downloaded and SHA-verified.

| feature | tool | model | what the pair has to show |
|---|---|---|---|
| object removal | Remove object | MI-GAN | the painted area rebuilt, not smeared |
| text removal | Remove text | MI-GAN + PP-OCR | the letters gone, the packaging texture intact |
| canvas extension | Extend | MI-GAN | the new area plausibly continues the background |
| text reading | Read label | PP-OCR det + rec | the recognised string matches the print |
| straighten | Straighten | MLSD | the horizon becomes level |
| relight | Relight | CPGA | the dark side lifts, the structure survives |
| enhance | Enhance | NAFNet | detail restored, no halo |
| upscale | Upscale | EDSR / Real-ESRGAN | 4x with visible detail, not interpolation |
| quality score | Score | NIMA aesthetic + technical | two numbers, not one |
| face | Brighten face | YuNet | the face lifted, the background untouched |
| white balance | White balance | none | the cast removed, no model involved |
| publish | Publish | none | the five marketplace specs |
