# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Cases and score

- [x] 2.1 Add sentences `13` through `20` with expected slots, and parse spoken pain including `so fünf bis sechs`. Unit test the phenomena and `ExpectedPain.parse`. Verify with Swift Testing.
- [x] 2.2 Report baseline, practice, and total on the spike screen and in the CSV. Baseline field count for a full run is 70. Practice field count is 55. Total is 125. Unit test the split. Verify with Swift Testing.
- [x] 2.3 Add the cohort and drop strings in German and English. Verify with `python3 scripts/check-string-catalog.py`.

## 3. Replay and screenshots

- [x] 3.1 Replay the 2026-11-19 CSV. The baseline field count stays 70 and the practice field count on that file is 0. The replay scores 42/70 and 45/70. Verify with Swift Testing.
- [x] 3.2 Capture German simulator screenshots of the test-set list, sentence `13`, and the split summary. The simulator on this Mac is iPad Air 11-inch (M4) on iOS 27.0. iOS 27.2 and the M3 simulator are not installed. Do not change prompts.
- [x] 3.3 Run `sh scripts/check-network.sh`. The internal channel gate stays the only way to open the test tools.
