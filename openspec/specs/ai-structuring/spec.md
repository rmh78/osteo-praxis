# ai-structuring Specification

## Purpose
Turn dictated text into reviewable field values on device. Extraction only; the MDR boundary is a hard requirement.

## Requirements

### Requirement: On-device model only
Structuring SHALL use the Foundation Models framework with `SystemLanguageModel.default` (on-device model)
and guided generation into typed structs. The app SHALL NOT use Private Cloud Compute, server models,
or any third-party AI service for patient data.

#### Scenario: Availability check
- **WHEN** `SystemLanguageModel.default.availability` is not `.available`, or the model does not support the
  transcript's locale
- **THEN** the app SHALL hide "Structure" and show the reason (device not eligible / Apple Intelligence off /
  model not ready / language), and the transcript SHALL remain usable as text with manual fields

### Requirement: Extraction only (MDR boundary)
The AI SHALL only map content that was dictated to fields. It SHALL NOT add, infer, complete, weight, rank or suggest diagnoses, red flags, safety answers, tests or treatments. Every extracted value SHALL carry a source span into the transcript. Token comparison SHALL fold case, diacritics, and number words, then one German ending, and MAY accept a strict prefix of at least 5 characters. A value that fails that comparison SHALL be discarded before display.

#### Scenario: Hallucination guard
- **WHEN** the model returns a value not supported by the transcript span
- **THEN** the value SHALL be dropped and counted in a local, non-identifying metric

#### Scenario: No inference
- **WHEN** the dictation says "Schmerz LWS seit drei Wochen, nachts schlimmer"
- **THEN** extracted fields MAY be region=LWS, duration=3 weeks, factor="nachts schlimmer"; the app SHALL NOT tick
  "night pain" in the safety checklist or propose any diagnosis

#### Scenario: German ending
- **WHEN** the transcript contains `stechenden` and the value is `stechende`
- **THEN** the guard keeps the value

#### Scenario: Compound prefix
- **WHEN** the transcript contains `Schläfenkopfschmerzen` and the value is `Schläfenkopf`
- **THEN** the guard keeps the value

#### Scenario: Invented word
- **WHEN** the transcript does not contain the value as a folded token, a one-ending stem, or a prefix of at least 5 characters
- **THEN** the guard drops the value

### Requirement: Review per field
Extracted values SHALL keep a source span. On an appointment, prefill SHALL write a kept proposal into an empty field, and a non-empty field SHALL stay unchanged until the user accepts an offer, edits, or confirms.

#### Scenario: Accept
- **WHEN** the user accepts an offer
- **THEN** the offer SHALL be written into the field and the field SHALL be marked dictated

### Requirement: No blind accept-all (planned)
A bulk "Alle übernehmen / Accept all" action SHALL be disabled until every proposal in the sheet has been
viewed (scrolled fully into view or opened). Its label SHALL show progress, e.g. "3 / 5 angesehen / viewed".

#### Scenario: Disabled until viewed
- **WHEN** the review sheet shows 5 proposals and the user has viewed 3
- **THEN** "Accept all" SHALL be disabled and show "3 / 5 angesehen"

#### Scenario: Enabled after viewing
- **WHEN** the user has viewed all 5 proposals
- **THEN** "Accept all" SHALL become enabled and accept only proposals not yet rejected

### Requirement: Quality targets (planned)
The extraction SHALL meet these targets on the synthetic test set (≥ 20 dictations, gold annotation) on iPad Air M3: per-field precision ≥ 0.90,
recall ≥ 0.75, unsupported-value rate after guard = 0, extraction latency ≤ 8 s for a 2-min dictation (p90),
median correction time < 30 s per case.

#### Scenario: Regression suite
- **WHEN** the extraction prompt or schema changes
- **THEN** the evaluation harness SHALL be rerun on device and results attached to the PR

### Requirement: Fixed anamnesis extraction
The dictation test SHALL extract only chief complaint, since when, trigger, localisation, pain intensity from 0 to 10, character, aggravating factors, and relieving factors.

#### Scenario: No diagnosis field
- **WHEN** extraction finishes
- **THEN** the review shows those fields and no diagnosis, red-flag, safety, or treatment field

### Requirement: Quote must support the value
The dictation test SHALL keep a text value only when its quote is in the transcript and the value is in that quote. It SHALL keep a pain score only when the quote states that score.

#### Scenario: Unsupported value
- **WHEN** a returned value's quote is not in the transcript
- **THEN** the test drops the value and counts the drop

#### Scenario: Spoken score
- **WHEN** the transcript contains "sechs von zehn" and the returned score is 6 with that quote
- **THEN** the test keeps 6

### Requirement: Mark every field
The dictation test SHALL require a right, wrong, or missing mark on every field before saving. It SHALL allow a correction. It SHALL NOT offer an accept-all control, and it SHALL NOT write a patient case.

#### Scenario: Unmarked field
- **WHEN** any field has no mark
- **THEN** the finish control stays disabled

#### Scenario: Correction stored
- **WHEN** the osteopath marks a field wrong and enters a replacement
- **THEN** the saved trial stores that mark and that replacement

### Requirement: On-device extraction only
The dictation test SHALL use the on-device system model. It SHALL NOT call a private-cloud or server model. If the model is unavailable, it SHALL show the reason and keep the transcript.

#### Scenario: Apple Intelligence off
- **WHEN** Apple Intelligence is off
- **THEN** the test shows that reason in German or English and does not crash

#### Scenario: Model missing
- **WHEN** the on-device model is unavailable for the device
- **THEN** the test shows that Foundation Models are unavailable and does not crash

### Requirement: Token quote guard
The dictation test SHALL keep a text value only when the quote's word tokens are a contiguous sequence in the transcript and the value's word tokens are a contiguous sequence in the quote. Comparison SHALL ignore case, diacritics, and punctuation, SHALL treat a hyphen as joining the surrounding letters, and SHALL treat digits and German or English number words as the same token. A value SHALL NOT match inside another word.

#### Scenario: Punctuation and number words
- **WHEN** the transcript says "drei Wochen" and "Lendenregion" and the model quotes "3 Wochen" and "Lenden-Region"
- **THEN** the test keeps both values

#### Scenario: Word boundary
- **WHEN** the value is "ein" and the quote is "keine Schmerzen" or "Steinen"
- **THEN** the test drops the value

### Requirement: Pain phrases
The dictation test SHALL read one pain score from `6/10`, from the number after "bei", or from the number before "von zehn" or "out of ten". It SHALL count "ein" or "eine" only beside "von" or "bis". It SHALL drop a range such as "sieben bis acht".

#### Scenario: Scale with bei
- **WHEN** the quote is "auf einer Skala von eins bis zehn bei sieben"
- **THEN** the score is 7

#### Scenario: Range
- **WHEN** the quote is "sieben bis acht"
- **THEN** the score is empty

### Requirement: Extraction status stored
The dictation test SHALL store and export whether extraction was ok, skipped, or failed, and SHALL store the proposed value, proposed quote, and dropped flag for each field the model returned.

#### Scenario: Skipped model
- **WHEN** the model is not available
- **THEN** the saved trial's extraction status is skipped and the detail names that readiness

#### Scenario: Failed model
- **WHEN** extraction throws
- **THEN** the saved trial's extraction status is failed and the transcript remains

### Requirement: Computed field match
For a test-set trial, the app SHALL compute one match state per anamnesis field. The states SHALL be `match`, `mismatch`, `expected-empty-ok`, `missing`, `unexpected-value`, and `overlong`. Text SHALL use canonical tokens and one German ending fold, and SHALL become `overlong` after more than two extra tokens. Pain SHALL follow the spoken pain expectation. A manual correction SHALL NOT change the state, and the app SHALL NOT offer accept-all.

#### Scenario: Expected tokens inside the extraction
- **WHEN** the expected text is "stechenden Nackenschmerzen" and the extracted text is "stechenden Nackenschmerzen links"
- **THEN** the state is `match`

#### Scenario: Mismatch
- **WHEN** the expected text is "Umzug" and the extracted text is "Sturz"
- **THEN** the state is `mismatch`

#### Scenario: Extraction inside the expected tokens
- **WHEN** the expected text is "links (Nacken)" and the extracted text is "links"
- **THEN** the state is `match`

#### Scenario: Expected excerpt inside a longer extraction
- **WHEN** the expected text is "links" and the extracted text is "links (Nacken)"
- **THEN** the state is `match`

#### Scenario: Number words
- **WHEN** the expected text is "seit fünf Tagen" and the extracted text is "seit 5 Tagen"
- **THEN** the state is `match`

#### Scenario: Umlauts
- **WHEN** the expected text is "Lendenwirbelsäule" and the extracted text is "lendenwirbelsaule"
- **THEN** the state is `match`

#### Scenario: Empty expected stays empty
- **WHEN** the expected slot is empty and the extracted value is empty
- **THEN** the state is `expected-empty-ok`

#### Scenario: Unexpected value
- **WHEN** the expected slot is empty and the extracted value is "Wärme"
- **THEN** the state is `unexpected-value`

#### Scenario: Missing value
- **WHEN** the expected text is "Umzug" and the extracted value is empty
- **THEN** the state is `missing`

#### Scenario: Pain integer match
- **WHEN** the expected pain intensity is 7 and the extracted value is "7"
- **THEN** the state is `match`

#### Scenario: Pain number word
- **WHEN** the expected pain intensity is 7 and the extracted value is "sieben"
- **THEN** the state is `match`

#### Scenario: Pain integer mismatch
- **WHEN** the expected pain intensity is 7 and the extracted value is "8"
- **THEN** the state is `mismatch`

#### Scenario: Pain missing
- **WHEN** the expected pain intensity is 7 and the extracted value is empty
- **THEN** the state is `missing`

#### Scenario: Unexpected pain
- **WHEN** the expected pain intensity is empty and the extracted value is "4"
- **THEN** the state is `unexpected-value`

### Requirement: Soll and Ist on the result
The test-set result SHALL show, for each of the eight fields, the expected value, the extracted value, and the computed match state. It SHALL show the extraction status `ok`, `skipped`, or `failed`, and the extraction detail, including when the status is `ok`. The result SHALL NOT show a diagnosis, red-flag, safety, or treatment field.

#### Scenario: Status visible
- **WHEN** a test-set extraction finishes with status `ok` and an empty detail
- **THEN** the result shows `ok` and the empty detail, and shows Soll and Ist for every field

#### Scenario: Failed extraction
- **WHEN** a test-set extraction finishes with status `failed` and a detail
- **THEN** the result shows `failed` and that detail

### Requirement: Match states stored and exported
The saved trial SHALL store the eight computed match states. The CSV SHALL include one match column per anamnesis field. A free-dictation trial SHALL store and export those match cells empty.

#### Scenario: Export states
- **WHEN** a test-set trial whose chief-complaint state is `match` is exported
- **THEN** the CSV contains that sentence id and `match` in the chief-complaint match column

#### Scenario: Free dictation has no computed match
- **WHEN** a free-dictation trial is exported
- **THEN** every match column for that row is empty

### Requirement: Extraction spike variants
The extraction spike SHALL run every bundled sentence through variant A (`current`) and variant B (`improved`) without the microphone, and only when the channel is `internal`. Variant B SHALL add the locale line, field lines, three fictional examples, and greedy sampling at temperature 0. Variant B SHALL contain none of the 12 baseline sentences.

#### Scenario: Prompt split
- **WHEN** the instructions for variant B are built
- **THEN** they contain `The person's locale is de_DE.` and they do not contain `stechenden Nackenschmerzen`, and the variant A instructions contain neither the locale line nor that phrase

#### Scenario: Greedy options
- **WHEN** the generation options for variant B are built
- **THEN** the sampling mode is greedy and the temperature is 0
- **WHEN** the generation options for variant A are built
- **THEN** sampling mode and temperature are unset

### Requirement: Raw output before the span guard
For each sentence and variant, the spike SHALL record the model value before SpanGuard, the value after SpanGuard, the C02e match state, the model readiness, and the latency. A summary SHALL count matches on expected non-empty fields and SHALL count values SpanGuard dropped. If the model is unavailable, the spike SHALL show that readiness and SHALL NOT crash.

#### Scenario: Unavailable model
- **WHEN** readiness is not available
- **THEN** the report has 40 rows, the model complete function is not called, every row names that readiness, and the match count is 0

#### Scenario: Summary
- **WHEN** one cohort of a variant has two matches on expected non-empty fields and SpanGuard dropped one value
- **THEN** that cohort summary is 2 matches, that cohort's non-empty field count, and 1 drop

### Requirement: Distribution channel mapping
The app SHALL resolve one `DistributionChannel` from StoreKit `AppTransaction.shared` and SHALL keep that channel for the rest of the launch. A verified `.sandbox` or `.xcode` environment SHALL be `internal`. A verified `.production` environment SHALL be `hidden`. A thrown read, an unverified transaction, or an unknown environment SHALL be `hidden`.

#### Scenario: Sandbox is internal
- **WHEN** the verified app transaction environment is sandbox
- **THEN** the channel is `internal`

#### Scenario: Xcode is internal
- **WHEN** the verified app transaction environment is xcode
- **THEN** the channel is `internal`

#### Scenario: Production is hidden
- **WHEN** the verified app transaction environment is production
- **THEN** the channel is `hidden`

#### Scenario: Failed verification is hidden
- **WHEN** `AppTransaction.shared` throws or the transaction is unverified
- **THEN** the channel is `hidden`

### Requirement: Spike follows the distribution channel
The extraction spike and the previous-prompt control SHALL be reachable only when `DistributionChannel` is `internal`. When the channel is `hidden`, dictation SHALL use variant B.

#### Scenario: Internal channel shows the spike
- **WHEN** the channel is `internal`
- **THEN** the spike runner is reachable

#### Scenario: Hidden channel hides the spike
- **WHEN** the channel is `hidden`
- **THEN** the spike runner is absent

#### Scenario: Hidden channel keeps variant B
- **WHEN** the channel is `hidden` and the previous-prompt flag is on
- **THEN** dictation uses variant B

#### Scenario: Internal previous prompt selects variant A
- **WHEN** the channel is `internal` and the previous-prompt flag is on
- **THEN** dictation uses variant A

### Requirement: Debug launch override
A DEBUG build SHALL accept a launch argument that sets the channel to `internal` or `hidden` before the first frame and SHALL skip `AppTransaction.shared` in that case. A Release build SHALL ignore that argument.

#### Scenario: UI test forces the channel
- **WHEN** a DEBUG build launches with the internal test argument
- **THEN** the spike runner is reachable without a StoreKit read
- **WHEN** a DEBUG build launches with the hidden test argument
- **THEN** the spike runner is absent

### Requirement: Production prompt is variant B
Dictation SHALL use variant B unless the channel is `internal` and the previous-prompt control is on. That control SHALL default to off and SHALL be reachable only from the internal spike. Variant A SHALL keep its previous instructions and required schema.

#### Scenario: Hidden channel
- **WHEN** the channel is `hidden` and the previous-prompt flag is on
- **THEN** dictation uses variant B

#### Scenario: Internal default
- **WHEN** the channel is `internal` and the previous-prompt flag is off
- **THEN** dictation uses variant B

#### Scenario: Internal previous prompt
- **WHEN** the channel is `internal` and the previous-prompt flag is on
- **THEN** dictation uses variant A

#### Scenario: Field lines and unseen sentences
- **WHEN** the variant B instructions are built
- **THEN** they contain a time-only line, an event-only line, a body-region line, a quality-word line that names `stechend`, `ziehend`, and `dumpf`, and they contain none of the 12 test-set sentences

### Requirement: Overlong extraction
A text extraction that contains the expected tokens SHALL be `match` only when it has at most two more tokens than the expected text. Otherwise it SHALL be `overlong`. Pain intensity SHALL follow the spoken pain expectation. The summary SHALL count `match` only. The UI and the CSV SHALL show `overlong`.

#### Scenario: Short frame
- **WHEN** the expected text is `Wärme` and the extracted text is `Linderung durch Wärme`
- **THEN** the state is `match`

#### Scenario: Three extra tokens
- **WHEN** the expected text is `Leistenschmerz rechts` and the extracted text is `Leistenschmerz rechts seit sechs Wochen`
- **THEN** the state is `overlong`

#### Scenario: Full sentence
- **WHEN** the expected text is `dumpfe Kopfschmerzen` and the extracted text is sentence 02
- **THEN** the state is `overlong`

#### Scenario: Shorter extraction
- **WHEN** the expected text is `links (Nacken)` and the extracted text is `links`
- **THEN** the state is `match`

#### Scenario: Pain integers
- **WHEN** the expected pain intensity is 7 and the extracted value is `7`
- **THEN** the state is `match`

### Requirement: Matcher uses the SpanGuard ending fold
Text grading SHALL compare the Soll and the Ist after `TranscriptText` canonical tokens and one call to `GermanInflection.stem` per token. The ending list SHALL stay in `GermanInflection`. Pain intensity SHALL follow the spoken pain expectation. A text Ist that contains the folded Soll SHALL be `match` when it has at most two more tokens than the Soll, and `overlong` otherwise. A shorter Ist whose folded tokens sit inside the Soll SHALL be `match`.

#### Scenario: Character inflection
- **WHEN** the Soll is `stechenden`, `dumpfe`, or `pochende` and the Ist is `stechend`, `dumpf`, or `pochend` in that pair
- **THEN** each state is `match`

#### Scenario: Case and punctuation
- **WHEN** the Soll is `Ziehende` and the Ist is `ziehend`
- **THEN** the state is `match`

#### Scenario: Overlong still fails the length check
- **WHEN** the Soll is `vor zehn Tagen` and the Ist is `seit einem Laufwettkampf vor zehn Tagen`
- **THEN** the state is `overlong`

### Requirement: Variant B localisation
Variant B instructions SHALL define localisation as the body region named in the sentence, including a region that is only part of a compound, plus the side when the speaker states one. The instructions SHALL forbid a region the sentence does not name.

#### Scenario: Compound region
- **WHEN** the variant B instructions are built
- **THEN** they say a temple headache names the temple and that a region may be part of a compound word

### Requirement: Variant B time and event
Variant B instructions SHALL define since-when as only the time span or onset time. They SHALL define trigger as the event that started the complaint, including an event inside a `seit` phrase.

#### Scenario: Time span and event
- **WHEN** the variant B instructions are built
- **THEN** they keep the time span out of the event and keep an event that sits inside a `seit` phrase on trigger

### Requirement: Variant B character
Variant B instructions SHALL define character as quality words only. They SHALL exclude `schlimmer` and `besser`. The examples SHALL be fictional and SHALL NOT be any of the 12 test-set sentences. The optional generation guides SHALL state the same split of time, event, region, and quality.

#### Scenario: Quality words
- **WHEN** the variant B instructions are built
- **THEN** they name `stechend`, `ziehend`, and `dumpf`, they exclude `schlimmer` and `besser`, and they contain none of the 12 test-set sentences

### Requirement: Compound region prefix
SpanGuard SHALL keep a localisation value when that value is a strict prefix of at least 5 characters of a compound token in the transcript, using the existing `GermanInflection` prefix rule.

#### Scenario: Temple fragment
- **WHEN** the transcript contains `Schläfenkopfschmerzen` and the localisation value is `Schläfe`
- **THEN** the guard keeps the value

### Requirement: Out-of-range pain stays visible
A pain value outside 0...10 SHALL be stored and shown as needing correction. The prompt sentinel -1 still means that no score was stated, and that sentinel SHALL NOT appear as a pain value. Any other integer outside 0...10 SHALL remain visible.

#### Scenario: Score 12
- **WHEN** extraction returns the pain score 12
- **THEN** the kept pain field stays empty, the proposal stores 12, and the appointment pain field shows 12 with a correction prompt

### Requirement: Prefill empty fields and offer on typed fields
`AppointmentAnamnesis.prefill` SHALL write a kept proposal into an empty field and mark that field dictated. It SHALL NOT change a non-empty field's text. When the proposal differs from the current text, it SHALL store the proposal as an offer. A second dictation SHALL append a transcript and SHALL NOT concatenate field text.

#### Scenario: Empty fields
- **WHEN** prefill runs on empty fields with a kept extraction
- **THEN** those fields contain the proposal and sit in `dictated`

#### Scenario: Typed field
- **WHEN** chief complaint already has text and the proposal differs
- **THEN** the typed text stays, the proposal is in `offers`, and accept writes it while dismiss removes it

#### Scenario: Second dictation
- **WHEN** the osteopath dictates again onto a non-empty field
- **THEN** a second transcript is stored and the field text is not replaced

### Requirement: Edit and confirm clear dictated
Edit SHALL write the text and remove the field from `dictated` and `offers`. Confirm SHALL remove the field from `dictated` and keep the text. Accept SHALL write the offer, remove it, and insert `dictated`. Dismiss SHALL remove the offer only. The follow-up update field SHALL have the same four operations.

#### Scenario: Edit after prefill
- **WHEN** the osteopath edits a dictated field
- **THEN** the dictated caption is gone and the new text is stored

### Requirement: Follow-up transcript goes to update since last
On a follow-up, prefill SHALL apply the empty or non-empty rule to `updateSinceLast` using the transcript. It SHALL NOT write `priorAnamnesisJSON`. The eight fields still follow the field rules. A first visit SHALL NOT write `updateSinceLast`.

#### Scenario: Follow-up
- **WHEN** `followUp` is true and `updateSinceLast` is empty
- **THEN** the transcript fills `updateSinceLast` and `priorAnamnesisJSON` is unchanged

### Requirement: Nil outcome appends transcript only
When the model is unavailable or extraction fails, prefill SHALL append the transcript and SHALL NOT change fields, dictated, offers, `updateSinceLast`, or `updateOffer`.

#### Scenario: Model unavailable
- **WHEN** `outcome` is nil
- **THEN** the transcript list grows by one and the fields stay as they were

### Requirement: Out-of-range pain stays a proposal
An out-of-range pain value that `PainEntry` marks `.needsCorrection` SHALL still fill an empty pain field. Dropped non-pain proposals SHALL be ignored.

#### Scenario: Score 12
- **WHEN** extraction proposes pain `12` on an empty pain field
- **THEN** the pain field shows `12` as needing correction

### Requirement: Split spike score
The spike screen and the CSV summary SHALL show a baseline score, a practice score, and a total for each variant. A field SHALL enter a score only when its Soll is non-empty, and it SHALL pass only when the state is `match`.

#### Scenario: Field counts
- **WHEN** the spike runs every bundled sentence
- **THEN** the baseline field count is 70, the practice field count is 55, and the total field count is 125

#### Scenario: Empty Soll stays outside
- **WHEN** a field's Soll is empty
- **THEN** that field does not change the pass count or the field count

#### Scenario: CSV rows
- **WHEN** the report is exported
- **THEN** the CSV contains one summary row for baseline, one for practice, and one for total, for each variant

### Requirement: Spoken pain expectation
Pain grading SHALL parse the Soll and the Ist with `ExpectedPain.parse`. A single number word or digit SHALL be a score. Two numbers separated by `bis` SHALL be a range. A range Soll SHALL match a score inside the range and SHALL match the same range. It SHALL NOT match a score outside the range or a different range.

#### Scenario: Word and digit
- **WHEN** the Soll score is 7 and the Ist is `sieben` or `7`
- **THEN** the state is `match`

#### Scenario: Range endpoints
- **WHEN** the Soll is the range 5 through 6 and the Ist is `5`, `sechs`, or `so fünf bis sechs`
- **THEN** the state is `match`

#### Scenario: Outside the range
- **WHEN** the Soll is the range 5 through 6 and the Ist is `7` or `vier bis acht`
- **THEN** the state is `mismatch`

### Requirement: Inflection fold on a region Soll
Text grading SHALL keep the existing `GermanInflection.stem` fold. An inflected region SHALL match the citation form when the folded tokens match within the existing extra-token allowance.

#### Scenario: Lendenregion
- **WHEN** the localisation Soll is `rechte Lendenregion` and the Ist is `rechten Lendenregion` or `in der rechten Lendenregion`
- **THEN** the state is `match`

### Requirement: Spike runs current and improved
The internal spike SHALL run `current` and `improved` only. Production dictation SHALL use `.improved` unless the internal previous-prompt toggle selects `.current`. `OnDeviceExtractor` SHALL default to `.improved`.

#### Scenario: Runner variants
- **WHEN** `SpikeRunner.run` finishes for the bundled sentences
- **THEN** every row variant is `current` or `improved`

#### Scenario: Extractor stays on B
- **WHEN** `OnDeviceExtractor` is constructed with its default variant
- **THEN** that variant is `.improved`

### Requirement: Spike CSV summary and metric rows
The CSV SHALL keep `summary,<cohort>,<variant>,<passes>,<fields>,<dropped>` for `baseline`, `practice`, and `total`, for each variant that has rows. After those rows it SHALL emit mean latency, p95 latency, and peak footprint for each variant that ran. It SHALL NOT emit a load-time row. `SpikeScore.summarize` SHALL omit a variant that has no rows.

#### Scenario: Improved metrics
- **WHEN** five `improved` sentence latencies are 1, 2, 3, 4, and 5 seconds and the peak footprint is 1234 bytes
- **THEN** the CSV contains mean `3.000`, p95 `5.000`, and peak `1234` for `improved`, and the CSV does not contain `loadSeconds`

#### Scenario: Unrun variant is absent
- **WHEN** a report has rows for `improved` only
- **THEN** the CSV has no `summary,baseline,current,` row

### Requirement: Mean, p95, and peak footprint
Mean latency SHALL be the arithmetic mean of the per-sentence durations. p95 SHALL sort those durations ascending and use index `max(0, Int((Double(count) * 0.95).rounded(.up)) - 1)`. Peak footprint SHALL be the max `phys_footprint` from `task_info` `TASK_VM_INFO` sampled around the run, or 0 when `task_info` fails.

#### Scenario: Five samples
- **WHEN** the durations are 1, 2, 3, 4, and 5 seconds
- **THEN** the mean is 3 seconds and p95 is 5 seconds

#### Scenario: task_info failure
- **WHEN** `task_info` fails
- **THEN** the peak footprint is 0

### Requirement: Variant B normalizes before the guard
Variant B SHALL normalize model output before SpanGuard. Variant A SHALL NOT run that normalization. Dictation SHALL still use variant B. The normalizer SHALL run only after the model returns. A kept text value SHALL be a contiguous window of the transcript. Variant A instructions and the required schema SHALL stay unchanged.

#### Scenario: Placeholder on A and B
- **WHEN** the model returns trigger `keine Angabe` and that phrase is not in the transcript
- **THEN** variant A drops it and counts the drop, and variant B stores an empty trigger and does not count a drop

#### Scenario: Article ending
- **WHEN** the transcript contains `einem Sturz beim Skifahren` and variant B returns `ein Sturz beim Skifahren`
- **THEN** variant B keeps `Sturz beim Skifahren` and does not count a drop

#### Scenario: Variant A keeps the strict guard
- **WHEN** the same `ein` value is passed to variant A
- **THEN** variant A drops it and counts the drop

#### Scenario: Hallucination still drops
- **WHEN** variant B returns a complaint the transcript does not contain
- **THEN** SpanGuard drops it and counts the drop

### Requirement: Empty means an empty string
Variant B SHALL treat a whole-field placeholder as empty and SHALL NOT count that clear as a drop. The placeholder list SHALL include `keine Angabe`, `nicht angegeben`, `unbekannt`, and `unklar`, in any case.

#### Scenario: Placeholder cause
- **WHEN** trigger is `keine Angabe` and aggravating is `Stress im Büro` after the word `Auslöser`
- **THEN** trigger is `Stress im Büro`, aggravating is empty, and the drop count does not increase

### Requirement: since-when is only the time
Variant B SHALL keep the rightmost time span in since-when. Words after the last `nein` SHALL replace the earlier wording. A since-when value with no time word and no leading `seit`, `vor`, or `ab` SHALL be cleared. That event SHALL move to trigger when trigger is empty.

#### Scenario: No time stated
- **WHEN** since-when is `nach intensivem Rudertraining` and trigger is empty
- **THEN** since-when is empty and trigger is `intensivem Rudertraining`

#### Scenario: Time inside a longer since-when
- **WHEN** since-when is `seit einem Laufwettkampf vor zehn Tagen`
- **THEN** since-when is `vor zehn Tagen`

#### Scenario: Spoken correction
- **WHEN** since-when is `seit zwei, nein drei Wochen`
- **THEN** since-when is `drei Wochen`

### Requirement: Trigger is the shortest cause
Variant B SHALL drop leading function words and a trailing time span from trigger. Trigger SHALL be cleared when it is only a time span, when its content words equal the since-when content words, or when it repeats the aggravating value. An activity immediately after `beim` or `schlimmer` SHALL move to aggravating unless `nach`, `seit`, or `Auslöser` is in the previous four tokens. An aggravating value immediately after `Auslöser` SHALL move to an empty trigger.

#### Scenario: Time is not a second trigger
- **WHEN** since-when is `seit vier Tagen` and trigger is `seit vier Tagen`
- **THEN** trigger is empty

#### Scenario: The time phrase is not also the cause
- **WHEN** since-when is `seit dem Gartenfest` and trigger is `dem Gartenfest`
- **THEN** trigger is empty and since-when stays `seit dem Gartenfest`

#### Scenario: Shortest cause
- **WHEN** trigger is `dem Umzug letzten Monat` and since-when is `seit dem Umzug letzten Monat`
- **THEN** trigger is `Umzug`

#### Scenario: Leading function words
- **WHEN** trigger is `nach einer langen Busfahrt`
- **THEN** trigger is `langen Busfahrt`

#### Scenario: Chewing is aggravating
- **WHEN** trigger is `Kauen` and the transcript has `beim Kauen`
- **THEN** trigger is empty and aggravating is `Kauen`

### Requirement: Localisation stays a region
Variant B SHALL drop a `*schmerz` token from localisation when another token remains. A localisation that is only a side the transcript does not contain SHALL be cleared and SHALL NOT count as a drop. A spoken side alone SHALL be replaced by an adjacent region prefix of at least 5 letters, or by the region named in the complaint when that region is in the transcript.

#### Scenario: Complaint is not the place
- **WHEN** localisation is `Knieschmerz links medial`
- **THEN** localisation is `links medial`

#### Scenario: Clipped compound
- **WHEN** localisation is `Nacke links` and the transcript contains `Nackenschmerzen links`
- **THEN** localisation is `Nacken` and the drop count does not increase

#### Scenario: Side without the region
- **WHEN** localisation is `links` and the complaint contains `Nacken`
- **THEN** localisation is `Nacken`

#### Scenario: Invented side
- **WHEN** localisation is `Rechts` and the transcript does not contain that side
- **THEN** localisation is empty and the drop count does not increase

#### Scenario: Spoken side stays
- **WHEN** localisation is `rechts` and the transcript contains `Iliosakralgelenk rechts` and the complaint is empty
- **THEN** localisation stays `rechts`

### Requirement: Quality word and pain range
An empty character SHALL take the first spoken quality word in the transcript. The quality words SHALL be `stechend`, `ziehend`, `dumpf`, `pochend`, `brennend`, `Spannungsgefühl`, `Druck`, and `Ziehen`. An empty pain score SHALL take the lower endpoint of the only spoken `bis` range from 0 to 10, ignoring a scale from 0 or 1 to 10. SpanGuard SHALL keep either endpoint of such a range.

#### Scenario: Quality word
- **WHEN** character is empty and the transcript contains `pochender`, `brennende`, `Brennende`, or `Spannungsgefühl`
- **THEN** character is that spoken word

#### Scenario: Pain range
- **WHEN** pain is empty and the transcript contains `fünf bis sechs`
- **THEN** pain is 5 and the quote is that range

### Requirement: Aggravating stops at the verb
Variant B SHALL cut aggravating before `verschlimmert` when the words before that verb are a contiguous window of the transcript.

#### Scenario: Repeated region
- **WHEN** aggravating is `Greifen verschlimmert den Ellenbogen`
- **THEN** aggravating is `Greifen`

### Requirement: Negation stays in its clause
A `kein` or `keine` SHALL negate an aggravating value only when it is in the same clause. A comma, period, semicolon, colon, question mark, or exclamation mark SHALL end the clause. A value that itself starts with `kein` or `keine` SHALL still be dropped.

#### Scenario: Same clause
- **WHEN** the transcript is `keine Schmerzen beim Bücken` and aggravating is `beim Bücken`
- **THEN** the guard drops aggravating

#### Scenario: Next clause
- **WHEN** the transcript contains `kein Auslöser bekannt, schlimmer barfuß` and aggravating is `schlimmer barfuß`
- **THEN** the guard keeps `schlimmer barfuß`
