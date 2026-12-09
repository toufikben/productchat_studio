# Incoming emulator captures

Staged by `tool/ingest_emulator_evidence.py` from the emulator-verify artifact
of run 48272649744 (commit cdd53a7). Promotion into numbered evidence folders
is a human decision - an emulator capture is a weaker claim than a capture
from the physical device.

Status in this run:
- Person cut-out and face light now work (mask-scale fix in cdd53a7):
  person alpha is a soft matte (31.6% transparent), face light changes
  16.7% of pixels.
- Quality wrote no output. Diagnosis from its logcat: the native bridge
  received a 224x3 input ("Input has 2016 floats, graph expects 150528") -
  runTensor read NHWC shape indices as if NCHW. Fixed alongside this staging.
- Replace background wrote no output and the app process died during the
  BiRefNet cut-out (launcher on the result screenshot). The session now
  loads with BASIC_OPT and no NNAPI EP; the next run also records the
  activity exit-info so a repeat death names its reason.
