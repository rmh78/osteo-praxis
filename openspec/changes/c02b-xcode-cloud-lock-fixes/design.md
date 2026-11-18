# Design

## Context

C02 locked the dictation test with one Face ID sentence and a Boolean authenticator. Xcode Cloud needs a generated project, a team id, and a build number before it can archive. The paid team is `7H4A6PWSPS`. The practice iPad is an iPad Air 11-inch (M3) with Touch ID.

## Goals / Non-Goals

**Goals:**

- A clean clone can generate a project that builds for the simulator with `CODE_SIGNING_ALLOWED=NO`.
- Xcode Cloud can archive with automatic signing and `CI_BUILD_NUMBER`.
- The lock screen names the biometry `LAContext.biometryType` reports.
- Without a device passcode the app stays locked and offers Settings.
- Unit tests cover the mapping from biometry and passcode to that gate.

**Non-Goals:**

- The patient model, consent, or a patient list. Those are C03.
- Creating the Xcode Cloud workflows from this repository. The steps live in `docs/xcode-cloud.md`.
- Creating certificates, profiles, or an Apple Developer account.
- Running the paid macOS GitHub job. It is `workflow_dispatch` only.

## Decisions

- `LockGate` is `.authenticate(BiometryKind)` or `.passcodeMissing`. The view switches on that value. A missing passcode cannot also show Unlock.
- `lockGate(biometry:passcodeSet:)` is the mapping. `SystemAuthenticator` is the only type that calls `LAContext`. It reads `biometryType` after `canEvaluatePolicy` and treats `LAError.passcodeNotSet` as no passcode. Any other evaluation error keeps the unlock button so a transient failure does not send the osteopath to Settings.
- Returning to the foreground reads the hardware again, unless a DEBUG launch argument is holding the gate for a screenshot.
- UI tests pass `-uiTestBiometry touchID` or `-uiTestPasscodeMissing`. Those arguments exist only in DEBUG. The simulator on this Mac is an iPad Air 11-inch (M4) and may not report Touch ID. The M3 device does. The screenshot shows the Touch ID sentence the mapping selects.
- The Settings button opens `UIApplication.openSettingsURLString`. There is no public URL for the passcode pane.
- `CURRENT_PROJECT_VERSION` lives in `Signing.xcconfig`, then `Local.xcconfig` overrides it. A value in `project.yml` would win over the xcconfig, so the key left the project file. The default remains 1.
- The post-clone script writes `Local.xcconfig` by replacing the file. A second run ends on the same team and build number. It refuses team `K7NUUHY6NB`.
- The app and both test targets include `Signing.xcconfig`, so automatic signing and the team apply to all three.
- `NSFaceIDUsageDescription` is in `InfoPlist.xcstrings` and in the generated Info.plist key. The string catalog check reads both catalogs.
- The macOS job keeps its steps and gains `github.event_name == 'workflow_dispatch'`. A skipped job does not take a runner.

## Risks / Trade-offs

- This Mac has the iOS 27.2 SDK and only the iOS 27.0 simulator runtime. Local tests use iPad Air 11-inch (M4) on iOS 27.0. The Xcode Cloud test workflow still asks for iOS 27.2.
- The first Xcode Cloud archive still needs the two workflows created by hand. This change does not open App Store Connect.
- A device install still needs the team id in `Local.xcconfig`. The script's fallback is the paid team. Running the script in a checkout overwrites that file.

## Migration Plan

- No store migration. Existing test trials stay readable.
- Copy `Local.xcconfig.example` to `Local.xcconfig` before a local device build if the post-clone script has not written one.
