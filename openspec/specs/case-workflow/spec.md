# case-workflow Specification

## Purpose
The core documentation flow: select patient, select or create an appointment, then document the session
in the user's four working steps, with the six-point school session structure mapped beneath them.

## Requirements

### Requirement: Walk-in appointment limit (planned)
"Create appointment now" for a patient with no appointment today SHALL open step 1 in at most 2 taps. A picker limited to today's open appointments, and a default duration, are part of that planned flow.

#### Scenario: Walk-in patient
- **WHEN** the patient has no appointment today and the user taps "Create appointment now"
- **THEN** an appointment starting now SHALL be created and step 1 SHALL open in at most 2 taps

### Requirement: Four steps
A case SHALL be documented in four steps shown as a single-row stepper with status (empty / in progress / done):
1 Anamnesis, 2 Inspection, 3 General exam, 4 Treatment & close. The user SHALL be able to move freely between
steps 1–3 at any time; autosave SHALL persist input ≤ 1 s after the last edit. The stepper SHALL NOT repeat a second title for the current step.

#### Scenario: Navigate steps
- **WHEN** the user taps step 3 in the stepper during step 1
- **THEN** step 3 SHALL open and step 1 input SHALL already be persisted

### Requirement: School session structure mapped beneath the steps (planned)
Each step SHALL show which points of the six-point school session structure it covers, as sub-sections:
step 1 = point 1 anamnesis; step 2 = point 2 inspection; step 3 = point 3 palpation/tests and point 4 working
hypothesis; step 4 = point 5 treatment and point 6 closing conversation. The mapping SHALL be data
(school-configurable), not hard-coded layout.

#### Scenario: Mapping visible
- **WHEN** the user opens step 3
- **THEN** the step SHALL show the sub-sections "Palpation / Tests" and "Working hypothesis" labelled with their school points 3 and 4

### Requirement: Field origin marker (planned)
Every documentation field SHALL carry an origin marker: "school flow" for fields from the school session
structure, "app addition" for fields the app adds (for example onset, triggers, safe signs, change assessment).
The marker SHALL be visible in the step and explained in a legend.

#### Scenario: App addition labelled
- **WHEN** the user views the onset and trigger fields in step 1
- **THEN** both SHALL show the "app addition" marker and SHALL NOT show the "school flow" marker

### Requirement: Gates before treatment and completion
Step 4 SHALL stay locked until the safety checklist of this case is complete (see safety-checklist). Tapping
Step 4 while that checklist is incomplete SHALL show the checklist in place and SHALL keep the treatment
fields hidden. Completing the checklist SHALL unlock Step 4 immediately. The case SHALL NOT be finished until
the working hypothesis is filled (see working-hypothesis). Both gates SHALL check completeness only and SHALL
NOT evaluate content.

#### Scenario: Finish blocked without hypothesis
- **WHEN** the user taps "Abschließen" or "Complete" while the working hypothesis is empty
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

### Requirement: Exam mode timer (planned)
The app SHALL offer an optional exam mode (off by default) that shows a subtle timer per step against
user-configurable time targets for exam practice. The timer SHALL never block input or navigation and
SHALL NOT be stored in the clinical record.

#### Scenario: Default off
- **WHEN** a new case opens with default settings
- **THEN** no timer SHALL be visible

#### Scenario: Exam mode on
- **WHEN** the user enables exam mode and opens step 3
- **THEN** a timer SHALL show elapsed time against the configured target and SHALL only change colour when the target is exceeded

### Requirement: First visit = baseline, follow-up = delta (planned)
The first case of an episode SHALL hold the full baseline. A follow-up case SHALL store only changes since the
previous case: previous values are shown read-only side by side and the user marks unchanged / changed / new /
resolved per item. The app SHALL NOT copy previous values into the new case as if newly found.

#### Scenario: Follow-up delta
- **WHEN** the user opens step 3 of a follow-up case
- **THEN** the previous case's values SHALL be visible read-only with date, and only items the user marks changed/new/resolved SHALL be stored

#### Scenario: Effective state
- **WHEN** viewing a patient's current findings
- **THEN** the app SHALL show baseline plus all later deltas in date order, each item labelled with its source case date

### Requirement: Episodes (planned)
Cases SHALL belong to an episode (complaint). The user SHALL be able to start a new episode (new baseline) or close one.

#### Scenario: New complaint
- **WHEN** the user selects "New complaint" on the appointment
- **THEN** the case SHALL be a first visit of a new episode with full baseline

### Requirement: Case completion and audit trail (planned)
A case SHALL be marked done when the user finishes step 4. Done cases remain editable; every edit after done
SHALL be recorded in an audit trail (timestamp, field, old and new value).

#### Scenario: Edit after done
- **WHEN** the user edits a done case
- **THEN** an audit entry SHALL be stored and shown in the case history

### Requirement: Allowed assistive features (non-MDR)
Templates, checklists, and knowledge-base search in this list are planned. The app SHALL offer only these assistive features: showing the patient's own prior documentation, user-defined
templates and checklists, completeness prompts triggered by the user's own entries, and user-initiated knowledge
base search (later). The app SHALL NOT generate diagnosis, red-flag, test or treatment suggestions.

#### Scenario: No system suggestions
- **WHEN** findings are entered in any step
- **THEN** no UI element SHALL propose a diagnosis, red flag, test or technique that the user did not select, dictate or define in her own template (verified by a UI inventory test per screen)

### Requirement: Appointment owns the documentation
Every documentation field for a visit SHALL belong to one appointment of one patient. The user SHALL open a visit only by selecting a patient and then an appointment, or by tapping "Create appointment now". That action SHALL set the start to the current date and time and the status to in progress. A planned appointment SHALL keep the status planned until the user changes it. Status values SHALL be planned, in progress, and completed.

#### Scenario: Create appointment now
- **WHEN** the user taps "Create appointment now" for a patient with no appointment
- **THEN** an in-progress appointment starting now SHALL open on step 1, and it SHALL be marked as a first appointment

#### Scenario: Delete patient
- **WHEN** the user deletes a patient who has appointments
- **THEN** those appointments SHALL be deleted with the patient

#### Scenario: Delete appointment
- **WHEN** the user deletes one appointment
- **THEN** the patient and the other appointments SHALL remain

#### Scenario: Toolbar chrome
- **WHEN** an appointment is open
- **THEN** the toolbar SHALL show the patient name, the date, and the status

#### Scenario: Edit date from the toolbar
- **WHEN** the user opens the date and status control in the appointment toolbar
- **THEN** the date picker and status control SHALL be available without a permanent metadata form on the canvas

#### Scenario: Delete from overflow
- **WHEN** the user opens the appointment overflow control
- **THEN** Delete SHALL be available and SHALL ask for confirmation

### Requirement: Four steps, three phases
The appointment screen SHALL show four steps. Step 1 SHALL show the phase 1 label. The working hypothesis on step 3 SHALL show the phase 2 label. Step 4 SHALL show the phase 3 label. The user SHALL be able to move between the steps. Step 2 SHALL be the body sketch, together with the visual-findings note.

#### Scenario: Move to therapy
- **WHEN** the user taps step 4
- **THEN** the treatment text and the change assessment SHALL be visible

### Requirement: New patient selection
Saving a newly created patient SHALL set `selectedPatientID` to that patient's `patientID`, so patient detail opens without a second tap.

#### Scenario: Save selects the new patient
- **WHEN** the user creates a patient named "Nora Beispiel" and taps Save
- **THEN** the list SHALL show Nora Beispiel and patient detail for Nora Beispiel SHALL be visible

### Requirement: Save and start first appointment
The create-patient editor SHALL offer **Save & Start First Appointment**. That action SHALL create the patient, select the patient, create an in-progress first appointment starting now, and open Step 1.

#### Scenario: Start first appointment from the editor
- **WHEN** the user enters a name and taps Save & Start First Appointment
- **THEN** Step 1 of a first appointment SHALL open for that patient

### Requirement: Wide Step 2 sketch and category chips
When the root container is at least 900 pt wide, Step 2 SHALL keep only the figure and view controls above the body sketch in the left card. The six category chips SHALL sit in a two-column grid at the top of the right column. Every category label SHALL remain fully visible. The stepper SHALL stay visible. Existing pin and marker identifiers SHALL stay unchanged.

#### Scenario: Landscape sketch
- **WHEN** the root container is at least 900 pt wide and Step 2 is open
- **THEN** the left card SHALL show the figure and view controls above a large body sketch, and the category chips SHALL sit on the right

#### Scenario: Category labels stay complete
- **WHEN** Step 2 is open in German or English, in portrait or landscape
- **THEN** every pin-category chip SHALL show its full label, including "Schonhaltung / Bewegung" and "Guarding / Movement"
