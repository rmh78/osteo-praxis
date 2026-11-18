# Design

## Context

See `proposal.md` for why this change exists. The app is an iPad shell with an in-memory fixture store and a `fatalError` when the on-disk store does not open. This machine cannot run Xcode, so CI is the build.

## Goals / Non-Goals

**Goals:**

- One dictation test the osteopath can run on an iPad with iPadOS 27.
- Separate recording time, transcription time, extraction time, and rating time.
- A visible reason when speech or the on-device model is unavailable.
- Unit tests for the CSV, the audio deletion, the marks, and the quote check. UI tests for the screens.

**Non-Goals:**

- A second app target, patient records, the case review sheet, or a 20-dictation gold set.
- Private Cloud Compute, server speech, or a network client in the app.
- Live microphone streaming. Recording and transcription stay separate so the file can be deleted and the two timings stay distinct.

## Decisions

- The test lives in `OsteoPraxis`. The roadmap draft described a separate target. The requested change is one screen inside this app, and a second target would duplicate the store, the catalog, and CI.
- A trial is one SwiftData row. The eight fields, their marks, and their corrections are one JSON object on that row. The timings and counts are columns because the CSV and the list read them directly.
- The screen is a phase enum. Idle, recording, transcribing, extracting, rating, and failure are one value. The UI does not keep a second flag for those states.
- Speech and extraction are protocols. `-uiTestFixtures` installs fakes that return one fictional German transcript. `-uiTestUnavailable` makes those fakes report a missing speech model and Apple Intelligence off. `-uiTestStoreFailure` shows the store error without opening the store.
- File transcription uses `AssetInputSequenceProvider` and `SpeechTranscriber` preset `.transcription`. Those are the iPadOS 27 file APIs. `CaptureInputSequenceProvider` is the live microphone API and is not used, because a live session would mix recording time with transcription time.
- Extraction calls `LanguageModelSession` with `SystemLanguageModel.default` and guided generation. The prompt forbids diagnosis, red flags, and treatment. A pure quote check drops any value the transcript does not contain. Pain intensity is kept only when the quote states that score.
- The recording is a temporary PCM file. `AudioRetention` deletes it unless keep-audio is on. The toggle is stored in `UserDefaults` and defaults to off.
- The on-disk store URL is explicit. After the container is created, every regular file in that directory is set to complete file protection. `-uiTestFixtures` still uses an in-memory store.
- The store-open failure is an error screen. The app no longer calls `fatalError`.
- CI selects `/Applications/Xcode_27.2.app` on `runs-on: xcode-27` and exits if that app is missing. XcodeGen 2.47.0 is downloaded from the release asset instead of `brew install`.
- The simulator picker prefers the name `iPad Air 11-inch (M4)`, then any `iPad Air 11-inch` name. It keeps iOS 27.2 when that runtime exists, and otherwise sorts runtime numbers so `27.10` ranks above `27.9`.

## Risks / Trade-offs

- Speech and Foundation Models do little in the Simulator. The UI tests prove the screens with canned text. A real judgment needs an iPad on iPadOS 27 with the speech model downloaded and Apple Intelligence on.
- The quote check rejects a paraphrase. The osteopath can mark the field missing and type the correction. That is slower than a loose match, and it keeps values that were not said out of the trial.
- Adding `DictationTrial` changes the SwiftData schema. The store has no patient rows, so the additive model is the migration.
- The first compile of the iPadOS 27 speech and model calls happens on CI.
- The iOS 27.2 Simulator reports `CompleteUntilFirstUserAuthentication` after the app sets complete protection. The app still requests `FileProtectionType.complete`. A device read is the check that can show `.complete`.

## Migration Plan

- Raise the deployment target to iPadOS 27.0 and select Xcode 27.2 in CI.
- Archive `c01-scaffold-ci` in this change. Archive `c00-dictation-test` after this pull request merges.
