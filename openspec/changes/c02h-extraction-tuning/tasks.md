# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Guard and matcher

- [ ] 2.1 Add `GermanInflection` and use it in `SpanGuard`. Unit test the three ending pairs in both directions, the `Schläfenkopf` prefix, the rejected reverse and the rejected short prefix, and an unrelated word. Verify with Swift Testing.
- [ ] 2.2 Add `FieldMatchState.overlong` with allowance 2. Unit test a two-token frame as `match`, a three-token addition as `overlong`, a shorter Ist as `match`, and pain as an integer compare. Verify with Swift Testing.

## 3. Prompt

- [ ] 3.1 Make variant B the dictation default. Keep variant A behind `usePreviousPrompt` on the internal channel only. Unit test the channel and the flag. Verify with Swift Testing.
- [ ] 3.2 Add the field lines and the two fictional examples to variant B. Remove sentence 01. Unit test that the B instructions contain the field lines and contain none of the 12 sentences. Verify with Swift Testing.
- [ ] 3.3 Add German and English catalog strings for the previous-prompt toggle and for `overlong`. Verify with `python3 scripts/check-string-catalog.py`.

## 4. Replay and screenshots

- [ ] 4.1 Replay `OsteoPraxisTests/Fixtures/spike-result-2026-11-19.csv` through the guard and the matcher. Assert the improved drop count is at most 1, and that the full-sentence chief rows for sentences 02, 04, 07, and 10 are `overlong`. Verify with Swift Testing.
- [ ] 4.2 Show Soll, Ist, and `overlong` on the spike row. Capture the summary and that row, in German and English, under `docs/screenshots/c02h/`. Run unit and UI tests on the iPad Air 11-inch simulator.
- [ ] 4.3 Add the C02h roadmap row. Run `sh scripts/check-network.sh`.
