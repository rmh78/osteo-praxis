# Design

## Context

C02e scores the extracted fields against 12 expected slots. The score is after SpanGuard. An empty Ist can mean the model returned an empty string, or that the guard dropped a quote that was not in the transcript.

## Goals / Non-Goals

**Goals:**

- Run variants A and B on the 12 sentences without the microphone.
- Keep the raw model value, the guarded value, the C02e match, availability, and latency.
- Summarize matches over expected non-empty fields, and SpanGuard drops.
- Leave the shipping extractor on variant A unless a DEBUG toggle selects B.

**Non-Goals:**

- Changing the shipping prompt, schema, or sampling in Release.
- Calling the model from unit tests.
- Adding a dependency or a network call.

## Decisions

- `ExtractionPrompt.instructions(for:)` builds the text. Variant A is the current instruction string. Variant B appends `The person's locale is de_DE.` and one German example whose words are sentence `01` from the test set.
- Variant A keeps `AnamnesisGeneration` with required strings and a pain score of `-1` when nothing was said. Variant B uses `OptionalAnamnesisGeneration`, where every field is optional and the guides do not say "Empty when not stated".
- `ExtractionRequest.options(for:)` returns a default `GenerationOptions` for A and `GenerationOptions(samplingMode: .greedy, temperature: 0)` for B.
- `AnamnesisModelClient` returns a `RawAnamnesis`. `SchemaMapping` turns that into the quoted values SpanGuard already accepts. The runner then calls `FieldMatcher`.
- When readiness is not `.available`, the runner still emits 24 rows, records the readiness name, does not call the model, and does not crash.
- The spike screen and the dictation toggle are `#if DEBUG`. Release dictation always passes `.current`.

## Risks / Trade-offs

- The few-shot example is sentence `01`, so variant B can look better on that sentence because the prompt contains the answer. The other 11 sentences are the comparison.
- Greedy sampling with temperature 0 is the deterministic setting this SDK exposes. It does not guarantee the same text across OS builds.
