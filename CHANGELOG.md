# Changelog

## Unreleased

- Restored the Android Gradle Wrapper and unified the Android package identity.
- Removed obsolete asset declarations and duplicate native entrypoint files.
- Hardened model downloads with resumable transfers and optional SHA-256 verification.
- Fixed app freeze/exit on AI buttons: removeBg, inpaint and upscale now run on
  background threads and report results on the main looper.
- Added MODEL_NOT_LOADED guards to inpaint/upscale and IMAGE_TOO_SMALL
  validation before PatchMatch, with actionable Dart-side messages.
- Documented model requirements in docs/MODEL_SETUP_GUIDE.md and the full crash
  report in docs/إصلاح_تجميد_التطبيق.md.
