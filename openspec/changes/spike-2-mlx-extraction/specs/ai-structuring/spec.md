# Spec Delta

## ADDED Requirements

### Requirement: Variant C is spike-only
The extraction registry SHALL keep `current` (A) and `improved` (B) and SHALL add two C cases whose raw values are exactly `C-qwen3-4b` and `C-ministral-3b`. Production dictation SHALL use `.current` or `.improved` only. `OnDeviceExtractor` SHALL stay on B. The internal previous-prompt toggle SHALL still select A. Variant C SHALL not run on a hidden channel.

#### Scenario: Production never returns C
- **WHEN** `ExtractionSelection.dictationVariant` is called on `.internal` or `.hidden`, with the previous-prompt flag on or off
- **THEN** the returned raw value is `current` or `improved`, never `C-qwen3-4b` or `C-ministral-3b`

#### Scenario: Extractor stays on B
- **WHEN** `OnDeviceExtractor` is constructed with its default variant
- **THEN** that variant is `.improved`

### Requirement: MLX weight registry
`MLXCandidate` SHALL register `C-qwen3-4b` as repo `mlx-community/Qwen3-4B-4bit`, family `.llm`, advertised size 2_300_000_000 bytes, loaded with `LLMModelFactory` / `LLMRegistry.qwen3_4b_4bit`. It SHALL register `C-ministral-3b` as repo `mlx-community/Ministral-3-3B-Instruct-2512-4bit`, family `.vlm`, advertised size 1_700_000_000 bytes, loaded with `VLMModelFactory` / `VLMRegistry.mistral3_3B_Instruct_4bit`. Ministral SHALL generate text only, with no image.

#### Scenario: Qwen3 loader
- **WHEN** the spike loads `C-qwen3-4b`
- **THEN** it uses `LLMRegistry.qwen3_4b_4bit`

#### Scenario: Ministral loader
- **WHEN** the spike loads `C-ministral-3b`
- **THEN** it uses `VLMRegistry.mistral3_3B_Instruct_4bit` and does not attach an image

### Requirement: MLX download state and gate
`MLXWeightState` SHALL be `.notDownloaded`, `.downloading(received:expected:)`, `.ready(bytes:)`, or `.failed(message:)`. `MLXDownloadGate.allows(channel:)` SHALL be true only for `DistributionChannel.internal`. Hub download SHALL stay inside mlx-swift-lm. A complete snapshot SHALL converge to `.ready` on a second download without a second copy. Delete SHALL remove that candidate's cached repo and return `.notDownloaded`. Unit tests SHALL NOT download weights.

#### Scenario: Internal channel may download
- **WHEN** `MLXDownloadGate.allows` is called with `.internal`
- **THEN** the result is true

#### Scenario: Hidden channel is refused
- **WHEN** `MLXDownloadGate.allows` is called with `.hidden`
- **THEN** the result is false

### Requirement: App Swift has no network types
App Swift SHALL NOT contain `URLSession`, `URLRequest`, `import Network`, `NWConnection`, or `PrivateCloudCompute`.

#### Scenario: Network guard
- **WHEN** `sh scripts/check-network.sh` runs
- **THEN** it passes

### Requirement: JSON parse then existing guard path
C SHALL use `ExtractionPrompt.instructions(for: .improved)` plus one JSON suffix. The B instruction string SHALL NOT change. `MLXAnamnesisJSON` SHALL strip `<think>...</think>` and markdown fences, take the outermost JSON object, and parse into `RawAnamnesis`. After that, the spike SHALL call `SchemaMapping.quoted`, then `SpanGuard.apply`, then `FieldMatcher.compare`. SpanGuard, FieldMatcher, GermanInflection, and the pass/drop arithmetic inside `SpikeScore.tally` SHALL NOT change.

#### Scenario: Mohr correction parses
- **WHEN** C JSON for the bundled Mohr sentence contains sinceWhen value and quote `drei Wochen`
- **THEN** `MLXAnamnesisJSON` parses that sinceWhen value, SpanGuard keeps it, and FieldMatcher reports `match` against that sentence's expected sinceWhen field

#### Scenario: Stitched correction is dropped
- **WHEN** C JSON for the bundled Mohr sentence contains sinceWhen value and quote `seit drei Wochen`
- **THEN** SpanGuard drops that sinceWhen, because those words are not a contiguous span of the transcript

#### Scenario: Unsupported span is dropped
- **WHEN** a C value is not a transcript span
- **THEN** SpanGuard increases the dropped count and does not keep the field

#### Scenario: Stub client still uses SpanGuard
- **WHEN** a stub `AnamnesisModelClient` is fed through `SpikeRunner` for a C variant
- **THEN** the C row's guarded text is the output of SpanGuard

### Requirement: C JSON contract
The C JSON suffix SHALL ask for one JSON object with the same keys as `OptionalAnamnesisGeneration`, quotes that are verbatim transcript spans, and `painIntensity` an Int or null. It SHALL forbid diagnosis, a red flag, and a treatment suggestion. On a mid-sentence correction, the value and the quote SHALL be the corrected words that still occur next to each other in the transcript. The suffix SHALL NOT ask the model to stitch separated words.

#### Scenario: Correction example
- **WHEN** the speaker says `seit zwei, nein drei Wochen`
- **THEN** the suffix tells the model to keep value and quote `drei Wochen`

### Requirement: Spike run and skipped unrun C
`SpikeRunner` SHALL run A and B always, and a C variant only when its weights are `.ready`, except the UI-test fixture which supplies C text with no download. `SpikeScore.summarize` SHALL skip a variant that has no rows. The tally body SHALL stay as it is.

#### Scenario: Unrun C is absent
- **WHEN** a C variant has no rows
- **THEN** `SpikeScore.summarize` does not emit `0/70` for that variant

### Requirement: Spike metrics CSV
The CSV SHALL keep `summary,<cohort>,<variant>,<passes>,<fields>,<dropped>` for `baseline|practice|total`. After those rows it SHALL emit mean latency, p95 latency, peak footprint, and load seconds for each variant that ran. `SpikeVariantMetrics` SHALL hold one value per variant that actually ran.

#### Scenario: CSV for a C variant
- **WHEN** a C variant has rows
- **THEN** the CSV contains the three summary cohorts for that variant and the four metric rows

### Requirement: Latency and footprint arithmetic
Mean latency SHALL be the arithmetic mean of per-sentence `complete()` durations. Load time SHALL NOT enter those durations. p95 SHALL sort those durations ascending and use index `max(0, Int((Double(count) * 0.95).rounded(.up)) - 1)`. Peak footprint SHALL be the max `phys_footprint` from `task_info` `TASK_VM_INFO` sampled around load and each sentence, or 0 if `task_info` fails.

#### Scenario: p95 index
- **WHEN** five sentence latencies are 1, 2, 3, 4, and 5 seconds
- **THEN** p95 is 5 seconds

### Requirement: Device quality bar is measured later
The quality bar of baseline at least 63/70 with at most 1 drop SHALL be an acceptance criterion Harald measures on TestFlight. This change SHALL NOT invent that number.

#### Scenario: This change does not fake the bar
- **WHEN** the spike unit tests run
- **THEN** they do not assert a 63/70 on-device C score

### Requirement: Simulator C figures are a stub
On `targetEnvironment(simulator)`, the spike SHALL show that MLX does not run in the Simulator and that any C figures are a stub. The app SHALL NOT present those figures as device numbers.

#### Scenario: Simulator banner
- **WHEN** the spike opens in the iOS Simulator
- **THEN** the German or English Simulator banner is visible
