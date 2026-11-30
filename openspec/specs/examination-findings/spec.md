# examination-findings Specification

## Purpose
Documentation fields for step 1 (anamnesis), step 2 (inspection) and the palpation/test part of step 3,
following the school session structure with clearly marked app additions; school catalogs are configurable.

## Requirements

### Requirement: Anamnesis fields in school order
Step 1 SHALL list the school-flow fields in this order: main problem, secondary problem, differential diagnosis
(as reported or considered by the therapist), medication, operations, imaging/radiology, traumas incl. emotional,
system review, short summary. All are free text plus dictation; only main problem is required.

#### Scenario: Order
- **WHEN** the user opens step 1 of a first visit
- **THEN** the school-flow fields SHALL appear in the order above, each with the "school flow" marker

### Requirement: Anamnesis app additions
Step 1 SHALL offer app-addition fields, visually grouped and marked "app addition": since when, trigger,
better with, worse with, prior diagnostics/therapies and their effect.

#### Scenario: Grouped additions
- **WHEN** the user opens step 1
- **THEN** the app-addition fields SHALL appear in a separate group marked "app addition"

### Requirement: System review with ten systems
The system review SHALL list ten systems, each with a short example hint: craniosacral (headache, birth, falls),
parietal, visceral-abdominal-urogenital (digestion, nocturia), venolymphatic (congestion, oedema), immune
(allergies, recurrent illness), endocrine (thyroid, menopause), psycho-emotional, neurovegetative (sleep, stress
response), metabolic (food intolerances), cardiopulmonary (blood pressure, pulse).

#### Scenario: States per system
- **WHEN** the user opens the system review
- **THEN** each system SHALL offer the states not asked / unremarkable / finding (+ note)

### Requirement: Short summary
Step 1 SHALL end with a short summary field (soft limit 300 characters) meant as a final check that nothing was
missed. Leaving it empty SHALL show a non-blocking completeness hint, never a block.

#### Scenario: Empty summary
- **WHEN** the user leaves step 1 with an empty summary
- **THEN** the stepper SHALL show step 1 as "in progress" with the hint "Kurze Zusammenfassung fehlt / Short summary missing"

### Requirement: Inspection
Step 2 SHALL record inspection highlights on a body sketch (front, back, side) with pins, marker type and
mandatory side, a direction choice (feet → head or head → feet), and school-flow fields for breathing and skin.
Position tabs (standing / sitting / supine) SHALL be optional and marked "app addition".

#### Scenario: Pin with side
- **WHEN** the user places a pin on the front view
- **THEN** a finding row SHALL be created with marker type and mandatory side (left/right/bilateral/midline) labelled as patient side

#### Scenario: Breathing and skin
- **WHEN** the user opens step 2
- **THEN** fields "Atmung / Breathing" and "Haut / Skin" SHALL be present with the "school flow" marker

### Requirement: Palpation and tests per system
Step 3 SHALL start with "Inspektion überprüft / Inspection reviewed", off by default. It SHALL then show these systems in order: craniosacral, parietal, visceral-abdominal-urogenital, venolymphatic, immune, endocrine, psycho-emotional, neurovegetative, metabolic, and cardiopulmonary. Each system SHALL offer not assessed, unremarkable, and finding, a quick-test field, and a note. A new case SHALL start not assessed with empty text. An empty quick test SHALL show the system as open.

#### Scenario: Nothing pre-filled
- **WHEN** step 3 opens on a new case
- **THEN** inspection reviewed SHALL be off, every system SHALL be not assessed with an empty quick test and note, and no test, chip, leading system, or dysfunction SHALL be present

### Requirement: Named symptom areas tested
Every symptom area the user documented in step 1 SHALL appear in step 3 as a row to test (region, test, side,
result). The row list SHALL come only from the user's own entries.

#### Scenario: Area carried over
- **WHEN** the main problem lists the region "LWS"
- **THEN** step 3 SHALL contain an empty test row for "LWS" marked "aus Anamnese / from anamnesis"

### Requirement: Leading system by inhibition test
Step 3 SHALL offer "Führendes System (Inhibitionstest) / Leading system (inhibition test)" with a system picker, an explicit empty choice, and a note. The app SHALL NOT pre-select a system.

#### Scenario: Empty by default
- **WHEN** step 3 opens
- **THEN** the leading-system field SHALL be empty

### Requirement: Neurological tests prompt for radiating symptoms
When the user ticks "ausstrahlend / radiating" on a symptom, step 3 SHALL show a required block "Neurologische
Tests" with a test field. The prompt SHALL be triggered only by that checkbox and SHALL NOT name or suggest
specific tests.

#### Scenario: Prompt appears
- **WHEN** the user ticks "radiating" in step 1
- **THEN** step 3 SHALL show the neurological tests block as required, and the case SHALL NOT finish until a test entry or "not done + reason" is recorded

#### Scenario: No trigger
- **WHEN** no symptom is marked radiating
- **THEN** the block SHALL NOT appear

### Requirement: Test rows with laterality
Each test row SHALL have system, region, a free-text test name, patient side, and result (positive / negative / restricted, plus text). Side is mandatory. The test name is free text until the osteopath's catalog exists.

#### Scenario: Laterality mandatory
- **WHEN** the user saves a test row without side
- **THEN** the row SHALL be flagged incomplete and step 3 SHALL NOT be marked done

### Requirement: Spinal notation
Step 3 SHALL offer structured spinal notation (segment, type NSR/FRS/ERS, side) rendered as a short chip and marked "app addition". German side tokens are li, re, bds, and med. English side tokens are L, R, B, and M. The motion code SHALL stay NSR, FRS, or ERS in both languages. The chip SHALL be stored as segment, type, and side.

#### Scenario: Notation rendered
- **WHEN** the user selects L4, FRS, and right
- **THEN** the German chip "L4 FRS re" or the English chip "L4 FRS R" SHALL be shown, and the stored value SHALL keep segment, type, and side

### Requirement: User-defined templates and checklists
The user SHALL be able to create, edit and order her own templates (sets of fields/tests) and checklists, and
choose a default per appointment type. Templates contain only what the user defined.

#### Scenario: Apply template
- **WHEN** the user selects her template "HWS" in step 3
- **THEN** exactly the rows defined in that template SHALL be added, empty

### Requirement: Optional global exam sheet
The app SHALL ship an optional, school-configurable global exam template (body type, balance and fascial
pattern tests, listening, abdominal and diaphragm tone, free text), off by default and marked "app addition".

#### Scenario: Enable template
- **WHEN** the user enables the global exam template in Settings
- **THEN** its fields SHALL appear as an extra section in step 3

### Requirement: Optional measurements
The app SHALL offer optional NRS pain 0–10 and range-of-motion entries, disabled by default and marked as not
part of the school scheme.

#### Scenario: Enable NRS
- **WHEN** the user enables NRS in Settings
- **THEN** an NRS slider (0–10, integer) SHALL appear in steps 1 and 4
