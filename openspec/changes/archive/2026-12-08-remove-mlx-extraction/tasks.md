# Tasks

## 1. Record the decision

- [x] 1.1 Add this change with the spike result, and archive `spike-2-mlx-extraction` without merging its deltas. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Remove the second runtime

- [x] 2.1 Delete the package dependencies, the loader, the weight UI, the extra variants, the kernel memory entitlements, `ci_scripts/macros.json`, `ci_scripts/Package.resolved`, and every `-skipMacroValidation` flag. Verify with `xcodegen generate` and an iPad simulator build that does not pass `-skipMacroValidation`.

## 3. Keep the eval for current and improved

- [x] 3.1 Keep the spike screen, the summary rows, mean latency, p95 latency, and peak memory, in German and English. Drop load time. Verify with unit tests, `python3 scripts/check-string-catalog.py`, `sh scripts/check-network.sh`, and the German UI test on the iPad simulator.

## 4. Screenshot

- [x] 4.1 Capture the German spike summary on the iPad simulator. Commit it under `docs/screenshots/remove-mlx-extraction/`. The sentences are the bundled fictional set.
