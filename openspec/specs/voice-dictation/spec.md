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

### Requirement: Dictation per section (planned)
A microphone control on every step section is planned. Finalized dictation SHALL delete its audio. The app SHALL NOT offer a control that keeps the recording. Live text while speaking, and appending finalized text to the section transcript, are part of that planned control.

#### Scenario: Audio deleted
- **WHEN** a dictation is finalized
- **THEN** no audio file SHALL remain in the container (unit test)

### Requirement: Latency (planned)
On iPad Air M3, finalized text SHALL lag speech by ≤ 2 s (p90) for de-DE.

#### Scenario: Latency measurement
- **WHEN** the spike's 20 synthetic dictations are played
- **THEN** p90 finalization lag SHALL be ≤ 2 s

### Requirement: Custom vocabulary (planned)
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

### Requirement: Bundled dictation test set
The dictation test SHALL include a compiled baseline set of exactly 12 fictional German sentences with ids `01` through `12`, plus the practice sentences named under Practice dictation cases. The app SHALL NOT parse a markdown file to load it. Each baseline sentence SHALL have one expected slot for each of the eight anamnesis fields. A slot SHALL be a text excerpt, a pain expectation, or empty.

#### Scenario: Resource count
- **WHEN** the bundled test set is read
- **THEN** the baseline cohort contains exactly the ids `01` through `12`

#### Scenario: Eight slots
- **WHEN** any bundled sentence is read
- **THEN** it exposes exactly one expected slot for each of the eight anamnesis fields, and sentence `06` has an empty since-when slot and an empty pain-intensity slot

#### Scenario: Sentence 01 slots
- **WHEN** sentence `01` is read
- **THEN** the text is "Testpatientin kommt mit stechenden Nackenschmerzen links seit fünf Tagen, Schmerz sieben von zehn." and the slots are chief complaint "stechenden Nackenschmerzen", since when "seit fünf Tagen", trigger empty, localisation "links (Nacken)", pain intensity 7, character "stechenden", aggravating factors empty, relieving factors empty

#### Scenario: Sentence 02 slots
- **WHEN** sentence `02` is read
- **THEN** the text is "Seit zwei Wochen dumpfe Kopfschmerzen im Hinterkopf, schlimmer am Bildschirm, besser an der frischen Luft." and the slots are chief complaint "dumpfe Kopfschmerzen", since when "seit zwei Wochen", trigger empty, localisation "im Hinterkopf", pain intensity empty, character "dumpfe", aggravating factors "am Bildschirm", relieving factors "an der frischen Luft"

#### Scenario: Sentence 03 slots
- **WHEN** sentence `03` is read
- **THEN** the text is "Hauptbeschwerde Schulterschmerz rechts nach einem Sturz beim Skifahren vor drei Wochen, Intensität liegt bei fünf." and the slots are chief complaint "Schulterschmerz rechts", since when "vor drei Wochen", trigger "Sturz beim Skifahren", localisation "Schulter rechts", pain intensity 5, character empty, aggravating factors empty, relieving factors empty

#### Scenario: Sentence 04 slots
- **WHEN** sentence `04` is read
- **THEN** the text is "Ziehende Schmerzen in der Lendenwirbelsäule seit dem Umzug letzten Monat, verstärkt beim Bücken und langen Sitzen, Linderung durch Wärme." and the slots are chief complaint "Ziehende Schmerzen in der Lendenwirbelsäule", since when "seit dem Umzug letzten Monat", trigger "Umzug", localisation "Lendenwirbelsäule", pain intensity empty, character "Ziehende", aggravating factors "beim Bücken und langen Sitzen", relieving factors "Wärme"

#### Scenario: Sentence 05 slots
- **WHEN** sentence `05` is read
- **THEN** the text is "Kiefergelenk links knackt und schmerzt beim Kauen, seit etwa drei Monaten, Schmerz vier von zehn." and the slots are chief complaint "Kiefergelenk links knackt und schmerzt", since when "seit etwa drei Monaten", trigger empty, localisation "Kiefergelenk links", pain intensity 4, character empty, aggravating factors "beim Kauen", relieving factors empty

#### Scenario: Sentence 06 slots
- **WHEN** sentence `06` is read
- **THEN** the text is "Brennende Schmerzen zwischen den Schulterblättern, begonnen nach intensivem Rudertraining, morgens am stärksten." and the slots are chief complaint "Brennende Schmerzen zwischen den Schulterblättern", since when empty, trigger "intensivem Rudertraining", localisation "zwischen den Schulterblättern", pain intensity empty, character "Brennende", aggravating factors "morgens", relieving factors empty

#### Scenario: Sentence 07 slots
- **WHEN** sentence `07` is read
- **THEN** the text is "Testpatient berichtet über Leistenschmerz rechts seit sechs Wochen, Intensität sechs von zehn, besser im Liegen." and the slots are chief complaint "Leistenschmerz rechts", since when "seit sechs Wochen", trigger empty, localisation "Leiste rechts", pain intensity 6, character empty, aggravating factors empty, relieving factors "im Liegen"

#### Scenario: Sentence 08 slots
- **WHEN** sentence `08` is read
- **THEN** the text is "Iliosakralgelenk rechts schmerzhaft seit der Geburt vor vier Monaten, ziehend, schlimmer beim Treppensteigen." and the slots are chief complaint "Iliosakralgelenk rechts schmerzhaft", since when "seit der Geburt vor vier Monaten", trigger "Geburt", localisation "Iliosakralgelenk rechts", pain intensity empty, character "ziehend", aggravating factors "beim Treppensteigen", relieving factors empty

#### Scenario: Sentence 09 slots
- **WHEN** sentence `09` is read
- **THEN** the text is "Seit gestern akuter Hexenschuss nach dem Anheben einer Getränkekiste, stechend, Schmerz acht von zehn, nur Seitenlage lindert." and the slots are chief complaint "akuter Hexenschuss", since when "Seit gestern", trigger "Anheben einer Getränkekiste", localisation empty, pain intensity 8, character "stechend", aggravating factors empty, relieving factors "Seitenlage"

#### Scenario: Sentence 10 slots
- **WHEN** sentence `10` is read
- **THEN** the text is "Spannungsgefühl im Oberbauch seit drei Wochen, verstärkt nach dem Essen, Besserung durch Spazierengehen." and the slots are chief complaint "Spannungsgefühl im Oberbauch", since when "seit drei Wochen", trigger empty, localisation "im Oberbauch", pain intensity empty, character "Spannungsgefühl", aggravating factors "nach dem Essen", relieving factors "Spazierengehen"

#### Scenario: Sentence 11 slots
- **WHEN** sentence `11` is read
- **THEN** the text is "Knieschmerz links medial seit einem Laufwettkampf vor zehn Tagen, Intensität drei von zehn, schlimmer beim Bergablaufen, Kühlen hilft." and the slots are chief complaint "Knieschmerz links medial", since when "vor zehn Tagen", trigger "Laufwettkampf", localisation "links medial (Knie)", pain intensity 3, character empty, aggravating factors "beim Bergablaufen", relieving factors "Kühlen"

#### Scenario: Sentence 12 slots
- **WHEN** sentence `12` is read
- **THEN** the text is "Nach der Behandlung: Patientin hatte vorher pochende Schläfenkopfschmerzen seit einer Woche, Schmerz bei sechs, Auslöser Stress im Büro, Dunkelheit lindert." and the slots are chief complaint "pochende Schläfenkopfschmerzen", since when "seit einer Woche", trigger "Stress im Büro", localisation "Schläfen", pain intensity 6, character "pochende", aggravating factors empty, relieving factors "Dunkelheit"

### Requirement: Test-set recording flow
The dictation test SHALL offer the test-set list from free dictation. Choosing a sentence SHALL show that sentence in full and the existing record control. Recording SHALL use the existing on-device transcription and on-device extraction pipeline, including the existing span guard. Free dictation SHALL remain available without a selected sentence. The test set SHALL NOT add a diagnosis, red-flag, safety, or treatment field.

#### Scenario: Open sentence 01
- **WHEN** the osteopath opens the test-set list and chooses sentence `01`
- **THEN** the recording screen shows the sentence text and the record control

#### Scenario: Free dictation
- **WHEN** the osteopath records from the free dictation screen
- **THEN** the trial has no test-sentence id

### Requirement: Test sentence stored with the trial
A saved test-set trial SHALL store the selected sentence id. A saved free-dictation trial SHALL store an empty sentence id. The CSV export SHALL include that id for every trial.

#### Scenario: Saved sentence id
- **WHEN** a trial recorded from sentence `01` is saved and exported
- **THEN** the trial and the CSV contain `01`

#### Scenario: Free dictation export
- **WHEN** a free-dictation trial is exported
- **THEN** the sentence-id cell is empty

### Requirement: Test-set screen follows the distribution channel
The test-set list SHALL be reachable from free dictation only when `DistributionChannel` is `internal`. When the channel is `hidden`, free dictation SHALL stay available and the test-set control SHALL be absent. The test-set sentences stay the bundled fictional set.

#### Scenario: Internal channel opens the list
- **WHEN** the channel is `internal` and the osteopath opens the test set
- **THEN** the test-set list is shown

#### Scenario: Hidden channel has no test-set control
- **WHEN** the channel is `hidden`
- **THEN** the test-set control is absent and free dictation remains available

### Requirement: Trial CSV omits audioKept
The trial model and the exported CSV SHALL NOT include an audioKept column. An existing on-disk store without the C03 schema mark SHALL be retired, and the trials in it SHALL be dropped because they are test data.

#### Scenario: Header
- **WHEN** the app renders a trial CSV
- **THEN** the header SHALL NOT contain audioKept

#### Scenario: Unmarked store
- **WHEN** the app opens a store file that has no schema mark
- **THEN** that file SHALL be moved aside and the new store SHALL open empty of the old trials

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

### Requirement: Practice dictation cases
The bundled test set SHALL contain the baseline sentences `01` through `12` and eight practice sentences `13` through `20`. Each practice sentence SHALL be fictional German, with invented names and events, and SHALL have one expected slot for each of the eight anamnesis fields. The app SHALL NOT parse a markdown file to load the sentences. The test-set control SHALL stay reachable only when `DistributionChannel` is `internal`.

#### Scenario: Cohort ids
- **WHEN** the bundled test set is read
- **THEN** ids `01` through `12` are the baseline cohort, ids `13` through `20` are the practice cohort, and the baseline cohort has 70 non-empty expected slots

#### Scenario: Fillers stay out of the Soll
- **WHEN** sentence `13` is read
- **THEN** the text contains `ähm` and `also`, and no expected slot contains those words

#### Scenario: Self-correction
- **WHEN** sentence `14` is read
- **THEN** the since-when Soll is `drei Wochen` and it does not contain `zwei`

#### Scenario: One complaint wins
- **WHEN** sentence `15` is read
- **THEN** the chief-complaint Soll is `Schmerzen im rechten Ellenbogen` and no expected slot contains `Knöchel` or `Winter`

#### Scenario: Negation leaves the trigger empty
- **WHEN** sentence `16` is read
- **THEN** the text contains `kein Auslöser bekannt` and the trigger slot is empty

#### Scenario: Inflected region
- **WHEN** sentence `17` is read
- **THEN** the localisation Soll is `rechte Lendenregion`

#### Scenario: Spoken score and colloquial evening
- **WHEN** sentence `18` is read
- **THEN** the since-when Soll is `seit gestern Abend`, the text states the pain as `sieben`, and the pain Soll is the score 7

#### Scenario: Spoken range
- **WHEN** sentence `19` is read
- **THEN** the text contains `so fünf bis sechs` and the pain Soll is the range 5 through 6

#### Scenario: Colloquial start
- **WHEN** sentence `20` is read
- **THEN** the since-when Soll is `seit Ostern`

#### Scenario: Hidden channel
- **WHEN** the channel is `hidden`
- **THEN** the test-set control is absent
