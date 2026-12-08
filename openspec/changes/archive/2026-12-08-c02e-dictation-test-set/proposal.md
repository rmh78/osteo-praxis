# Proposal

## Why

Harald needs to measure on-device extraction quality against known expected values. The C00 dictation test records a free dictation and stores a manual right, wrong, or missing mark. It does not know what the sentence was supposed to contain, so a saved trial cannot be scored against a fixed test set.

## What Changes

- Add a test-set mode to the existing dictation test. The mode lists 12 fictional German sentences, shows the chosen sentence to read aloud, and then uses the existing record, transcribe, and extract flow.
- After extraction, show the expected value (Soll) beside the extracted value (Ist) for each of the eight anamnesis fields, plus a computed match state.
- Keep the manual right, wrong, and missing marks. Do not add an accept-all control. Saving a trial still requires a mark on every field.
- Store the selected sentence id and the computed match states on the trial, and add them to the CSV export.
- Leave free dictation available. A trial with no selected sentence stores an empty sentence id and empty match states.
- Ship every new UI string in German and English.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `voice-dictation`: The dictation test can open a list of 12 bundled sentences and record one of them with the existing on-device pipeline.
- `ai-structuring`: A test-set result shows Soll, Ist, a computed match state, and the extraction status. The span guard and the field set stay as they are.
- `localization`: The test-set screens have German and English strings.

## Impact

- The dictation test gains a list, a prompted recording screen, and extra columns on the rating screen and in the CSV. It still writes no patient case.
- The MDR boundary stays in place. The test set compares a transcript with expected excerpts. It does not diagnose, raise a red flag, or suggest treatment.
- Speech and extraction stay on device. The sentences are fictional test data compiled into the app. The app does not read the source markdown at runtime.
- An existing local store opens. The new trial columns have defaults.
