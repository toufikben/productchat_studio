# Local-first refactor status

## Implemented in this change

The Android runtime no longer registers or imports the removed cloud conversational editor. Qwen-related Dart and Kotlin runtime files were deleted, the feature flag was removed, and conversational/recipe dispatch now returns an explicit offline-capability message instead of attempting a remote request. Historical research documents may still mention the former integration, but `lib/`, `android/`, `pubspec.yaml`, and runtime configuration contain no Qwen reference.

`AiService` now validates the operation contract before native work. It rejects empty paths, missing masks, and missing image files with structured `EditResult` failures. Relighting is not silently routed through an unrelated service.

`ModelManager` no longer trusts an existing model file blindly. A cached file is returned only when its configured SHA-256 is valid or the project explicitly marks the checksum as unavailable. Invalid cached files are removed before download, downloads continue through a `.part` file, and the verified file is renamed atomically.

Product fidelity validation now compares color, luminance, estimated silhouette coverage, aspect ratio, edge density, and a weighted score. Results are classified as `PASS`, `WARNING`, or `REJECT` through `FidelityStatus`. Pixel sampling is bounds-safe for very small images in the fidelity, smart-analysis, and compliance services.

Android cleartext traffic was disabled in the main manifest. HTTPS remains available for optional model downloads; core editing continues to use local processing and native/local bridges.

## Verification status

Repository-level checks completed in this environment include a runtime reference scan, Git diff inspection, and manifest/model-manager review. Flutter and Dart SDKs are not installed in the sandbox, so `flutter analyze`, `flutter test`, and Android compilation could not be rerun here. The existing historical build report must not be treated as validation of this commit.

The next required validation is to run the pinned Flutter toolchain, localization generation, `flutter analyze`, the complete test suite, a debug APK build, and an Android device/emulator smoke test for native inference and model checksum handling.

The second audit also connected local relighting to `AiService`, replaced direct router casts with validated route arguments, made compliance corner sampling safe for tiny images, and replaced the editor's export-only snackbar with a real `ExportService` call. These changes are source-verified only until the Flutter test gate and Android runtime checks are executed.

The final hardening pass added the public Smart Photo planner contract, a sequential Batch state machine with pause/resume/cancel/retry controls, replayable History metadata, a non-destructive storage inventory, device-profile memory policy, native ONNX contract documentation, and the v3 acceptance matrix. None of these additions are claimed as runtime verified because the required Flutter and Android tools are unavailable in this environment.

## Explicitly not claimed as complete

The full UI redesign, production-grade segmentation model validation, Android runtime inference benchmarks, signed release evidence, and external billing setup remain separate work items. No cloud AI has been reintroduced to satisfy those items.
