# icloud-sync Specification

## Purpose
Optional, user-toggled iCloud/CloudKit sync and backup of the encrypted local store; off by default and never required.

## Requirements

### Requirement: Opt-in sync and backup (planned)
Sync SHALL be off by default. Enabling it SHALL show what is synced (all records, no audio by default), require
confirmation, and use the CloudKit private database via SwiftData. Disabling stops sync; local data stays.

#### Scenario: Default off
- **WHEN** the app is first installed
- **THEN** no CloudKit container SHALL be used until the user enables sync

### Requirement: End-to-end encryption of patient fields (planned)
All patient-data attributes SHALL be marked `.allowsCloudEncryption` so they are stored as CloudKit encrypted values.
The settings screen SHALL show whether Advanced Data Protection is recommended and explain its effect.
OPEN ITEM (verify before implementation): exact E2E guarantees with and without Advanced Data Protection for
SwiftData/CloudKit, incl. record names/metadata.

#### Scenario: Encryption flag check
- **WHEN** the schema test runs
- **THEN** every String/Data attribute of patient entities SHALL have `.allowsCloudEncryption`

### Requirement: CloudKit-compatible schema (planned)
The SwiftData schema SHALL be CloudKit-compatible (no unique constraints, all attributes optional or defaulted,
optional relationships with inverses).

#### Scenario: Schema load
- **WHEN** the app starts with sync enabled in a test container
- **THEN** the store SHALL load without CloudKit schema errors
