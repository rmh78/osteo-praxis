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
The AI SHALL only map content that was dictated to fields. It SHALL NOT add, infer, complete, weight, rank or
suggest diagnoses, red flags, safety answers, tests or treatments, and SHALL NOT fill the safety checklist.
Every extracted value SHALL carry a source span (character range) into the transcript; values whose span does
not contain the value (normalized) SHALL be discarded before display.

#### Scenario: Hallucination guard
- **WHEN** the model returns a value not supported by the transcript span
- **THEN** the value SHALL be dropped and counted in a local, non-identifying metric

#### Scenario: No inference
- **WHEN** the dictation says "Schmerz LWS seit drei Wochen, nachts schlimmer"
- **THEN** extracted fields MAY be region=LWS, duration=3 weeks, factor="nachts schlimmer"; the app SHALL NOT tick
  "night pain" in the safety checklist or propose any diagnosis

### Requirement: Review per field
Extracted values SHALL be shown as proposals, each with its highlighted source span, with accept / reject / edit
per field. Nothing SHALL be written to the case before acceptance.

#### Scenario: Accept
- **WHEN** the user taps accept on a proposal
- **THEN** the value SHALL be stored with origin = dictation and the source span reference

### Requirement: No blind accept-all
A bulk "Alle übernehmen / Accept all" action SHALL be disabled until every proposal in the sheet has been
viewed (scrolled fully into view or opened). Its label SHALL show progress, e.g. "3 / 5 angesehen / viewed".

#### Scenario: Disabled until viewed
- **WHEN** the review sheet shows 5 proposals and the user has viewed 3
- **THEN** "Accept all" SHALL be disabled and show "3 / 5 angesehen"

#### Scenario: Enabled after viewing
- **WHEN** the user has viewed all 5 proposals
- **THEN** "Accept all" SHALL become enabled and accept only proposals not yet rejected

### Requirement: Quality targets
The extraction SHALL meet these targets on the synthetic test set (≥ 20 dictations, gold annotation) on iPad Air M3: per-field precision ≥ 0.90,
recall ≥ 0.75, unsupported-value rate after guard = 0, extraction latency ≤ 8 s for a 2-min dictation (p90),
median correction time < 30 s per case.

#### Scenario: Regression suite
- **WHEN** the extraction prompt or schema changes
- **THEN** the evaluation harness SHALL be rerun on device and results attached to the PR
