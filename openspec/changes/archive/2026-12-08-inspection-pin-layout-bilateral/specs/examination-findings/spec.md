# Spec Delta

## ADDED Requirements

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
