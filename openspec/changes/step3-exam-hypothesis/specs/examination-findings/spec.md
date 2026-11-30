# Spec Delta

## MODIFIED Requirements

### Requirement: Palpation and tests per system
Step 3 SHALL start with a check "Inspektion überprüft / Inspection reviewed", off by default. It SHALL then show these ten systems in order: craniosacral, parietal, visceral-abdominal-urogenital, venolymphatic, immune, endocrine, psycho-emotional, neurovegetative, metabolic, and cardiopulmonary. Each system SHALL offer the states not assessed, unremarkable, and finding, a quick-test field, and a note. A new case SHALL start with not assessed and empty text. A system with an empty quick test SHALL be shown as open. Once the osteopath edits Step 3, the stepper SHALL mark it in progress and list the open systems. The list SHALL NOT block navigation.

#### Scenario: No system forgotten
- **WHEN** the user leaves step 3 while a system has no quick test
- **THEN** the stepper SHALL mark step 3 in progress, list the open systems, and still open the other steps

#### Scenario: Nothing pre-filled
- **WHEN** step 3 opens on a new case
- **THEN** inspection reviewed SHALL be off, every system SHALL be not assessed with an empty quick test and note, and no test, chip, leading system, or dysfunction SHALL be present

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

### Requirement: Leading system by inhibition test
Step 3 SHALL offer "Führendes System (Inhibitionstest) / Leading system (inhibition test)" with a system picker, an explicit empty choice, and a note. The app SHALL NOT pre-select a system.

#### Scenario: Empty by default
- **WHEN** step 3 opens
- **THEN** the leading-system field SHALL be empty
