# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Package and entitlements

- [ ] 2.1 Pin mlx-swift-lm 3.33.0 in `project.yml` and link `MLXLLM`, `MLXVLM`, `MLXLMCommon`, and `MLXHuggingFace` on the app target only. Add the HuggingFace and Tokenizers products the macros need. Set Release `SWIFT_OPTIMIZATION_LEVEL` to `-O`. Add the two memory entitlements. Verify with `xcodegen generate`.

## 3. Parser, metrics, and production path

- [ ] 3.1 Add C variants, `MLXCandidate`, `MLXWeightState`, `MLXDownloadGate`, `MLXAnamnesisJSON`, and `SpikeVariantMetrics`. Keep `SpikeScore.tally` as it is. Skip unrun variants in `summarize`. Verify with Swift Testing. No download in tests.
- [ ] 3.2 Keep `ExtractionSelection.dictationVariant` on `.current` or `.improved` only. Keep `OnDeviceExtractor` on B. Verify with Swift Testing.

## 4. UI and strings

- [ ] 4.1 Add the variant C section, Simulator banner, download progress, delete, and per-variant metrics. Update `spike.run`. Add German and English catalog strings. Verify with `python3 scripts/check-string-catalog.py`.
- [ ] 4.2 Add the UI-test launch argument and German attachments `spike-mlx-download-de` and `spike-mlx-summary-de`. Keep the existing spike assertions.

## 5. Build

- [ ] 5.1 Run `sh scripts/check-network.sh`. Run unit tests on the iPad Air 11-inch (M4) simulator, or the destination `python3 scripts/choose-simulator.py` would pick. Build Release with `CODE_SIGNING_ALLOWED=NO`. Record whether MLX linked for the iOS Simulator.
