# Incoming emulator captures

Staged by `tool/ingest_emulator_evidence.py` from the emulator-verify artifact
of run 48343559075 (commit d662683): the full 24-tool sweep on the x86_64
emulator with all 18 models staged. **All 24 tools wrote outputs in this run.**
Promotion into numbered evidence folders is a human decision - an emulator
capture is a weaker claim than a capture from the physical device.

Notes per tool (measured in each folder's meta.json):
- Replace background now composites the MODNet cut-out (BiRefNet peaked at
  ~6GB PSS and was LMK-killed; see the fix commit on this branch).
- Quality's after.png is pixel-identical to its input by design; the two
  NIMA scores travel in EditResult metadata, and no text chunks are embedded
  in the file.
- Read label's recognised text is recorded in its meta.json and matches the
  printed label exactly.
- Portrait blur's pixel diff is small because the synthetic backdrop is a
  smooth gradient; low light shows CPGA tiling seams on the dark fixture.
- Two pairs from this run are promoted into numbered folders (02, 03),
  superseding offline reproductions; the rest stay staged here.
