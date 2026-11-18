# Proposal

## Why

Later changes need a build, a test run, and a screenshot from CI before any patient feature exists.

## What Changes

- Add the `OsteoPraxis` SwiftUI app target for iPad only, iPadOS 26, Swift 6 strict concurrency.
- Add a shell screen with the app title and an empty patient-list placeholder, in German and English.
- Add a Swift Testing unit test for an in-memory SwiftData store, and a UI test that launches with `-uiTestFixtures` and keeps a screenshot.
- Add a macOS GitHub Actions workflow that validates OpenSpec, builds, tests, and uploads the screenshots.
- Generate the Xcode project from `project.yml` in CI. Do not commit the generated project.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This change sets `skip_specs: true`. It does not change a requirement. The localization spec already requires German and English, and the app-security spec already requires the CI network guard. This change implements those checks.

## Impact

- New app, unit-test, and UI-test targets. No third-party runtime dependencies and no network entitlements.
- The shell does not generate a diagnosis, a red-flag alert, or a treatment suggestion. The MDR boundary stays documentation only.
- CI runs on `pull_request` and `workflow_dispatch` on a `macos-26` runner. It does not run on a push to `main`.
