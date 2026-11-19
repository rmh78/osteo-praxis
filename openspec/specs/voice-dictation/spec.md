# voice-dictation Specification

## Purpose
Capture dictation per documentation section with on-device speech recognition only, deleting audio after recognition by default.

## Requirements

### Requirement: On-device transcription only
Dictation SHALL use `SpeechAnalyzer` with `SpeechTranscriber` running on device for locale de-DE (en-US optional).
The app SHALL NOT use `SFSpeechRecognizer` server mode or any network speech service.

#### Scenario: Locale not available
- **WHEN** `SpeechTranscriber.supportedLocales` does not contain de-DE or assets are not installed
- **THEN** the mic button SHALL show "Diktat nicht verfügbar" with reason, offer asset download (model only, no
  patient data), and manual entry SHALL remain fully usable

### Requirement: Dictation per section
Each step section SHALL have a mic button; live (volatile) text SHALL appear while speaking and finalized text
SHALL be appended to the section transcript. Audio SHALL be kept only until finalization, then deleted, unless
"keep audio" is enabled (default off).

#### Scenario: Audio deleted
- **WHEN** a dictation is finalized with "keep audio" off
- **THEN** no audio file SHALL remain in the container (unit test)

### Requirement: Latency
On iPad Air M3, finalized text SHALL lag speech by ≤ 2 s (p90) for de-DE.

#### Scenario: Latency measurement
- **WHEN** the spike's 20 synthetic dictations are played
- **THEN** p90 finalization lag SHALL be ≤ 2 s

### Requirement: Custom vocabulary
The app SHALL feed the user's catalogs (tests, techniques, patterns) as contextual strings/vocabulary where the API
supports it, to improve recognition of terms like "Glenard", "FRS", "HVT".

#### Scenario: Term recognition
- **WHEN** the spike dictations are transcribed
- **THEN** domain-term word accuracy SHALL be reported separately (target ≥ 90 %)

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
The dictation test SHALL delete the recording after transcription. The app SHALL NOT offer a keep-audio control. The trial CSV SHALL NOT contain an audioKept column.

#### Scenario: Default deletion
- **WHEN** transcription finishes
- **THEN** the recording file is gone

#### Scenario: No audioKept column
- **WHEN** the osteopath exports the trials
- **THEN** the CSV header has no audioKept column

### Requirement: Trial timings
Each saved trial SHALL store recording duration, transcription time, extraction time, rating time, and the right, wrong, and missing counts.

#### Scenario: Export
- **WHEN** the osteopath exports the trials
- **THEN** the CSV contains those timings and counts for every saved trial
