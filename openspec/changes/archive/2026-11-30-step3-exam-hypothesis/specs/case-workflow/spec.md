# Spec Delta

## ADDED Requirements

### Requirement: Open exam work stays in progress
After an edit, the stepper SHALL mark Step 3 in progress and list every system whose quick test is empty. A test row with no side SHALL keep Step 3 in progress. Neither condition SHALL block movement between steps.

#### Scenario: No system forgotten
- **WHEN** the user leaves step 3 while a system has no quick test
- **THEN** the stepper SHALL mark step 3 in progress, list the open systems, and still open the other steps

#### Scenario: Open systems do not block
- **WHEN** Step 3 lists systems that still have no quick test
- **THEN** the user SHALL still be able to open Step 1

## MODIFIED Requirements

### Requirement: Gates before treatment and completion
Step 4 SHALL stay locked until this case's safety checklist is complete (see safety-checklist). An incomplete checklist SHALL show in place of the treatment fields. Completing it SHALL unlock Step 4 at once. The case SHALL NOT finish until the working hypothesis is filled (see working-hypothesis). Both gates SHALL check completeness only and SHALL NOT evaluate content.

#### Scenario: Finish blocked without hypothesis
- **WHEN** the user taps "Termin abschließen" or "Complete appointment" while the working hypothesis is empty
- **THEN** the app SHALL keep the case open, show Step 3 at the hypothesis field, and show "Arbeitshypothese fehlt" or "Working hypothesis missing"

#### Scenario: Treatment locked
- **WHEN** the user taps step 4 and the safety checklist is incomplete
- **THEN** the app SHALL show the checklist and SHALL NOT show the treatment fields

#### Scenario: Treatment unlocks
- **WHEN** the checklist becomes complete while step 4 is showing the checklist
- **THEN** the treatment fields SHALL appear
