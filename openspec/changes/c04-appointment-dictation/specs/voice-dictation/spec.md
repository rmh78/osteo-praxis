# Spec Delta

## ADDED Requirements

### Requirement: Appointment dictation on the anamnesis step
The appointment anamnesis step SHALL offer Record and Stop on this iPad. Dictation SHALL use the shared on-device engine. The appointment SHALL store transcripts as text and SHALL NOT store audio.

#### Scenario: Record and stop
- **WHEN** the osteopath starts recording on a new appointment and then stops
- **THEN** the trimmed transcript is appended to the appointment transcripts and the audio file is gone

#### Scenario: Identifiers
- **WHEN** the anamnesis step is on screen
- **THEN** Record uses `appointment.dictate`, Stop uses `appointment.dictate.stop`, and the recording state uses `appointment.dictation.recording`

### Requirement: Shared recording engine
Start, stop, transcribe, extract, and delete-after-recognition SHALL run through `DictationEngine`. `DictationSession` SHALL keep test-set navigation, ratings, and `TrialDraft`.

#### Scenario: Test session interruption
- **WHEN** an interruption begins while the dictation test is recording
- **THEN** the session cancels and deletes the file without a transcript

#### Scenario: Appointment interruption
- **WHEN** an interruption begins while appointment dictation is recording
- **THEN** the engine transcribes the file captured so far, appends that transcript, and deletes the audio

#### Scenario: Cancel
- **WHEN** the osteopath cancels appointment dictation
- **THEN** the audio is deleted and no transcript is appended

### Requirement: Model unavailable still keeps the transcript
When the on-device model cannot extract, appointment dictation SHALL still return the transcript and a nil outcome. The appointment SHALL show the existing model availability messages and SHALL leave the fields for manual entry.

#### Scenario: Apple Intelligence off
- **WHEN** launch includes `-uiTestModelUnavailable`
- **THEN** speech stays ready, the model is off, recording still works, the transcript is stored, and the eight fields are unchanged by extraction

#### Scenario: Dictation-test unavailable flag
- **WHEN** launch includes `-uiTestUnavailable`
- **THEN** the dictation test still treats speech as not downloaded and the model as off

### Requirement: Microphone denied on the appointment
When the microphone is not allowed, the appointment SHALL show `failure.microphoneDenied` with identifier `appointment.microphoneDenied` and a Settings button `appointment.openSettings`.

#### Scenario: Open Settings
- **WHEN** microphone permission is denied
- **THEN** the Settings button opens the system settings URL
