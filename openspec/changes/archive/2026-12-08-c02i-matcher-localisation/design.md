# Design

## Context

C02h ships variant B and folds one German ending inside `SpanGuard`. `FieldMatcher` still compares canonical tokens for exact equality. `SpikeScore.summarize` increments `matches` only when the state is `match`, and it increments `expectedNonEmpty` only when the Soll text is non-empty. The screen and the CSV summary row print `matches/expectedNonEmpty`.

On the C02h TestFlight run the screen showed variant B `57/70`. That number is 57 `match` states among 70 non-empty Soll fields. `mismatch` and `overlong` do not increment it. A manual count of states other than `match` and `expected-empty-ok` is 15. The gap of 2 is the pair of `unexpected-value` cells whose Soll is empty: sentence 06 since-when, and sentence 11 character. Those cells are outside the 70.

## Goals / Non-Goals

**Goals:**

- Make `stechend` match `stechenden`, `dumpf` match `dumpfe`, and `pochend` match `pochende`.
- Give the summary one pass rule and show that rule on the screen and in the CSV.
- Tell variant B how to split time from event, how to read a region inside a compound, and which words are not quality words.
- Keep a localisation value that is a prefix of a compound in the transcript.

**Non-Goals:**

- Calling the on-device model from a unit test.
- Replaying cells the failure list does not contain.
- Applying the compound-prefix rule to Soll versus Ist. A longer compound is not a match for a short region.
- A stemming library, umlaut reversal, or a second ending list.

## Decisions

### One fold, two callers

`TranscriptText.canonicalTokens` still owns case, diacritics, `ß`, hyphen, and punctuation. `GermanInflection.stem` still removes one ending from `en`, `em`, `er`, `es`, `e`, `n`, `s` when the stem has at least 5 characters. `FieldMatcher` maps those canonical tokens through `GermanInflection.stem` and then uses the existing sequence check and the two-token allowance. Pain stays an integer compare on the unstemmed path.

Two shapes were considered. Folding inside `TranscriptText.canonicalTokens` would also stem the pain and number-word path. C02h already rejected that. Calling `GermanInflection.contains` from the matcher would also apply the compound-prefix rule, so `Schläfen` would match `Schläfenkopfschmerzen` as a grade. The prefix rule stays on the guard, where a value has to be a span of the transcript. The matcher only needs the ending fold.

### Pass rule

`SpikeScore.isPass` is the only definition. A field passes when its state is `match` or `expected-empty-ok`. `mismatch`, `missing`, `unexpected-value`, and `overlong` fail. The denominator is every graded field, 8 per sentence. The screen line and the CSV summary row both print `passes/fields` plus the drop count. `SpikeSummary` no longer stores a second fraction.

The C02h sentence "the summary counts match only" is the rule this change replaces. The old fraction is why 57/70 and a manual count of 15 can both be true.

### Replay number

The failure-list fixture is replayed through `SpanGuard` and `FieldMatcher`. The three character cells become `match`. The other listed cells stay fails. The device baseline of 57 `match` values among 70 non-empty Soll fields plus these three repairs is 60/70. That inference holds only if no unlisted cell changes state. The ending fold cannot turn a `match` into a non-match: it only adds equalities, and a reverse containment that is shorter than the Soll cannot become `overlong`. The test asserts the three repairs and the listed cells that stay fails. It does not invent the other raw cells. The committed 2026-11-19 CSV is an earlier run and is not this device total. Replayed under the new pass rule it scores current 64/96 and improved 66/96. That run is deterministic and does not call the model. The old match-only scores on the same file were 40/70 and 44/70.

### Prompt

Variant B field lines and the `OptionalAnamnesisGeneration` guides state the same split. Examples are fictional and are not any of the 12 test sentences. A compound such as a wrist-pain word yields the wrist, not the whole compound. A `seit <event> vor <span>` phrase yields the span in since-when and the event in trigger. `schlimmer` stays an aggravating factor.

### Guard

No new match rule. The existing prefix of at least 5 characters already accepts `Schläfe` inside `Schläfenkopfschmerzen` after canonical folding. The new test locks that case. `links Knieschmerz` against a transcript that has those words in the other order stays dropped. `ein Sturz` against `einem Sturz` stays dropped because `ein` is shorter than 5 characters.

## Risks

- The 60/70 figure is the device 57 plus three measured repairs. It is not a fresh full-table replay.
- Prompt wording is untested on device until the next TestFlight run. The unit test only checks the instruction text.
