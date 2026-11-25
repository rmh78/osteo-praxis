# Design

## Context

Variant B (`improved`) is the dictation prompt. Variant A (`current`) stays available from the internal spike. SpanGuard keeps a value only when its tokens sit in a contiguous transcript window, with one German ending fold and a prefix of at least 5 characters. The matcher counts `match` only, with two extra tokens allowed.

The 2026-11-25 device run cannot be repeated here. Foundation Models do not run in this simulator. The unit tests feed the recorded failure shapes into `ExtractionPipeline` and assert the field text, the match state, and the drop count.

## Goals / Non-Goals

**Goals:**

- Clear placeholders to empty without counting a drop.
- Keep the shortest time in since-when and the shortest cause in trigger.
- Realign `ein`/`einem` and one ending to the exact transcript window.
- Keep a spoken range as its lower endpoint.
- Stop a `kein` from cancelling the next clause.
- Leave variant A byte-for-byte on instructions and schema.

**Non-Goals:**

- Calling the on-device model from a unit test.
- Copying an expected string into the prompt.
- Changing the CSV columns or the match-state names.
- Loosening SpanGuard so a word the transcript does not contain can pass.

## Decisions

### Where the rules run

`ExtractionPipeline.outcome` calls `ExtractionNormalizer.apply` only for variant B, and only after the model returns. The spike stores the model text in the raw CSV cells and the normalized text in the guarded cells. An unavailable model does not run the normalizer, so an empty run stays empty.

Variant A goes straight to SpanGuard, including the article mismatch `ein` against `einem`.

### Verbatim window

`TranscriptWindow` tokenizes with the same fold SpanGuard uses and remembers the original character range. Realignment may swap articles (`ein`, `eine`, `einem`, `einen`, `einer`, `eines`) or one stem from `GermanInflection`. The stored string is the transcript slice, not the model's spelling. If the whole value does not align, localisation may keep the longest exact subspan. Other fields keep the model text so SpanGuard still drops a hallucination and counts it.

A region prefix such as `Nacken` inside `Nackenschmerzen` is a character window of at least 5 letters. That is the same prefix rule SpanGuard already allows. The normalizer does not invent letters.

### Field rules

Placeholders are the whole field after folding: `keine Angabe`, `nicht angegeben`, `unbekannt`, `unklar`, and the close variants in `ExtractionNormalizer`. A cleared placeholder is not a drop.

`nein` keeps the words after the last `nein`.

since-when keeps the rightmost time span (`vor`/`seit`/`ab` plus a number and a unit, `letzten` plus a unit, or a named day). A value that does not start with `seit`, `vor`, or `ab` and has no time span is cleared. If trigger is empty, that event moves to trigger after a leading `nach` or `begonnen`.

Trigger drops leading function words and a trailing time span. A value that is only a time span is cleared, or moved into an empty since-when. Trigger is cleared when its content words equal the since-when content words. A value whose previous transcript token is `beim`, `bei`, or `schlimmer`, and whose lookback has no onset word (`nach`, `seit`, `Auslöser`), moves to aggravating. An aggravating value that sits directly after `Auslöser` moves to an empty trigger.

Aggravating is cut before `verschlimmert`, `verstärkt`, `lindert`, `bessert`, or `mildert` when the left side is a transcript window.

Localisation drops a `*schmerz` token when another token remains. A value that is only a side word the transcript does not contain is cleared and not counted as a drop. A spoken side alone is replaced by the adjacent `*schmerz` prefix of at least 5 letters, or by the region word in the complaint. `rechts` next to `Iliosakralgelenk` stays `rechts`, because that word is not a `*schmerz` compound and the complaint is empty.

An empty character takes the first quality token in the transcript: stem `stechend`, `ziehend`, `dumpf`, `pochend`, or `brennend`, or the word `Spannungsgefühl`, `Druck`, or `Ziehen`. `ziehe` is not in that set.

An empty pain score takes the lower endpoint of the only `bis` range in the transcript. `eins bis zehn` is a scale, not a pain range, and is ignored. SpanGuard accepts either endpoint. `SpokenIntensity.score` still returns nil for a range, so a single-score quote is unchanged.

### Negation

`NegatedPhrase` looks for `kein` or `keine` only in the clause before the value. A comma, period, or other clause mark ends the clause. `keine Schmerzen beim Bücken` still drops `beim Bücken`. `kein Auslöser bekannt, schlimmer barfuß` keeps `schlimmer barfuß`.

## Risks / Trade-offs

- Shortening since-when to the rightmost time can turn an exact long Soll into a shorter Ist. The matcher already counts a shorter Ist as `match` when the shorter tokens sit inside the Soll.
- Filling an empty character or pain from the transcript helps when the model omits a spoken word. It can also fill a field the model left empty on purpose. The word lists are the quality words and one `bis` range, and the stored text is still a transcript window.
- Clearing an unspoken side does not increment the drop count. A hallucination that is not a side, such as a complaint the speaker did not say, still drops and counts.
- The device score is not measured here. Harald has to rerun variant B on TestFlight.
