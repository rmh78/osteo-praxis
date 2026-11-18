# Spec Delta

## ADDED Requirements

### Requirement: Bundled dictation test set
The dictation test SHALL include a compiled test set of exactly 12 fictional German sentences with ids `01` through `12`. The app SHALL NOT parse a markdown file to load it. Each sentence SHALL have one expected slot for each of the eight anamnesis fields. A slot SHALL be a text excerpt, an integer pain score, or empty.

#### Scenario: Resource count
- **WHEN** the bundled test set is read
- **THEN** it contains exactly 12 sentences with ids `01` through `12` and no other ids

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
