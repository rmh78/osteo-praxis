# Design

## Context

The internal spike already runs variant A (`current`) and variant B (`improved`) through Foundation Models. Production dictation uses B. The previous-prompt toggle on the internal spike still selects A. Harald needs a third extraction path on device so he can compare two 4-bit MLX checkpoints against that B baseline on the same bundled German sentences.

## Goals / Non-Goals

**Goals:**

- Register two C variants, download their weights on the internal channel, run them when ready, and score them with the existing guard and matcher.
- Record mean latency, p95 latency, peak `phys_footprint`, and model load time for each variant that ran.
- Keep A, B, production dictation, SpanGuard, FieldMatcher, and the `SpikeScore.tally` arithmetic unchanged.

**Non-Goals:**

- Claiming a 63/70 score in this change.
- Substituting Mistral 7B or any other checkpoint.
- Downloading weights in unit tests.
- Changing App Store or hidden-channel behavior.
- Sending patient data off device.

## Decisions

### Registries

`ExtractionVariant` stays the extraction registry. `current` and `improved` keep their raw values. The new cases use raw values `C-qwen3-4b` and `C-ministral-3b`.

`MLXCandidate` is the weight registry, one case per C variant.

| Candidate raw value | Hub repo | Family | Advertised size | Loader |
| --- | --- | --- | --- | --- |
| `C-qwen3-4b` | `mlx-community/Qwen3-4B-4bit` | `.llm` | 2_300_000_000 bytes | `LLMModelFactory` / `LLMRegistry.qwen3_4b_4bit` |
| `C-ministral-3b` | `mlx-community/Ministral-3-3B-Instruct-2512-4bit` | `.vlm` | 1_700_000_000 bytes | `VLMModelFactory` / `VLMRegistry.mistral3_3B_Instruct_4bit` |

Ministral 3B 4-bit is a mistral3 VLM because mlx-community converted it with mlx-vlm. The spike generates text only. It does not attach an image.

### Download state

`MLXWeightState` is `.notDownloaded`, `.downloading(received:expected:)`, `.ready(bytes:)`, or `.failed(message:)`. There are no parallel booleans.

`MLXDownloadGate.allows(channel:)` is true only for `DistributionChannel.internal`. The download function checks that gate even though the spike screen is already internal-only.

Hub download stays inside mlx-swift-lm (`#hubDownloader()` / `loadContainer` progress). The cache is the hub client's directory in the app container. Delete on the spike screen removes that candidate's cached repo and returns the state to `.notDownloaded`. A second download of a complete snapshot converges to `.ready` without a second copy. The UI shows advertised size before download, and fraction plus received/expected bytes during download.

### Package

`project.yml` pins `https://github.com/ml-explore/mlx-swift-lm` at exact version `3.33.0`. That tag exists. The app target links `MLXLLM`, `MLXVLM`, `MLXLMCommon`, and `MLXHuggingFace`. The unit-test target hosts the app, so it picks the modules up through `@testable import`.

mlx-swift-lm 3.33.0 documents that `#hubDownloader()` and `#huggingFaceTokenizerLoader()` also need `HuggingFace` from `https://github.com/huggingface/swift-huggingface` and `Tokenizers` from `https://github.com/huggingface/swift-transformers`. Those two packages are linked on the app target only so the macros compile. They are not a second model.

App Swift must not contain `URLSession`, `URLRequest`, `import Network`, `NWConnection`, or `PrivateCloudCompute`. `sh scripts/check-network.sh` must pass.

### Prompt and generation

C uses `ExtractionPrompt.instructions(for: .improved)` plus one JSON suffix. The B instruction string does not change. The suffix asks for one JSON object and nothing else, with the same keys as `OptionalAnamnesisGeneration` (value and quote per field, `painIntensity` an Int or null). Quotes are verbatim transcript spans. The model must not invent, diagnose, add a red flag, or suggest treatment. On a mid-sentence correction, the value and the quote are the corrected words that still sit next to each other in the transcript. `seit zwei, nein drei Wochen` yields `drei Wochen`. SpanGuard requires a contiguous token window, so the suffix does not ask for the stitched phrase `seit drei Wochen`. That phrase is not a window of the transcript, and sentence 14's Soll is `drei Wochen`.

Generation uses temperature 0 and about 800 max tokens. The parser strips `<think>...</think>` and markdown fences, then takes the outermost JSON object. `MLXAnamnesisJSON` is the boundary parse into `RawAnamnesis`. After that, `SchemaMapping.quoted` → `SpanGuard.apply` → `FieldMatcher.compare` is unchanged.

Before load, the engine sets `Memory.cacheLimit = 20 * 1024 * 1024` the way LLMEval does.

### Scoring, CSV, metrics

`SpikeRunner` always runs A and B. It runs a C variant only when that candidate is `.ready`. The UI-test fixture is the exception and supplies C text with no download.

`SpikeScore.summarize` skips a variant that has no rows, so an unrun C is not `0/70`. The tally body stays as it is. Non-empty Soll only. Pass only on `.match`. Drops from `outcome.droppedCount`.

CSV summary rows stay `summary,<cohort>,<variant>,<passes>,<fields>,<dropped>` with cohort `baseline|practice|total`. After those rows, one row each:

```
metric,meanLatencySeconds,<variant>,<seconds>
metric,p95LatencySeconds,<variant>,<seconds>
metric,peakFootprintBytes,<variant>,<bytes>
metric,loadSeconds,<variant>,<seconds>
```

Escaping and seconds formatting use `TrialCSV`.

p95 sorts per-sentence `complete()` durations ascending. The index is `max(0, Int((Double(count) * 0.95).rounded(.up)) - 1)`. Mean is the arithmetic mean of those durations. Model load time is not part of them. Peak footprint is the max `phys_footprint` from `task_info` `TASK_VM_INFO` sampled around load and each sentence. If `task_info` fails, the stored value is 0.

`SpikeVariantMetrics` holds one value per variant that actually ran.

### Production path

`ExtractionSelection.dictationVariant` returns only `.current` or `.improved`. `OnDeviceExtractor` stays on B. The internal previous-prompt toggle still selects A. Variant C is spike-only.

### Simulator

On `targetEnvironment(simulator)`, the spike shows a German and English banner that MLX does not run in the Simulator and that any C figures are a stub. The MLX products still compile into the simulator app if they link. If the simulator link fails, the engine is wrapped in `#if !targetEnvironment(simulator)` with a stub that surfaces the same banner. The outcome of that link attempt belongs in this file after the build.

**Link outcome:** the four mlx-swift-lm products linked for the iOS Simulator. The first simulator compile failed with a missing Metal Toolchain (`xcodebuild -downloadComponent metaltoolchain`, build 27B47). After that component was present, Debug tests and a Release `-O` build both linked Cmlx and MLXLLM/MLXVLM. The engine still throws `MLXEngineError.simulator` at download/load/generate time, so the banner is not covering a fake device run. The load and generate bodies stay behind `#if !targetEnvironment(simulator)` so the simulator does not call `LLMModelFactory` / `VLMModelFactory`.

Ministral on device is loaded with `VLMModelFactory.shared.loadContainer` and `VLMRegistry.mistral3_3B_Instruct_4bit`. Qwen3 uses `LLMModelFactory.shared.loadContainer` and `LLMRegistry.qwen3_4b_4bit`.

Command-line `xcodebuild` must pass `-skipMacroValidation` (or Trust & Enable `MLXHuggingFaceMacros` in Xcode). `ci_scripts/macros.json` records the 3.33.0 fingerprint `ca661dc6885f8603e911746838b60d312439a368` so Xcode Cloud can enable that macro without trusting every plugin. Xcode Cloud does not resolve package versions. `ci_post_clone.sh` copies `ci_scripts/Package.resolved` into the generated project after `xcodegen generate`.

### Entitlements and Release

`OsteoPraxis.entitlements` adds:

- `com.apple.developer.kernel.increased-memory-limit` = true
- `com.apple.developer.kernel.extended-virtual-addressing` = true

App target Release `SWIFT_OPTIMIZATION_LEVEL` is `-O`, not `-Osize`. Debug stays the Xcode default.

These two entitlements are normally included by automatic signing without a portal capability. If Xcode Cloud signing reports that the profile lacks them, Harald (team 7H4A6PWSPS, never the personal team) opens developer.apple.com → Certificates, Identifiers & Profiles → Identifiers → `com.rmh78.osteopraxis`, enables Increased Memory Limit and Extended Virtual Addressing if those switches exist, saves, then regenerates the Xcode Cloud profile by re-running the workflow. This change does not click anything in the portal.

### UI-test fixture

A launch argument, in the same style as `AppModelContainer.uiTestFixturesArgument`, makes the German UI test show a download in progress (fraction and byte counts, no network). After Run, the summary includes `C-qwen3-4b` and `C-ministral-3b` plus latency and memory. Attachments are `spike-mlx-download-de` and `spike-mlx-summary-de`. Existing spike assertions for current, improved, `/70`, `/55`, `/125`, and export id `spike.export` stay green.

## Risks / Trade-offs

- Qwen3 4B 4-bit is about 2.3 GB and Ministral 3B 4-bit is about 1.7 GB. Peak resident memory on an iPad Air M3 may still exceed the increased memory limit. The spike records `phys_footprint` so a failed run is visible.
- Ministral is loaded as a VLM and asked for text only. A vision tower still occupies memory if the checkpoint loads it.
- Release `-O` can change MLX codegen relative to Debug. The Release build with `CODE_SIGNING_ALLOWED=NO` is the check that the link still works.
- Simulator C rows from the fixture are not device numbers.

## Migration Plan

No stored patient data changes. Cached MLX snapshots live in the app container and can be deleted from the spike screen.

## Open Questions

None. The 63/70 bar is measured on device after this change lands.
