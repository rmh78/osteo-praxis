# Spec Delta

## MODIFIED Requirements

### Requirement: Migrated documentation surfaces
Steps 1–4, the safety checklist, and the patient editor SHALL use opaque Direction A cards and fields. Content SHALL NOT use frameless `TextField`s. Wide layouts of 900 pt or more SHALL use two columns. Narrow layouts SHALL use one column with a maximum width of 720 pt. Wide Step 2 SHALL keep the body sketch on the left and the category chips on the right. A wide follow-up safety checklist SHALL keep current answers on the left and previous answers on the right.

#### Scenario: Wide step 3
- **WHEN** the root container is at least 900 pt wide and Step 3 is open
- **THEN** the system check SHALL sit in a left card and each system SHALL offer its three states in one segmented row

#### Scenario: Narrow step 1
- **WHEN** the root container is narrower than 900 pt and Step 1 is open
- **THEN** dictation, prior visit, and anamnesis fields SHALL stack in one column

#### Scenario: Wide step 2
- **WHEN** the root container is at least 900 pt wide and Step 2 is open
- **THEN** the body sketch SHALL sit in the left card and the category chips SHALL sit on the right
