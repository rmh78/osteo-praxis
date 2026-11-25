# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Variant B

- [x] 2.1 Keep variant A instructions and `AnamnesisGeneration` unchanged. Extend variant B field lines, the third example, and `OptionalAnamnesisGeneration` guides. Verify with `ExtractionSpikeTests.improvedPromptAddsLocaleAndFewShot`.
- [x] 2.2 Normalize variant B only, after the model returns. Verify with `ExtractionNormalizerTests` and `ExtractionSpikeTests.unavailableModelSkipsTheCallAndStillReports`.

## 3. Guard

- [x] 3.1 Keep either endpoint of a spoken `bis` range, and stop `kein`/`keine` at a clause boundary. Verify with `DictationTests.spokenIntensityReadsScalePhrases`, `DictationTests.keineSchmerzenBeimBueckenDropsTheAggravatingFactor`, and `DictationTests.negationStopsAtAClauseBoundary`.
- [x] 3.2 Replay the 2026-11-19 CSV without the normalizer. Verify with `SpikeReplayTests`.

## 4. Checks

- [x] 4.1 Run the unit tests and the UI tests. No screen changes, so no new screenshot.
- [x] 4.2 Run `python3 scripts/check-string-catalog.py` and `sh scripts/check-network.sh`.
