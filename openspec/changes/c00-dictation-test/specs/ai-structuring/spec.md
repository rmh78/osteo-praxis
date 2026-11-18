# Spec Delta

## ADDED Requirements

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
