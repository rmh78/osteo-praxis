# Proposal

## Why

The dictation test cannot be installed on an iPad while signing is forced off, and the review of the merged test found leaks, a quote guard that drops true values, and a store that can enter a device backup. C02 hardens that test and adds the app lock. The patient model stays in C03.

## What Changes

- Turn signing back on. `DEVELOPMENT_TEAM` comes from a gitignored `Local.xcconfig`. CI still passes `CODE_SIGNING_ALLOWED=NO`.
- Delete every recording after transcription. Remove the keep-audio toggle. Sweep leftover `dictation-*.caf` files at launch. Cancel and audio interruption stop a recording and delete the file.
- Request complete file protection before the store opens, exclude the store folder from backup, and add the privacy manifest.
- Persist extraction status and the model's proposed value, quote, and dropped flag. Match quotes as word-token sequences.
- Fix save retry, right-mark corrections, discard, and swipe-to-delete. Build the CSV only for the share sheet, with a UTF-8 BOM and formula-prefix neutralising.
- Lock the app with Face ID or the device passcode, a timeout, and a neutral app-switcher cover.
- Run cheap checks on Linux, retry a UI test at most once, and verify the XcodeGen download.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `app-security`: The store is excluded from backup, protection is requested as `.complete`, and the app locks with Face ID or the device passcode.
- `voice-dictation`: The dictation test deletes every recording, including after cancel, interruption, or a crash.
- `ai-structuring`: The quote check uses word tokens, and each trial stores the extraction status and the dropped proposals.
- `localization`: Lock, failure, and export strings exist in German and English.

## Impact

- There is still no patient record. The app documents a fictional dictation test and locks that test.
- The MDR boundary stays in place. The test copies what was said. It does not diagnose, raise a red flag, or suggest treatment.
- No patient data is sent over the network. The CSV leaves the device only through the share sheet.
