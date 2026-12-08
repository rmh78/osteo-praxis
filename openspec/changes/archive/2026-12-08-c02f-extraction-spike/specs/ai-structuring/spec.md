# Spec Delta

## ADDED Requirements

### Requirement: Extraction spike variants
The DEBUG extraction spike SHALL run the 12 bundled sentences as fixed transcripts through variants A and B, without the microphone. Variant A SHALL keep the current instructions and required schema. Variant B SHALL add the locale line, greedy sampling at temperature 0, optional fields, and one German example from sentence `01`. Release dictation SHALL keep variant A.

#### Scenario: Prompt split
- **WHEN** the instructions for variant B are built
- **THEN** they contain `The person's locale is de_DE.` and `stechenden Nackenschmerzen`, and the variant A instructions contain neither

#### Scenario: Greedy options
- **WHEN** the generation options for variant B are built
- **THEN** the sampling mode is greedy and the temperature is 0
- **WHEN** the generation options for variant A are built
- **THEN** sampling mode and temperature are unset

### Requirement: Raw output before the span guard
For each sentence and variant, the spike SHALL record the model value before SpanGuard, the value after SpanGuard, the C02e match state, the model readiness, and the latency. A summary SHALL count matches on expected non-empty fields and SHALL count values SpanGuard dropped. If the model is unavailable, the spike SHALL show that readiness and SHALL NOT crash.

#### Scenario: Unavailable model
- **WHEN** readiness is not available
- **THEN** the report has 24 rows, the model complete function is not called, every row names that readiness, and the match count is 0

#### Scenario: Summary
- **WHEN** a variant has two matches on expected non-empty fields and SpanGuard dropped one value
- **THEN** the summary for that variant is 2 matches, the expected non-empty count, and 1 drop

### Requirement: Debug toggle only
A DEBUG control MAY select variant B for the dictation extractor. The default SHALL be variant A. Release builds SHALL NOT offer the control.

#### Scenario: Default extractor
- **WHEN** the DEBUG toggle is off
- **THEN** dictation uses variant A
