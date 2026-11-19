# app-security Specification

## Purpose
Protect patient data on the device: app lock, data protection classes, app-switcher cover and no network paths for patient data.

## Requirements

### Requirement: Encrypted local store
The app SHALL store all data in a SwiftData store whose files (incl. `-wal`/`-shm`, audio, PDFs,
exports) use Data Protection class `.complete`.

#### Scenario: Files protected
- **WHEN** the app has created its store and any attachment
- **THEN** a unit test reading `FileAttributeKey.protectionKey` for every file in the app container SHALL find `.complete`

### Requirement: App lock
The app SHALL require Face ID or device passcode (LocalAuthentication `.deviceOwnerAuthentication`)
on launch and after returning from background longer than the configured timeout (default 60 s, options 0 s/60 s/5 min).

#### Scenario: Lock after background
- **WHEN** the app is backgrounded for longer than the timeout and reopened
- **THEN** no patient data SHALL be visible until authentication succeeds

#### Scenario: Privacy in app switcher
- **WHEN** the app enters the background
- **THEN** the app switcher snapshot SHALL show a neutral cover, not patient data

### Requirement: No patient data off device
The app SHALL NOT transmit patient data over any network, except via user-enabled CloudKit sync
(see icloud-sync) and user-initiated share/export. The app SHALL NOT include analytics or remote
logging SDKs. Logging SHALL use `os.Logger` with patient fields marked `.private`.

#### Scenario: Static guard in CI
- **WHEN** CI runs
- **THEN** a check SHALL fail the build if code references `URLSession`, `Network`, Private Cloud Compute
  or server-model APIs outside an allow-list file (allow-list empty in v1)

### Requirement: Test data only
Development builds SHALL offer a "Load demo data" action (DEBUG only) that seeds synthetic
patients; release builds SHALL NOT contain demo data.

#### Scenario: Demo seed
- **WHEN** a DEBUG build runs with `-seedDemoData`
- **THEN** ≥ 10 synthetic patients with ≥ 3 cases each SHALL be available for screenshots and UI tests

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
