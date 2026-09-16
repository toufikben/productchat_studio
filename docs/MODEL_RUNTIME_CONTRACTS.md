# ONNX model runtime contracts

These contracts are transcribed from the current Kotlin native implementations. They are **NOT RUNTIME VERIFIED** on an Android device in this environment.

| Model | Input | Preprocessing | Output/postprocessing | Native source | Status |
|---|---|---|---|---|---|
| BiRefNet Lite | `[1,3,1024,1024]`, float32, NCHW; verified from the official ONNX artifact | RGB `/255`, then ImageNet mean/std normalization; output sigmoid is converted to alpha and resized to source dimensions | Output `[1,1,1024,1024]`, float32; alpha is composited over source RGB into RGBA PNG | `BiRefNetChannel.kt` | NOT RUNTIME VERIFIED |
| MI-GAN | `uint8` RGB image `[1,3,H,W]` plus `uint8` grayscale mask `[1,1,H,W]`; input names and shapes are inspected | NCHW planar RGB/mask bytes | Requires `uint8` RGB output `[1,3,H,W]`; output is resized to source dimensions; no alpha interpretation | `MIGanChannel.kt` | NOT RUNTIME VERIFIED |
| LaMa | Image `[1,3,512,512]` and mask `[1,1,512,512]`, float32 | RGB `/255`; mask luminance thresholded to binary 0/1 | Output channels are converted to 0–255; negative ranges are rescaled; output resized to source dimensions | `SeikaChannel.kt` | NOT RUNTIME VERIFIED |
| Real-ESRGAN | `[1,3,H,W]`, float32, dimensions limited and rounded to multiples of 32 | RGB `/255`; large images bounded by native max dimension | Output is interpreted as 3 channels, optionally rescaled from `[-1,1]`, then converted to bitmap | `SeikaChannel.kt` | NOT RUNTIME VERIFIED |

## Architectural constraint

LaMa is treated as **inpainting** and receives an image plus mask. `SeikaChannel.removeBg` rejects `balanced`/`best` requests instead of supplying an all-white mask. Balanced and best background removal use BiRefNet Lite; MI-GAN is reserved for masked conversational object removal/inpainting; PatchMatch remains the explicit fast fallback path.

## Missing evidence

The repository does not currently contain a device-run log proving model load, input/output shape acceptance, successful inference, output dimensions, memory use, or failure recovery for these exact committed model hashes. Those gates remain open until an Android runtime is available.
