# Spec Delta

## ADDED Requirements

### Requirement: Computed field match
For a test-set trial, the app SHALL compute one match state per anamnesis field from the expected slot and the extracted value. The states SHALL be `match`, `mismatch`, `expected-empty-ok`, `missing`, and `unexpected-value`. Text SHALL use transcript token canonicalisation and SHALL match when either token sequence contains the other. Pain intensity SHALL compare integers. A manual correction SHALL NOT change the computed state, and the app SHALL NOT offer accept-all.

#### Scenario: Expected tokens inside the extraction
- **WHEN** the expected text is "stechenden Nackenschmerzen" and the extracted text is "stechenden Nackenschmerzen links"
- **THEN** the state is `match`

#### Scenario: Mismatch
- **WHEN** the expected text is "Umzug" and the extracted text is "Sturz"
- **THEN** the state is `mismatch`

#### Scenario: Extraction inside the expected tokens
- **WHEN** the expected text is "links (Nacken)" and the extracted text is "links"
- **THEN** the state is `match`

#### Scenario: Expected excerpt inside a longer extraction
- **WHEN** the expected text is "links" and the extracted text is "links (Nacken)"
- **THEN** the state is `match`

#### Scenario: Number words
- **WHEN** the expected text is "seit fünf Tagen" and the extracted text is "seit 5 Tagen"
- **THEN** the state is `match`

#### Scenario: Umlauts
- **WHEN** the expected text is "Lendenwirbelsäule" and the extracted text is "lendenwirbelsaule"
- **THEN** the state is `match`

#### Scenario: Empty expected stays empty
- **WHEN** the expected slot is empty and the extracted value is empty
- **THEN** the state is `expected-empty-ok`

#### Scenario: Unexpected value
- **WHEN** the expected slot is empty and the extracted value is "Wärme"
- **THEN** the state is `unexpected-value`

#### Scenario: Missing value
- **WHEN** the expected text is "Umzug" and the extracted value is empty
- **THEN** the state is `missing`

#### Scenario: Pain integer match
- **WHEN** the expected pain intensity is 7 and the extracted value is "7"
- **THEN** the state is `match`

#### Scenario: Pain number word
- **WHEN** the expected pain intensity is 7 and the extracted value is "sieben"
- **THEN** the state is `match`

#### Scenario: Pain integer mismatch
- **WHEN** the expected pain intensity is 7 and the extracted value is "8"
- **THEN** the state is `mismatch`

#### Scenario: Pain missing
- **WHEN** the expected pain intensity is 7 and the extracted value is empty
- **THEN** the state is `missing`

#### Scenario: Unexpected pain
- **WHEN** the expected pain intensity is empty and the extracted value is "4"
- **THEN** the state is `unexpected-value`

### Requirement: Soll and Ist on the result
The test-set result SHALL show, for each of the eight fields, the expected value, the extracted value, and the computed match state. It SHALL show the extraction status `ok`, `skipped`, or `failed`, and the extraction detail, including when the status is `ok`. The result SHALL NOT show a diagnosis, red-flag, safety, or treatment field.

#### Scenario: Status visible
- **WHEN** a test-set extraction finishes with status `ok` and an empty detail
- **THEN** the result shows `ok` and the empty detail, and shows Soll and Ist for every field

#### Scenario: Failed extraction
- **WHEN** a test-set extraction finishes with status `failed` and a detail
- **THEN** the result shows `failed` and that detail

### Requirement: Match states stored and exported
The saved trial SHALL store the eight computed match states. The CSV SHALL include one match column per anamnesis field. A free-dictation trial SHALL store and export those match cells empty.

#### Scenario: Export states
- **WHEN** a test-set trial whose chief-complaint state is `match` is exported
- **THEN** the CSV contains that sentence id and `match` in the chief-complaint match column

#### Scenario: Free dictation has no computed match
- **WHEN** a free-dictation trial is exported
- **THEN** every match column for that row is empty
