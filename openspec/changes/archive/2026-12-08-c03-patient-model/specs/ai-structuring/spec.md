# Spec Delta

## ADDED Requirements

### Requirement: Out-of-range pain stays visible
A pain value outside 0...10 SHALL be stored and shown as needing correction. The prompt sentinel -1 still means that no score was stated, and that sentinel SHALL NOT appear as a pain value. Any other integer outside 0...10 SHALL remain visible.

#### Scenario: Score 12
- **WHEN** extraction returns the pain score 12
- **THEN** the kept pain field stays empty, the proposal stores 12, and the appointment pain field shows 12 with a correction prompt

### Requirement: Directly negated aggravating factor
The guard SHALL drop an aggravating factor when `kein` or `keine` is the first token of the value, or when one of those tokens appears in the four transcript tokens before the value.

#### Scenario: keine Schmerzen beim Bücken
- **WHEN** the transcript is "keine Schmerzen beim Bücken" and the aggravating value is "beim Bücken"
- **THEN** the kept aggravating field is empty and the proposal is marked dropped

#### Scenario: Stated aggravating factor
- **WHEN** the transcript is "Schmerzen beim Bücken" and the aggravating value is "beim Bücken"
- **THEN** the guard keeps "beim Bücken"
