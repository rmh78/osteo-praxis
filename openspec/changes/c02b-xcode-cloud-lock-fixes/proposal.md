# Proposal

## Why

Xcode Cloud cannot archive Osteo Praxis until the clone generates the project, signs the app and the tests, and numbers the build. The lock screen also names Face ID on an iPad Air, which has Touch ID, and it offers unlock when the iPad has no passcode. C02b fixes both. The patient model stays in C03.

## What Changes

- Add `ci_scripts/ci_post_clone.sh`. It installs XcodeGen 2.47.0, writes `Local.xcconfig` from `CI_TEAM_ID` (fallback `7H4A6PWSPS`), sets the build number from `CI_BUILD_NUMBER`, and runs `xcodegen generate`.
- Use automatic signing for the app and both test targets through `Signing.xcconfig`. Set `ITSAppUsesNonExemptEncryption` to NO. Keep `PrivacyInfo.xcprivacy` in the app bundle.
- Add German and English TestFlight notes that describe the fictional dictation test.
- Name the biometry `LAContext` reports. Touch ID, Face ID, Optic ID, or the device passcode each have their own sentence.
- Add `NSFaceIDUsageDescription` in German and English.
- When the iPad has no passcode, stay locked, explain that, and offer a button that opens Settings.
- Run the macOS GitHub job only on `workflow_dispatch`. Pull requests keep the Linux checks.
- Document the two Xcode Cloud workflows in `docs/xcode-cloud.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `app-security`: The lock names the device biometry, stays locked without a passcode, and the Xcode Cloud clone can sign and number a build.
- `localization`: The biometry sentences, the missing-passcode explanation, the Settings button, and the Face ID usage description exist in German and English.

## Impact

- There is still no patient record. The app documents a fictional dictation test and locks that test.
- The MDR boundary stays in place. The test copies what was said. It does not diagnose, raise a red flag, or suggest treatment.
- No patient data is sent over the network. This change does not create a certificate, a profile, or an Apple Developer account.
