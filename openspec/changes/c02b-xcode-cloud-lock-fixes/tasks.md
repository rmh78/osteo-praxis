# Tasks

## 1. Xcode Cloud project

- [x] 1.1 Add `ci_scripts/ci_post_clone.sh` that installs XcodeGen 2.47.0, writes `Local.xcconfig` from `CI_TEAM_ID` with fallback `7H4A6PWSPS`, sets `CURRENT_PROJECT_VERSION` from `CI_BUILD_NUMBER`, and runs `xcodegen generate`. Verify by running the script in a clean temporary clone and building that project with `CODE_SIGNING_ALLOWED=NO`.
- [x] 1.2 Point the app and both test targets at `Signing.xcconfig`, set `ITSAppUsesNonExemptEncryption` to NO, and keep `PrivacyInfo.xcprivacy` in the built app. Verify with a Release simulator build and `plutil` on the built Info.plist and the privacy manifest.
- [x] 1.3 Add `TestFlight/WhatToTest.de-DE.txt` and `TestFlight/WhatToTest.en-US.txt` with fictional test notes, and describe the manual workflows in `docs/xcode-cloud.md`.
- [x] 1.4 Run the macOS job in `.github/workflows/ios.yml` only on `workflow_dispatch`. Leave the Linux checks job on pull requests.

## 2. Lock

- [x] 2.1 Map `LAContext.biometryType` and a missing passcode to `LockGate`. Name Touch ID, Face ID, Optic ID, or the device passcode. Verify with `stateMappingNamesTheBiometryWhenThePasscodeIsSet`, `stateMappingStaysLockedWithoutAPasscode`, and `passcodeNotSetErrorIsTheOnlyMissingPasscodeSignal`.
- [x] 2.2 Stay locked without a passcode, explain that in German and English, and offer Settings. Verify with `noPasscodeStaysLocked`, `lostPasscodeSwitchesToTheSettingsGate`, `aNewPasscodeClearsTheSettingsGate`, `testMissingPasscodeInGerman`, and `testMissingPasscodeInEnglish`.
- [x] 2.3 Add `NSFaceIDUsageDescription` in German and English. Verify with `python3 scripts/check-string-catalog.py`.
- [x] 2.4 Capture portrait simulator screenshots of both lock states in German and English under `docs/screenshots/c02b/`.

## 3. Spec

- [x] 3.1 Add the OpenSpec change `c02b-xcode-cloud-lock-fixes` and put C02b before C03 in `docs/roadmap.md`. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.
