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

| # | folder | tool | model | verdict |
|---|--------|------|-------|---------|
| 1 | `01_remove_bg` | Remove BG | MODNet | real cut-out |
| 2 | `02_portrait_blur` | Portrait blur | Depth-Anything-V2 small | depth-aware |
| 3 | `03_auto_frame` | Auto frame | UniSal | **fixed on device** |

Verified and recorded below; the remaining features are appended as they pass.
