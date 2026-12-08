# Spec Delta

## MODIFIED Requirements

### Requirement: Dictation per section
Each step section SHALL have a mic button; live (volatile) text SHALL appear while speaking and finalized text SHALL be appended to the section transcript. Audio SHALL be deleted after recognition. The app SHALL NOT offer a control that keeps the recording.

#### Scenario: Audio deleted
- **WHEN** a dictation is finalized
- **THEN** no audio file SHALL remain in the container (unit test)

## ADDED Requirements

### Requirement: Dictation test recording lifecycle
The dictation test SHALL record one file at a time, SHALL delete that file after transcription, cancel, or an audio interruption, and SHALL delete leftover `dictation-*.caf` files at launch.

#### Scenario: Second start
- **WHEN** a second record request arrives while permission is still pending
- **THEN** only one recording file exists

#### Scenario: Cancel
- **WHEN** the osteopath cancels during recording
- **THEN** the recording file is gone and the phase is idle

#### Scenario: Launch sweep
- **WHEN** the app launches and a previous `dictation-*.caf` is still in the recordings folder
- **THEN** that file is deleted and unrelated files in the folder remain

### Requirement: Empty recognition
The dictation test SHALL NOT call extraction when recognition returns no words.

#### Scenario: Silence
- **WHEN** transcription returns an empty string
- **THEN** the test shows that nothing was recognized and extraction is not called
