# Proposal

## Why

The on-device quality bar is variant B at 63/70 or better, with at most one SpanGuard drop, on the iPad. That 70 counts non-empty Soll fields in the original 12 sentences. Those sentences are clean. The practice cohort's dictation includes fillers, mid-sentence corrections, more than one complaint, negations, inflected regions, spoken pain, ranges, and colloquial time. A bar that never sees those cases does not measure the extraction those sessions will produce. Adding the new sentences into the same fraction would also make 63/70 incomparable.

## What Changes

- Add eight fictional German dictations, ids `13` through `20`, cohort `practice`, with an expected slot for every anamnesis field.
- Keep ids `01` through `12` as cohort `baseline`. Their non-empty Soll count stays 70.
- Score each variant three times. Baseline is matches over those 70 fields. The practice score and the total use the same rule on their own non-empty fields. The spike screen and the CSV summary rows show all three.
- Parse a spoken pain value as one score or as a `bis` range. A range Soll matches either endpoint or the same range.
- Leave the extraction prompts unchanged.
- Keep the test-set list and the spike behind `DistributionChannel.internal`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `voice-dictation`: The bundled test set adds eight practice sentences. The channel gate is unchanged.
- `ai-structuring`: The spike summary reports baseline, practice, and total. Pain grading accepts a spoken range.
- `localization`: The cohort labels, the drop label, and the summary heading exist in German and English.

## Impact

- This change does not touch the MDR boundary. The new sentences are fictional documentation fixtures. The app still does not diagnose, raise a red flag, or suggest treatment.
- Speech and extraction stay on device. The sentences are compiled into the app.
- The baseline denominator stays 70, so a later device run can be compared with the 63/70 bar. An unexpected value on an empty Soll stays outside that fraction, as it did when the bar was defined. The row still shows `unexpected-value`.
- No network calls.
