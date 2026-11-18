# Spec Delta

## ADDED Requirements

### Requirement: Visible store failure
When the local store does not open, the app SHALL show an error screen in German or English and SHALL NOT terminate.

#### Scenario: Store fails
- **WHEN** the store cannot be opened
- **THEN** the error screen is visible and the app stays open

### Requirement: Trial export stays on device
Dictation trials SHALL live in the protected local store. The CSV SHALL be created on device and SHALL leave the device only through the share sheet.

#### Scenario: Protected files
- **WHEN** the app has created the on-disk store
- **THEN** each regular file in the store directory reports complete file protection

#### Scenario: Share sheet
- **WHEN** the osteopath exports trials
- **THEN** the app presents the share sheet with a local CSV
