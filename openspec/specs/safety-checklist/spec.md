# safety-checklist Specification

## Purpose
A manual "safe signs" checklist (symptoms that call for medical clarification) that must be completed before
treatment. It is an app addition built from the user's coursework, documentation only, with no evaluation logic.

## Requirements

### Requirement: Mandatory before treatment
Step 4 SHALL be locked until the user has answered every checklist item (yes / no / not assessed) and, for any
"yes", recorded a decision and a non-empty rationale. The checklist SHALL be completed per case. Tapping Step 4
while items remain SHALL show the checklist in place, with the count of remaining answers, and SHALL keep
treatment hidden.

#### Scenario: Gate
- **WHEN** the user opens step 4 with unanswered items
- **THEN** the app SHALL show the checklist instead and keep step 4 locked

#### Scenario: Unlock
- **WHEN** the last unanswered item is answered and every yes already has a decision and a non-empty rationale
- **THEN** step 4 SHALL unlock immediately and the checklist JSON SHALL be saved

### Requirement: Follow-up handling
On a follow-up whose previous checklist is complete, the app SHALL show those answers read-only with the date and SHALL offer confirm-unchanged beside re-answering. Neither action SHALL be pre-selected. Confirming SHALL store the previous appointment id, the time, and a frozen copy, and SHALL unlock step 4 without copying answers onto the new items. A later answer SHALL clear that confirmation.

#### Scenario: Confirm unchanged
- **WHEN** the user taps "confirm unchanged" on a follow-up
- **THEN** the case SHALL store a reference to the previous checklist and the confirmation time, and step 4 SHALL unlock

#### Scenario: Not pre-selected
- **WHEN** a follow-up checklist opens
- **THEN** "Confirm unchanged" SHALL be visible and SHALL NOT be selected

### Requirement: Default items
The app SHALL ship an editable default list [school-configurable] of these 12 items: night pain, progressive
pain, constant pain, immediate load pain, unexplained weight loss, tumour history, systemic disease, suspected
fracture, osteoporosis, cortisone use, painkiller use, and paresthesia, plus region-specific optional items.
Further items SHALL appear only when the user adds them. A region-specific item SHALL stay optional.

#### Scenario: New default items present
- **WHEN** a new case opens with the default list
- **THEN** the items painkiller use, systemic disease, tumour history and immediate load pain SHALL be present

#### Scenario: Painkiller hint text
- **WHEN** the user reads the painkiller item
- **THEN** the item SHALL carry the static explanation "verfälscht die Schmerzangabe / may mask pain reports"

#### Scenario: Edit list
- **WHEN** the user adds a custom item in Settings
- **THEN** it SHALL appear in all new checklists, and past cases SHALL keep their original item text and answers

### Requirement: Static hint only, no evaluation
When any item is answered "yes", the app SHALL show the same static hint "Ärztliche Abklärung empfohlen /
Medical clarification recommended" and require a decision (treat / treat with modification / refer / postpone)
with free text. The app SHALL NOT score, combine, weight or interpret answers. The hint and the decision
SHALL NOT change with which item is yes or with how many items are yes.

#### Scenario: Yes answer
- **WHEN** the user ticks "night pain = yes"
- **THEN** the identical static hint SHALL appear and a decision plus a non-empty rationale SHALL be required before step 4

#### Scenario: AI never ticks
- **WHEN** a dictation mentions "nachts schlimmer"
- **THEN** no checklist item SHALL be ticked or proposed

### Requirement: Labelled as app addition
The checklist SHALL carry the "App-Zusatz / App addition" marker, because it is not part of the six-point
school session structure.

#### Scenario: Marker
- **WHEN** the user opens the checklist
- **THEN** its header SHALL show the "App-Zusatz / App addition" marker

### Requirement: Selected decision is visible
Each of the four safety decisions SHALL show an unmistakable selected state: accent border, accent-soft fill, and a selected badge. Unselected decisions SHALL keep the opaque card or subtle fill.

#### Scenario: Treat is selected
- **WHEN** the user taps treat after a yes answer
- **THEN** the treat control SHALL show the selected badge and the selected accessibility trait

### Requirement: Wide safety checklist columns
When the root container is at least 900 pt wide and a follow-up has previous safety answers, the checklist SHALL use two columns. Current items and the four decision cards SHALL sit on the left. Previous answers SHALL sit on the right. Below 900 pt the checklist SHALL stay one column with a maximum width of 720 pt.

#### Scenario: Follow-up landscape
- **WHEN** a follow-up safety checklist opens on a container at least 900 pt wide
- **THEN** the current items SHALL be reachable without scrolling past the previous answers, and the previous answers SHALL sit on the right

#### Scenario: Narrow checklist
- **WHEN** the safety checklist opens on a container narrower than 900 pt
- **THEN** the checklist SHALL stack in one column

#### Scenario: First visit stays balanced
- **WHEN** a first-visit checklist opens on a container at least 900 pt wide
- **THEN** the checklist SHALL stay one balanced column
