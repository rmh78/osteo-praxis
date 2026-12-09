# Design

## Context

C02f compares variant A (`current`) and variant B (`improved`) on 12 fictional sentences. C02g shows that runner on TestFlight and Xcode, and hides it for an App Store transaction. The device CSV from 2026-11-19 is the input to this change. Variant names in the CSV stay `current` and `improved`.

The device totals were A 48/70 with 9 drops, and B 51/70 with 3 drops. Those totals use the model's quote, which the CSV does not store. The replay treats each raw cell as the quote. On the old rules that replay scores A 49/70 with 8 drops and B 51/70 with 3 drops. One A drop does not reproduce without the original quote.

## Goals / Non-Goals

**Goals:**

- Ship variant B for dictation.
- Keep a quote only when its tokens are in the transcript, with the fold and the prefix rule below.
- Stop counting a long Ist as a match.
- Remove sentence 01 from the prompt so all 12 sentences are unseen.

**Non-Goals:**

- Calling the on-device model from a unit test.
- A stemming library, umlaut reversal, or suffix compounds.
- Folding the gold-string matcher. `stechende` against expected `stechenden` stays a mismatch after the guard keeps the value.
- Renaming the variant raw values. The CSV and the summary still say `current` and `improved`.

## Decisions

### Shipping prompt

Variant B is the dictation default on every channel. `OnDeviceExtractor` defaults to `.improved`. `ExtractionSelection.dictationVariant(channel:usePreviousPrompt:)` returns `.current` only when the channel is `internal` and `usePreviousPrompt` is true. A hidden channel ignores the flag and uses `.improved`.

The spike screen keeps one toggle. Its label is "use the previous prompt (A)". The default is off. The spike runner still executes both variants, so the toggle is not how the 12-sentence comparison runs. It is how a live dictation on TestFlight uses A. Removing it would leave A visible in the table and unreachable for a new sentence. The flag replaces `useImprovedPrompt`. There is one boolean.

Two shapes were considered. The chosen shape leaves inflection out of `TranscriptText.canonicalTokens`. A rejected shape folded those tokens for both the guard and the matcher. That would make a gold-string difference look like a match, and it would put stemming on the pain and number-word path.

### SpanGuard

`GermanInflection` is a pure function on one already-folded token. `TranscriptText` still does case, diacritic, `ß`, hyphen, and number-word folding. The guard then stems each token and compares sequences.

Ending removal tries `en`, `em`, `er`, `es`, `e`, `n`, `s`, longest first, once. The stem must be at least 5 characters. Otherwise the token stays whole.

That length is what makes the three device pairs meet:

- `stechende` and `stechenden` both become `stechend`.
- `intensives` and `intensivem` both become `intensiv`.
- `lange` does not lose `e`, because `lang` has length 4. `langen` loses `n`, because `lang` is too short and `lange` has length 5. Both land on `lange`.

A stem minimum of 4 also pairs those words, and it turns `besser` into `bess`, which then misses `besseren`. Five avoids that.

A value token may also match a transcript token when the value is a strict prefix of that token and the value has at least 5 characters. `Schläfenkopf` matches `Schläfenkopfschmerzen`. `kopf` does not match `kopfschmerzen`. The reverse does not match, so a longer word is not accepted when the transcript has only the fragment. The prefix is measured on the canonical token, before ending removal, so a 6-letter token is not shortened under the bar.

The quote sequence has to match a contiguous transcript sequence under those two rules, and the value sequence has to match a contiguous quote sequence the same way. A gap still drops the value. Sentence 05 B, `Kiefergelenk knackt und schmerzt beim Kauen` against a transcript that has `links` in the middle, stays dropped.

Limits, all intentional. One ending only. No umlaut mapping (`Apfel` does not meet `Äpfel`). No match on a suffix or an infix (`Schmerz` does not meet `Nackenschmerzen`). No second library.

### Matcher

`FieldMatchState` gains `overlong`, raw value `overlong`.

When the Soll token sequence occurs inside the Ist, the state is `match` if `istCount <= sollCount + 2`. Otherwise it is `overlong`. When the Ist occurs inside the Soll, the state stays `match`. Pain still compares integers and never returns `overlong`. The summary counts `match` only, so `overlong` does not add to the score.

The allowance was rehearsed on the replay. The number that would change the choice is whether two mixed rows count as matches.

- Allowance 3 still matches sentence 11 B `seit einem Laufwettkampf vor zehn Tagen` against Soll `vor zehn Tagen` (three extra tokens). That is the sinceWhen and trigger mix from the device run.
- Allowance 3 still matches sentence 07 B `Leistenschmerz rechts seit sechs Wochen` against Soll `Leistenschmerz rechts`.
- Allowance 2 marks both `overlong`.
- Allowance 2 still matches a two-token frame, including `Linderung durch Wärme` against `Wärme`, `Besserung durch Spazierengehen` against `Spazierengehen`, and `dumpfe Kopfschmerzen im Hinterkopf` against `dumpfe Kopfschmerzen`.
- Allowance 4 matches the same replay rows as allowance 3. It does not recover a tighter field.
- The full-sentence chiefs on sentences 02, 04, 07, and 10 are `overlong` at 2 and at 3.

Allowance 2 is the constant. On this replay the new guard and matcher score A 40/70 with 5 drops, and B 44/70 with 1 drop. The Swift test is the check. The drop that remains on B is the sentence 05 gap above. The run is deterministic. It does not call the model, so there is no run-to-run spread.

### Prompt

Variant A instructions stay the current string. Variant B appends the locale line, one line per field, and two examples. The lines that separate the confused fields are:

- `sinceWhen` is time only.
- `trigger` is the event only.
- `localisation` is the body region and side only.
- `character` is quality words only, for example `stechend`, `ziehend`, `dumpf`.
- `aggravatingFactors` is what makes it worse.
- `relievingFactors` is what makes it better.

The optional schema guides use the same split. Variant A keeps the required schema.

The two examples are fictional and are not sentences 01 to 12.

```
Testperson schildert ein dumpfes Ziehen in der linken Wade nach dem Aufstehen heute Morgen, stärker beim Gehen, leichter im Sitzen.
```

```
Seit Montag brennt der rechte Unterarm nach langem Tippen, Nachtruhe mildert es, Stärke fünf von zehn.
```

Sentence 01 is not an example. B uses greedy sampling at temperature 0, as in C02f.

### Replay and UI

The CSV lives at `OsteoPraxisTests/Fixtures/spike-result-2026-11-19.csv`. The test parses it and runs `SpanGuard` and `FieldMatcher`. It asserts the B drop count is at most 1, and that the full-sentence chief rows for 02, 04, 07, and 10 are `overlong`.

The spike row shows Soll, Ist, and the match label. The label uses `match.overlong`. A DEBUG fixture returns sentence 02's full text as the chief complaint so the simulator screenshot shows that state. Release has no fixture.

## Risks / Trade-offs

- The replay is not a new model run. A later device run can still miss a field the prompt now defines.
- Prefix matching keeps `Nacken` inside `Nackenschmerzen`. That is the same rule as `Schläfenkopf`. A short token under 5 characters does not take that path.
- Allowance 2 still matches some two-token additions, such as `beim Kauen` on the end of a chief complaint.
