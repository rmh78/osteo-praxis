# Spec Delta

## ADDED Requirements

### Requirement: Spike runs current and improved
The internal spike SHALL run `current` and `improved` only. Production dictation SHALL use `.improved` unless the internal previous-prompt toggle selects `.current`. `OnDeviceExtractor` SHALL default to `.improved`.

#### Scenario: Runner variants
- **WHEN** `SpikeRunner.run` finishes for the bundled sentences
- **THEN** every row variant is `current` or `improved`

#### Scenario: Extractor stays on B
- **WHEN** `OnDeviceExtractor` is constructed with its default variant
- **THEN** that variant is `.improved`

### Requirement: Spike CSV summary and metric rows
The CSV SHALL keep `summary,<cohort>,<variant>,<passes>,<fields>,<dropped>` for `baseline`, `practice`, and `total`, for each variant that has rows. After those rows it SHALL emit mean latency, p95 latency, and peak footprint for each variant that ran. It SHALL NOT emit a load-time row. `SpikeScore.summarize` SHALL omit a variant that has no rows.

#### Scenario: Improved metrics
- **WHEN** five `improved` sentence latencies are 1, 2, 3, 4, and 5 seconds and the peak footprint is 1234 bytes
- **THEN** the CSV contains mean `3.000`, p95 `5.000`, and peak `1234` for `improved`, and the CSV does not contain `loadSeconds`

#### Scenario: Unrun variant is absent
- **WHEN** a report has rows for `improved` only
- **THEN** the CSV has no `summary,baseline,current,` row

### Requirement: Mean, p95, and peak footprint
Mean latency SHALL be the arithmetic mean of the per-sentence durations. p95 SHALL sort those durations ascending and use index `max(0, Int((Double(count) * 0.95).rounded(.up)) - 1)`. Peak footprint SHALL be the max `phys_footprint` from `task_info` `TASK_VM_INFO` sampled around the run, or 0 when `task_info` fails.

#### Scenario: Five samples
- **WHEN** the durations are 1, 2, 3, 4, and 5 seconds
- **THEN** the mean is 3 seconds and p95 is 5 seconds

#### Scenario: task_info failure
- **WHEN** `task_info` fails
- **THEN** the peak footprint is 0

## REMOVED Requirements

### Requirement: Variant C is spike-only
**Reason**: Spike 2 is closed. The extra cases are gone.
**Migration**: The registry is `current` and `improved`. Dictation stays on B.

### Requirement: MLX weight registry
**Reason**: The downloaded checkpoints are not the extraction path.
**Migration**: No weight registry remains.

### Requirement: MLX download state and gate
**Reason**: The spike no longer downloads weights.
**Migration**: The app no longer downloads or deletes weights.

### Requirement: App Swift has no network types
**Reason**: This requirement was added with the spike and was never merged into the main spec. The network guard already covers the app.
**Migration**: Keep `scripts/check-network.sh`. Do not add a second copy of the rule.

### Requirement: JSON parse then existing guard path
**Reason**: There is no second model text to parse.
**Migration**: Foundation Models still returns a guided struct. SpanGuard and FieldMatcher stay as they are.

### Requirement: C JSON contract
**Reason**: The JSON suffix existed only for the second path.
**Migration**: Variant B instructions are unchanged.

### Requirement: Spike run and skipped unrun C
**Reason**: The runner no longer has an optional third variant.
**Migration**: `SpikeRunner` always runs `current` and `improved`. A variant with no rows is still omitted from the summary.

### Requirement: Spike metrics CSV
**Reason**: The spike CSV included a load-time row for the weight load.
**Migration**: The CSV keeps summary rows, mean latency, p95 latency, and peak footprint. It drops load time. See "Spike CSV latency and footprint".

### Requirement: Latency and footprint arithmetic
**Reason**: The old requirement bundled load time with the latency math.
**Migration**: Mean, p95, and peak footprint keep the same arithmetic under "Spike CSV latency and footprint". Load time is not measured.

### Requirement: Device quality bar is measured later
**Reason**: The 63/70 bar was the later judgment for the second path. That path is dropped.
**Migration**: Tune B. This change does not set a new score bar.

### Requirement: Simulator C figures are a stub
**Reason**: The simulator banner described figures from the second path.
**Migration**: The spike shows `current` and `improved` only.
