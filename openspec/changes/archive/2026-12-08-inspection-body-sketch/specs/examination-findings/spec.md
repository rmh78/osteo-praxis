# Spec Delta

## MODIFIED Requirements

### Requirement: Inspection
Step 2 SHALL record inspection on a body sketch with three views, Front, Back, and Side, and a figure of female or male. The figure SHALL default to female when none is stored. Switching the figure SHALL keep every pin at its normalized coordinates. Front and Back SHALL label the patient-side edges. On Front the left edge is the patient's right and the right edge is the patient's left. On Back those edges are swapped. Side SHALL be one neutral profile and SHALL NOT show R or L edge labels.

A pin SHALL store an id, the active view, normalized coordinates in the closed range 0 to 1, one category, patient side, and an optional note. The categories SHALL be posture and asymmetry, scar, skin change, swelling and edema, tissue and relief, and guarding and movement. Each category SHALL have its own color and symbol.

Tapping the sketch SHALL create a pin and select its row. The osteopath SHALL be able to move, edit, and delete that pin. On Front and Back the app SHALL suggest patient side from the horizontal position. A position in the center band SHALL suggest midline. On Side the app SHALL NOT suggest left or right, and SHALL show a required patient-side prompt until the osteopath chooses left, right, bilateral, or midline.

Step 2 SHALL offer an inspection direction of feet to head or head to feet, the school-flow fields breathing and skin, an optional posture chip that can be cleared, and the existing visual-findings note. Position tabs SHALL NOT be shown. The screen SHALL NOT score, interpret, or suggest a finding.

#### Scenario: Pin with side
- **WHEN** the user places a pin on the left half of the front view
- **THEN** a finding row SHALL be created with a category and patient side set to right

#### Scenario: Side view asks for patient side
- **WHEN** the user places a pin on the side view
- **THEN** patient side SHALL be unset and the row SHALL show a prompt to choose the patient side

#### Scenario: Breathing and skin
- **WHEN** the user opens step 2
- **THEN** the fields "Atmung" or "Breathing", and "Haut" or "Skin", SHALL be present with the school-flow caption

#### Scenario: No position tabs
- **WHEN** the user opens step 2
- **THEN** standing, sitting, and supine tabs SHALL NOT be shown

## ADDED Requirements

### Requirement: Older visual findings stay intact
Loading an appointment that already has a visual-findings note SHALL keep that note unchanged and SHALL start with no pins, empty breathing, skin, direction, and posture, and the female figure.

#### Scenario: Existing note
- **WHEN** an appointment is loaded that stored only a visual-findings note
- **THEN** that note SHALL be shown unchanged and the sketch SHALL have no pins
