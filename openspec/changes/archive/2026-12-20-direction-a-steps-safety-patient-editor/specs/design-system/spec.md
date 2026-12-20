# Spec Delta

## MODIFIED Requirements

### Requirement: Token guard
CI SHALL fail when a Swift view file outside `OsteoTheme` introduces `Color(red:`, `Color(hex:`, or `.font(.system(size:`. The token guard SHALL NOT keep an allowlist of unmigrated Step 1–4 or Safety Checklist files.

#### Scenario: New raw color
- **WHEN** a new appointment-shell file contains `Color(red:`
- **THEN** the token guard SHALL fail

#### Scenario: Empty allowlist
- **WHEN** the token guard runs
- **THEN** it SHALL scan `InspectionStep.swift`, `GeneralExamStep.swift`, and `SafetyChecklistView.swift`

## ADDED Requirements

### Requirement: Migrated documentation surfaces
Steps 1–4, the safety checklist, and the patient editor SHALL use opaque Direction A cards and fields. Content SHALL NOT use frameless `TextField`s. Wide layouts of 900 pt or more SHALL use two columns. Narrow layouts SHALL use one column with a maximum width of 720 pt.

#### Scenario: Wide step 3
- **WHEN** the root container is at least 900 pt wide and Step 3 is open
- **THEN** the system check SHALL sit in a left card and each system SHALL offer its three states in one segmented row

#### Scenario: Narrow step 1
- **WHEN** the root container is narrower than 900 pt and Step 1 is open
- **THEN** dictation, prior visit, and anamnesis fields SHALL stack in one column
