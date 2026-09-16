# ONNX model runtime contracts

These contracts are transcribed from the current Kotlin native implementations. They are **NOT RUNTIME VERIFIED** on an Android device in this environment.

| Model | Input | Preprocessing | Output/postprocessing | Native source | Status |
|---|---|---|---|---|---|
| MI-GAN | `[1,3,512,512]`, float32, NCHW; model input is inspected and must be rank-4 with batch 1 and 3 channels | RGB normalized from 0–255 to `[-1,1]`; discovered input name is used | Requires output `[1,1,H,W]` or `[1,4,H,W]`; alpha is read from channel 0 or 3, composited over source RGB, resized to original dimensions; output/inputs are closed | `MIGanChannel.kt` | NOT RUNTIME VERIFIED |
| LaMa | Image `[1,3,512,512]` and mask `[1,1,512,512]`, float32 | RGB `/255`; mask luminance thresholded to binary 0/1 | Output channels are converted to 0–255; negative ranges are rescaled; output resized to source dimensions | `SeikaChannel.kt` | NOT RUNTIME VERIFIED |
| Real-ESRGAN | `[1,3,H,W]`, float32, dimensions limited and rounded to multiples of 32 | RGB `/255`; large images bounded by native max dimension | Output is interpreted as 3 channels, optionally rescaled from `[-1,1]`, then converted to bitmap | `SeikaChannel.kt` | NOT RUNTIME VERIFIED |

## Architectural constraint

LaMa is treated as **inpainting** and receives an image plus mask. `SeikaChannel.removeBg` now rejects `balanced`/`best` requests instead of supplying an all-white mask. It remains available only through `inpaint` with a real mask. MI-GAN is the dedicated model-backed background-removal path; PatchMatch remains the explicit fast fallback path.

## Missing evidence

The repository does not currently contain a device-run log proving model load, input/output shape acceptance, successful inference, output dimensions, memory use, or failure recovery for these exact committed model hashes. Those gates remain open until an Android runtime is available.
