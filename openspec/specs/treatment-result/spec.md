# treatment-result Specification

## Purpose
Step 4: what was treated and why (school point 5) and the closing conversation with the patient (school point 6),
plus the app's change assessment and optional pain scale.

## Requirements

### Requirement: Treatment entry point
Step 4 SHALL start with "Einstieg / Entry point": the system the user starts with and a short reason. Both
fields are marked "school flow" and SHALL be empty by default.

#### Scenario: Entry point recorded
- **WHEN** the user picks "parietal" and types "LWS führend laut These"
- **THEN** both values SHALL be stored and printed at the top of the treatment section in the PDF

### Requirement: Techniques performed
Step 4 SHALL record technique rows: technique from the catalog, region, mandatory side, linked dysfunction
from the hypothesis with its primary/secondary rank, optional "technique changed" note and patient reaction.

#### Scenario: Linked to hypothesis
- **WHEN** the user adds a technique row
- **THEN** she SHALL be able to link it to a dysfunction from her hypothesis, and the row SHALL show that dysfunction's rank

### Requirement: Technique catalog without unclear categories
The default technique catalog [school-configurable] SHALL include MET, HVT, fascial, visceral, craniosacral and
a neutral "weitere / custom" entry. "Ausgleichstechniken" SHALL NOT be a category until its meaning is clarified.
Naming SHALL be "HVT", never "HVLA".

#### Scenario: Custom technique
- **WHEN** the user taps "weitere / custom"
- **THEN** she SHALL be able to name a technique, which is added to her own catalog

### Requirement: Same as last time
In a follow-up, "Wie letztes Mal / Same as last time" SHALL insert the previous case's technique rows as
editable draft rows. It SHALL copy only the user's own prior entries.

#### Scenario: One-tap repeat
- **WHEN** the user taps "Same as last time"
- **THEN** the previous rows SHALL be inserted, marked "kopiert vom <date> / copied from <date>"

### Requirement: Retest and comparison inspection
Step 4 SHALL list every positive finding of this case for retest (before shown read-only, after entered) and
SHALL offer a field "Vergleichsinspektion am Ende / Comparison inspection at the end" (school flow).

#### Scenario: Retest linked
- **WHEN** a positive test row exists in step 3
- **THEN** step 4 SHALL list it for retest with its original result shown

### Requirement: Closing conversation
Step 4 SHALL contain a closing-conversation block (school flow) with: explanation given in own words (note),
recommendations (nutrition, movement, other) each with a reason, next visit with when AND why, and a checkbox
"Raum für Fragen gegeben / Room for questions given".

#### Scenario: Next visit needs reason
- **WHEN** the user picks a next-visit date without a reason
- **THEN** the block SHALL show "Grund fehlt / Reason missing" and the case SHALL NOT be finished

### Requirement: Change assessment (app addition)
Step 4 SHALL offer "Veränderung in dieser Sitzung / Change in this session" (better / same / worse + text),
marked "app addition". NRS before/after SHALL stay optional.

#### Scenario: Marker
- **WHEN** the user views the change assessment
- **THEN** it SHALL show the "app addition" marker

### Requirement: Fast entry
Step 4 for a typical case (3 techniques, 2 retests, closing notes by dictation) SHALL be completable in ≤ 90 s
by a trained user, median of 5 synthetic cases.

#### Scenario: Timing test
- **WHEN** the first user completes 5 synthetic step-4 test cases
- **THEN** the median time SHALL be ≤ 90 s
