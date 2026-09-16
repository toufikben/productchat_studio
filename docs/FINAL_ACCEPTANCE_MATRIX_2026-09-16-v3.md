# ProductChat Studio — Final Acceptance Matrix v3

Statuses are reassessed against the current working tree. No runtime result is inferred from source code or workflow YAML.

| ID | Area | Task | Status | Evidence | Files | Runtime Tested |
|---|---|---|---|---|---|---|
| AUDIT-001 | Audit | Baseline and working-tree review | DONE — NOT RUNTIME VERIFIED | `git status`, `git diff --check`, source scans, and targeted file reads executed in this session | repository-wide | No |
| AI-001 | Smart Photo | Unified validation → analysis → plan → conditional operations → fidelity → compliance → export → history pipeline | DONE — NOT RUNTIME VERIFIED | `SmartProductPhotoEngine.run` contains each stage and validates output existence before history | `lib/services/smart_product_photo_engine.dart` | No |
| AI-002 | Planner | Public deterministic planner contract | DONE — NOT RUNTIME VERIFIED | `SmartProductPhotoEngine.plan` returns structured analysis, plan flags, and reasons without native inference | `lib/services/smart_product_photo_engine.dart` | No |
| AI-003 | Background | Dedicated MI-GAN removal path separate from LaMa inpainting | PARTIAL | Native source documents MI-GAN alpha path and LaMa image+mask path; no device inference evidence | `MIGanChannel.kt`, `SeikaChannel.kt` | No |
| AI-004 | Relight | Local Relight service with input/output error path | DONE — NOT RUNTIME VERIFIED | `AiService` delegates to `RelightService`; missing/invalid input is handled in the service contract | `lib/services/ai_service.dart`, `lib/services/ai/relight_service.dart` | No |
| AI-005 | Shadow | Local deterministic shadow compositing | DONE — NOT RUNTIME VERIFIED | Existing alpha/offset/blur/compositing implementation reviewed; no device edge-case run | `lib/services/ai_service.dart` | No |
| AI-006 | Fidelity | PASS/WARNING/REJECT product protection | DONE — NOT RUNTIME VERIFIED | Multi-metric fidelity service and bounds-safe pixel sampling reviewed | `lib/services/product_fidelity_service.dart` | No |
| BATCH-001 | Batch | Queue state machine and one-item-at-a-time processing | DONE — NOT RUNTIME VERIFIED | Batch service exposes item states and processes sequentially; source gate passes | `lib/services/batch_service.dart` | No |
| BATCH-002 | Batch | Pause/resume/cancel/retry/remove/clear transitions | DONE — NOT RUNTIME VERIFIED | Methods and UI controls exist; cancellation marks queued items and retry filters failed items | `lib/services/batch_service.dart`, `lib/features/batch/batch_screen.dart` | No |
| STORAGE-001 | Storage | Single owner for credits and generated history | DONE — NOT RUNTIME VERIFIED | Home now reads `HistoryService` and `StorageService.getCredits`; inventory documents remaining legacy keys | `lib/features/home/home_screen.dart`, `lib/services/storage_service.dart`, `docs/STORAGE_INVENTORY_2026-09-16.md` | No |
| STORAGE-002 | Storage | Non-destructive legacy compatibility | DONE — NOT RUNTIME VERIFIED | `HistoryEntry.fromJson` accepts old path/operation/timestamp records; no data deletion migration executed | `lib/services/history_service.dart` | No |
| HISTORY-001 | History | Rebuildable operation metadata serialization | DONE — NOT RUNTIME VERIFIED | Metadata fields, serialization, and legacy parsing implemented; tests added but not run | `lib/services/history_service.dart`, `test/history_brand_service_test.dart`, `test/smart_pipeline_contract_test.dart` | No |
| MODEL-001 | Model | Checksum, partial download, atomic rename, corrupt-file removal | DONE — NOT RUNTIME VERIFIED | Model manager source reviewed; no network/download run | `lib/services/model_manager.dart` | No |
| MODEL-002 | Model | Native tensor contracts documented | NOT RUNTIME VERIFIED | Contracts transcribed from Kotlin implementation; device load/inference was not executed | `docs/MODEL_RUNTIME_CONTRACTS.md`, `android/.../MIGanChannel.kt`, `SeikaChannel.kt` | No |
| LICENSE-001 | License | Model source/license/redistribution/attribution gate | LICENSE NOT VERIFIED | Source links are listed; independent legal and weight-license verification was not performed | `docs/MODEL_LICENSES.md` | No |
| MEMORY-001 | Memory | Device profile and bounded working dimensions | DONE — NOT RUNTIME VERIFIED | `MemoryPolicy` source and unit contract added; native peak memory not measured | `lib/services/memory_policy.dart`, `test/smart_pipeline_contract_test.dart` | No |
| ROUTER-001 | Router | Malformed extras do not use direct casts | DONE — NOT RUNTIME VERIFIED | Regression scan found no direct `s.extra as` or `state.extra as` | `lib/core/router.dart` | Source only |
| SECURITY-001 | Security | Runtime cloud-AI/Qwen/cleartext scan | DONE — VERIFIED | `rg` runtime scan found no Qwen/OpenAI/Gemini/API-key matches; cleartext scan empty; Manifest XML parsed successfully | `lib/`, `android/`, `pubspec.yaml`, `AndroidManifest.xml` | Source only |
| SECURITY-002 | Security | Marketplace Authorization headers | PARTIAL | Authorization exists only in optional marketplace integration and uses user-entered credentials; no cloud-AI use; production security review remains open | `lib/features/settings/marketplace_screen.dart` | No |
| UI-001 | UI truth | Smart Photo, Batch, Home, Export paths are wired | DONE — NOT RUNTIME VERIFIED | Smart button, Batch controls, real export, History-backed Home paths are source-linked | `lib/features/chat/chat_screen.dart`, `lib/features/batch/`, `lib/features/home/`, `lib/features/editor/` | No |
| UI-002 | UI | Arabic/English/French RTL/responsive/accessibility visual audit | BLOCKED | Flutter/device unavailable; hardcoded strings and visual behavior cannot be honestly verified | `lib/features/`, `lib/l10n/` | No |
| TEST-001 | Tests | Planner, invalid input, memory, history metadata, batch cancellation contracts | NOT EXECUTED | Tests were added/updated, but Flutter test runner is unavailable | `test/smart_pipeline_contract_test.dart` | No |
| BUILD-001 | Build | `flutter analyze`, `flutter test`, `flutter pub get` | NOT EXECUTED | `flutter` and `dart` commands are unavailable | `pubspec.yaml`, `test/` | No |
| BUILD-002 | Build | Debug APK, release APK, AAB | RELEASE BUILD NOT VERIFIED | Flutter and Gradle are unavailable; workflow YAML is not treated as evidence | `android/`, `.github/workflows/` | No |
| SIGN-001 | Signing | Production keystore/release signing | BLOCKED | Production signing secrets/keystore were not provided or available | `android/`, `.github/workflows/` | No |
| DEVICE-001 | Android | App launch/import/edit/export/history/batch/offline | NOT VERIFIED ON DEVICE | `adb` is unavailable and no device/emulator is attached | Android runtime | No |
| ONNX-001 | Android AI | MI-GAN/LaMa/ESRGAN load→inference→output | NOT RUNTIME VERIFIED | Kotlin contracts are documented, but no Android inference was executed | native channels, model files | No |
| PERF-001 | Performance | Startup/model/inference/export/batch/memory measurements | NOT MEASURED | No Android runtime or benchmark was available | `docs/PERFORMANCE_REPORT.md` | No |
| REG-001 | Regression | Final diff and runtime scan | DONE — VERIFIED | `git diff --check` and final source gates passed in this session | repository-wide | Source only |

## Decision

The release gates remain open because Flutter tests, builds, Android runtime, ONNX inference, performance, and license verification were not executed or resolved.

**Final status: PARTIALLY IMPLEMENTED**
