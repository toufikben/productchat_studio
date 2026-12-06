# Model contract verification — measured, not read

Every entry below was produced by running the **actual shipped artifact** through
onnxruntime or the LiteRT interpreter on this machine, then comparing the output
against what the Dart/Kotlin code assumes. Sizes are checked against
`constants.dart` and `model_manager.dart` so a silently-swapped artifact is
caught too.

Where a graph could not be run (memory), the entry says so and records only the
contract taken from graph metadata — not a quality claim.

---

## Verified end to end

| Artifact | Size (catalogue / actual) | Input | Output | Measured result |
|---|---|---|---|---|
| `birefnet_lite_fp16.onnx` | 114,538,221 / same | `[1,3,1024,1024]` NCHW float, ImageNet | `[1,1,1024,1024]` | object centre α **1.000**, backdrop corner **0.000**, coverage 12.7% |
| `migan.onnx` | 29,546,882 / same | `[1,3,H,W]` **uint8** dynamic, `[1,1,H,W]` mask | `[1,3,H,W]` uint8 | white mask ⇒ input returned unchanged (0.0/255); black ⇒ full repaint (74.6/255) |
| `ppocr_det_fp16.tflite` | 10,094,464 / same | `[1,3,640,640]` NCHW, `/255`+ImageNet | `[1,1,640,640]` | finds text at x 73–230 y 289–330; blank image ⇒ **0** pixels over threshold |
| `ppocr_rec_fp16.tflite` | 17,173,552 / same | `[1,3,48,320]` NCHW, `(x/255−0.5)/0.5` | `[1,40,18385]` | reads `SALE`, `HELLO`, `MILK 1L` exactly |
| `ppocrv5_dict.txt` | 74,012 / same | — | 18,383 lines, no CR | `1 + 18383 + 1 == 18385` = graph class count |
| `depth_anything_v2_small_wi8_afp32.tflite` | 27,733,680 / same | `[1,3,518,686]` NCHW, ImageNet | `[1,518,686]` float32 | near 3.261 > far 3.069, variance 0.46, range 1.808–4.903 (normalised in-app) |
| `nafnet_fp16.tflite` | 38,314,240 / same | `[1,3,256,256]` NCHW, `/255` | `[1,3,256,256]` float32 | clean product photo: pass-through, error **0.4/255** |
| `cpga_fp16.tflite` | 93,820 / same | `[1,3,256,256]` NCHW, `/255` | `[1,3,256,256]` float32 | dark scene 0.115 → **0.584**, structure kept (std 0.046→0.112), no clipping |
| `nima_aesthetic_fp16.tflite` | 6,448,632 / same | `[1,224,224,3]` NHWC, `−1..1` | `[1,10]` | genuine probability distribution: all ≥ 0, sum **1.0000** |
| `nima_technical_fp16.tflite` | 6,449,632 / same | `[1,224,224,3]` NHWC, `−1..1` | `[1,10]` | genuine probability distribution: all ≥ 0, sum **1.0000** |
| `realesr_general_x4v3.tflite` | 3,549,456 / same | `[1,128,128,3]` **NHWC**, 0..1 | `[1,3,512,512]` **NCHW** | asymmetric layout correct: R tracks x, G tracks y, no channel swap |
| `edsr.tflite` | 7,714,836 / same | `[1,3,128,128]` NCHW, 0..1 | `[1,3,512,512]` NCHW | R ramp 0.198→0.796 across x, G 0.199→0.796 down y |
| `unisal_fp16.tflite` | 6,532,768 / same | `[1,3,256,256]` NCHW, ImageNet | `[1,1,256,256]` | **logits**: centre +1.699, corner −5.747, so a 0..1 clamp gives a two-tone mask |
| `mlsd_fp16.tflite` | 1,389,952 / same | `[1,4,512,512]` NCHW, RGB + ones | `[1,9,256,256]` | **logits**, range −912..+900; a drawn line raises the centre-row map above the background |
| `yunet_fp16.tflite` | 256,228 / same | `[1,3,640,640]` **NCHW** | 12 buffers | layout confirmed by the interpreter rejecting NHWC (`expected 3 for dimension 1`); flat grey ⇒ no faces |
| `selfie_multiclass` routes face/hair without a second model | — | — | — | see the hair segmenter note below |

## Notes that matter for the code

### MI-GAN mask polarity is inverted relative to the app

White = **keep**, black = **paint**. Every app-side mask producer uses the
opposite convention (white = hole). The single inversion lives in
`MIGanChannel.createMaskBuffer`; see `test/migan_mask_polarity_test.dart`.

### NAFNet output range depends on input noise

The graph is a GoPro-trained deblurrer and is extremely sensitive to
high-frequency input. Measured on the shipped artifact:

| Input | Raw output range | Outside 0..1 |
|---|---|---|
| blurred synthetic | 0.137 .. 0.661 | 0% |
| clean product photo (no noise) | 0.18 .. 0.79 | 0% |
| **same photo + σ=6 sensor noise** | **−19.97 .. +21.65** | **85.6%** |

`LitertOutput.unit` clamps to 0..1, so a noisy tile is destroyed rather than
merely degraded: mean absolute error 118/255.

**The app is safe in practice, for one reason:** `RestorationService.maxLongEdge
= 1600` downscales every capture before tiling, and box-averaging away sensor
noise is what keeps the tile clean. Re-measured on a 6× downscaled capture:
raw range 0.238 .. 0.777, **0%** clipped, error **0.16/255**.

This means the 1600px cap is load-bearing for correctness, not only for speed.
Raising it, or feeding an already-small noisy image straight through, would
bring the defect back. Any future change to `maxLongEdge` must be re-measured
against a noisy input, not a synthetic gradient.

### Single-channel maps must not be composited onto the photo

`LitertChannel` wrote a one-channel result with the value in RGB and alpha at
255, then routed it through `applyMatteToSource` whenever `restoreSize` was set
and the size differed. `DST_IN` with an opaque matte keeps every pixel, so the
caller received **the original photo** as a valid PNG. Depth and saliency both
read the photo's red channel as if it were model output - portrait blur ranked
blur by brightness, and auto-frame cropped to the centre every time.

Two things were wrong and both are now pinned by
`test/single_channel_map_output_test.dart`:

- the resize branch scales the map instead of compositing it;
- the mode is `auto` (min-max into RGB) for both graphs, because their outputs
  are outside 0..1 - depth is 1.808..4.903 and saliency is logits - and `gray`
  clamps, which collapses either map to a single value.

### The hair segmenter was a download with no caller

`hair_segmenter.tflite` (780KB) was catalogued for `portraitCutout` and
`portraitBlur`, which `PortraitEngine` serves from `selfie_multiclass`. Removed.

Measured before removing, in case it is wanted later: `[1,512,512,4]` float32 →
`[1,512,512,2]` **logits** (−5.66..+6.26, softmax mandatory), and the fourth
channel does affect the output (max diff 10.29) rather than being ignored.

### Depth output is not 0..1

Raw range is roughly 1.808..4.903. The graph therefore declares
`LitertOutput.auto`, which min-max scales the single channel into RGB before it
becomes a PNG; `gray` clamps and would turn the whole map into 255.
`DepthEngine._depthRange` then removes the byte quantisation and `keepAt`
consumes the 0..1 value.

### NIMA emits a real distribution, so do not softmax it

`QualityEngine.scoreOf` takes the expectation over the 10 bins directly. That
looks like a missing softmax and is not: measured, both graphs emit values that
are all ≥ 0 and sum to exactly 1.0000, so they are already probabilities.
Applying softmax again would produce a flatter distribution and a wrong score —
5.31 instead of 3.64 on the same input.

### `requireFp32` on NAFNet is not optional

The model card records that the reduced-precision delegate produces a grid
pattern instead of an error, because the residual stream carries values outside
FP16 range. `nafNetGraph.requireFp32 = true` sends `precision: 'accurate'`.
