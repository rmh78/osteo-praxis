# Proposal

## Why

Spike 2 measured two on-device checkpoints against variant B on the same 70 baseline fields. C-qwen3-4b scored 64/70 with 2 drops, mean latency 19.4 s, p95 29.9 s. C-ministral-3b scored 45/70 with 22 drops. Variant B scored 60/70 with 3 drops, mean latency 10.5 s. The decision on 2026-11-25 is to drop that runtime and tune B.

## What Changes

- Remove the two extra extraction cases, their weight download, the delete control, and the model loader.
- Remove the package dependencies that existed only for that loader, the two kernel memory entitlements, and the macro-validation skip.
- Keep the internal spike on `current` and `improved`. Keep mean latency, p95 latency, and peak memory. Drop load time.
- Archive `spike-2-mlx-extraction` without merging its deltas into `openspec/specs/`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: The spike runs `current` and `improved` only. The CSV keeps summary rows plus mean latency, p95 latency, and peak memory. Dictation stays on B.
- `localization`: The run control again says that it starts both variants. The three metric labels stay in German and English. The variant C strings go away.

## Impact

- Production dictation still uses variant B. The internal previous-prompt toggle still selects variant A.
- The change stays inside extraction. It does not diagnose, raise a red flag, or suggest a test or a treatment.
- No network calls. The app has no third-party model package.
- Screenshots and the CSV use the bundled fictional sentences only.
