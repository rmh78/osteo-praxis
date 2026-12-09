# Proposal

## Why

Harald's on-device run of the C02h TestFlight build on 2026-11-19 scored variant A 43/70 with 8 drops and variant B 57/70 with 3 drops. Three character cells failed only because the grader compared German endings that SpanGuard already folds: `stechend` against `stechenden`, `dumpf` against `dumpfe`, and `pochend` against `pochende`. The same run left localisation empty when the region sat inside a compound, and it stored the starting event in since-when. The summary fraction also hides failures. It counts `match` only among fields whose Soll is non-empty, so two `unexpected-value` cells sit outside the 70 and a manual count of non-passes is 15.

## What Changes

- Grade Soll against Ist with the same case, punctuation, and one-ending fold SpanGuard already uses. `GermanInflection.stem` stays the only copy of that fold.
- Count a pass as `match` or `expected-empty-ok`. Every other state is a fail. Show that fraction on the spike screen and in the CSV summary row.
- Tighten the variant B field lines so localisation reads a region inside a compound, since-when keeps only the time span, trigger keeps the event even inside a `seit` phrase, and character rejects `schlimmer` and `besser`.
- Add a SpanGuard test that a region prefix inside a compound is kept.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: The matcher folds one German ending. The spike summary counts `match` and `expected-empty-ok` as passes. Variant B field lines separate time, event, compound region, and quality words.
- `localization`: The spike summary heading states that pass rule in German and in English.

## Impact

- Grading and the variant B prompt change. The app still only copies dictated words into reviewable fields. It does not diagnose, raise a red flag, or suggest a test or a treatment.
- The device CSV of the full C02h run is not in the repo. The replay fixture holds the raw cells named in that run's failure list. The inferred variant B match count is 60/70 after the three character repairs. Unlisted cells are not invented.
- No network calls and no stemming library.
