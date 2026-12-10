# Incoming captures — physical phone (primary)

Staged by `tool/ingest_emulator_evidence.py` from the physical-device sweep
(device IR7X5DJ7KZGEHMS8, arm64, app built by emulator-verify.yml commit
d662683, installed via adb). 23 of 24 tools wrote outputs on the phone;
every pair's input photo was SHA-verified against its fixture.

- `tap_to_select` wrote no output on the phone: the staged
  `interactive_segmentation.task` copy in the app was corrupt
  (`ZipException: invalid LFH signature` in MagicTouchChannel, native log).
  The emulator pair for this tool remains valid; a phone re-run needs the
  model file re-pushed first.
- `publish` wrote its marketplace file; the in-app verdict sits below the
  fold and was not captured on screen.
- The previous emulator staging (run 48343559075) is in git history
  (commit bd05f32). One pair is byte-identical between the two runs:
  `auto_frame`'s 364x364 crop.

Promotion into numbered folders remains a human decision; `02_portrait_blur`
now carries the phone capture (see its meta.json).
