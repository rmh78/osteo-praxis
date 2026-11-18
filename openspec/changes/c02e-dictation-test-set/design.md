# Design

## Context

C00 records a dictation, runs on-device transcription, runs on-device extraction through `SpanGuard`, and asks for a manual mark on each `AnamnesisField`. The trial and the CSV already store the extracted text, the proposal, the mark, and the correction. Free dictation is the only entry.

The source list is the fictional set in the task upload (Diktat-Testset v1, 12 sentences). A dash in that list means the field must stay empty. The people and events are invented. Nothing in the set is a patient record.

## Goals / Non-Goals

**Goals:**

- Harald can pick one of 12 sentences, read it aloud, and see Soll next to Ist with a computed match state.
- The match uses `TranscriptText` token canonicalisation. Pain intensity compares integers.
- The sentence id and the eight match states are stored on the trial and exported in the CSV.
- Free dictation, the manual marks, and the existing pipeline stay.

**Non-Goals:**

- Parsing the markdown file at runtime.
- Replacing the manual mark with the computed match, or adding accept-all.
- Changing `SpanGuard`, the speech client, or the extractor prompt.
- Adding a diagnosis, red-flag, safety, or treatment field.
- Scoring the 20 longer texts in `docs/c00-dictation-set.md`. That file stays documentation.

## Decisions

Two shapes were compared.

1. A typed Swift table, `DictationTestSet`, owns the 12 sentences. `ExpectedAnamnesis` has the same eight slots as `ExtractedAnamnesis` (`String?` for text, `Int?` for pain). `FieldMatcher` is a pure function from expected slot plus extracted string to `FieldMatchState`. The trial stores `testSentenceID` and `matchStatesJSON` as their own columns. This is the shape to build.
2. A JSON resource decoded at launch, with the match state added as a key on `StoredField`. This was rejected. A new `Codable` key without a custom decoder drops old trials whose JSON lacks that key. A JSON object can also omit a slot without a compiler error.

Other decisions:

- Sentence ids are `01` through `12`, in that order. Empty expected slots are `nil`, not the dash character.
- `FieldMatchState` raw values are `match`, `mismatch`, `expected-empty-ok`, `missing`, and `unexpected-value`.
- Text match canonicalises both sides with `TranscriptText.canonicalTokens` (case fold, diacritic fold, `ß` to `ss`, number words). It is a match when `TranscriptText.containsSequence` finds the expected tokens inside Ist, or the Ist tokens inside the expected tokens. Any other non-empty pair is `mismatch`.
- Pain does not use sequence containment. An empty extracted pain value is `missing` when a score was expected, and `unexpected-value` when the expected slot is empty and Ist is non-empty. A non-empty Ist becomes an integer when the whole string parses as an integer, or when its canonical tokens are a single integer token (`sieben` becomes `7`). Equal integers are `match`. A non-empty value that is not that integer is `mismatch`.
- Both sides empty is `expected-empty-ok`. Expected text with an empty Ist is `missing`. Empty expected with a non-empty Ist is `unexpected-value`.
- The matcher runs once, when the rating draft is built, against the extracted values. Manual corrections do not change it. The locale is the draft locale.
- `DictationSession` keeps `selectedTestSentenceID`. `startRecording` copies it into an armed id so a later navigation cannot retag the in-flight trial. Cancel clears the armed id. Finish and discard leave the selection in place so the same sentence can be recorded again.
- The detail screen is one of three idle screens owned by the session: free dictation, the sentence list, or the selected sentence. The sentence screen shows the full sentence and the existing record controls. Rating replaces that screen, as it does today. Back from the sentence returns to the list and clears the selection only while idle. Back from the list returns to free dictation.
- The rating card for a test-set trial shows Soll, Ist, and the match state, then the existing mark buttons and correction field. Free-dictation cards stay as they are.
- The test-set rating screen always shows the extraction status raw value (`ok`, `skipped`, or `failed`) and the detail string, including when the status is `ok` and the detail is empty.
- CSV gains `testSentenceID` immediately after `extractionDetail`, and `{field}Match` immediately after each field's correction column. Free dictation writes those cells empty. Existing column order before that insertion stays put.
- New `DictationTrial` properties default to `""` and `"{}"`, so an existing store opens.
- UI tests keep using `-uiTestFixtures`. The Soll/Ist screenshot uses `FixtureText.outcome` as Ist against sentence `01`. That fixture path is DEBUG-only.

## Risks / Trade-offs

- Sequence containment treats a shorter excerpt as a match in either direction. "links" matches the expected slot "links (Nacken)". Two different word orders do not match. That follows the excerpt rule in the source list.
- The fixture outcome is not sentence 01, so the screenshot shows real mismatches. It proves the comparison layout. It is not a quality score.
- Local Simulator runtimes may be iOS 27.0 when 27.2 is absent. `scripts/choose-simulator.py` picks iPad Air 11-inch (M4) on 27.2 when that runtime exists, and otherwise the newest iPad Air 11-inch runtime.

## Migration Plan

- No archive step. `c00-dictation-test` is already archived.
- Add the C02e row to `docs/roadmap.md` after C02d.
- New trial columns have defaults. No store reset.
