# Proposal

## Why

Harald ran the C02f spike on device through TestFlight. Variant A answered sentence 08 in English, and SpanGuard dropped the row. Variant B kept that sentence in German. SpanGuard also dropped values that differ from the transcript by one German ending, or that are a leading fragment of a compound. The C02e matcher counted a full-sentence Ist as a match whenever it contained the Soll, so the 48/70 and 51/70 scores are high.

## What Changes

- Make variant B the dictation prompt. It keeps the locale line, greedy sampling at temperature 0, and optional fields. Variant A stays available only on the internal channel, from the spike screen, as the previous prompt.
- Compare SpanGuard tokens after a light German ending fold, and allow a value token to match a longer transcript token when the value is a prefix of at least 5 characters. The quote still has to occur in the transcript. The guard does not invent a word.
- Add the match state `overlong`. An Ist that contains the Soll is a match only when the Ist has at most two more tokens than the Soll. Pain stays an integer compare.
- Replace the sentence 01 few-shot with two fictional German examples, and add one line per field that separates quality, time, event, place, and the aggravating and relieving factors.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: The shipping prompt is variant B. SpanGuard folds German endings and compound prefixes. The test-set matcher has an `overlong` state.
- `localization`: The previous-prompt toggle and the `overlong` label exist in German and English.

## Impact

- Dictation on a hidden channel uses variant B. The internal spike can still run A and B, and can send a live dictation through A.
- The change stays inside extraction. It does not diagnose, raise a red flag, or suggest a test or a treatment.
- No network calls and no stemming library. The fold is a pure function.
- The device CSV is fictional test data. A unit test replays its raw cells. It does not call the model.
