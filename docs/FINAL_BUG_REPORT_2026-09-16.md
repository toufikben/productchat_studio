# Final bug report — 2026-09-16

## CRITICAL

### BUG-CRIT-001 — No critical runtime defect established, but release evidence is absent

| Field | Detail |
|---|---|
| Impact | A source-only review cannot establish release safety. |
| Evidence | `flutter`, `dart`, `gradle`, and `adb` are unavailable; no runtime/build commands can be executed. |
| File | Repository-wide release gate |
| Status | BLOCKED |

## HIGH

### BUG-HIGH-001 — Smart Photo native inference is not runtime verified

| Field | Detail |
|---|---|
| Impact | Background removal, LaMa inpainting, and enhancement may still fail on exact model artifacts or device memory. |
| Evidence | Kotlin contracts are documented, but no Android load/inference/output run occurred. |
| File | `android/app/src/main/kotlin/com/productchat/studio/native/` |
| Status | NOT RUNTIME VERIFIED |

### BUG-HIGH-002 — Flutter test and build gates are unavailable

| Field | Detail |
|---|---|
| Impact | Dart compile errors, widget regressions, APK packaging, and release artifacts remain unverified. |
| Evidence | `flutter`, `dart`, and `gradle` commands returned unavailable. |
| File | `pubspec.yaml`, `android/`, `test/` |
| Status | NOT EXECUTED |

### BUG-HIGH-003 — Production signing is not available

| Field | Detail |
|---|---|
| Impact | A production-signed APK/AAB cannot be claimed. |
| Evidence | No production keystore/secrets are present in this environment. |
| File | `android/`, `.github/workflows/` |
| Status | BLOCKED |

### BUG-HIGH-004 — Native Smart Photo stages are not runtime verified

| Field | Detail |
|---|---|
| Impact | The deterministic replacement and mask-gated inpainting paths are now source-connected, but exact Android model behavior remains unproven. |
| Evidence | `_replaceBackground` is implemented locally; `SeikaService.inpaint` is called only with an existing mask; no Android inference run is available. |
| File | `lib/services/smart_product_photo_engine.dart`, `lib/services/seika_service.dart` |
| Status | NOT RUNTIME VERIFIED |

## MEDIUM

### BUG-MED-001 — Legacy Hive settings coexist with StorageService

| Field | Detail |
|---|---|
| Impact | Future settings migration could create inconsistent values if changed without versioned migration. |
| Evidence | Inventory identifies Hive `settings` consumers and SharedPreferences abstraction. |
| File | `docs/STORAGE_INVENTORY_2026-09-16.md`, `lib/services/haptics_service.dart` |
| Status | DOCUMENTED; migration pending |

### BUG-MED-002 — Optional marketplace credentials require a separate security review

| Field | Detail |
|---|---|
| Impact | User-entered marketplace credentials and Authorization headers are outside the local image-processing core and were not penetration-tested. |
| Evidence | Repository scan found Authorization only in marketplace integration. |
| File | `lib/features/settings/marketplace_screen.dart` |
| Status | PARTIAL |

### BUG-MED-003 — UI localization and visual accessibility are not verified

| Field | Detail |
|---|---|
| Impact | RTL, font scaling, overflow, contrast, and small/large-screen behavior may regress. |
| Evidence | No Flutter/device visual test environment is available. |
| File | `lib/features/`, `lib/l10n/` |
| Status | BLOCKED |

### BUG-MED-004 — Model license status remains unresolved

| Field | Detail |
|---|---|
| Impact | Commercial distribution cannot rely on an independently verified license conclusion. |
| Evidence | Source links are recorded, but exact weights/runtime redistribution terms were not independently verified. |
| File | `docs/MODEL_LICENSES.md` |
| Status | LICENSE NOT VERIFIED |

## LOW

### BUG-LOW-001 — Historical documentation contains removed cloud-integration references

| Field | Detail |
|---|---|
| Impact | May confuse maintainers, but does not affect runtime/build paths. |
| Evidence | Repository-wide scan separates documentation/history references from clean `lib/`, `android/`, and `pubspec.yaml` runtime scan. |
| File | `docs/`, `ROADMAP.md`, historical reports |
| Status | DOCUMENTED |

## Source-level corrections in this pass

### BUG-HIGH-005 — Seika background-removal model mismatch

| Field | Detail |
|---|---|
| Impact | Previously, `balanced`/`best` `removeBg` requests ran LaMa with an all-white mask, which was not valid background segmentation. |
| Evidence | `fast` uses PatchMatch, while `balanced`/`best` route to the verified BiRefNet Lite ONNX bridge. LaMa remains behind `inpaint` with an explicit mask, while MI-GAN is reserved for masked object removal/inpainting. |
| File | `SeikaChannel.kt`, `BiRefNetChannel.kt`, `MIGanChannel.kt`, `lib/services/ai/migan_service.dart` |
| Status | FIXED SOURCE-LEVEL; ANDROID RUNTIME NOT VERIFIED |

### BUG-HIGH-006 — MI-GAN ONNX resource/contract safety

| Field | Detail |
|---|---|
| Impact | Incorrect model shape/output handling could cause invalid inference or resource leaks. |
| Evidence | The supplied MI-GAN bridge validates model input rank/channels, checks output shape/channels/buffer size, and closes tensor/result resources in inference cleanup. |
| File | `MIGanChannel.kt` |
| Status | HARDENED SOURCE-LEVEL; ANDROID RUNTIME NOT VERIFIED |

### BUG-HIGH-007 — Dart SeikaService exposed LaMa removeBg API

| Field | Detail |
|---|---|
| Impact | The Dart service could previously describe LaMa as a background-removal quality path even though LaMa requires a mask. |
| Evidence | `SeikaService.removeBg` was removed from `ai_service.dart`; `SeikaService.inpaint` now validates both image and mask paths before invoking `inpaint`. Background removal routes to PatchMatch for fast and BiRefNet for balanced/best. |
| File | `lib/services/ai_service.dart`, `lib/services/ai/birefnet_service.dart` |
| Status | FIXED SOURCE-LEVEL; ANDROID RUNTIME NOT VERIFIED |

### BUG-HIGH-008 — MI-GAN readiness trusted file existence only

| Field | Detail |
|---|---|
| Impact | A non-empty but invalid ONNX file could previously be reported as ready. |
| Evidence | `MIGanService.isModelReady()` now calls `ensureLoaded()`; `ensureLoaded()` requires native `loadModel` success, and `removeBg()` validates the produced output file. |
| File | `lib/services/ai/migan_service.dart` |
| Status | FIXED SOURCE-LEVEL; ANDROID RUNTIME NOT VERIFIED |
