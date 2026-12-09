# Incoming emulator captures

Staged by `tool/ingest_emulator_evidence.py` from the emulator-verify artifact
of run 48202840144 (commit beba8dd). Promotion into numbered evidence folders
is a human decision: an x86_64 emulator capture is a weaker claim than a
capture from the physical device, and several of these supersede offline
reproductions that the index in `../README.md` currently flags.

Pairs with suffix `''` and a "no output file written" verdict in meta.json are
failed operations from that run (auto frame, person cut-out, face light,
quality) - kept as the failure record, not as evidence of a working tool.
