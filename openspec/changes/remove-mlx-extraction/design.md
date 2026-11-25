# Design

## Context

The internal spike runs variant A (`current`) and variant B (`improved`) through Apple Foundation Models. Production dictation uses B. Spike 2 added a second path with two downloaded checkpoints, a weight cache, and kernel memory entitlements. That path is finished. The code should look as if the second path had never been added, except for the latency and footprint numbers that still describe A and B.

## Data shape

`ExtractionVariant` is `current` or `improved`.

`SpikeReport` holds `rows`, `summaries`, and `metrics`.

`SpikeVariantMetrics` holds one variant, `meanLatencySeconds`, `p95LatencySeconds`, and `peakFootprintBytes`. There is no load-time field.

`SpikeRunner.run` always walks `ExtractionVariant.allCases`. `SpikeScore.summarize` emits a cohort row only for a variant that has rows. `SpikeCSV` writes the summary rows, then mean latency, p95 latency, and peak footprint. It does not write load seconds.

`SpikeComposition.makeClient` returns `SystemAnamnesisModel`, or the DEBUG fixture when the UI test asks for it.

## What goes away

`project.yml` has no Swift packages. The app target has no package products. Release optimization is the Xcode default.

`OsteoPraxis.entitlements` keeps `com.apple.developer.default-data-protection` and nothing else from the spike.

`ci_scripts/ci_post_clone.sh` generates the project and stops. There is no `Package.resolved` and no `macros.json`. The GitHub workflow does not pass `-skipMacroValidation`.

The spike screen has no download section and no delete control. The run control again says that it starts both variants.

## What stays

Dictation on a hidden channel uses B. The internal toggle can still send a live dictation through A. SpanGuard, FieldMatcher, and the pass and drop arithmetic inside `SpikeScore.tally` stay as they are.

Peak footprint is `phys_footprint` from `task_info` `TASK_VM_INFO`, sampled before the run and after each sentence. If `task_info` fails, the value is 0. Mean latency is the arithmetic mean of the per-sentence durations. p95 sorts those durations and takes index `max(0, Int((Double(count) * 0.95).rounded(.up)) - 1)`.

## Risks

- A later archive of `spike-2-mlx-extraction` must not merge its deltas. The folder is under `openspec/changes/archive/` and its `.openspec.yaml` sets `skip_specs: true`.
- The kept metrics change the CSV compared with the pre-spike file. They add three rows per variant that ran. They do not change a score.
