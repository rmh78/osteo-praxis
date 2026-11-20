# Tasks

## 1. Note and list filter

- [x] 1.1 Add `AppointmentNote` with prefill, edit, confirm, accept, and dismiss. Verify empty-field prefill, offer accept and dismiss, edit and confirm, second dictation, follow-up, model unavailable, and out-of-range pain `12`.
- [x] 1.2 Persist note columns on `Appointment` and `Patient.archivedAt`. Add `PatientListFilter` and `PatientDeletion.appointmentCount`. Do not change `StoreSchemaMark`. Verify archive visibility and the cascade-delete count.

## 2. Engine

- [x] 2.1 Extract `DictationEngine`. Keep `DictationSession` interruption as cancel. Add `AppointmentDictation` with `.keepTranscript`. Verify existing session tests and that appointment dictation deletes the audio file after recognition.

## 3. Screens

- [x] 3.1 Ship anamnesis dictation, dictated captions, offers, archive swipe, and confirmed delete in German and English. Verify with `python3 scripts/check-string-catalog.py` and the appointment UI tests on iPad Air 11-inch (M4). This Mac has the iOS 27.0 simulator runtime. Xcode Cloud PR Tests still uses iOS 27.2.
- [x] 3.2 Capture Simulator screenshots: `c04-recording-de`, `c04-dictated-de`, `c04-offer-de`, `c04-unavailable-de`, `c04-archive-de`, `c04-delete-de`, `c04-dictated-en`. `c04-dictated-de` and `c04-offer-de` are different frames.
- [x] 3.3 Keep the eight field names visible in every state, with "Deine Eingabe" / "Your entry" and "Vorschlag aus Diktat" / "Dictation proposal". UI tests assert all eight labels in German and in English.

## 4. Specs

- [x] 4.1 Add the change `c04-appointment-dictation` and update the C04 roadmap row. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.
