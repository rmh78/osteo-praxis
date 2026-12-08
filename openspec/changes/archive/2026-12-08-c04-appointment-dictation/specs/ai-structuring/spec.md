# Spec Delta

## ADDED Requirements

### Requirement: Prefill empty fields and offer on typed fields
`AppointmentAnamnesis.prefill` SHALL write a kept proposal into an empty field and mark that field dictated. It SHALL NOT change a non-empty field's text. When the proposal differs from the current text, it SHALL store the proposal as an offer. A second dictation SHALL append a transcript and SHALL NOT concatenate field text.

#### Scenario: Empty fields
- **WHEN** prefill runs on empty fields with a kept extraction
- **THEN** those fields contain the proposal and sit in `dictated`

#### Scenario: Typed field
- **WHEN** chief complaint already has text and the proposal differs
- **THEN** the typed text stays, the proposal is in `offers`, and accept writes it while dismiss removes it

#### Scenario: Second dictation
- **WHEN** the osteopath dictates again onto a non-empty field
- **THEN** a second transcript is stored and the field text is not replaced

### Requirement: Edit and confirm clear dictated
Edit SHALL write the text and remove the field from `dictated` and `offers`. Confirm SHALL remove the field from `dictated` and keep the text. Accept SHALL write the offer, remove it, and insert `dictated`. Dismiss SHALL remove the offer only. The follow-up update field SHALL have the same four operations.

#### Scenario: Edit after prefill
- **WHEN** the osteopath edits a dictated field
- **THEN** the dictated caption is gone and the new text is stored

### Requirement: Follow-up transcript goes to update since last
On a follow-up, prefill SHALL apply the empty or non-empty rule to `updateSinceLast` using the transcript. It SHALL NOT write `priorAnamnesisJSON`. The eight fields still follow the field rules. A first visit SHALL NOT write `updateSinceLast`.

#### Scenario: Follow-up
- **WHEN** `followUp` is true and `updateSinceLast` is empty
- **THEN** the transcript fills `updateSinceLast` and `priorAnamnesisJSON` is unchanged

### Requirement: Nil outcome appends transcript only
When the model is unavailable or extraction fails, prefill SHALL append the transcript and SHALL NOT change fields, dictated, offers, `updateSinceLast`, or `updateOffer`.

#### Scenario: Model unavailable
- **WHEN** `outcome` is nil
- **THEN** the transcript list grows by one and the fields stay as they were

### Requirement: Out-of-range pain stays a proposal
An out-of-range pain value that `PainEntry` marks `.needsCorrection` SHALL still fill an empty pain field. Dropped non-pain proposals SHALL be ignored.

#### Scenario: Score 12
- **WHEN** extraction proposes pain `12` on an empty pain field
- **THEN** the pain field shows `12` as needing correction
