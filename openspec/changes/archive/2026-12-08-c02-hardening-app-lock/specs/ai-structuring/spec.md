# Spec Delta

## ADDED Requirements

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
