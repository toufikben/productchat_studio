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
| 1 | `01_remove_bg` | Remove BG | MODNet | **real cut-out** |
| 2 | `02_portrait_blur` | Portrait blur | Depth-Anything-V2 small | **depth-aware** |
| 3 | `03_auto_frame` | Auto frame | UniSal | **regression found and fixed** |

## What each pair proves

**`01_remove_bg`** — corners 0, centre 255, 88% of the frame transparent. A
threshold would have kept the corners; this found the subject. The RGB differs
from the input by 73.4 on average, so it is not a passthrough either.

**`02_portrait_blur`** — the intermediate depth map is the important artifact,
not the blurred image. It is grey (R=G=B), has 256 distinct levels, a standard
deviation of 67, and correlates with the photo's luminance at only 0.50. That
last number is what separates "a depth map" from "the input echoed back". The far
wall reads 33 and the near table 189, so the ordering is by distance and not by
brightness. The product keeps 98.9% of its detail while the near table loses 21%.

**`03_auto_frame`** — this one is kept as a *failure*, because it is the clearest
evidence the checks are real. The graph had localised the subject correctly all
along (peak at fraction 0.211,0.180 against a subject at 0.200,0.167) and the app
was throwing that away: `after_BUGGY_auto_mode.png` is a 900x900 centre crop of a
900x1200 photo with the subject untouched in the corner. The fix is one enum
case; the measured difference is in `meta.json`, and
`test/frame_engine_test.dart` now pins both readings so it cannot regress.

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
