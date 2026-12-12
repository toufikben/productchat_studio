# Project instructions

## Device inspection — one inspector at a time (hard rule)

The physical phone is shared between concurrent inspection sessions.

1. **Before** opening/installing/running the app on the physical device, check
   the foreground app. If a foreign app (not the launcher, not ours) is in the
   foreground, **wait** — poll at a low rate until that app is **closed**.
   A closed app (launcher in foreground) is the signal the device is free.
   Do not start early, and never kill a non-owned background service.
2. The harness enforces this: `wait_device_free` in
   `.github/ci/emulator_check.sh` runs before the sweep.
3. **When your inspection ends, close the app** (`am force-stop` + go to the
   launcher). That closure is the hand-off that lets the next inspector begin.
   The harness does this at the end of every sweep (`handoff_close`).
4. Never run two inspections against the same device concurrently, even briefly.
