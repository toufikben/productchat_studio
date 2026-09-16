# ProductChat Studio — acceptance matrix v2

All statuses below use the allowed vocabulary from the execution protocol. Runtime claims are limited to commands that were actually executed on the current working tree.

| ID | Area | Task | Status | Evidence | Files | Runtime Tested |
|---|---|---|---|---|---|---|
| P0-001 | Audit | Repository/source audit and documentation comparison | DONE — NOT RUNTIME VERIFIED | Source scans and file reviews executed in the sandbox; Flutter runtime unavailable | `lib/`, `android/`, `test/`, `docs/` | No |
| AI-001 | Architecture | Local Smart Product Photo Planner and Engine | DONE — NOT RUNTIME VERIFIED | New engine performs validation → analysis → conditional local steps → fidelity → compliance → export → history | `lib/services/smart_product_photo_engine.dart` | No |
| AI-002 | Planner | Structured image analysis and adaptive decisions | DONE — NOT RUNTIME VERIFIED | `SmartImageAnalysis` and `SmartProcessingPlan` expose dimensions, brightness, coverage, confidence, reasons, and skip decisions | `lib/services/smart_product_photo_engine.dart`, `lib/services/smart_analysis_service.dart` | No |
| AI-003 | Relight | `AiService` delegates Relight to local `RelightService` | DONE — NOT RUNTIME VERIFIED | Source path is `AiService → RelightService`; no unnecessary mask contract | `lib/services/ai_service.dart`, `lib/services/ai/relight_service.dart` | No |
| AI-004 | Shadow | Deterministic local alpha/offset/blur compositing | DONE — NOT RUNTIME VERIFIED | Existing service extracts alpha, shifts, blurs, applies opacity, and composites behind source | `lib/services/ai_service.dart` | No |
| AI-005 | Background | Segmentation/removal and LaMa separation | PARTIAL | Native paths exist, but Android ONNX execution and tensor output were not run | `android/app/src/main/kotlin/com/productchat/studio/native/`, `lib/services/ai_service.dart` | No |
| AI-006 | Fidelity | Multi-metric product identity protection | DONE — NOT RUNTIME VERIFIED | Color, luminance, silhouette coverage, aspect, edges, weighted PASS/WARNING/REJECT logic present; tiny-image accesses clamped | `lib/services/product_fidelity_service.dart` | No |
| BATCH-001 | Batch | Sequential queue with item states and real progress | DONE — NOT RUNTIME VERIFIED | Queue processes one input at a time and exposes per-item `QUEUED/PROCESSING/COMPLETED/FAILED/CANCELLED` | `lib/services/batch_service.dart` | No |
| BATCH-002 | Batch | Pause, resume, cancel, retry failed/single item, remove, clear completed | DONE — NOT RUNTIME VERIFIED | Public service methods and UI controls added; cancellation prevents queued items from starting | `lib/services/batch_service.dart`, `lib/features/batch/batch_screen.dart` | No |
| EXPORT-001 | Export | Actual filesystem export with format/quality/size | DONE — NOT RUNTIME VERIFIED | Editor calls `ExportService.export`, checks output existence, and only then shows success | `lib/features/editor/editor_screen.dart`, `lib/services/compliance_service.dart` | No |
| HISTORY-001 | History | Replayable operation metadata with legacy-compatible reads | DONE — NOT RUNTIME VERIFIED | History now stores original path, operations, parameters, model versions, fidelity, export format, dimensions, and status | `lib/services/history_service.dart` | No |
| STORAGE-001 | Storage | SharedPreferences source for credits and versioned history | PARTIAL | Home no longer reads duplicate Hive credits; other legacy Hive services still exist and need migration audit | `lib/services/storage_service.dart`, `lib/features/home/home_screen.dart` | No |
| MEMORY-001 | Memory | Device profile and bounded inference dimensions | DONE — NOT RUNTIME VERIFIED | `MemoryPolicy` provides LOW/BALANCED/HIGH profiles and max dimensions; native peak RSS not measured | `lib/services/memory_policy.dart` | No |
| MODEL-001 | Model manager | Verify cached checksum, delete invalid, partial download, atomic rename | DONE — NOT RUNTIME VERIFIED | Static path reviewed; no download/device test executed | `lib/services/model_manager.dart` | No |
| MODEL-002 | Licensing | Model source/license/commercial status | LICENSE NOT VERIFIED | Repository license document has source links, but no independent legal verification was performed | `docs/MODEL_LICENSES.md` | No |
| SECURITY-001 | Security | Remove runtime Qwen/cloud references and cleartext traffic | DONE — VERIFIED | `rg` runtime scan returned no Qwen or direct route casts; cleartext scan and XML parse passed | `lib/`, `android/`, `pubspec.yaml`, `AndroidManifest.xml` | Source only |
| ROUTER-001 | Router | Validate missing, wrong-type, and malformed route extras | DONE — NOT RUNTIME VERIFIED | Typed helper functions and invalid-route screen added | `lib/core/router.dart` | No |
| UI-001 | UI truth | Remove dead Home/Chat/Export callbacks | DONE — NOT RUNTIME VERIFIED | Home actions route to real screens, Chat dead image button removed, Editor performs export | `lib/features/home/home_screen.dart`, `lib/features/chat/chat_studio_screen.dart`, `lib/features/editor/editor_screen.dart` | No |
| TEST-001 | Tests | Add smart pipeline, memory, history metadata, batch cancellation tests | NOT EXECUTED | Test file added but Flutter test runner is unavailable | `test/smart_pipeline_contract_test.dart` | No |
| BUILD-001 | Build | Flutter analyze and tests | NOT EXECUTED | `flutter` and `dart` executables are unavailable in the sandbox | `pubspec.yaml`, `test/` | No |
| BUILD-002 | Build | Debug/release APK/AAB | RELEASE BUILD NOT VERIFIED | No Flutter/Gradle build was executed on the current tree | `android/`, `.github/workflows/` | No |
| DEVICE-001 | Android | Import, local inference, batch, restart, offline flow | NOT VERIFIED ON DEVICE | No emulator or physical Android device is attached | Android runtime | No |
| PERF-001 | Performance | Startup/model/inference/export/batch/RAM measurements | NOT MEASURED | No Android runtime or benchmark environment available | `docs/PERFORMANCE_REPORT.md` | No |
| UI-002 | UI | Full Arabic/English/French RTL, accessibility, responsive audit | BLOCKED | Requires Flutter runtime and visual/device checks; broad hardcoded strings remain | `lib/features/`, `lib/widgets/` | No |

## Final bug list

### CRITICAL

No new critical defect was established by source inspection. This is not a release clearance because runtime and build gates are pending.

### HIGH

Smart Product Photo background replacement and inpainting are represented as planner capabilities but are not executed by the new engine. Native ONNX inference is not runtime verified. Flutter analyze, tests, and Android builds have not been executed. Billing production security is not independently verified.

### MEDIUM

Storage still has legacy Hive consumers beside the SharedPreferences abstraction. Full localization, RTL, accessibility, responsive-layout, and visual-overflow review remains incomplete. Model tensor contracts and commercial licensing remain unverified.

### LOW

Historical documents contain references to removed cloud integrations. These are documentation-only and excluded from runtime/build paths.

## Final status

**PARTIALLY IMPLEMENTED**
