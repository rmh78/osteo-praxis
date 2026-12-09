# Spec Delta

## ADDED Requirements

### Requirement: Split spike score
The spike screen and the CSV summary SHALL show a baseline score, a practice score, and a total for each variant. A field SHALL enter a score only when its Soll is non-empty, and it SHALL pass only when the state is `match`.

#### Scenario: Field counts
- **WHEN** the spike runs every bundled sentence
- **THEN** the baseline field count is 70, the practice field count is 55, and the total field count is 125

#### Scenario: Empty Soll stays outside
- **WHEN** a field's Soll is empty
- **THEN** that field does not change the pass count or the field count

#### Scenario: CSV rows
- **WHEN** the report is exported
- **THEN** the CSV contains one summary row for baseline, one for practice, and one for total, for each variant

### Requirement: Spoken pain expectation
Pain grading SHALL parse the Soll and the Ist with `ExpectedPain.parse`. A single number word or digit SHALL be a score. Two numbers separated by `bis` SHALL be a range. A range Soll SHALL match a score inside the range and SHALL match the same range. It SHALL NOT match a score outside the range or a different range.

#### Scenario: Word and digit
- **WHEN** the Soll score is 7 and the Ist is `sieben` or `7`
- **THEN** the state is `match`

#### Scenario: Range endpoints
- **WHEN** the Soll is the range 5 through 6 and the Ist is `5`, `sechs`, or `so fünf bis sechs`
- **THEN** the state is `match`

#### Scenario: Outside the range
- **WHEN** the Soll is the range 5 through 6 and the Ist is `7` or `vier bis acht`
- **THEN** the state is `mismatch`

### Requirement: Inflection fold on a region Soll
Text grading SHALL keep the existing `GermanInflection.stem` fold. An inflected region SHALL match the citation form when the folded tokens match within the existing extra-token allowance.

#### Scenario: Lendenregion
- **WHEN** the localisation Soll is `rechte Lendenregion` and the Ist is `rechten Lendenregion` or `in der rechten Lendenregion`
- **THEN** the state is `match`
