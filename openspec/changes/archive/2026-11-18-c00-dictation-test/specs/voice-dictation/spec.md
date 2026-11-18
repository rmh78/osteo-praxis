# Spec Delta

## ADDED Requirements

### Requirement: Dictation test recording
The dictation test SHALL record on this iPad, transcribe with the on-device German speech model, and offer English. It SHALL NOT send the recording to a server.

#### Scenario: German recording
- **WHEN** the osteopath records a test dictation in German
- **THEN** the app shows an on-device transcript

#### Scenario: English locale
- **WHEN** the osteopath selects English
- **THEN** the app uses the English on-device speech model for the next recording

### Requirement: Speech asset message
When the speech model for the selected language is not on the iPad, the dictation test SHALL show the reason in German or English and SHALL offer to download that model only.

#### Scenario: Model not downloaded
- **WHEN** the selected speech model is not downloaded
- **THEN** recording is unavailable, the not-downloaded message is visible, and a download control is visible

### Requirement: Recording deleted after transcription
The dictation test SHALL delete the recording after transcription. A keep-audio control SHALL default to off and SHALL be required to retain the file.

#### Scenario: Default deletion
- **WHEN** transcription finishes and keep-audio is off
- **THEN** the recording file is gone

#### Scenario: Keep for debugging
- **WHEN** keep-audio is on and transcription finishes
- **THEN** the recording file remains and uses complete file protection

### Requirement: Trial timings
Each saved trial SHALL store recording duration, transcription time, extraction time, rating time, and the right, wrong, and missing counts.

#### Scenario: Export
- **WHEN** the osteopath exports the trials
- **THEN** the CSV contains those timings and counts for every saved trial
