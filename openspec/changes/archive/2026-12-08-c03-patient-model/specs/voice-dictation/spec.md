# Spec Delta

## ADDED Requirements

### Requirement: Trial CSV omits audioKept
The trial model and the exported CSV SHALL NOT include an audioKept column. An existing on-disk store without the C03 schema mark SHALL be retired, and the trials in it SHALL be dropped because they are test data.

#### Scenario: Header
- **WHEN** the app renders a trial CSV
- **THEN** the header SHALL NOT contain audioKept

#### Scenario: Unmarked store
- **WHEN** the app opens a store file that has no schema mark
- **THEN** that file SHALL be moved aside and the new store SHALL open empty of the old trials
