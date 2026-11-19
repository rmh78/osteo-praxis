# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Matcher and summary

- [x] 2.1 Grade text fields after `GermanInflection.stem`. Unit test `stechend` against `stechenden`, `dumpf` against `dumpfe`, and `pochend` against `pochende`. Verify with Swift Testing.
- [x] 2.2 Count a pass as `match` or `expected-empty-ok`, and every other state as a fail. Show `passes/fields` on the spike screen and in the CSV summary row. Unit test the definition. Verify with Swift Testing.
- [x] 2.3 State the pass rule in the German and English summary heading. Verify with `python3 scripts/check-string-catalog.py`.

## 3. Prompt and guard

- [x] 3.1 Update the variant B field lines, the two fictional examples, and the optional-schema guides. Unit test that the instructions contain the new rules and contain none of the 12 test sentences. Verify with Swift Testing.
- [x] 3.2 Add a SpanGuard test that `Schläfe` is kept inside `Schläfenkopfschmerzen`. Verify with Swift Testing.

## 4. Replay and screenshots

- [x] 4.1 Replay the listed variant B raw cells. Assert the three character repairs and the listed cells that stay fails. Record the inferred 60/70. Verify with Swift Testing.
- [x] 4.2 Capture the German spike screen with a character inflection marked Treffer and the summary line visible. Save it under `docs/screenshots/c02i/`. Run unit and UI tests on the iPad Air 11-inch (M4) simulator.
- [x] 4.3 Add the C02i roadmap row. Run `sh scripts/check-network.sh`.
