# Spec Delta

## MODIFIED Requirements

### Requirement: Inspection
Step 2 SHALL record inspection on a body sketch with Front, Back, and Side. The sketch figure SHALL come from the active patient's gender. Female SHALL use the female sketch. Male SHALL use the male sketch. Not specified SHALL use the female sketch. Step 2 SHALL NOT show a figure switcher. Changing the patient's gender SHALL keep every pin. Front and Back SHALL label the patient-side edges. On Front the left edge is the patient's right. On Back those edges are swapped. Side SHALL be one neutral profile and SHALL NOT show R or L labels.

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

### Requirement: Older visual findings stay intact
Loading an appointment that already has a visual-findings note SHALL keep that note unchanged and SHALL start with no pins, empty breathing, skin, direction, and posture. The sketch SHALL follow the patient's gender, using the female figure when gender is Not specified.

#### Scenario: Existing note
- **WHEN** an appointment is loaded that stored only a visual-findings note
- **THEN** that note SHALL be shown unchanged and the sketch SHALL have no pins
