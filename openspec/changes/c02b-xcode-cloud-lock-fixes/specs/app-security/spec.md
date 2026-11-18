# Spec Delta

## MODIFIED Requirements

### Requirement: App lock
The app SHALL require device-owner authentication (LocalAuthentication `.deviceOwnerAuthentication`) on launch and after returning from background longer than the configured timeout (default 60 s, options 0 s/60 s/5 min). The lock screen SHALL name the biometry reported by `LAContext.biometryType` after `canEvaluatePolicy`. Touch ID, Face ID, and Optic ID each have their own sentence, and a device with no biometry SHALL name the device passcode. When the device has no passcode (`LAError.passcodeNotSet`), the app SHALL stay locked, SHALL explain that in the system language, and SHALL offer a button that opens Settings. Trial text SHALL stay hidden until authentication succeeds.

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
- **THEN** the app SHALL stay locked, SHALL explain that a passcode is required, SHALL offer a button that opens Settings, and trial text SHALL stay hidden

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

### Requirement: Face ID usage description
The app SHALL include `NSFaceIDUsageDescription` in German and in English.

#### Scenario: Usage string
- **WHEN** the string catalog check runs
- **THEN** `NSFaceIDUsageDescription` has a translated German value and a translated English value

### Requirement: Xcode Cloud clone
The post-clone script SHALL install XcodeGen 2.47.0, write `Local.xcconfig`, and generate the Xcode project. `DEVELOPMENT_TEAM` SHALL come from `CI_TEAM_ID`, or `7H4A6PWSPS` when that variable is unset. The script SHALL NOT create a certificate or a provisioning profile.

#### Scenario: Clean clone
- **WHEN** `ci_scripts/ci_post_clone.sh` runs in a clean clone with no `CI_TEAM_ID`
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
