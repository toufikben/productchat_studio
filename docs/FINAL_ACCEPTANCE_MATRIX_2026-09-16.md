# ProductChat Studio — Final acceptance matrix

**Verification rule:** A source-level change is not reported as runtime verified unless the corresponding Flutter, Android, or device command was actually executed on the current working tree.

| Area | Task | Status | Evidence | File(s) |
|---|---|---|---|---|
| P0 | Startup guards isolate optional Hive, billing, remote-config, and native failures | DONE — NOT RUNTIME VERIFIED | Source inspection shows per-service guards and fallback launch path; Flutter runtime was not available | `lib/main.dart` |
| P0 | Storage initialization has a guarded fallback | DONE — NOT RUNTIME VERIFIED | `storageService.init()` is guarded; SharedPreferences fallback map exists | `lib/main.dart`, `lib/services/storage_service.dart` |
| P0 | Router rejects malformed image/map extras without direct casts | DONE — NOT RUNTIME VERIFIED | Route builders now validate `String` and map entries and render a safe error screen | `lib/core/router.dart` |
| P0 | Corrupted cached model is not trusted | DONE — NOT RUNTIME VERIFIED | Existing cached model is SHA-256 checked; invalid file is deleted before download; `.part` is atomically renamed | `lib/services/model_manager.dart` |
| P0 | Tiny-image pixel access in fidelity, smart analysis, and compliance | DONE — NOT RUNTIME VERIFIED | Boundary coordinates are clamped; static scan found remaining accesses inside bounded loops or guarded helpers | `lib/services/product_fidelity_service.dart`, `lib/services/smart_analysis_service.dart`, `lib/services/compliance_service.dart` |
| Security | Cleartext Android traffic disabled | DONE — VERIFIED | XML parse passed and `usesCleartextTraffic="true"` scan returned no matches | `android/app/src/main/AndroidManifest.xml` |
| Security | Qwen removed from runtime architecture | DONE — VERIFIED | `rg -i qwen lib android pubspec.yaml` returned no matches; Dart/Kotlin runtime files and channel registration were deleted | `lib/`, `android/` |
| AI | Local relighting is connected to `AiService` | DONE — NOT RUNTIME VERIFIED | `AiService.apply(EditOp.relight)` now calls `RelightService`; no mask is required | `lib/services/ai_service.dart`, `lib/services/ai/relight_service.dart` |
| AI | Local enhancement uses classical processing when ESRGAN is unavailable | DONE — NOT RUNTIME VERIFIED | `BasicEnhanceService` is the explicit fallback; ESRGAN is not called unconditionally | `lib/services/ai_service.dart`, `lib/features/chat/chat_controller.dart` |
| AI | Shadow generation uses local alpha/offset/blur compositing | DONE — NOT RUNTIME VERIFIED | Source path uses alpha extraction, offset, repeated blur, opacity, and behind-product compositing | `lib/services/ai_service.dart` |
| AI | Background removal model inference | PARTIAL | Native bridges and controller paths exist, but ONNX inference was not executed on an Android device | `android/app/src/main/kotlin/com/productchat/studio/native/`, `lib/features/chat/chat_controller.dart` |
| AI | Inpainting through LaMa | PARTIAL | Native channel and mask contract exist; no device inference evidence on this commit | `lib/services/ai_service.dart`, `android/app/src/main/kotlin/com/productchat/studio/native/SeikaChannel.kt` |
| AI | Smart Product Photo adaptive pipeline | NOT IMPLEMENTED | No single verified planner/engine path covering analyze → isolate → background → lighting → shadow → fidelity → export was found | `lib/services/`, `lib/features/` |
| Models | Model download/checksum/atomic install | DONE — NOT RUNTIME VERIFIED | Static code path reviewed; no network download or checksum test executed in this environment | `lib/services/model_manager.dart` |
| Batch | Sequential processing avoids loading all images at once | DONE — NOT RUNTIME VERIFIED | `BatchService` processes one path per loop and stores path metadata, not decoded image lists | `lib/services/batch_service.dart` |
| Batch | Pause/resume/cancel/retry controls | PARTIAL | Sequential queue and failed state exist; pause/resume/cancel/retry are not implemented as complete user-facing controls | `lib/services/batch_service.dart`, `lib/features/batch/batch_screen.dart` |
| Export | Editor export writes an actual file | DONE — NOT RUNTIME VERIFIED | Editor now calls `ExportService.export` and reports the generated filesystem path | `lib/features/editor/editor_screen.dart`, `lib/services/compliance_service.dart` |
| History | History records output path and operation | DONE — NOT RUNTIME VERIFIED | `historyService.record` and storage-backed history paths are present; full rebuildable operation metadata is not complete | `lib/services/history_service.dart`, `lib/services/storage_service.dart` |
| UI | Home quick actions no longer have empty handlers | DONE — NOT RUNTIME VERIFIED | Actions route to Chat, Editor, or History; empty recent grid is replaced with an explicit empty state | `lib/features/home/home_screen.dart` |
| UI | Chat Studio dead image button removed | DONE — NOT RUNTIME VERIFIED | Empty callback was removed; remaining screen behavior still needs runtime UX review | `lib/features/chat/chat_studio_screen.dart` |
| UI | Full responsive/RTL/accessibility audit | BLOCKED | Flutter SDK and device/emulator are unavailable; source contains many hardcoded strings and requires a dedicated UI pass | `lib/features/`, `lib/widgets/` |
| Build | Flutter analyze | NOT EXECUTED | `flutter` and `dart` executables are not installed in the sandbox | repository-wide |
| Build | Flutter tests | NOT EXECUTED | Flutter test runner is unavailable in the sandbox | `test/` |
| Build | Debug APK / release APK / AAB | RELEASE BUILD NOT VERIFIED | No Flutter/Gradle build was executed on the current working tree; signing secrets were not supplied | `android/`, `.github/workflows/` |
| Device | Android startup/import/inference/export/history/batch | NOT VERIFIED ON DEVICE | No emulator or physical Android device is attached | Android runtime |
| Performance | Model load, inference, peak RAM, export time, batch throughput | NOT MEASURED | No device runtime or benchmark was available | Android runtime |
| License | Model commercial safety | LICENSE NOT VERIFIED | Repository documentation records license questions; no independent legal verification was performed | `docs/MODEL_LICENSES.md` |

## Second-audit findings

The second audit found and fixed three concrete regressions that were not covered by the earlier change: direct router casts, the unsupported `Relight` branch in `AiService`, and out-of-bounds corner sampling in compliance. It also removed an empty Chat Studio image handler and replaced the editor's `Export requested` snackbar with an actual export call.

The repository still contains historical Qwen mentions in audit and research documents. These are not imported, compiled, registered, or used by runtime code. The runtime scan over `lib/`, `android/`, and `pubspec.yaml` is clean.

## Bug list

### CRITICAL

No additional critical issue was established by static inspection. Device/runtime verification is still required before release claims.

### HIGH

The complete Smart Product Photo adaptive pipeline is not implemented as one verified end-to-end path. Batch pause/resume/cancel/retry behavior is incomplete. Flutter analysis, tests, and Android builds have not been executed on this working tree.

### MEDIUM

The UI still has broad localization and responsive-design debt. The current history representation stores output references and operation names but not a complete replayable operation graph. Model licenses and real tensor contracts remain unverified on device.

### LOW

Some legacy services and hardcoded user-facing strings remain outside the repaired paths. Historical audit documents mention removed integrations by design.

## Final status

**PARTIALLY IMPLEMENTED**

This status is intentional. The local runtime cleanup and source-level safety fixes are implemented, but the mandatory Flutter test gate, Android build, device inference, performance measurements, and complete UI/Smart Product Photo scope are not verified or complete.
