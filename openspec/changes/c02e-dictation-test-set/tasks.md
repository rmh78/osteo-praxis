# Tasks

## 1. Spec

- [ ] 1.1 Add this change with proposal, design, and the voice-dictation, ai-structuring, and localization deltas. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Resource and matcher

- [ ] 2.1 Add `DictationTestSet` with the 12 sentences and eight expected slots from the ai-structuring delta. Verify with a Swift Testing test that the resource has 12 entries, ids `01` through `12`, and one slot for each `AnamnesisField`.
- [ ] 2.2 Add `FieldMatcher` and `FieldMatchState`. Verify with Swift Testing for each match state, number words, umlauts, empty expected, either-direction token containment, and integer pain comparison.

## 3. Trial and CSV

- [ ] 3.1 Store `testSentenceID` and the match states on `TrialDraft` and `DictationTrial`, and write them in `TrialCSV`. Verify with a Swift Testing test that a test-set trial round-trips the id and the eight states, and that a free-dictation row leaves those CSV cells empty. Existing CSV assertions stay green.

## 4. Screens and strings

- [ ] 4.1 Add the list, the prompted recording screen, and the Soll/Ist rows on the existing rating screen. Keep free dictation and the manual marks. Show extraction status and detail on the test-set result. Add German and English strings. Verify with `python3 scripts/check-string-catalog.py` and a UI test that opens the list, picks sentence `01`, and reaches the recording screen with the record control.
- [ ] 4.2 Capture iPad Air 11-inch simulator screenshots of the list, the recording screen with sentence `01`, and the Soll/Ist result from the DEBUG fixture outcome. Save them under `docs/screenshots/c02e/`. German is required. English shots of the same three screens are included.

## 5. Build

- [ ] 5.1 Generate the project and run the unit and UI tests on the iPad Air 11-inch simulator chosen by `scripts/choose-simulator.py`. Verify that the build and every test are green. Add the C02e row to `docs/roadmap.md`.
