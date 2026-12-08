# case-workflow Specification

## Purpose
The core documentation flow: select patient, select or create an appointment, then document the session
in the user's four working steps, with the six-point school session structure mapped beneath them.

## Requirements

### Requirement: Entry flow
The app SHALL open a case only via patient → appointment. The appointment picker SHALL show today's and the
patient's open appointments and an action "Create appointment now" (start = now, default duration).

#### Scenario: Walk-in patient
- **WHEN** the patient has no appointment today and the user taps "Create appointment now"
- **THEN** an appointment starting now SHALL be created and step 1 SHALL open in ≤ 2 taps total

### Requirement: Four steps
A case SHALL be documented in four steps shown as a stepper with status (empty / in progress / done):
1 Anamnesis, 2 Inspection, 3 General exam, 4 Treatment & close. The user SHALL be able to move freely between
steps 1–3 at any time; autosave SHALL persist input ≤ 1 s after the last edit.

#### Scenario: Navigate steps
- **WHEN** the user taps step 3 in the stepper during step 1
- **THEN** step 3 SHALL open and step 1 input SHALL already be persisted

### Requirement: School session structure mapped beneath the steps
Each step SHALL show which points of the six-point school session structure it covers, as sub-sections:
step 1 = point 1 anamnesis; step 2 = point 2 inspection; step 3 = point 3 palpation/tests and point 4 working
hypothesis; step 4 = point 5 treatment and point 6 closing conversation. The mapping SHALL be data
(school-configurable), not hard-coded layout.

#### Scenario: Mapping visible
- **WHEN** the user opens step 3
- **THEN** the step SHALL show the sub-sections "Palpation / Tests" and "Working hypothesis" labelled with their school points 3 and 4

### Requirement: Field origin marker
Every documentation field SHALL carry an origin marker: "school flow" for fields from the school session
structure, "app addition" for fields the app adds (for example onset, triggers, safe signs, change assessment).
The marker SHALL be visible in the step and explained in a legend.

#### Scenario: App addition labelled
- **WHEN** the user views the onset and trigger fields in step 1
- **THEN** both SHALL show the "app addition" marker and SHALL NOT show the "school flow" marker

### Requirement: Gates before treatment and completion
Step 4 SHALL stay locked until this case's safety checklist is complete (see safety-checklist). An incomplete checklist SHALL show in place of the treatment fields. Completing it SHALL unlock Step 4 at once. The case SHALL NOT finish until the working hypothesis is filled (see working-hypothesis). Both gates SHALL check completeness only and SHALL NOT evaluate content.

#### Scenario: Finish blocked without hypothesis
- **WHEN** the user taps "Termin abschließen" or "Complete appointment" while the working hypothesis is empty
- **THEN** the app SHALL keep the case open, show Step 3 at the hypothesis field, and show "Arbeitshypothese fehlt" or "Working hypothesis missing"

#### Scenario: Treatment locked
- **WHEN** the user taps step 4 and the safety checklist is incomplete
- **THEN** the app SHALL show the checklist and SHALL NOT show the treatment fields

#### Scenario: Treatment unlocks
- **WHEN** the checklist becomes complete while step 4 is showing the checklist
- **THEN** the treatment fields SHALL appear

### Requirement: Open exam work stays in progress
After an edit, the stepper SHALL mark Step 3 in progress and list every system whose quick test is empty. A test row with no side SHALL keep Step 3 in progress. Neither condition SHALL block movement between steps.

#### Scenario: No system forgotten
- **WHEN** the user leaves step 3 while a system has no quick test
- **THEN** the stepper SHALL mark step 3 in progress, list the open systems, and still open the other steps

#### Scenario: Open systems do not block
- **WHEN** Step 3 lists systems that still have no quick test
- **THEN** the user SHALL still be able to open Step 1

### Requirement: Exam mode timer
The app SHALL offer an optional exam mode (off by default) that shows a subtle timer per step against
user-configurable time targets for exam practice. The timer SHALL never block input or navigation and
SHALL NOT be stored in the clinical record.

#### Scenario: Default off
- **WHEN** a new case opens with default settings
- **THEN** no timer SHALL be visible

#### Scenario: Exam mode on
- **WHEN** the user enables exam mode and opens step 3
- **THEN** a timer SHALL show elapsed time against the configured target and SHALL only change colour when the target is exceeded

### Requirement: First visit = baseline, follow-up = delta
The first case of an episode SHALL hold the full baseline. A follow-up case SHALL store only changes since the
previous case: previous values are shown read-only side by side and the user marks unchanged / changed / new /
resolved per item. The app SHALL NOT copy previous values into the new case as if newly found.

#### Scenario: Follow-up delta
- **WHEN** the user opens step 3 of a follow-up case
- **THEN** the previous case's values SHALL be visible read-only with date, and only items the user marks changed/new/resolved SHALL be stored

#### Scenario: Effective state
- **WHEN** viewing a patient's current findings
- **THEN** the app SHALL show baseline plus all later deltas in date order, each item labelled with its source case date

### Requirement: Episodes
Cases SHALL belong to an episode (complaint). The user SHALL be able to start a new episode (new baseline) or close one.

#### Scenario: New complaint
- **WHEN** the user selects "New complaint" on the appointment
- **THEN** the case SHALL be a first visit of a new episode with full baseline

### Requirement: Case completion and audit trail
A case SHALL be marked done when the user finishes step 4. Done cases remain editable; every edit after done
SHALL be recorded in an audit trail (timestamp, field, old and new value).

#### Scenario: Edit after done
- **WHEN** the user edits a done case
- **THEN** an audit entry SHALL be stored and shown in the case history

### Requirement: Allowed assistive features (non-MDR)
The app SHALL offer only these assistive features: showing the patient's own prior documentation, user-defined
templates and checklists, completeness prompts triggered by the user's own entries, and user-initiated knowledge
base search (later). The app SHALL NOT generate diagnosis, red-flag, test or treatment suggestions.

#### Scenario: No system suggestions
- **WHEN** findings are entered in any step
- **THEN** no UI element SHALL propose a diagnosis, red flag, test or technique that the user did not select, dictate or define in her own template (verified by a UI inventory test per screen)
