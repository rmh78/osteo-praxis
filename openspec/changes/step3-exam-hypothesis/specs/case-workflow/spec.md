# Spec Delta

## MODIFIED Requirements

### Requirement: Gates before treatment and completion
Step 4 SHALL stay locked until the safety checklist of this case is complete (see safety-checklist). Tapping Step 4 while that checklist is incomplete SHALL show the checklist in place and SHALL keep the treatment fields hidden. Completing the checklist SHALL unlock Step 4 immediately. The case SHALL NOT be finished until the working hypothesis is filled (see working-hypothesis). Both gates SHALL check completeness only and SHALL NOT evaluate content. Open systems and a test row without a side SHALL keep Step 3 in progress and SHALL NOT block movement between steps.

#### Scenario: Finish blocked without hypothesis
- **WHEN** the user taps "Termin abschließen" or "Complete appointment" while the working hypothesis is empty
- **THEN** the app SHALL keep the case open, show Step 3 at the hypothesis field, and show "Arbeitshypothese fehlt" or "Working hypothesis missing"

#### Scenario: Treatment locked
- **WHEN** the user taps step 4 and the safety checklist is incomplete
- **THEN** the app SHALL show the checklist and SHALL NOT show the treatment fields

#### Scenario: Treatment unlocks
- **WHEN** the checklist becomes complete while step 4 is showing the checklist
- **THEN** the treatment fields SHALL appear

#### Scenario: Open systems do not block
- **WHEN** Step 3 lists systems that still have no quick test
- **THEN** the user SHALL still be able to open Step 1
