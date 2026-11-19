# Spec Delta

## ADDED Requirements

### Requirement: Matcher uses the SpanGuard ending fold
Text grading SHALL compare the Soll and the Ist after `TranscriptText` canonical tokens and one call to `GermanInflection.stem` per token. The ending list SHALL stay in `GermanInflection`. Pain intensity SHALL stay an integer compare. A text Ist that contains the folded Soll SHALL be `match` when it has at most two more tokens than the Soll, and `overlong` otherwise. A shorter Ist whose folded tokens sit inside the Soll SHALL be `match`.

#### Scenario: Character inflection
- **WHEN** the Soll is `stechenden`, `dumpfe`, or `pochende` and the Ist is `stechend`, `dumpf`, or `pochend` in that pair
- **THEN** each state is `match`

#### Scenario: Case and punctuation
- **WHEN** the Soll is `Ziehende` and the Ist is `ziehend`
- **THEN** the state is `match`

#### Scenario: Overlong still fails the length check
- **WHEN** the Soll is `vor zehn Tagen` and the Ist is `seit einem Laufwettkampf vor zehn Tagen`
- **THEN** the state is `overlong`

### Requirement: Spike summary pass rule
A graded field SHALL pass only when its state is `match` or `expected-empty-ok`. `mismatch`, `missing`, `unexpected-value`, and `overlong` SHALL fail. The spike screen and the CSV summary row SHALL show the same pass count over the same field count for each variant, plus the drop count.

#### Scenario: Empty Soll
- **WHEN** the Soll is empty and the Ist is empty
- **THEN** the field passes

#### Scenario: Unexpected value
- **WHEN** the Soll is empty and the Ist is `schlimmer`
- **THEN** the field fails

#### Scenario: Overlong
- **WHEN** the state is `overlong`
- **THEN** the field fails

#### Scenario: Same numbers
- **WHEN** the spike report is shown and exported
- **THEN** the screen fraction and the CSV summary row use the same pass count and the same field count

### Requirement: Variant B localisation
Variant B instructions SHALL define localisation as the body region named in the sentence, including a region that is only part of a compound, plus the side when the speaker states one. The instructions SHALL forbid a region the sentence does not name.

#### Scenario: Compound region
- **WHEN** the variant B instructions are built
- **THEN** they say a temple headache names the temple and that a region may be part of a compound word

### Requirement: Variant B time and event
Variant B instructions SHALL define since-when as only the time span or onset time. They SHALL define trigger as the event that started the complaint, including an event inside a `seit` phrase.

#### Scenario: Time span and event
- **WHEN** the variant B instructions are built
- **THEN** they keep the time span out of the event and keep an event that sits inside a `seit` phrase on trigger

### Requirement: Variant B character
Variant B instructions SHALL define character as quality words only. They SHALL exclude `schlimmer` and `besser`. The examples SHALL be fictional and SHALL NOT be any of the 12 test-set sentences. The optional generation guides SHALL state the same split of time, event, region, and quality.

#### Scenario: Quality words
- **WHEN** the variant B instructions are built
- **THEN** they name `stechend`, `ziehend`, and `dumpf`, they exclude `schlimmer` and `besser`, and they contain none of the 12 test-set sentences

### Requirement: Compound region prefix
SpanGuard SHALL keep a localisation value when that value is a strict prefix of at least 5 characters of a compound token in the transcript, using the existing `GermanInflection` prefix rule.

#### Scenario: Temple fragment
- **WHEN** the transcript contains `Schläfenkopfschmerzen` and the localisation value is `Schläfe`
- **THEN** the guard keeps the value
