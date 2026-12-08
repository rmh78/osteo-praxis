# Proposal

## Why

The test set shows when an extracted field misses the expected value. It does not show whether the on-device model returned nothing, or whether SpanGuard discarded a value the model did return. Harald needs that split, and a second prompt he can compare on the same 12 sentences.

## What Changes

- Add a DEBUG-only extraction spike. It sends each of the 12 test-set sentences through as a fixed transcript. It does not use the microphone.
- Run two variants. A is the current prompt and schema. B adds the locale line, greedy sampling, optional generable fields, and one short German example taken from the test set.
- Show and export, per sentence and variant, the raw model fields, the fields after SpanGuard, the C02e match state, model availability, and latency.
- Show a summary of matches against expected non-empty fields, and how many values SpanGuard dropped.
- A DEBUG toggle can make variant B the extractor used by dictation. The default stays variant A. Release builds have no toggle and no spike screen.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: A DEBUG spike compares two on-device extraction variants and records raw output before the span guard.
- `localization`: Spike strings exist in German and English.

## Impact

- Dictation still uses the current prompt unless the DEBUG toggle is on. The toggle is absent from Release.
- The spike does not diagnose, raise a red flag, or suggest treatment. It only records what the model returned and what the guard kept.
- No network calls and no new dependencies. The model call sits behind a protocol. Tests use a fake.
