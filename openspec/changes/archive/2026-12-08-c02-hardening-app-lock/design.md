# Design

## Context

C00 shipped the dictation test with signing disabled, a keep-audio toggle, and a substring quote check. The review of that pull request is the source of the fixes. The app lock from the app-security spec lands in the same change. The patient model does not.

## Goals / Non-Goals

**Goals:**

- A signed device build is possible when `Local.xcconfig` contains an existing development team.
- Recordings do not survive transcription, cancel, interruption, or the next launch.
- A trial records whether extraction ran, and what the model proposed.
- The app shows no trial text until Face ID or the device passcode succeeds, and the app switcher shows a cover.
- Unit tests fail when the protection calls or the session outcomes disappear.

**Non-Goals:**

- The patient model, consent, or a patient list. Those are C03.
- Keeping audio for debugging. The toggle left files that nothing could play or delete.
- A clinical negation parser. Word tokens stop `ein` matching inside `keine`.
- Creating certificates, profiles, or an Apple Developer account.

## Decisions

- Signing uses `CODE_SIGN_STYLE = Automatic` and `Signing.xcconfig`, which optionally includes `Local.xcconfig`. CI overrides signing off on the command line. The three `CODE_SIGNING_*` keys leave `project.yml`.
- `DictationPhase` gains `.preparing` before the permission await, so a second tap cannot start a second recorder. Cancel bumps a generation id and deletes the file.
- Recordings live in `Application Support/OsteoPraxis/Recordings`, created with `.complete` and excluded from backup. Launch deletes every `dictation-*.caf`.
- The store folder gets the same protection and backup exclusion before `ModelContainer` opens. A later seal failure is logged and does not replace an open store with the error screen. The default-data-protection entitlement asks the system for `.complete` on new files.
- The file-protection test injects `FileProtecting` and asserts the requested class is `.complete`. The simulator does not report `.complete` back. A device-only test reads the attribute.
- `SpanGuard` folds case and diacritics, maps `ß` to `ss`, deletes hyphens and apostrophes, turns other punctuation into spaces, and compares contiguous word tokens. Number words and digits share one token. Pain scores prefer `6/10`, the number after `bei`, and the number before `von zehn` or `out of ten`. `ein` and `eine` count only beside `von` or `bis`. A range such as `sieben bis acht` stays empty.
- Extraction status is `ok`, `skipped`, or `failed`. A failure stores `guardrail`, `contextWindow`, `unsupportedLocale`, `unavailable`, or `other`. Each field stores the proposed value, the proposed quote, and whether the guard dropped it.
- A failed `save()` deletes the inserted trial before the next finish. Marking a field right clears its correction. Discard drops the draft. Swipe deletes a saved trial.
- The CSV is a `Transferable` value with a UTF-8 BOM and CRLF. It is not written at launch. Leading `=`, `+`, `-`, `@`, tab, and CR get a prefix apostrophe.
- `AppLock` is locked on launch. Background longer than the timeout (0 s, 60 s, or 5 min, default 60 s) locks again. Inactive and background show a cover with the app name and no trial text. Authentication is `LAContext` `.deviceOwnerAuthentication` behind a protocol. UI tests pass `-uiTestUnlocked` except for the lock screenshots.
- Fixture speech, the canned transcript, and the `-uiTest*` switches are `#if DEBUG`. CI builds Release so that stays true.
- Linux runs OpenSpec, the string catalog, and the network guard. The macOS job runs only when the pull request changes more than docs and Markdown. UI tests use `-retry-tests-on-failure -test-iterations 2`. Unit tests do not retry. The XcodeGen zip is checked with SHA-256.

## Risks / Trade-offs

- This Mac has the iOS 27.2 SDK and only the iOS 27.0 simulator runtime, with too little free disk to install another runtime. Local tests use iPad Air 11-inch (M4) on iOS 27.0. CI still prefers the 27.2 runtime when that image has it.
- `.complete` can make SQLite fail a write while the iPad is locked. The spec still requires `.complete`. The entitlement and the pre-open class are the implementation. A lock during a save has not been tried on a device in this change.
- The lock screen waits for a tap. An automatic Face ID prompt would cover the simulator screenshot.
- No iPad is connected here, and this change does not create a signing identity. A device install needs the team id in `Local.xcconfig`.

## Migration Plan

- Archive `c00-dictation-test` in this change.
- New `DictationTrial` columns have defaults, so an existing test store opens.
- Copy `Local.xcconfig.example` to `Local.xcconfig` and set the existing team id before a device build.
