# app-security Specification

## Purpose
Protect patient data on the device: app lock, data protection classes, app-switcher cover and no network paths for patient data.

## Requirements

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
The app SHALL require device-owner authentication on launch and after a background longer than the timeout (default 60 s, also 0 s or 5 min). The lock screen SHALL name the available biometry or the device passcode. With no passcode the app SHALL stay locked and SHALL offer Settings. Patient data SHALL stay hidden until authentication succeeds.

#### Scenario: Touch ID
- **WHEN** `biometryType` is Touch ID and the device has a passcode
- **THEN** the lock screen SHALL name Touch ID and SHALL offer unlock

#### Scenario: Face ID
- **WHEN** `biometryType` is Face ID and the device has a passcode
- **THEN** the lock screen SHALL name Face ID and SHALL offer unlock

#### Scenario: Passcode only
- **WHEN** `biometryType` is none and the device has a passcode
- **THEN** the lock screen SHALL name the device passcode and SHALL offer unlock

#### Scenario: No passcode
- **WHEN** the device has no passcode
- **THEN** the app SHALL stay locked, SHALL explain that a passcode is required, SHALL offer a button that opens Settings, and patient data SHALL stay hidden

#### Scenario: Lock after background
- **WHEN** the app is backgrounded for longer than the timeout and reopened
- **THEN** no patient data SHALL be visible until authentication succeeds

#### Scenario: Short background stays open
- **WHEN** the app is backgrounded for less than the timeout and reopened
- **THEN** the unlocked screen stays visible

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

### Requirement: Test data only (planned)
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

### Requirement: Privacy manifest
The app SHALL ship a privacy manifest that declares the UserDefaults required-reason API and declares no tracking and no collected data types.

#### Scenario: Manifest present
- **WHEN** the app target is generated
- **THEN** `PrivacyInfo.xcprivacy` is in the app bundle sources and sets `NSPrivacyTracking` to false

### Requirement: Face ID usage description
The app SHALL include `NSFaceIDUsageDescription` in German and in English.

#### Scenario: Usage string
- **WHEN** the string catalog check runs
- **THEN** `NSFaceIDUsageDescription` has a translated German value and a translated English value

### Requirement: Xcode Cloud clone
The post-clone script SHALL install XcodeGen 2.47.0, write `Local.xcconfig`, and generate the Xcode project. `DEVELOPMENT_TEAM` SHALL be `OSTEO_TEAM_ID` when that variable is set, and `7H4A6PWSPS` when it is not. The team SHALL be 10 uppercase letters or digits. The script SHALL refuse `K7NUUHY6NB`. The script SHALL NOT read `CI_TEAM_ID`. The script SHALL NOT create a certificate or a provisioning profile.

#### Scenario: Clean clone
- **WHEN** `ci_scripts/ci_post_clone.sh` runs in a clean clone with no `OSTEO_TEAM_ID`
- **THEN** `Local.xcconfig` SHALL set the team to `7H4A6PWSPS` and the generated project SHALL build for the simulator with signing disabled on the command line

### Requirement: Xcode Cloud build number
`CURRENT_PROJECT_VERSION` SHALL come from `CI_BUILD_NUMBER`. When that variable is unset, the build number SHALL be 1.

#### Scenario: Build number
- **WHEN** `CI_BUILD_NUMBER` is set
- **THEN** `CURRENT_PROJECT_VERSION` in `Local.xcconfig` SHALL equal that number

#### Scenario: Default build number
- **WHEN** `ci_scripts/ci_post_clone.sh` runs with no `CI_BUILD_NUMBER`
- **THEN** `CURRENT_PROJECT_VERSION` SHALL be 1

### Requirement: Automatic signing for tests
The app target and both test targets SHALL use automatic signing through `Signing.xcconfig`.

#### Scenario: Test targets
- **WHEN** XcodeGen generates the project
- **THEN** the app and both test targets SHALL reference `Signing.xcconfig`

### Requirement: Export compliance and privacy manifest
The app SHALL set `ITSAppUsesNonExemptEncryption` to false and SHALL include `PrivacyInfo.xcprivacy` in the built app.

#### Scenario: Encryption and privacy manifest
- **WHEN** a Release simulator build finishes
- **THEN** the app Info.plist SHALL set `ITSAppUsesNonExemptEncryption` to false and the app bundle SHALL contain `PrivacyInfo.xcprivacy`
