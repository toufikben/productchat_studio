# Incoming captures — physical phone, REAL photographs (primary)

Staged by `tool/ingest_emulator_evidence.py` from physical-device sweeps
(device IR7X5DJ7KZGEHMS8, arm64) run with **real high-resolution photographs**
(Wikimedia Commons, CC-licensed — see `docs/evidence/fixtures-real/`), not
synthetic drawings. Every pair's input photo was SHA-verified.

**24 of 24 tools wrote outputs on the phone.** Notable findings, all fixed
and re-verified on device:
- `tap_to_select`: .task bundle has a 2-byte prefix before the first zip
  header; current-Android ZipFile rejects it and ZipInputStream stops after
  the first entry. Fixed with a manual LFH walk (a68ec37) — passes on phone.
- `person_cutout` + `brighten_face`: main-isolate pixel loops ANR-killed
  the app on hi-res portraits (exit-info ANR). Fixed via background isolates
  (245fad3, 6c23726) — both pass on the 1350x1800 real portrait, and the
  user-visible freeze the owner reported was this ANR, now eliminated.
- `backdrop` uses the standard MODNet cut-out: BiRefNet peaks ~6GB PSS and
  was LMK-killed on an 8GB emulator (d662683).

Promotion into numbered folders remains a human decision; `02_portrait_blur`
carries the phone capture. The emulator staging (run 48343559075) and the
synthetic-phone staging are in git history (bd05f32, 135586e).

- `shadow` pair still predates the cut-out fix (its input cut-out was
  MODNet-degenerate); refresh pending a phone rerun with the U2Netp cut-out.
