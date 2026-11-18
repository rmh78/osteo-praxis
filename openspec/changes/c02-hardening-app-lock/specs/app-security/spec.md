# Spec Delta

## MODIFIED Requirements

### Requirement: Encrypted local store
The app SHALL store all data in a SwiftData store whose files use Data Protection class `.complete`. The app SHALL create the store folder with that class before opening the store, and SHALL exclude that folder from device backup.

#### Scenario: Files protected
- **WHEN** the app has created its store and any attachment
- **THEN** the app SHALL have requested `.complete` for the store folder and the store file, and a device reading `FileAttributeKey.protectionKey` SHALL find `.complete`

#### Scenario: Protection requested
- **WHEN** the app creates the on-disk store
- **THEN** a unit test records a request for `.complete` on the store folder and the store file, and records that the folder is excluded from backup

#### Scenario: Removed protection fails the test
- **WHEN** the protection and backup calls are removed from store creation
- **THEN** the unit test fails

### Requirement: App lock
The app SHALL require Face ID or device passcode (LocalAuthentication `.deviceOwnerAuthentication`) on launch and after returning from background longer than the configured timeout (default 60 s, options 0 s/60 s/5 min).

#### Scenario: Lock after background
- **WHEN** the app is backgrounded for longer than the timeout and reopened
- **THEN** no trial text SHALL be visible until authentication succeeds

#### Scenario: Short background stays open
- **WHEN** the app is backgrounded for less than the timeout and reopened
- **THEN** the unlocked screen stays visible

#### Scenario: Privacy in app switcher
- **WHEN** the app enters the background
- **THEN** the app switcher snapshot SHALL show a neutral cover, not trial text

## ADDED Requirements

### Requirement: Privacy manifest
The app SHALL ship a privacy manifest that declares the UserDefaults required-reason API and declares no tracking and no collected data types.

#### Scenario: Manifest present
- **WHEN** the app target is generated
- **THEN** `PrivacyInfo.xcprivacy` is in the app bundle sources and sets `NSPrivacyTracking` to false
