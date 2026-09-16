# ProductChat Studio — Final Acceptance Matrix v4

This matrix reassesses the current working tree after the final hardening pass. It distinguishes source evidence from runtime evidence.

| ID | Area | Task | Status | Evidence | Files | Runtime Tested |
|---|---|---|---|---|---|---|
| SMART-001 | Smart Engine | Validation → analysis → plan → conditional processing → fidelity → compliance → export → history | DONE — NOT RUNTIME VERIFIED | `SmartProductPhotoEngine.run` has explicit stage ordering and output-file validation | `lib/services/smart_product_photo_engine.dart` | No |
| SMART-002 | Planner | Structured `OperationPlanStep` contract with enabled/reason/confidence/dependencies/cost | DONE — NOT RUNTIME VERIFIED | `SmartProcessingPlan.steps` is returned as part of engine result; Planner API is public | `lib/services/smart_product_photo_engine.dart` | No |
| SMART-003 | Background replacement | Deterministic solid/gradient local background replacement after isolation | DONE — NOT RUNTIME VERIFIED | `_replaceBackground` creates a local RGB gradient/solid canvas and composites the isolated source; replacement forces isolation | `lib/services/smart_product_photo_engine.dart` | No |
| SMART-004 | Inpainting | LaMa receives a real mask only when a mask path exists | DONE — NOT RUNTIME VERIFIED | `run` enables inpaint only when `inpaintMaskPath` exists and delegates image+mask to `SeikaService`; absent mask keeps `inpaint=false` | `lib/services/smart_product_photo_engine.dart`, `lib/services/seika_service.dart` | No |
| SMART-004B | Dart contracts | No LaMa-backed `removeBg` API remains in `ai_service.dart` | DONE — NOT RUNTIME VERIFIED | `fast` uses `BorderCutService`; `balanced`/`best` use `BiRefNetService`; `SeikaService` exposes masked `inpaint` only and MI-GAN is used for masked conversational removal | `lib/services/ai_service.dart`, `lib/services/ai/birefnet_service.dart`, `lib/services/ai/migan_service.dart` | No |
| MODEL-001B | MI-GAN readiness | Native model load, not file existence, is the readiness proof | DONE — NOT RUNTIME VERIFIED | `MIGanService.isModelReady()` calls `ensureLoaded()`; native `loadModel` response must be `{ok:true}`; output file is checked after inference | `lib/services/ai/migan_service.dart`, `MIGanChannel.kt` | No |
| SMART-005 | Background removal | BiRefNet/native segmentation produces RGBA output | PARTIAL | BiRefNet source validates the verified `[1,3,1024,1024]` float input and `[1,1,1024,1024]` mask output; Android inference not executed | `BiRefNetChannel.kt` | No |
| SMART-006 | Failure contracts | Invalid path, missing mask/model, native failure, cancellation, and missing export output | DONE — NOT RUNTIME VERIFIED | Dart services return structured failures; engine checks cancellation and output existence; no native run available | `smart_product_photo_engine.dart`, `seika_service.dart`, `model_manager.dart` | No |
| BATCH-001 | Batch | Queue state machine and sequential processing | DONE — NOT RUNTIME VERIFIED | `BatchItemStatus`, one-item loop, progress/current item and terminal states implemented | `lib/services/batch_service.dart` | No |
| BATCH-002 | Batch | Pause/resume/cancel/retry transitions | DONE — NOT RUNTIME VERIFIED | Pause gates new items, cancel marks queued items, retry filters failed items, UI controls exist; transition tests added | `batch_service.dart`, `batch_screen.dart`, `smart_pipeline_contract_test.dart` | No |
| HISTORY-001 | History | Rebuildable metadata and legacy compatibility | DONE — NOT RUNTIME VERIFIED | Serialization includes original/output paths, operations, params, models, fidelity, export, dimensions, timestamp, status; old records parse | `history_service.dart` | No |
| STORAGE-001 | Storage | Inventory and source-of-truth ownership | DONE — NOT RUNTIME VERIFIED | Home uses `HistoryService`; credits use `StorageService`; legacy Hive keys are inventoried without destructive deletion | `STORAGE_INVENTORY_2026-09-16.md`, `home_screen.dart` | No |
| STORAGE-002 | Storage | Full settings migration | PARTIAL | Legacy Hive settings consumers remain; migration is documented but not executed to avoid data loss without runtime coverage | `haptics_service.dart`, `STORAGE_INVENTORY_2026-09-16.md` | No |
| MODEL-001 | Model contracts | MI-GAN, LaMa, Real-ESRGAN input/output documentation matches inspected Kotlin paths | DONE — NOT RUNTIME VERIFIED | Contract document was compared with native shape, normalization, resizing, and bitmap conversion code | `MODEL_RUNTIME_CONTRACTS.md`, native Kotlin files | No |
| MODEL-002 | Model runtime | Load → inference → output on Android | NOT RUNTIME VERIFIED | `adb` and Android runtime are unavailable | native channels | No |
| LICENSE-001 | Licensing | Exact weights/artifact/runtime/attribution gate | LICENSE NOT VERIFIED | Documentation explicitly marks independent verification unresolved | `MODEL_LICENSES.md` | No |
| SECURITY-001 | Security | Runtime cloud AI/Qwen/API-key/cleartext scan | DONE — VERIFIED | Final `rg` scans and XML parsing passed for runtime/build directories | `lib/`, `android/`, `pubspec.yaml`, Manifest | Source only |
| ROUTER-001 | Router | Malformed extras do not crash through direct casts | DONE — NOT RUNTIME VERIFIED | Final scan found no direct route casts | `lib/core/router.dart` | No |
| UI-001 | UI truth | No fake export/recent/dead core actions | DONE — NOT RUNTIME VERIFIED | Export writes/checks a file; Home reads HistoryService; core empty callbacks scan clean | Home/Editor/Chat/Batch | No |
| UI-002 | UI | RTL, localization, responsive, accessibility visual gate | BLOCKED | Flutter and device are unavailable; visual verification not possible | `lib/features/`, `lib/l10n/` | No |
| TEST-001 | Test gate | Analyze and unit/widget test suite | NOT EXECUTED | `flutter` and `dart` unavailable | `test/` | No |
| BUILD-001 | Build | Debug APK, release APK, AAB | RELEASE BUILD NOT VERIFIED | Flutter and Gradle unavailable; workflows are not evidence | `android/`, workflows | No |
| SIGN-001 | Signing | Production signing | BLOCKED | Production keystore/secrets unavailable | `android/`, workflows | No |
| DEVICE-001 | Device | Critical Android workflows and offline mode | NOT VERIFIED ON DEVICE | `adb` unavailable; no device/emulator attached | Android runtime | No |
| PERF-001 | Performance | Startup/model/inference/export/batch/memory measurements | NOT MEASURED | No Android runtime available | `docs/PERFORMANCE_REPORT.md` | No |
| REG-001 | Regression | Diff/source/security gates | DONE — VERIFIED | `git diff --check`, runtime scan, cleartext scan, Manifest XML parse, artifact existence checks passed | repository-wide | Source only |

## Final release decision

High source-level blockers for deterministic background replacement, mask-gated inpainting, operation-step contract, and Batch transition coverage are addressed. Runtime, build, Android, ONNX, performance, and license gates remain open.

**Final status: IMPLEMENTED — RUNTIME VERIFICATION PENDING**
