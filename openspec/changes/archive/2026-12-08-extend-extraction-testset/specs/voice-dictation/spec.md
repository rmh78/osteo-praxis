# Spec Delta

## ADDED Requirements

### Requirement: Practice dictation cases
The bundled test set SHALL contain the baseline sentences `01` through `12` and eight practice sentences `13` through `20`. Each practice sentence SHALL be fictional German, with invented names and events, and SHALL have one expected slot for each of the eight anamnesis fields. The app SHALL NOT parse a markdown file to load the sentences. The test-set control SHALL stay reachable only when `DistributionChannel` is `internal`.

#### Scenario: Cohort ids
- **WHEN** the bundled test set is read
- **THEN** ids `01` through `12` are the baseline cohort, ids `13` through `20` are the practice cohort, and the baseline cohort has 70 non-empty expected slots

#### Scenario: Fillers stay out of the Soll
- **WHEN** sentence `13` is read
- **THEN** the text contains `ähm` and `also`, and no expected slot contains those words

#### Scenario: Self-correction
- **WHEN** sentence `14` is read
- **THEN** the since-when Soll is `drei Wochen` and it does not contain `zwei`

#### Scenario: One complaint wins
- **WHEN** sentence `15` is read
- **THEN** the chief-complaint Soll is `Schmerzen im rechten Ellenbogen` and no expected slot contains `Knöchel` or `Winter`

#### Scenario: Negation leaves the trigger empty
- **WHEN** sentence `16` is read
- **THEN** the text contains `kein Auslöser bekannt` and the trigger slot is empty

#### Scenario: Inflected region
- **WHEN** sentence `17` is read
- **THEN** the localisation Soll is `rechte Lendenregion`

#### Scenario: Spoken score and colloquial evening
- **WHEN** sentence `18` is read
- **THEN** the since-when Soll is `seit gestern Abend`, the text states the pain as `sieben`, and the pain Soll is the score 7

#### Scenario: Spoken range
- **WHEN** sentence `19` is read
- **THEN** the text contains `so fünf bis sechs` and the pain Soll is the range 5 through 6

#### Scenario: Colloquial start
- **WHEN** sentence `20` is read
- **THEN** the since-when Soll is `seit Ostern`

#### Scenario: Hidden channel
- **WHEN** the channel is `hidden`
- **THEN** the test-set control is absent
