# Proposal

## Why

The first user needs to judge on-device speech and on-device extraction on a real iPad before the documentation flow exists. The app also needs to move from iPadOS 26 and Xcode 26.6 to iPadOS 27 and Xcode 27.2.

## What Changes

- Add a dictation test in the existing iPad app. The osteopath records a fictional dictation, sees the transcript beside the extracted fields, and marks each field right, wrong, or missing.
- Extract only the fixed anamnesis fields. Drop a value whose quote is not in the transcript. Do not write a patient case.
- Store each trial in the local SwiftData store with complete file protection, and export all trials as CSV through the share sheet.
- Delete the recording after transcription unless keep-audio is on. Keep-audio defaults to off.
- Show a German and English message when Foundation Models are unavailable, Apple Intelligence is off, or the speech model is not downloaded. Show an error screen when the store does not open.
- Run speech and extraction behind protocols. UI tests and the Simulator use canned German text with `-uiTestFixtures`.
- Move CI to the `xcode-27` runner and Xcode 27.2. Prefer the iPad Air 11-inch (M4) simulator on iOS 27.2, and sort runtimes numerically.
- Pin XcodeGen 2.47.0 in CI. Archive the merged `c01-scaffold-ci` change.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `voice-dictation`: The dictation test records on device, deletes audio by default, and records timings.
- `ai-structuring`: The dictation test extracts a fixed field set, drops unsupported values, and requires a mark on every field.
- `app-security`: Trials stay in the protected local store. A failed store open shows an error screen.
- `localization`: Dictation-test strings exist in German and English.

## Impact

- The shell screen becomes the dictation test. There is still no patient record.
- The MDR boundary stays in place. The test copies what was said. It does not diagnose, raise a red flag, or suggest treatment.
- Speech uses the iPadOS 27 file input. Extraction uses the on-device system model. No patient data is sent over the network.
- Local builds need Xcode 27.2. The test iPad needs iPadOS 27.
