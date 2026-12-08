# Design

## Context

`DictationTestSentence` is the compiled test set. `FieldMatcher` grades Soll against Ist. `SpikeScore.summarize` used to count every slot, including an empty Soll, so twelve sentences scored out of 96. The device bar people compare is matches among the 70 non-empty Soll fields.

## Goals / Non-Goals

**Goals:**

- Represent the dictation phenomena listed in the proposal with expected values.
- Report baseline, practice, and total with one rule, and keep the baseline denominator at 70.
- Parse spoken pain, including a range, at the matcher boundary.

**Non-Goals:**

- Changing `ExtractionPrompt` or SpanGuard.
- Running the on-device model in this change. The simulator screenshot uses the DEBUG fixture.

## Decisions

1. Each sentence has `DictationCohort`: `baseline` or `practice`. Ids `01`...`12` stay baseline by default. Ids `13`...`20` are practice. The cohort lives on the sentence so the score does not infer it from the id string.
2. `ScoreCohort` is `baseline`, `practice`, or `total`. `SpikeSummary` carries the cohort, the variant, the match count, the non-empty field count, and the drop count. A field enters the fraction only when its Soll is non-empty. It passes only when the state is `match`. `expected-empty-ok` stays outside. An `unexpected-value` on an empty Soll stays outside, so a clean baseline run is still `x/70`.
3. `ExpectedPain` is `.score` or `.range`. `ExpectedPain.parse` reads canonical tokens, so `fünf` and `5` are the same number, and `bis` between two numbers is a range. A range matches a single score inside it, or the same range. A single score does not match a range Ist.
4. The CSV summary row is `summary,cohort,variant,passes,fields,dropped`. Data rows are unchanged. The replay parser already skips a row whose sentence id is `summary`.
5. The self-correction Soll for since-when is `drei Wochen`, the corrected span that occurs in the sentence. `zwei` is not the Soll. The negation Soll for trigger is empty.

## Risks / Trade-offs

- Empty-Soll leaks do not move `x/70`. That is the same gap the historical bar has. The practice cases still fail when the main complaint, the corrected time, the region, or the pain is wrong, because those Solls are non-empty.
- A range Soll treats either endpoint as a match. The schema stores one integer, so the model cannot return both ends. Accepting either end is the grade for what the app can store.
- The DEBUG fixture screenshot is not a device quality number. It shows the three lines and the new list row. On this Mac the fixture run shows 4/70, 2/55, and 6/125 because the canned model returns one extraction for every sentence.
- The 2026-11-19 CSV replays as current 42/70 and improved 45/70. Those counts are matches on non-empty Soll fields in that file. They are not an on-device run, and they are not the 63/70 target.

## Migration Plan

No stored data changes. Existing trials keep their sentence ids.

## Open Questions

None.
