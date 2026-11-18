# Tasks

## 1. Dictation test

- [x] 1.1 Add the dictation, rating, trial list, and unavailable states with German and English strings. Verify with `python3 scripts/check-string-catalog.py` and the UI tests `testDictationFlowInGerman` and `testDictationFlowInEnglish`.
- [x] 1.2 Record with the on-device transcriber and extract with the on-device model behind protocols. The Simulator path uses `-uiTestFixtures`. Verify with the UI tests, which show the canned German transcript and the extracted fields.
- [x] 1.3 Drop values the transcript does not support, and block saving until every field is marked. Verify with `spanGuardDropsAValueThatWasNotSaid`, `cannedGermanExtractionKeepsSpokenFields`, and `finishStaysBlockedUntilEveryFieldIsMarked`.
- [x] 1.4 Delete the recording after transcription unless keep-audio is on. Verify with `audioIsDeletedWhenKeepIsOff` and `audioIsKeptAndProtectedWhenKeepIsOn`.
- [x] 1.5 Store trials with complete file protection and export CSV through the share sheet. Verify with `savedTrialAppearsInTheCSV`, `csvIncludesTimingsCountsAndEscapedTranscript`, and `onDiskStoreFilesUseCompleteProtection`.
- [x] 1.6 Show the unavailable-model messages and the store-open error instead of crashing. Verify with `availabilityMessagesMatchTheBlockedReason`, `testUnavailableModelInGerman`, `testUnavailableModelInEnglish`, `testStoreOpenFailureInGerman`, and `testStoreOpenFailureInEnglish`.

## 2. Toolchain

- [x] 2.1 Move the project and CI to iPadOS 27 and Xcode 27.2, pin XcodeGen 2.47.0, and sort simulator runtimes numerically with the M4 preference. Verify with `python3 scripts/choose-simulator.py --self-test` and a green pull request run.
- [x] 2.2 Tick `c01-scaffold-ci` task 3.2 and archive that change. Verify with `openspec validate --all --strict`.

## Workflow follow-up

- Archive `c00-dictation-test` after the pull request merges.
