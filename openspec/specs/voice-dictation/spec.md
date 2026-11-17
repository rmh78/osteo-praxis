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
