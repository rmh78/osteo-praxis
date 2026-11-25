# Proposal

Superseded on 2026-11-25 by `remove-mlx-extraction`. These deltas were not merged into `openspec/specs/`. Do not apply them. The measured result is recorded on that change.

## Why

Variant B on device is the current baseline. It scores 60/70 with 3 drops on the baseline set, 47/55 with 1 drop on the practice set, and 107/125 with 4 drops in total. Harald wants to measure whether on-device MLX Qwen3 4B 4-bit and Ministral 3B 4-bit extract the same 8 anamnesis fields better than that. The quality bar he will judge later is baseline at least 63/70 with at most 1 drop. This change wires that measurement. It does not claim that score.

## What Changes

- Keep `ExtractionVariant` as the registry. Keep `current` (A) and `improved` (B). Add two C cases whose `rawValue` is `C-qwen3-4b` and `C-ministral-3b`.
- Add `MLXCandidate` as the weight registry, `MLXWeightState` as the download state machine, and `MLXDownloadGate` that allows the internal channel only.
- Parse C model text through `MLXAnamnesisJSON` into `RawAnamnesis`. After that, use the existing `SchemaMapping.quoted` → `SpanGuard.apply` → `FieldMatcher.compare` path.
- Run A and B on every spike run. Run a C variant only when its weights are `.ready`. The UI-test fixture is the exception and supplies C text with no download.
- Export latency, p95 latency, peak `phys_footprint`, and load time per variant that ran.
- Show a variant C section on the internal spike screen, with German and English strings. On Simulator, show a banner that MLX does not run there and that C figures are a stub.
- Keep production dictation on B. `ExtractionSelection.dictationVariant` still returns only `.current` or `.improved`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: The internal spike can download two MLX 4-bit candidates, run them as variant C, parse JSON into the existing guard path, and export latency and memory. Production extraction stays on variant B.
- `localization`: Variant C, download, Simulator banner, run, and metric strings exist in German and English.

## Impact

- App Store and hidden-channel behavior does not change. The spike screen stays internal-only. The download function still checks the gate.
- C does not diagnose, raise a red flag, or suggest treatment. Quotes must be transcript spans. SpanGuard still drops unsupported values.
- Hub download stays inside mlx-swift-lm. App Swift does not contain `URLSession`, `URLRequest`, `import Network`, `NWConnection`, or `PrivateCloudCompute`.
- Weights are public model files, not patient data. Patient data still does not leave the device.
- The 63/70 bar is an acceptance criterion Harald measures on TestFlight. This change does not invent that number.
