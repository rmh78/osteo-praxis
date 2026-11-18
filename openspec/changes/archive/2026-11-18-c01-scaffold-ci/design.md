# Design

## Context

See `proposal.md` for why this change exists. The repo has specs and no Xcode project. This machine cannot run Xcode, so CI is the build.

## Goals / Non-Goals

**Goals:**

- One diffable `project.yml` that CI turns into an Xcode project.
- A shell screen a UI test can screenshot in German and in English.
- One macOS job, short enough that a private-repo minute budget can survive it.

**Non-Goals:**

- Patient records, demo data, app lock, SwiftLint, a privacy manifest, or a committed `.xcodeproj`.
- A DerivedData or Swift package cache. The app has no packages, and uploading DerivedData costs more than compiling this target.

## Decisions

- `project.yml` is the source. CI installs XcodeGen and runs `xcodegen generate`. A committed `pbxproj` would be hand-written here, and it would drift from `project.yml`. XcodeGen is a build tool, not an app dependency.
- The runner is `macos-26`. The job selects `/Applications/Xcode_26.6.app` and fails if that app is missing. It does not accept the Xcode 27 preview.
- The destination is `iPad Air 11-inch (M3)` on the newest available iOS runtime. If that device is absent, the job uses the closest `iPad Air 11-inch` and writes the chosen name into the step summary.
- The SwiftData schema is `PersistenceProbe`, a timestamp row used to prove the store. It is not a patient. `-uiTestFixtures` opens the store in memory. The unit test opens an in-memory store itself and saves one probe.
- Signing is off. The workflow passes `CODE_SIGNING_ALLOWED=NO` and targets the simulator only.
- Screenshot export uses `xcrun xcresulttool export attachments`. The job uploads the PNG files and not the `.xcresult` bundle.

## Risks / Trade-offs

- The Xcode 26.6 path can move on a later image. The select step lists installed Xcode apps and fails closed.
- The English UI test can still show German if the launch argument does not stick. The test asserts the English placeholder, so that run fails.
- The first compile happens on CI. Failures are fixed on this branch.
