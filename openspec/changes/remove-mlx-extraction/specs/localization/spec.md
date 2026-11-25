# Spec Delta

## ADDED Requirements

### Requirement: Spike run and metric strings
The run control SHALL say that it starts both variants. Mean latency, p95 latency, and peak memory SHALL each have a translated German value and a translated English value.

#### Scenario: German run control
- **WHEN** the UI language is German
- **THEN** the run control reads `Beide Varianten starten`

#### Scenario: English run control
- **WHEN** the UI language is English
- **THEN** the run control reads `Run both variants`

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** `spike.run`, `spike.metric.meanLatency`, `spike.metric.p95Latency`, and `spike.metric.peakMemory` each have `state: translated` for German and for English

## REMOVED Requirements

### Requirement: Variant C spike strings
**Reason**: The variant C section, download, delete, and load-time strings are gone.
**Migration**: Keep the run control and the three metric labels. See "Spike run and metric strings".
