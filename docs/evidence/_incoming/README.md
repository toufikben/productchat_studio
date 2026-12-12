# Incoming captures — physical phone, REAL photographs (primary)

Staged by `tool/ingest_emulator_evidence.py` from the physical-device sweep
(device IR7X5DJ7KZGEHMS8, arm64) run with **real high-resolution photographs**
(Wikimedia Commons, CC-licensed — see `docs/evidence/fixtures-real/` and each
file's provenance there), not synthetic drawings. Every pair's input photo
was SHA-verified against its fixture byte-for-byte.

- 23 of 24 tools wrote outputs.
- `person_cutout` wrote none: the app ANR-killed mid-operation on the
  1800px portrait (exit-info reason ANR; main-isolate pixel loops). Fixed by
  moving compositing to a background isolate (commit 245fad3); phone retest
  with the new build is pending a stable device window. The emulator pair
  for this tool (run 48343559075, git history) worked at 768px.
- `tap_to_select` PASSED on the phone with the manual LFH unzip fix
  (commit a68ec37) — the .task bundle's 2-byte prefix defeated ZipFile on
  this Android version while the API 34 emulator tolerated it.
- `publish` wrote its marketplace JPEG; the in-app verdict was captured
  this time ("Open in editor" seen).
- Read-label OCR on the dense bilingual coffee label is noisy at small
  sizes (honest result; the clean synthetic label read perfectly).

The previous synthetic-phone staging is in git history (commit 135586e);
the emulator staging before it in bd05f32.
