# ProductChat Studio — Code Audit + Model Consolidation Plan

Date: 2026-12-02
Repo: `toufikben/productchat_studio` @ `c717b6e` (2026-09-30)
Scope: full functional audit (Dart + Android Kotlin native) and model-reduction proposal.
All artifact sizes and SHA-256 below were re-verified against the live Hugging Face API on this date.

---

## Part 1 — Defect Report

### P0 — Blocking / ships broken

| # | Location | Defect | Impact |
|---|---|---|---|
| 1 | `lib/core/feature_flags.dart` vs `docs/MODEL_INVENTORY.md` vs `AI_HANDOFF.md` | `miGan`, `lamaInpaint`, `realEsrgan` are `beta` (enabled). `MODEL_INVENTORY` says MI-GAN runtime "not installed"; `AI_HANDOFF` says MI-GAN must stay disabled pending commercial permission. | Users can trigger ops that cannot succeed. Direct contradiction between code and docs. |
| 2 | `lib/features/settings/models_screen.dart:33` (`kModels`) | Model Center lists only 3 models (`lama`, `real_esrgan`, `birefnet`). MI-GAN and MODNet absent. | No UI path to download MI-GAN, yet `FeatureFlags.miGan` is on and `DeviceTierService` selects MI-GAN for high/medium. Dead-end feature. |
| 3 | `lib/services/ai/migan_service.dart` | Reads model file directly from disk. Bypasses `ModelManager` entirely — no SHA-256 verify, no `.part` handling, no readiness check. | Corrupt/partial/hostile model file executes silently. Every other model goes through `ModelManager.isReady()`. |
| 4 | `android/.../native/BiRefNetChannel.kt` | `handleRemoveBg` runs ONNX inference on the MethodChannel calling thread. `SeikaChannel` correctly spawns a `Thread`. | 1024×1024 matting on a 109 MB model blocks the platform thread → UI jank or ANR. This is the app's most-used AI op. |
| 5 | `lib/features/chat/chat_controller.dart` `_dispatch` vs `lib/services/ai_service.dart` `apply` | `EditOp.enhance` → Chat uses `UpscaleService.upscale(factor: 4)`; `AiService.apply` uses `BasicEnhanceService` (bicubic + unsharp). | Same user intent, two completely different outputs depending on entry screen. |
| 6 | `android/.../native/SeikaChannel.kt` `runEsrgan` | `factor` argument from Dart is ignored; model is fixed x4. Output dimensions never validated against the requested factor. | `upscale(factor: 2)` silently returns 4×. Callers that budget on 2× get 4× memory. |
| 7 | `lib/services/ai_service.dart:438` and `lib/services/compliance_service.dart:244` | Two distinct `ExportService` classes with different behaviour; consumers paper over it with `hide ExportService` on imports. | Two export semantics in one app. Any new caller silently picks whichever the import order resolves. |

### P1 — Functional / logic

| # | Location | Defect |
|---|---|---|
| 8 | `lib/services/smart_product_photo_engine.dart` `_plan` | `crop: image.productCoverage < 0.35` fires for essentially every low-coverage photo; `enhance` is ordered *after* `crop`, so detail work is done on pixels that are then discarded. `removeBackground` and `replaceBackground` can both be scheduled → two full segmentation passes for one job. |
| 9 | `SeikaChannel.runLaMa` | `LAMA_SIZE` hardcoded 512. Any non-512 input is resized down (quality loss, upscaled back). Mask binarised at `lum > 128` with no feathering → visible hard seams on hair and soft edges. |
| 10 | `feature_flags.dart` (`conversationalEdit` = `comingSoon`) vs `chat_controller.dart` / `EditOp.conversational` | Path is fully wired but gated `comingSoon`; reaching it produces a generic error rather than the "not available yet" message the flag tier promises. |
| 11 | `lib/services/ai_service.dart:503,517` (`removeBgQuality`) + `lib/core/constants.dart:9-10` | `removeBgQuality` (`fast`/`balanced`/`best`) is only ever set by `developer_screen.dart` — never plumbed from product UI. `creditsPerBackgroundPro` (2) and `creditsPerBackgroundUltra` (3) are defined and referenced nowhere; only `creditsPerBackgroundFast` (1) is ever charged. Published 3-tier pricing, 1-tier implementation. |
| 12 | `MainActivity.kt` (`registerSafely`) | `com.productchat/modnet` and `com.productchat/mobilesam` channels are registered; grep finds zero Dart callers for either. Dead native surface, extra APK weight, extra attack surface. |
| 13 | `lib/services/device_tier_service.dart:130` | Low tier selects `'modnet'` — but nothing calls the MODNet channel. Low-tier devices fall through to no model at all. |
| 14 | `lib/services/` (`ShadowService`, `RelightService`, `ColorizeService`, `AIDescriptionService`) | Not AI. Box-blur alpha shift presented as "shadow"; fixed colour matrix as "relight"; fixed LUT as "colorize"; brightness/colour heuristics as "AI description". Sold to the user as model-backed features. |
| 15 | `docs/MODEL_LICENSES.md` | LaMa and MI-GAN were trained on Places2, whose terms are non-commercial. The doc itself carries a "LICENSE NOT VERIFIED independently" note. Commercial resale risk on the two inpainting models. |

### P2 — Structural / UI

| # | Location | Defect |
|---|---|---|
| 16 | `lib/widgets/` | 12 stub files of exactly 28 bytes, each only re-exporting `app_widgets.dart`: `action_chip`, `app_icons`, `before_after_slider`, `credits_pill`, `dialogs`, `empty_state`, `gradient_button`, `image_preview`, `modern_card`, `offline_banner`, `share_button`, `undo_redo_bar`. Dead indirection layer; every import is a lie about where the widget lives. |
| 17 | `lib/models/edit_result.dart` (45 B), `lib/services/marketplace_service.dart` (114 B), `lib/services/notification_service.dart` (67 B), `lib/services/platform/analytics_service.dart` (99 B), `lib/models/recipe.dart` (180 B), `lib/models/platform_spec.dart` (400 B) | Near-empty files. `marketplace_service.dart` duplicates a class already defined at `marketplace_screen.dart:245`. |
| 18 | `lib/core/feature_flags.dart` + `lib/ui/productchat_ui_overhaul.dart:17` | Two unrelated classes both named `FeatureFlags`. One is a tier registry, one is a bag of `const bool`s. Conflicting source of truth for "is this feature on". |
| 19 | `lib/core/constants.dart:21` | `creditsPerBackground = creditsPerBackgroundFast` alias keeps a dead 3-tier pricing model alive. |

### Cross-cutting

- `minSdk 24`, `compileSdk/targetSdk 36`, no `abiFilters` → all ABIs shipped, ONNX Runtime runs on 32-bit too. Any LiteRT-based migration forces `minSdk 30` + `arm64-v8a` only (see Part 3).
- Model download total today: **318.9 MB** across 4 downloadable artifacts.

---

## Part 2 — Verified Model Candidates

### 2.1 Segmentation / background removal

| Model | License | Size (verified) | SHA-256 | Runtime | Note |
|---|---|---|---|---|---|
| **BiRefNet-lite fp16** (already in app) | MIT | 114,538,221 B | `d39b897c…ec402` | ONNX, works today | Keep. 1024² in/out. |
| **BEN2 Base fp16** `onnx-community/BEN2-ONNX` | MIT | 219,121,675 B | `dfdc25f4…5cedf1` | ONNX | Best hair/product matting (confidence-guided). +104 MB over BiRefNet-lite. |
| **ORMBG fp16** `onnx-community/ormbg-ONNX` | Apache-2.0 | 88,117,930 B | `06e4236d…3cf57` | ONNX | ISNet arch, **human-portrait optimised** — wrong domain for products. Rejected. |
| MODNet (native, unused) | Apache-2.0 | ~25 MB | — | ONNX | Zero callers. Delete. |

**Verdict:** BiRefNet-lite stays as the single segmentation model. BEN2 is a quality-tier upgrade only if the 104 MB is acceptable.

### 2.2 Inpainting / object removal

| Model | License | Size (verified) | SHA-256 | Runtime | Latency |
|---|---|---|---|---|---|
| **MI-GAN pipeline v2 ONNX** | MIT | ~28.1 MB | `6f1f3530…8c40b` | ONNX, minSdk 24 | self-contained uint8 image+mask → uint8, dynamic H/W, internal crop/resize/feather. No custom Kotlin preprocessing needed. |
| **MI-GAN LiteRT fp16** `litert-community/MI-GAN-512-Places2-LiteRT` | MIT | 16,312,640 B | `ef53f8dc…63c25f` | LiteRT | **~6 ms** Pixel 8a GPU. Requires minSdk 30 + arm64-v8a. XNNPACK has no CPU path — GPU mandatory. |
| LaMa fp16 (current) | Apache-2.0 | 107,762,632 B | `37f2e488…7fb4ea` | ONNX | 512 hardcoded, no feathering, Places2 licence risk. **Delete.** |
| `qualcomm/LaMa-Dilated` | — | 174 MB | — | QNN/TFLite | Larger than LaMa, no benefit. Rejected. |
| `qualcomm/AOT-GAN` | — | 58 MB | — | ONNX | Face-trained (CelebAHQ). Wrong domain. Rejected. |

**Verdict:** one inpainting model, not two. Pick by minSdk tolerance (see Part 3).

### 2.3 Upscaling / detail restoration

| Model | License | Size (verified) | SHA-256 | Note |
|---|---|---|---|---|
| **Real-ESRGAN-general-x4v3 fp16** `skillsafe-ai/realesr-general-x4v3` | BSD-3-Clause | **2,445,496 B** | `8dedfc4b…133a67` | SRVGGNetCompact, 1.21 M params, dynamic H/W, opset 17. **30× smaller than the current 67 MB model.** |
| Real-ESRGAN-general-x4v3 fp32 | BSD-3-Clause | 4,866,428 B | `a946f7a9…4a00e` | Use if fp16 causes banding. |
| **NERVE 4x** `Phips/NERVE` | Apache-2.0 | 7,212,448 B | `9701ff48…f9e3d3` | 1.8 M params, CC0 training data — cleanest licence of all. ONNX + ncnn fp16. Has `OTF_gan` restoration mode. |
| SPAN `spanx4_ch48` | Apache-2.0 | 0.9 MB fp16 | — | Fastest, lowest quality. |
| Real-ESRGAN x4plus (current) | BSD-3 | 67,051,616 B | `5c586662…b89c033` | Replace. |

**Verdict:** swap x4plus → general-x4v3. 67 MB → 2.33 MB, and x4v3 is the *better* model for real-world photos (it is the general/denoise variant; x4plus over-sharpens).

### 2.4 Depth (enables real relight + contact shadow)

| Model | License | Size | Runtime |
|---|---|---|---|
| **Depth-Anything-V2-Small fp16** `onnx-community/depth-anything-v2-small` | Apache-2.0 | 49.6 MB (`model_int8.onnx` 27.3 MB, `model_q4f16.onnx` 19.1 MB) | ONNX |

This is the missing piece: with a depth map, relight and shadow become **deterministic shading maths** (Lambert + contact-shadow projection) instead of fake colour matrices — no diffusion model, no 1.7 GB IC-Light.

### 2.5 Optional analytics tier

| Model | License | Size (verified) | SHA-256 | Replaces |
|---|---|---|---|---|
| **NIMA aesthetic fp16** `litert-community/NIMA-LiteRT` | Apache-2.0 | 6,448,632 B | `a5051a0f…bcb9320` | heuristic "quality analysis" |
| **NIMA technical fp16** | Apache-2.0 | 6,449,632 B | `34fe245d…b81f0fa` | heuristic "sharpness/noise" |
| **DDColor-tiny fp16** `edgetools/ddcolor` | Apache-2.0 | 135,444,402 B | `2653da00…5e82e6` | fixed-LUT `ColorizeService` |
| **SmolVLM2-500M** `litert-community/SmolVLM2-500M` | Apache-2.0 | 363 MB int4 | repo `0243cfa3…99260` | keyword `_parse` NLU + `AIDescriptionService` |

`flutter_edge_ai` 2.8.0 + `flutter_edge_ai_litertlm` 1.22.1 (pub.dev) runs `.litertlm` on Android/iOS/desktop via FFI. Android requires **minSdk 30, arm64-v8a only**.

### 2.6 Explicitly rejected

| Model | Why |
|---|---|
| RMBG-2.0 (BRIA) | Non-commercial weights. |
| DreamLite (ByteDance) | CC BY-NC 4.0. Already `dreamLiteEnabled = false`. |
| `mlfarinha/pixlrelight` | CC BY-NC 4.0. |
| SDMatte / LiteSDMatte | 12.2 GB checkpoint — phone-impossible. |
| IC-Light / SD1.5 relight | 0.86–1.7 GB UNet. Superseded by depth + shading. |
| FLUX.2 klein 4B, Z-Image 6B, OmniGen2, Qwen-Image-Edit 20B, Step1X-Edit | 13–31 GB VRAM. Server-only. |
| Bonsai Image (ternary FLUX.2) | 126 s/render, 5 GB peak. |
| Mobile-O-0.5B | Licence unverified; unified T2I+edit but ~2 GB. |
| BlazeEdit (Google, 195 M) | Best conceptual fit (290 ms on Edge TPU, no text encoder) but **no public weights**. Watch item. |

---

## Part 3 — Proposed Target Architecture

### Option A — ONNX-only (recommended)

Keeps `minSdk 24`, all ABIs, all existing Kotlin bridges. No new runtime.

| # | Model | Size | Serves |
|---|---|---|---|
| 1 | BiRefNet-lite fp16 (keep) | 114.5 MB | background removal, **mask source for shadow/relight** |
| 2 | MI-GAN pipeline v2 ONNX | 28.1 MB | inpaint / object removal (replaces MI-GAN + LaMa) |
| 3 | Real-ESRGAN-general-x4v3 fp16 | 2.4 MB | upscale + detail restoration (replaces x4plus) |
| 4 | Depth-Anything-V2-Small fp16 | 49.6 MB | real relight, contact shadow, optional bokeh |

**Core download: ~195 MB** (was 318.9 MB, −39%).
**Model count: 6 → 4.** Deleted: LaMa (107.8 MB), Real-ESRGAN-x4plus (67 MB), MODNet (25 MB unused), PatchMatch stays as free algorithmic fallback.

### Option B — LiteRT-first (fastest, narrower device support)

- MI-GAN LiteRT 16.3 MB @ ~6 ms GPU, NIMA LiteRT 12.9 MB, SmolVLM2-500M 363 MB via `flutter_edge_ai`.
- Cost: **minSdk 24 → 30**, **arm64-v8a only**. Segmentation still has no LiteRT build → mixed ONNX + LiteRT runtimes, two model managers.

**Recommendation: Option A.** Option B buys ~50 ms on inpaint and costs a runtime fork plus a device-support cut.

### Function coverage

| Function | Today | Option A | Coverage |
|---|---|---|---|
| Background removal | BiRefNet | BiRefNet | ✅ |
| Object removal / inpaint | MI-GAN + LaMa | MI-GAN | ✅ |
| Enhance | fake (bicubic+unsharp) | ESRGAN-x4v3 + unsharp | ✅ real |
| Upscale | x4plus (67 MB) | x4v3 (2.4 MB) | ✅ better, 30× smaller |
| Relight | fake colour matrix | depth + Lambert shading | ✅ real |
| Shadow | fake box-blur | mask + depth projection | ✅ real |
| Colorize | fake LUT | *(optional DDColor 129 MB)* | ⚠️ opt-in |
| Quality analysis | heuristics | *(optional NIMA 12.9 MB)* | ⚠️ opt-in |
| Description / NLU | keyword `_parse` | *(optional SmolVLM2 363 MB)* | ⚠️ opt-in |
| Export / batch / recipe / compliance / fidelity / border-cut | deterministic | deterministic | ✅ unchanged |

Core 4 models cover **6 of 9** AI functions with real inference (67%); optional tier takes it to 100%.

---

## Part 4 — Migration notes

1. `migan_pipeline_v2.onnx` needs a new Kotlin bridge contract: image + mask as uint8 tensors in, RGB uint8 out, dynamic H/W. `MIGanChannel.kt` can be simplified — drop all preprocessing.
2. ESRGAN swap is drop-in: same `runEsrgan` signature, but **honour `factor`** and validate output size (defect #6).
3. BiRefNet thread fix (defect #4) is independent of model choice — do it first.
4. Depth model adds one bridge; shading is done in Dart or a fragment shader, no extra model.
5. `MIGanService` must be rewritten on top of `ModelManager` (defect #3) before any model swap lands.
6. If DDColor / NIMA / SmolVLM2 are adopted, they should be **download-on-demand, never bundled**, and gated behind real `FeatureFlags` entries with a Model Center row each (fixes defect #2 structurally).
