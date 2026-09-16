# Performance report

## Status

**NOT MEASURED.** No Flutter SDK, Android emulator, or physical Android device was available for this working tree. The project therefore has no honest measurements for cold startup, model download, model load, ONNX inference, export time, batch throughput, or peak memory.

## Measurement plan

When an Android runtime is available, record the commit, device model, Android version, RAM profile, image dimensions, model checksum, cold/warm state, and cancellation state for each measurement. Capture cold startup, model download, model load, inference, export, one-at-a-time batch throughput, and peak memory. Do not compare results across devices without recording these variables.

## Source-level safeguards added

The current source includes a sequential batch queue, bounded inference dimensions through `MemoryPolicy`, lazy model download paths, and explicit cleanup/error boundaries. These are implementation safeguards, not performance measurements.
