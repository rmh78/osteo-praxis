# working-hypothesis Specification

## Purpose
The therapist's own working hypothesis ("These") at the end of step 3: dysfunctions linked to the symptoms,
primary versus secondary. Required before a case can be finished; never generated or suggested by the app.

## Requirements

### Requirement: Required working hypothesis
Step 3 SHALL end with a working-hypothesis section marked "school flow". A case SHALL NOT be finished while its
hypothesis text is empty. Follow-ups SHALL show the previous hypothesis read-only and require at least a
confirmation or an update.

#### Scenario: Required
- **WHEN** the hypothesis is empty and the user taps "Finish session"
- **THEN** finishing SHALL be blocked with "Arbeitshypothese fehlt / Working hypothesis missing"

#### Scenario: Follow-up confirmation
- **WHEN** the user taps "unverändert / unchanged" on the previous hypothesis in a follow-up
- **THEN** the case SHALL store the confirmation with reference to the previous case and count as filled

### Requirement: Content structure
The hypothesis SHALL have: free text linking dysfunctions and symptoms in the user's own words (required),
dysfunction rows each marked primary (leading) or secondary, and an optional field for the time order of symptoms.

#### Scenario: Primary and secondary
- **WHEN** the user adds "L4 FRS re" as primary and "Zwerchfell re" as secondary
- **THEN** both SHALL be stored with their rank and shown in step 4 for linking treatments

### Requirement: Dysfunction notation
Dysfunction rows SHALL use structured notation (system, structure, pattern, side/direction) from a
school-configurable catalog plus the user's custom patterns; autocomplete SHALL draw only on that catalog.

#### Scenario: Static autocomplete
- **WHEN** the user types "FR" in the pattern field
- **THEN** autocomplete SHALL offer only catalog and custom entries, never values derived from patient data

### Requirement: No generated hypothesis
The app and its AI SHALL NOT propose, rank or pre-fill a hypothesis or dysfunctions. Dictated text MAY be
extracted verbatim per ai-structuring with source span and per-field review.

#### Scenario: Empty by default
- **WHEN** the hypothesis section opens for a new case
- **THEN** no text and no dysfunction SHALL be pre-filled
