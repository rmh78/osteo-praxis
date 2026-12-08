# Spec Delta

## MODIFIED Requirements

### Requirement: Extraction only (MDR boundary)
The AI SHALL only map content that was dictated to fields. It SHALL NOT add, infer, complete, weight, rank or
suggest diagnoses, red flags, safety answers, tests or treatments, and SHALL NOT fill the safety checklist.
Every extracted value SHALL carry a source span into the transcript. The quote token sequence SHALL occur in
the transcript, and the value token sequence SHALL occur in the quote. Token comparison SHALL use the existing
case, diacritic, and number-word folding, then one German ending fold. A value token MAY match a longer
transcript token when the value token is a strict prefix of at least 5 characters. A value whose tokens do not
meet that comparison SHALL be discarded before display. The comparison SHALL NOT invent a token that the
transcript does not contain.

#### Scenario: Hallucination guard
- **WHEN** the model returns a value not supported by the transcript span
- **THEN** the value SHALL be dropped and counted in a local, non-identifying metric

#### Scenario: No inference
- **WHEN** the dictation says "Schmerz LWS seit drei Wochen, nachts schlimmer"
- **THEN** extracted fields MAY be region=LWS, duration=3 weeks, factor="nachts schlimmer"; the app SHALL NOT tick
  "night pain" in the safety checklist or propose any diagnosis

#### Scenario: German ending
- **WHEN** the transcript contains `stechenden` and the value is `stechende`
- **THEN** the guard keeps the value

#### Scenario: Compound prefix
- **WHEN** the transcript contains `Schläfenkopfschmerzen` and the value is `Schläfenkopf`
- **THEN** the guard keeps the value

#### Scenario: Invented word
- **WHEN** the transcript does not contain the value as a folded token, a one-ending stem, or a prefix of at least 5 characters
- **THEN** the guard drops the value

## ADDED Requirements

### Requirement: Production prompt is variant B
Dictation SHALL use variant B unless the channel is `internal` and the previous-prompt control is on. That control SHALL default to off and SHALL be reachable only from the internal spike. Variant A SHALL keep its previous instructions and required schema.

#### Scenario: Hidden channel
- **WHEN** the channel is `hidden` and the previous-prompt flag is on
- **THEN** dictation uses variant B

#### Scenario: Internal default
- **WHEN** the channel is `internal` and the previous-prompt flag is off
- **THEN** dictation uses variant B

#### Scenario: Internal previous prompt
- **WHEN** the channel is `internal` and the previous-prompt flag is on
- **THEN** dictation uses variant A

#### Scenario: Field lines and unseen sentences
- **WHEN** the variant B instructions are built
- **THEN** they contain a time-only line, an event-only line, a body-region line, a quality-word line that names `stechend`, `ziehend`, and `dumpf`, and they contain none of the 12 test-set sentences

### Requirement: Overlong extraction
A text extraction that contains the expected tokens SHALL be `match` only when it has at most two more tokens than the expected text. Otherwise it SHALL be `overlong`. Pain intensity SHALL compare integers. The summary SHALL count `match` only. The UI and the CSV SHALL show `overlong`.

#### Scenario: Short frame
- **WHEN** the expected text is `Wärme` and the extracted text is `Linderung durch Wärme`
- **THEN** the state is `match`

#### Scenario: Three extra tokens
- **WHEN** the expected text is `Leistenschmerz rechts` and the extracted text is `Leistenschmerz rechts seit sechs Wochen`
- **THEN** the state is `overlong`

#### Scenario: Full sentence
- **WHEN** the expected text is `dumpfe Kopfschmerzen` and the extracted text is sentence 02
- **THEN** the state is `overlong`

#### Scenario: Shorter extraction
- **WHEN** the expected text is `links (Nacken)` and the extracted text is `links`
- **THEN** the state is `match`

#### Scenario: Pain integers
- **WHEN** the expected pain intensity is 7 and the extracted value is `7`
- **THEN** the state is `match`
