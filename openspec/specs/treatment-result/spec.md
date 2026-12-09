# treatment-result Specification

## Purpose
Step 4: what was treated and why (school point 5) and the closing conversation with the patient (school point 6),
plus the app's change assessment and optional pain scale.

## Requirements

### Requirement: Treatment text and session change
Step 4 SHALL store a free-text treatment note and a change assessment for this session with the values better, same, and worse, or no selection, plus an optional note. The screen SHALL NOT offer a technique category list.

#### Scenario: Values
- **WHEN** the user opens step 4
- **THEN** the change control offers better, same, and worse, and it can be left unset

#### Scenario: Change stored
- **WHEN** the user writes a treatment note and selects better
- **THEN** both values SHALL be stored on the appointment

### Requirement: Treatment entry point (planned, roadmap C10)
Step 4 SHALL start with "Einstieg / Entry point": the system the user starts with and a short reason. Both fields are marked "school flow" and SHALL be empty by default.

#### Scenario: Entry point recorded
- **WHEN** the user picks "parietal" and types "LWS führend laut These"
- **THEN** both values SHALL be stored and printed at the top of the treatment section in the PDF

### Requirement: Techniques performed (planned, roadmap C10)
Step 4 SHALL record technique rows: technique from the catalog, region, mandatory side, linked dysfunction from the hypothesis with its primary/secondary rank, optional "technique changed" note and patient reaction.

#### Scenario: Linked to hypothesis
- **WHEN** the user adds a technique row
- **THEN** the row SHALL link to a dysfunction from the hypothesis and SHALL show that dysfunction's rank

### Requirement: Technique catalog without unclear categories (planned, roadmap C10)
The default technique catalog SHALL include MET, HVT, fascial, visceral, craniosacral and a neutral "weitere / custom" entry. "Ausgleichstechniken" SHALL NOT be a category until its meaning is clarified. Naming SHALL be "HVT", never "HVLA".

#### Scenario: Custom technique
- **WHEN** the user taps "weitere / custom"
- **THEN** the user SHALL be able to name a technique, which is added to that user's catalog

### Requirement: Same as last time (planned, roadmap C10)
In a follow-up, "Wie letztes Mal / Same as last time" SHALL insert the previous case's technique rows as editable draft rows. It SHALL copy only the user's own prior entries.

#### Scenario: One-tap repeat
- **WHEN** the user taps "Same as last time"
- **THEN** the previous rows SHALL be inserted, marked "kopiert vom <date> / copied from <date>"

### Requirement: Retest and comparison inspection (planned, roadmap C10)
Step 4 SHALL list every positive finding of this case for retest (before shown read-only, after entered) and SHALL offer a field "Vergleichsinspektion am Ende / Comparison inspection at the end" (school flow).

#### Scenario: Retest linked
- **WHEN** a positive test row exists in step 3
- **THEN** step 4 SHALL list it for retest with its original result shown

### Requirement: Closing conversation (planned, roadmap C10)
Step 4 SHALL contain a closing-conversation block (school flow) with: explanation given in own words (note), recommendations (nutrition, movement, other) each with a reason, next visit with when and why, and a checkbox "Raum für Fragen gegeben / Room for questions given".

#### Scenario: Next visit needs reason
- **WHEN** the user picks a next-visit date without a reason
- **THEN** the block SHALL show "Grund fehlt / Reason missing" and the case SHALL NOT be finished

### Requirement: Fast entry (planned, roadmap C10)
Step 4 for a typical case (3 techniques, 2 retests, closing notes by dictation) SHALL be completable in at most 90 seconds by a trained user, median of 5 synthetic cases.

#### Scenario: Timing test
- **WHEN** the first user completes 5 synthetic step-4 test cases
- **THEN** the median time SHALL be at most 90 seconds
