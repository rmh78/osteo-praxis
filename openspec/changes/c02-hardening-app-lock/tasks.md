# Tasks

## 1. Signing and protection

- [x] 1.1 Remove the forced-off signing keys, use automatic signing, and read `DEVELOPMENT_TEAM` from gitignored `Local.xcconfig`. Verify with `xcodegen generate` and a simulator test run that still passes `CODE_SIGNING_ALLOWED=NO`.
- [x] 1.2 Request `.complete` and exclude the store and recordings folders from backup. Add `PrivacyInfo.xcprivacy`. Verify with `onDiskStoreRequestsCompleteProtectionAndSkipsBackup`.

## 2. Dictation test fixes

- [x] 2.1 One recording at a time, delete it after transcription, cancel, interruption, and the launch sweep. Verify with `aSecondStartWhilePreparingCreatesOneFile`, `cancelDeletesTheRecording`, `interruptionCancelsTheRecording`, `transcriptionFailureDeletesTheRecording`, and `recordingSweepDeletesOnlyDictationFiles`.
- [x] 2.2 Persist extraction status and proposals. Match quote tokens. Read the pain phrases from the review. Verify with `failedExtractionIsPersisted`, `skippedExtractionIsPersisted`, `spanGuardJoinsHyphenationAndNumberWords`, `spanGuardDropsEinInsideKeineOrSteinen`, and `spokenIntensityReadsScalePhrases`.
- [x] 2.3 One trial after a failed save, a right mark clears the correction, discard and delete exist, and the CSV is share-only with a BOM and neutralised prefixes. Verify with `failedSaveThenRetryStoresOneTrial`, `markingRightClearsTheCorrection`, `csvNeutralisesFormulaPrefixesAndKeepsInteriorNewlines`, and the UI tests.

## 3. App lock

- [x] 3.1 Face ID or device passcode on launch, timeout, and the app-switcher cover. Verify with `backgroundLongerThanTheTimeoutLocks`, `authenticationFailureStaysLocked`, `authenticationSuccessUnlocks`, `testLockScreenInGerman`, and `testLockScreenInEnglish`.

## 4. Docs and CI

- [x] 4.1 Archive `c00-dictation-test`, point the roadmap at hardening plus app lock, and add the 20 fictional German dictations. Verify with `openspec validate --all --strict`.
- [x] 4.2 Linux cheap checks, one UI retry, and the XcodeGen checksum. Verify by reading `.github/workflows/ios.yml` and a green pull request run.
