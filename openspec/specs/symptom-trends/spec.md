# symptom-trends Specification

## Purpose
Show per-patient trends of values the user documented (optional NRS/ROM, retests) without interpretation, forecast or advice.

## Requirements

### Requirement: Descriptive trends per patient (planned)
The app SHALL chart documented values per patient over cases (x = case date): NRS (if enabled), ROM per movement/side,
retest results (improved/unchanged/worse), count of documented dysfunctions per region. Only documented values;
no forecasts, thresholds, scores or interpretations.

#### Scenario: NRS chart
- **WHEN** a patient has ≥ 2 cases with NRS
- **THEN** a line chart with exact values and dates SHALL be shown; tapping a point opens that case

#### Scenario: No interpretation
- **WHEN** trends are displayed
- **THEN** no text like "improving"/"worsening", trend lines or colors implying assessment SHALL be generated

### Requirement: Empty state (planned)
With < 2 data points the chart SHALL show "Noch zu wenig Daten" / "Not enough data yet".

#### Scenario: One value
- **WHEN** only one NRS value exists
- **THEN** the empty state SHALL show
