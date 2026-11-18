# osteo-praxis

Native iPad app (SwiftUI, iPadOS 27) for an osteopath to document patients, sessions, findings, a working hypothesis, and treatment.

## OpenSpec 2.1

Current specs live in `openspec/specs/<capability>/spec.md`.

Put each change in `openspec/changes/<id>/` with `proposal.md`, `design.md`, `tasks.md`, and delta specs. After the PR merges, move that change to `openspec/changes/archive/`.

## Hard rules

These rules apply to every change.

- Use test data only. Never put real patient data in the repo, in screenshots, or in CI.
- Do not send patient data over the network. AI and speech stay on device.
- The app does not generate diagnoses, red-flag alerts, or treatment suggestions. That is the EU MDR boundary. The app documents what the osteopath records.
- Each change is one small PR. The build and tests are green, and the PR includes iPad Simulator screenshots of every screen that changed.
- Ship every app string in German and in English.
- Write code, specs, and PR text in English.

## Build and test

`project.yml` is the Xcode project source. The generated `.xcodeproj` is not committed.

On a Mac with Xcode 27.2, from the repo root, run these commands.

1. Install XcodeGen 2.47.0.
2. `xcodegen generate`
3. `xcodebuild -project OsteoPraxis.xcodeproj -scheme OsteoPraxis -destination 'platform=iOS Simulator,name=iPad Air 11-inch (M4),OS=27.2' -resultBundlePath build/OsteoPraxis.xcresult CODE_SIGNING_ALLOWED=NO test`

CI uses the `xcode-27` runner and selects `/Applications/Xcode_27.2.app`. The destination is `iPad Air 11-inch (M4)` on the iOS 27.2 runtime when that simulator exists. The workflow does not cache DerivedData. There are no Swift packages to cache. The test iPad needs iPadOS 27.

Validate specs with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

Check the string catalog with `python3 scripts/check-string-catalog.py`.

Check the network guard with `sh scripts/check-network.sh`.

