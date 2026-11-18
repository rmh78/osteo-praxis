# Screens and navigation (iPad, draft)

Root: `NavigationSplitView` (3 columns, landscape) – Sidebar: Patients | Calendar | Settings (later: Knowledge base).
Portrait: sidebar collapses. Lock screen overlays everything (app-security).

| # | Screen | Column | Content / actions | Spec |
|---|---|---|---|---|
| S0 | Lock | full | Biometry or passcode prompt, or a Settings button when the iPad has no passcode. Neutral cover. | app-security |
| S1 | Patient list | sidebar/content | search, + new, archived filter, consent badge | patients |
| S2 | Patient detail | detail | master data, consent, episodes, appointments, last working hypothesis/techniques (read-only), trends link | patients |
| S3 | Patient edit (sheet) | sheet | form | patients |
| S4 | Consent (sheet) | sheet | consent text version, method, sign with Pencil | patients |
| S5 | Calendar day/week | content+detail | timeline, long-press create, drag move | calendar |
| S6 | Appointment picker | sheet | today's/open appointments of patient, "Create appointment now", "New complaint" | case-workflow |
| S7 | Case | detail (full width) | stepper 1–4 with school points beneath (1 · 2 · 3+4 · 5+6), lock on step 4 (safe signs), autosave, previous-case panel (follow-up), optional exam-mode timer | case-workflow |
| S7.1 | Step 1 Anamnesis | in S7 | sub-tabs "Anamnese (school 1)" and "Safe Signs (+)"; school fields in order, app-addition group, system review with examples, short summary, mic | examination-findings |
| S7.1b | Safe signs | in S7.1 | items yes/no/n.a., static hint, decision, follow-up "confirm unchanged" | safety-checklist |
| S7.2 | Step 2 Inspection | in S7 | direction, body sketch with pins (front/back/side), side required, breathing, skin, optional position tabs | examination-findings |
| S7.3 | Step 3 General exam | in S7 | sub-tabs "Palpation / Tests (school 3)" and "These (school 4)"; inspection reviewed, system grid with quick test, leading system, symptom-area rows, neuro-tests block if radiating, notation | examination-findings |
| S7.3b | Working hypothesis | in S7.3 | required own-words text, dysfunction rows primary/secondary, optional time order, previous read-only | working-hypothesis |
| S7.4 | Step 4 Treatment | in S7 | sub-tabs "Behandlung (school 5)" and "Abschlussgespräch (school 6)"; entry point + reason, technique rows with rank, retest, comparison inspection, change assessment (+), NRS optional | treatment-result |
| S7.4b | Closing conversation | in S7.4 | explanation note, recommendations with reason, next visit when + why, questions invited, finish (blocked without hypothesis) | treatment-result |
| S8 | Extraction review | sheet over S7 | transcript spans, proposal list accept/reject/edit, "accept all" disabled until all viewed (n / m viewed) | ai-structuring |
| S9 | Trends | detail | charts NRS/ROM/retests per case date | symptom-trends |
| S10 | Export | sheet | PDF case, patient export, full export (password) | data-export-deletion |
| S11 | Settings | detail | security, language, sync, dictation/AI status, scheme & catalogs, templates, safety items, retention | several |
| S12 | Case history | sheet | audit entries | case-workflow |

Flow: S1 → S2 → "Start session" → S6 → S7 (step 1 incl. safe signs → 2 → 3 incl. working hypothesis → 4 incl. closing) → finish → S2.
Gates: step 4 locked until safe signs complete; finish blocked until working hypothesis filled (and neuro-tests block, next-visit reason if applicable).
Wireframes: `docs/wireframes/*.png` (low-fi, 2026-11-17).

- [00-navigation.png](wireframes/00-navigation.png)
- [01-anamnese.png](wireframes/01-anamnese.png)
- [01b-safe-signs.png](wireframes/01b-safe-signs.png)
- [02-sichtbefund.png](wireframes/02-sichtbefund.png)
- [03-untersuchung.png](wireframes/03-untersuchung.png)
- [03b-these.png](wireframes/03b-these.png)
- [04-therapie-beurteilung.png](wireframes/04-therapie-beurteilung.png)
- [04b-abschlussgespraech.png](wireframes/04b-abschlussgespraech.png)
Calendar entry: S5 tap appointment → S7 directly (patient preselected).

## UI string keys (DE / EN) – excerpt, String Catalog
| Key | DE | EN |
|---|---|---|
| nav.patients | Patienten | Patients |
| nav.calendar | Kalender | Calendar |
| nav.settings | Einstellungen | Settings |
| lock.title | Osteo Praxis ist gesperrt. | Osteo Praxis is locked. |
| lock.body.touchID | Entsperre mit Touch ID oder dem Gerätecode. | Unlock with Touch ID or the device passcode. |
| lock.body.faceID | Entsperre mit Face ID oder dem Gerätecode. | Unlock with Face ID or the device passcode. |
| lock.body.opticID | Entsperre mit Optic ID oder dem Gerätecode. | Unlock with Optic ID or the device passcode. |
| lock.body.passcode | Entsperre mit dem Gerätecode. | Unlock with the device passcode. |
| lock.passcodeMissing | Ohne Gerätecode bleibt Osteo Praxis gesperrt. Lege in den Einstellungen einen Code fest. | Osteo Praxis stays locked until this iPad has a passcode. Set a passcode in Settings. |
| lock.unlock | Entsperren | Unlock |
| lock.settings | Einstellungen öffnen | Open Settings |
| patients.search | Patient suchen | Search patient |
| patients.new | Neuer Patient | New patient |
| patients.consent.missing | Einwilligung fehlt | Consent missing |
| patients.consent.recordNow | Einwilligung jetzt erfassen | Record consent now |
| patients.lastSession | Letzte Sitzung | Last session |
| session.start | Sitzung starten | Start session |
| appointment.createNow | Termin jetzt anlegen | Create appointment now |
| appointment.newComplaint | Neue Beschwerde | New complaint |
| appointment.kind.first | Ersttermin | First visit |
| appointment.kind.followUp | Folgetermin | Follow-up |
| case.step1 | Anamnese | Anamnesis |
| case.step2 | Sichtbefund / Inspektion | Inspection |
| case.step3 | Allgemeine Untersuchung | General exam |
| case.step4 | Therapie & Abschluss | Treatment & close |
| case.safety | Safe Signs | Safety check |
| case.hypothesis | These / Arbeitshypothese | Working hypothesis |
| case.hypothesis.missing | Arbeitshypothese fehlt | Working hypothesis missing |
| case.closing | Abschlussgespräch | Closing conversation |
| case.examMode | Prüfungsmodus | Exam mode |
| origin.school | Schule | School flow |
| origin.addition | Ergänzung | App addition |
| exam.inspectionReviewed | Inspektion überprüft | Inspection reviewed |
| exam.quickTest | Schnelltest | Quick test |
| exam.leadingSystem | Führendes System (Inhibitionstest) | Leading system (inhibition test) |
| exam.neuroTests | Neurologische Tests (Pflicht bei ausstrahlender Symptomatik) | Neurological tests (required for radiating symptoms) |
| symptom.radiating | ausstrahlend | radiating |
| treatment.entry | Einstieg: System + Begründung | Entry point: system + reason |
| treatment.primary / .secondary | primär / sekundär | primary / secondary |
| treatment.custom | weitere / eigene | other / custom |
| treatment.comparisonInspection | Vergleichsinspektion am Ende | Comparison inspection at the end |
| closing.explanation | Erklärung in eigenen Worten | Explanation in own words |
| closing.recommendations | Empfehlungen mit Begründung | Recommendations with reason |
| closing.nextVisit | Wiedervorstellung: wann und warum | Next visit: when and why |
| closing.questions | Raum für Fragen gegeben | Room for questions given |
| case.previous | Vorbefund vom %@ | Previous findings from %@ |
| case.updateSinceLast | Update seit letztem Mal | Update since last time |
| delta.unchanged | unverändert | unchanged |
| delta.changed | verändert | changed |
| delta.new | neu | new |
| delta.resolved | behoben | resolved |
| laterality.left / .right / .bilateral / .midline | links / rechts / beidseits / mittig | left / right / bilateral / midline |
| safety.hint | Ärztliche Abklärung empfohlen | Medical clarification recommended |
| safety.decision.treat / .modified / .refer / .postpone | behandeln / modifiziert behandeln / überweisen / verschieben | treat / treat with modification / refer / postpone |
| dictation.start | Diktat starten | Start dictation |
| dictation.unavailable | Diktat nicht verfügbar | Dictation unavailable |
| ai.structure | Strukturieren | Structure |
| ai.unavailable.device | Auf diesem Gerät nicht verfügbar | Not available on this device |
| ai.unavailable.disabled | Apple Intelligence ist ausgeschaltet | Apple Intelligence is turned off |
| ai.unavailable.notReady | Modell wird geladen | Model not ready yet |
| ai.review.title | Vorschläge prüfen | Review extracted fields |
| ai.review.accept / .reject / .acceptAll | Übernehmen / Verwerfen / Alle übernehmen | Accept / Reject / Accept all |
| ai.review.viewedProgress | %d / %d angesehen | %d / %d viewed |
| ai.review.source | Aus dem Diktat | From dictation |
| treatment.sameAsLast | Wie letztes Mal | Same as last time |
| result.retest | Retest | Retest |
| result.improved / .unchanged / .worse | besser / unverändert / schlechter | improved / unchanged / worse |
| trends.title | Verlauf | Trends |
| trends.empty | Noch zu wenig Daten | Not enough data yet |
| export.casePDF | Fall als PDF | Case as PDF |
| export.full | Vollständiger Export | Full export |
| delete.patient.confirm | Patient und alle Daten endgültig löschen? | Permanently delete patient and all data? |
| delete.retentionWarning | Aufbewahrungsfrist noch nicht abgelaufen | Retention period not yet expired |
| sync.toggle | iCloud-Sync & Backup | iCloud sync & backup |
| sync.adpHint | Für Ende-zu-Ende-Verschlüsselung „Erweiterten Datenschutz“ aktivieren | Turn on Advanced Data Protection for end-to-end encryption |
| measurement.notSchool | Optional, kein Schulstandard | Optional, not part of the school scheme |
