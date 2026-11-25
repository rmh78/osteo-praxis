# Spec Delta

## ADDED Requirements

### Requirement: Variant B normalizes before the guard
Variant B SHALL normalize model output before SpanGuard. Variant A SHALL NOT run that normalization. Dictation SHALL still use variant B. The normalizer SHALL run only after the model returns. A kept text value SHALL be a contiguous window of the transcript. Variant A instructions and the required schema SHALL stay unchanged.

#### Scenario: Placeholder on A and B
- **WHEN** the model returns trigger `keine Angabe` and that phrase is not in the transcript
- **THEN** variant A drops it and counts the drop, and variant B stores an empty trigger and does not count a drop

#### Scenario: Article ending
- **WHEN** the transcript contains `einem Sturz beim Skifahren` and variant B returns `ein Sturz beim Skifahren`
- **THEN** variant B keeps `Sturz beim Skifahren` and does not count a drop

#### Scenario: Variant A keeps the strict guard
- **WHEN** the same `ein` value is passed to variant A
- **THEN** variant A drops it and counts the drop

#### Scenario: Hallucination still drops
- **WHEN** variant B returns a complaint the transcript does not contain
- **THEN** SpanGuard drops it and counts the drop

### Requirement: Empty means an empty string
Variant B SHALL treat a whole-field placeholder as empty and SHALL NOT count that clear as a drop. The placeholder list SHALL include `keine Angabe`, `nicht angegeben`, `unbekannt`, and `unklar`, in any case.

#### Scenario: Placeholder cause
- **WHEN** trigger is `keine Angabe` and aggravating is `Stress im Büro` after the word `Auslöser`
- **THEN** trigger is `Stress im Büro`, aggravating is empty, and the drop count does not increase

### Requirement: since-when is only the time
Variant B SHALL keep the rightmost time span in since-when. Words after the last `nein` SHALL replace the earlier wording. A since-when value with no time word and no leading `seit`, `vor`, or `ab` SHALL be cleared. That event SHALL move to trigger when trigger is empty.

#### Scenario: No time stated
- **WHEN** since-when is `nach intensivem Rudertraining` and trigger is empty
- **THEN** since-when is empty and trigger is `intensivem Rudertraining`

#### Scenario: Time inside a longer since-when
- **WHEN** since-when is `seit einem Laufwettkampf vor zehn Tagen`
- **THEN** since-when is `vor zehn Tagen`

#### Scenario: Spoken correction
- **WHEN** since-when is `seit zwei, nein drei Wochen`
- **THEN** since-when is `drei Wochen`

### Requirement: Trigger is the shortest cause
Variant B SHALL drop leading function words and a trailing time span from trigger. Trigger SHALL be cleared when it is only a time span, when its content words equal the since-when content words, or when it repeats the aggravating value. An activity immediately after `beim` or `schlimmer` SHALL move to aggravating unless `nach`, `seit`, or `Auslöser` is in the previous four tokens. An aggravating value immediately after `Auslöser` SHALL move to an empty trigger.

#### Scenario: Time is not a second trigger
- **WHEN** since-when is `seit vier Tagen` and trigger is `seit vier Tagen`
- **THEN** trigger is empty

#### Scenario: The time phrase is not also the cause
- **WHEN** since-when is `seit dem Gartenfest` and trigger is `dem Gartenfest`
- **THEN** trigger is empty and since-when stays `seit dem Gartenfest`

#### Scenario: Shortest cause
- **WHEN** trigger is `dem Umzug letzten Monat` and since-when is `seit dem Umzug letzten Monat`
- **THEN** trigger is `Umzug`

#### Scenario: Leading function words
- **WHEN** trigger is `nach einer langen Busfahrt`
- **THEN** trigger is `langen Busfahrt`

#### Scenario: Chewing is aggravating
- **WHEN** trigger is `Kauen` and the transcript has `beim Kauen`
- **THEN** trigger is empty and aggravating is `Kauen`

### Requirement: Localisation stays a region
Variant B SHALL drop a `*schmerz` token from localisation when another token remains. A localisation that is only a side the transcript does not contain SHALL be cleared and SHALL NOT count as a drop. A spoken side alone SHALL be replaced by an adjacent region prefix of at least 5 letters, or by the region named in the complaint when that region is in the transcript.

#### Scenario: Complaint is not the place
- **WHEN** localisation is `Knieschmerz links medial`
- **THEN** localisation is `links medial`

#### Scenario: Clipped compound
- **WHEN** localisation is `Nacke links` and the transcript contains `Nackenschmerzen links`
- **THEN** localisation is `Nacken` and the drop count does not increase

#### Scenario: Side without the region
- **WHEN** localisation is `links` and the complaint contains `Nacken`
- **THEN** localisation is `Nacken`

#### Scenario: Invented side
- **WHEN** localisation is `Rechts` and the transcript does not contain that side
- **THEN** localisation is empty and the drop count does not increase

#### Scenario: Spoken side stays
- **WHEN** localisation is `rechts` and the transcript contains `Iliosakralgelenk rechts` and the complaint is empty
- **THEN** localisation stays `rechts`

### Requirement: Quality word and pain range
An empty character SHALL take the first spoken quality word in the transcript. The quality words SHALL be `stechend`, `ziehend`, `dumpf`, `pochend`, `brennend`, `Spannungsgefühl`, `Druck`, and `Ziehen`. An empty pain score SHALL take the lower endpoint of the only spoken `bis` range from 0 to 10, ignoring a scale from 0 or 1 to 10. SpanGuard SHALL keep either endpoint of such a range.

#### Scenario: Quality word
- **WHEN** character is empty and the transcript contains `pochender`, `brennende`, `Brennende`, or `Spannungsgefühl`
- **THEN** character is that spoken word

#### Scenario: Pain range
- **WHEN** pain is empty and the transcript contains `fünf bis sechs`
- **THEN** pain is 5 and the quote is that range

### Requirement: Aggravating stops at the verb
Variant B SHALL cut aggravating before `verschlimmert` when the words before that verb are a contiguous window of the transcript.

#### Scenario: Repeated region
- **WHEN** aggravating is `Greifen verschlimmert den Ellenbogen`
- **THEN** aggravating is `Greifen`

### Requirement: Negation stays in its clause
A `kein` or `keine` SHALL negate an aggravating value only when it is in the same clause. A comma, period, semicolon, colon, question mark, or exclamation mark SHALL end the clause. A value that itself starts with `kein` or `keine` SHALL still be dropped.

#### Scenario: Same clause
- **WHEN** the transcript is `keine Schmerzen beim Bücken` and aggravating is `beim Bücken`
- **THEN** the guard drops aggravating

#### Scenario: Next clause
- **WHEN** the transcript contains `kein Auslöser bekannt, schlimmer barfuß` and aggravating is `schlimmer barfuß`
- **THEN** the guard keeps `schlimmer barfuß`
