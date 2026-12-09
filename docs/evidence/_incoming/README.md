# Incoming emulator captures

Staged by `tool/ingest_emulator_evidence.py` from the emulator-verify artifact
of run 48261687305 (commit 70ee587): the full 24-tool sweep on the x86_64
emulator with all 18 models staged. Promotion into numbered evidence folders
is a human decision - an emulator capture is a weaker claim than a capture
from the physical device, and several of these supersede the offline
reproductions that the index in `../README.md` currently flags.

Quality is the one failure in this run: no output file was written. Its
logcat is in the run artifact (`quality.logcat.txt`). Person cut-out and
face light captured in this run are exact copies of their inputs - a mask
double-scaling defect in `portrait_engine.dart`, fixed in the commit that
follows this staging; re-capture pending.
