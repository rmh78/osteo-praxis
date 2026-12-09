# Proposal

## Why

Variant B is the only on-device prompt, and the 2026-11-25 TestFlight run still misses fields for reasons that repeat: placeholders instead of empty, a trigger that copies the time or the complaint, a since-when that includes the event or a rejected number, a localisation that copies the complaint or invents a side, a missing quality word, a spoken pain range, and an article ending that SpanGuard drops. The fixes are generic field rules and a verbatim window, not per-sentence patches.

## What Changes

- Keep variant A instructions and its required schema unchanged.
- Tighten variant B instructions and the optional `@Guide` text: empty means an empty string, copy a contiguous span, keep the shortest time and the shortest cause, and use the lower number of a spoken range.
- After variant B generation, normalize before SpanGuard. Clear known placeholders. Realign an article or one German ending to the transcript window. Apply the field rules below. A value that is not a contiguous window of the transcript does not pass.
- Keep a spoken `bis` range as one endpoint so SpanGuard can store it. A `kein`/`keine` negation does not cross a comma.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: Variant B normalizes placeholders, spans, time, cause, place, quality, and pain ranges before SpanGuard. Variant A does not.

## Impact

- Dictation still uses variant B. The spike still runs A and B. The CSV columns do not change.
- The change stays inside extraction. It does not diagnose, raise a red flag, or suggest a test or a treatment.
- No network calls. The normalizer is a pure function. Unit tests use the fictional test sentences. They do not call the model.
- The 63/70 bar is still an on-device measurement. This change does not claim that score.
