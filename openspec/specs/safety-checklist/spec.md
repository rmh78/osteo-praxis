# safety-checklist Specification

## Purpose
A manual "safe signs" checklist (symptoms that call for medical clarification) that must be completed before
treatment. It is an app addition built from the user's coursework, documentation only, with no evaluation logic.

## Requirements

### Requirement: Mandatory before treatment
Step 4 SHALL be locked until the user has answered every checklist item (yes / no / not assessed) and, for any
"yes", recorded a decision. The checklist SHALL be completed per case.

#### Scenario: Gate
- **WHEN** the user opens step 4 with unanswered items
- **THEN** the app SHALL show the checklist instead and keep step 4 locked

### Requirement: Follow-up handling
On a follow-up case the checklist SHALL show the previous answers read-only and offer "unverändert bestätigen /
confirm unchanged" or re-answering. Which option is the default is an open question for the first user.

#### Scenario: Confirm unchanged
- **WHEN** the user taps "confirm unchanged" on a follow-up
- **THEN** the case SHALL store a reference to the previous checklist and the confirmation time, and step 4 SHALL unlock

### Requirement: Default items
The app SHALL ship an editable default list [school-configurable] that includes night pain, progressive pain,
constant pain, immediate load pain, weight loss, tumour history, systemic disease, suspected fracture,
osteoporosis, cortisone use, painkiller use and paresthesia, plus region-specific optional items.

#### Scenario: New default items present
- **WHEN** a new case opens with the default list
- **THEN** the items painkiller use, systemic disease, tumour history and immediate load pain SHALL be present

#### Scenario: Painkiller hint text
- **WHEN** the user reads the painkiller item
- **THEN** the item SHALL carry the static explanation "verfälscht die Schmerzangabe / may mask pain reports"

#### Scenario: Edit list
- **WHEN** the user adds a custom item in Settings
- **THEN** it SHALL appear in all new checklists, and past cases SHALL keep their original item text

### Requirement: Static hint only, no evaluation
When any item is answered "yes", the app SHALL show the same static hint "Ärztliche Abklärung empfohlen /
Medical clarification recommended" and require a decision (treat / treat with modification / refer / postpone)
with free text. The app SHALL NOT score, combine, weight or interpret answers.

#### Scenario: Yes answer
- **WHEN** the user ticks "night pain = yes"
- **THEN** the identical static hint SHALL appear and a decision SHALL be required before step 4

#### Scenario: AI never ticks
- **WHEN** a dictation mentions "nachts schlimmer"
- **THEN** no checklist item SHALL be ticked or proposed

### Requirement: Labelled as app addition
The checklist SHALL carry the "app addition" marker, because it is not part of the six-point school session
structure.

#### Scenario: Marker
- **WHEN** the user opens the checklist
- **THEN** its header SHALL show the "app addition" marker
