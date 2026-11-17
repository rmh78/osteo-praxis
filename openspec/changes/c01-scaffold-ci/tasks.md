# Tasks

## 1. Project

- [x] 1.1 Add `project.yml` for the iPad app, unit tests, and UI tests. Verify by `xcodegen generate` in CI.
- [x] 1.2 Add the shell screen and the German and English string catalog. Verify with `python3 scripts/check-string-catalog.py` and the UI test labels.

## 2. Tests

- [x] 2.1 Add the in-memory SwiftData round trip. Verify with the Swift Testing test `inMemoryStoreRoundTripsAProbe` on the iPad simulator.
- [x] 2.2 Add the UI test that launches with `-uiTestFixtures` and attaches `shell-de` and `shell-en`. Verify by exporting those attachments from the xcresult.

## 3. CI

- [x] 3.1 Add `.github/workflows/ios.yml` on `macos-26` with Xcode 26.6, OpenSpec validation, the network guard, and screenshot upload. Verify by a green pull request run.
- [ ] 3.2 Put the simulator screenshots and the run's macOS minutes in the pull request body. Verify by reading the updated body.
