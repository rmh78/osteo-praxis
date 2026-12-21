# examination-findings Specification

## Purpose
Documentation fields for step 1 (anamnesis), step 2 (inspection) and the palpation/test part of step 3,
following the school session structure with clearly marked app additions; school catalogs are configurable.

## Requirements

### Requirement: Anamnesis fields in school order (planned)
Step 1 SHALL list the school-flow fields in this order: main problem, secondary problem, differential diagnosis
(as reported or considered by the therapist), medication, operations, imaging/radiology, traumas incl. emotional,
system review, short summary. All are free text plus dictation; only main problem is required.

#### Scenario: Order
- **WHEN** the user opens step 1 of a first visit
- **THEN** the school-flow fields SHALL appear in the order above, each with the "school flow" marker

### Requirement: Anamnesis app additions (planned)
Step 1 SHALL offer app-addition fields, visually grouped and marked "app addition": since when, trigger,
better with, worse with, prior diagnostics/therapies and their effect.

#### Scenario: Grouped additions
- **WHEN** the user opens step 1
- **THEN** the app-addition fields SHALL appear in a separate group marked "app addition"

### Requirement: System review with ten systems (planned)
The system review SHALL list ten systems, each with a short example hint: craniosacral (headache, birth, falls),
parietal, visceral-abdominal-urogenital (digestion, nocturia), venolymphatic (congestion, oedema), immune
(allergies, recurrent illness), endocrine (thyroid, menopause), psycho-emotional, neurovegetative (sleep, stress
response), metabolic (food intolerances), cardiopulmonary (blood pressure, pulse).

#### Scenario: States per system
- **WHEN** the user opens the system review
- **THEN** each system SHALL offer the states not asked / unremarkable / finding (+ note)

### Requirement: Short summary (planned)
Step 1 SHALL end with a short summary field (soft limit 300 characters) meant as a final check that nothing was
missed. Leaving it empty SHALL show a non-blocking completeness hint, never a block.

#### Scenario: Empty summary
- **WHEN** the user leaves step 1 with an empty summary
- **THEN** the stepper SHALL show step 1 as "in progress" with the hint "Kurze Zusammenfassung fehlt / Short summary missing"

### Requirement: Inspection
Step 2 SHALL record inspection on a body sketch with Front, Back, and Side. The sketch SHALL follow the active patient's gender, and Step 2 SHALL NOT show a figure switcher. Changing gender SHALL keep every pin. Front and Back SHALL label the patient-side edges. On Front the left edge is the patient's right. On Back those edges are swapped. Side SHALL be one neutral profile and SHALL NOT show R or L labels.

#### Scenario: Default figure
- **WHEN** the patient's gender is Not specified
- **THEN** the sketch shows the female figure

#### Scenario: Female patient
- **WHEN** Step 2 opens for a Female patient
- **THEN** the sketch shows the female figure and no figure switcher

#### Scenario: Male patient
- **WHEN** Step 2 opens for a Male patient
- **THEN** the sketch shows the male figure and no figure switcher

#### Scenario: Not specified
- **WHEN** Step 2 opens for a patient whose gender is Not specified
- **THEN** the sketch shows the female figure and no figure switcher

### Requirement: Inspection pin
A pin SHALL store an id, the active view, normalized coordinates from 0 to 1, one category, patient side, and an optional note. The categories SHALL be posture and asymmetry, scar, skin change, swelling and edema, tissue and relief, and guarding and movement. Each category SHALL have its own color and symbol.

#### Scenario: Pin with side
- **WHEN** the user places a pin on the left half of the front view
- **THEN** a finding row SHALL be created with a category and patient side set to right

### Requirement: Inspection pin editing
Tapping the sketch SHALL create a pin and select its row. The osteopath SHALL be able to move, edit, and delete that pin. On Front and Back the app SHALL suggest patient side from the horizontal position, and a center band SHALL suggest midline. On Side the app SHALL NOT suggest left or right, and SHALL require a choice of left, right, bilateral, or midline.

#### Scenario: Side view asks for patient side
- **WHEN** the user places a pin on the side view
- **THEN** patient side SHALL be unset and the row SHALL show a prompt to choose the patient side

### Requirement: Inspection fields
Step 2 SHALL offer a direction of feet to head or head to feet, the school-flow fields breathing and skin, an optional posture chip that can be cleared, and the visual-findings note. Position tabs for standing, sitting, and supine MAY be shown and SHALL be marked as an app addition when they are shown. The screen SHALL NOT score, interpret, or suggest a finding.

#### Scenario: Breathing and skin
- **WHEN** the user opens step 2
- **THEN** the fields "Atmung" or "Breathing", and "Haut" or "Skin", SHALL be present with the school-flow caption

#### Scenario: Position tabs optional
- **WHEN** the user opens step 2
- **THEN** standing, sitting, and supine tabs MAY be absent, and any tab that is shown SHALL be marked as an app addition

### Requirement: Palpation and tests per system
Step 3 SHALL start with "Inspektion überprüft / Inspection reviewed", off by default. It SHALL then show these systems in order: craniosacral, parietal, visceral-abdominal-urogenital, venolymphatic, immune, endocrine, psycho-emotional, neurovegetative, metabolic, and cardiopulmonary. Each system SHALL offer not assessed, unremarkable, and finding, a quick-test field, and a note. A new case SHALL start not assessed with empty text. An empty quick test SHALL show the system as open.

#### Scenario: Nothing pre-filled
- **WHEN** step 3 opens on a new case
- **THEN** inspection reviewed SHALL be off, every system SHALL be not assessed with an empty quick test and note, and no test, chip, leading system, or dysfunction SHALL be present

### Requirement: Named symptom areas tested (planned)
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

### Requirement: Neurological tests prompt for radiating symptoms (planned)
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

### Requirement: User-defined templates and checklists (planned)
The user SHALL be able to create, edit and order her own templates (sets of fields/tests) and checklists, and
choose a default per appointment type. Templates contain only what the user defined.

#### Scenario: Apply template
- **WHEN** the user selects her template "HWS" in step 3
- **THEN** exactly the rows defined in that template SHALL be added, empty

### Requirement: Optional global exam sheet (planned)
The app SHALL ship an optional, school-configurable global exam template (body type, balance and fascial
pattern tests, listening, abdominal and diaphragm tone, free text), off by default and marked "app addition".

#### Scenario: Enable template
- **WHEN** the user enables the global exam template in Settings
- **THEN** its fields SHALL appear as an extra section in step 3

### Requirement: Optional measurements (planned)
The app SHALL offer optional NRS pain 0–10 and range-of-motion entries, disabled by default and marked as not
part of the school scheme.

#### Scenario: Enable NRS
- **WHEN** the user enables NRS in Settings
- **THEN** an NRS slider (0–10, integer) SHALL appear in steps 1 and 4

### Requirement: C03 anamnesis fields stay editable
Step 1 SHALL show chief complaint, since when, trigger, localisation, pain intensity, character, aggravating factors, relieving factors, and a free-text anamnesis note. Each field SHALL be editable in place.

#### Scenario: Edit a dictated field
- **WHEN** a field already contains text
- **THEN** the user SHALL be able to change that text without recording again

### Requirement: Visual findings text
Step 2 SHALL keep an editable visual-findings note together with the body sketch.

#### Scenario: Note field
- **WHEN** the user opens step 2
- **THEN** the visual-findings note is editable and the body sketch is on the same step

### Requirement: Older visual findings stay intact
Loading an appointment that already has a visual-findings note SHALL keep that note unchanged and SHALL start with no pins, empty breathing, skin, direction, and posture. The sketch SHALL follow the patient's gender, using the female figure when gender is Not specified.

#### Scenario: Existing note
- **WHEN** an appointment is loaded that stored only a visual-findings note
- **THEN** that note SHALL be shown unchanged and the sketch SHALL have no pins

### Requirement: Inspection pin editor row
The pin editor SHALL place the category menu and the four patient-side choices on one horizontal row. The order SHALL be left, right, midline, then bilateral. German and English SHALL show the full words. The row SHALL NOT ellipsize or clip those words on iPad. The patient-side heading SHALL NOT take a separate row, and it SHALL remain available to VoiceOver.

#### Scenario: One row in German
- **WHEN** a pin row is visible on iPad in German
- **THEN** the category menu and Links, Rechts, Mittellinie, and Beidseitig SHALL sit on one row and each word SHALL be complete

#### Scenario: One row in English
- **WHEN** a pin row is visible on iPad in English
- **THEN** the category menu and Left, Right, Midline, and Bilateral SHALL sit on one row and each word SHALL be complete

### Requirement: Bilateral front and back marks
A bilateral pin on Front or Back SHALL draw the category icon at the stored point and at the horizontal mirror. The mirror x SHALL be one minus the clamped stored x, and y SHALL be unchanged. Choosing left, right, or midline SHALL draw one icon.

#### Scenario: Front pair
- **WHEN** the user sets a front pin at x 0.25 to bilateral
- **THEN** the sketch SHALL show the icon at x 0.25 and at x 0.75 with the same y

#### Scenario: Return to one icon
- **WHEN** the user changes that pin from bilateral to left, right, or midline
- **THEN** the sketch SHALL show one icon

### Requirement: Bilateral drag and selection
Dragging either icon of a bilateral Front or Back pin SHALL move both icons so the grabbed icon stays under the finger and the other stays mirrored. Tapping either icon SHALL select that pin.

#### Scenario: Drag the mirror
- **WHEN** the user drags the mirrored icon of a front bilateral pin to x 0.8
- **THEN** the stored x SHALL be 0.2 and the mirrored icon SHALL stay under the finger

### Requirement: Bilateral badge when the pair is not two bodies
When the clamped stored x is 0.5, Front and Back SHALL draw one icon plus a paired badge. On Side, bilateral SHALL draw one icon plus the paired badge and SHALL NOT mirror x.

#### Scenario: Midline collapse
- **WHEN** a bilateral front pin has clamped x 0.5
- **THEN** the sketch SHALL show one icon and the paired badge

#### Scenario: Side badge
- **WHEN** the user sets a side pin to bilateral
- **THEN** the sketch SHALL show one icon and the paired badge, and SHALL NOT show a mirrored icon

### Requirement: Bilateral coordinates are clamped
A coordinate outside 0 to 1, and a non-finite coordinate, SHALL be clamped before the mirror is computed. The screen SHALL NOT score, interpret, or suggest a finding.

#### Scenario: Clamp then mirror
- **WHEN** a bilateral front pin is stored with x above 1
- **THEN** the stored mark SHALL be at x 1 and the mirror SHALL be at x 0
