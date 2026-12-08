# Roadmap (draft) – one change = one PR

Global DoD for every implementation PR: build green, all tests green, new behaviour tested, Simulator
screenshots (iPad Air 11-inch (M4) on iOS 27.2, DE + EN) of every changed screen in the PR, test data only,
CI network guard green, spec deltas in `openspec/changes/<id>/`.

The target device is an iPad Air 11-inch (M3). The M4 simulator is the CI stand-in when that runtime exists.

## Stage 0 – Feasibility
**C00 `feasibility-test-app`** – dictation test inside the iPad app
- Flow: the therapist dictates a synthetic case → sees the transcript and the extracted fields side by side →
  marks each field **right / wrong / missing** → the app measures time (dictation, recognition, extraction,
  review) → **CSV export** of all marks and timings (share sheet, manual).
- Audio is **deleted after recognition**. C02 removes the keep-audio toggle.
- Pipeline: SpeechAnalyzer/SpeechTranscriber (de-DE, on-device, `AssetInputSequenceProvider` on iPadOS 27) → Foundation Models on-device guided
  generation → span guard. Airplane-mode run proves no network.
- Test set: 20 synthetic German dictations in `docs/c00-dictation-set.md` (10 first visit, 10 follow-up)
  with gold field annotations. The texts are fictional and written for this repo. Speaking time is estimated
  from word count, not measured on a device. Test data only.
- Go if: domain-term accuracy ≥ 90 %, precision ≥ 0.90, recall ≥ 0.75, unsupported after guard = 0,
  extraction p90 ≤ 8 s, median correction < 30 s. Otherwise: decision memo (dictation-only, no AI, or rescope).

## Stage 1 – Documentation core (v1)
| # | Change | Acceptance criteria (beyond global DoD) |
|---|---|---|
| C01 | `project-scaffold` | Xcode project, iPadOS 27, Swift 6 strict, String Catalog DE/EN with CI missing-key check, network guard, XCUITest screenshot job on iPad Air 11-inch. SwiftLint and the DEBUG demo seed move to C17. The privacy manifest is delivered in C02. |
| C02 | `hardening-app-lock` | Dictation-test review fixes plus the app lock. Face ID or device passcode, timeout 0 s / 60 s / 5 min, app-switcher cover, store excluded from backup, `.complete` requested before open. No patient model. |
| C02b | `xcode-cloud-lock-fixes` | Xcode Cloud archive of `main` to TestFlight Internal Testing, and a Test action on an iPad simulator running iOS 27.2 for pull requests. Xcode 27.2. The lock screen names `LAContext.biometryType` (Touch ID on iPad Air M3), ships `NSFaceIDUsageDescription` in German and English, and stays locked with a Settings button when the iPad has no passcode. |
| C02d | `app-icon` | Designed 1024x1024 opaque `AppIcon` so App Store Connect can prepare the TestFlight build. `CFBundleIconName` is `AppIcon`. |
| C02e | `dictation-test-set` | 12-sentence Soll/Ist acceptance. |
| C02f | `extraction-spike` | DEBUG runner for the 12 sentences through variants A and B. Raw output before SpanGuard, guarded value, C02e match, availability, latency, and a summary. Variant B is a DEBUG toggle. |
| C02g | `testflight-test-tools` | The test-set screen, the extraction spike, and the variant B toggle follow one DistributionChannel. TestFlight sandbox and Xcode are internal. App Store production and a failed AppTransaction stay hidden. |
| C02h | `extraction-tuning` | Variant B is the dictation prompt. The internal spike can still select the previous prompt A. SpanGuard folds one German ending and a compound prefix of at least 5 characters. The matcher adds `overlong` when the Ist is more than two tokens longer than the Soll. |
| C02i | `matcher-localisation` | The matcher stems tokens with `GermanInflection`. A pass is `match` or `expected-empty-ok`. Variant B reads a region inside a compound, keeps since-when to the time span, and keeps the event on trigger. |
| C03 | `patient-model` | Patient (name, date of birth, optional contact note) and appointment (date, status planned / in progress / completed). Flow: patient, then appointment or "Create appointment now", then four steps mapped onto three phases. Step 1 anamnesis uses the eight dictation fields plus free text. A follow-up shows the previous anamnesis read-only and an editable "update since last time" field. Step 2 is a visual-findings text field. Step 3 is the general examination, the main symptom, and the working hypothesis, which is required before completion. Step 4 is treatment text and a better / same / worse change for this session. Every extracted field stays editable. A pain value outside 0...10 stays visible for correction. An unmarked previous trial store is retired (test data only) and the CSV has no audioKept column. No consent, calendar sync, billing, iCloud, body sketch, technique catalog, or diagnosis suggestion. |
| C04 | `appointment-dictation` | Dictate the anamnesis into the appointment on device. Empty fields take a kept extraction and show Dictated until edit or confirm. A typed field keeps its text and shows an offer. A nil outcome stores the transcript only. Audio is deleted after recognition. Archive replaces swipe delete. Confirmed patient delete states the appointment count. No diagnosis, no red-flag detection, no free-form summary, no body sketch, no iCloud. |
|  | `extend-extraction-testset` | Eight fictional practice dictations. The spike summary and CSV keep the baseline score as matches over the 70 non-empty fields, and show the new set and the total with the same rule. Prompts stay as they are. |
|  | `remove-mlx-extraction` | Spike 2 is withdrawn. Extraction stays on Apple Foundation Models. The spike still runs current and improved and exports mean latency, p95 latency, and peak memory. |
|  | `inspection-body-sketch` | Step 2 shows a female or male body figure with six pin categories, Front, Back, and Side, patient side, inspection direction, an optional posture chip, breathing, skin, and the existing visual-findings note. Position tabs are not shown. The rest of C07 stays open. |
|  | `inspection-pin-layout-bilateral` | Category menu and the four patient-side choices sit on one pin-editor row, and a bilateral Front or Back pin draws a mirrored mark. |
|  | `step3-exam-hypothesis` | Step 3 system grid, sided test rows, spinal chips, leading system, and the required working hypothesis. Finish stays blocked while the hypothesis is empty. |
|     | `calendar-local` | S5 day/week, create/move/cancel, overlap warning, kind default; no EventKit. |
| C05 | `case-flow-shell` | S6 + S7 4-step stepper with school-point mapping as data, origin markers, exam-mode timer (default off), "Create appointment now" ≤ 2 taps (UI test), episodes, autosave ≤ 1 s, audit trail after done. |
| C06 | `catalogs-and-templates` | Default school catalogs (tests, techniques incl. "custom", patterns, regions, safety items) as data, user templates/checklists CRUD, apply template test. |
| C07 | `steps-1-3-findings-manual` | Anamnesis in school order and the app-addition group, system review with examples, short summary, and the exam system grid with a quick test, leading system, symptom-area rows, radiating to a neuro-tests block, and mandatory laterality. The Step 2 pin sketch, breathing, and skin are delivered by `inspection-body-sketch`. |
| C08 | `safety-checklist-gate` | Step 4 locked until all answered; static identical hint; decision required; follow-up confirm unchanged; item text snapshot test. |
| C09 | `working-hypothesis` | Required hypothesis (finish blocked when empty), dysfunction rows primary/secondary, static autocomplete, no prefill test. |
| C10 | `treatment-and-closing` | Entry point + reason, technique rows with rank, retest linked to step-3 rows, comparison inspection, change assessment, closing conversation (next visit when + why required); "same as last time"; ≤ 90 s usability check. |
| C11 | `followup-delta` | Baseline vs. delta storage, previous-case panel, effective-state view with source dates, no silent copy test. |
| C12 | `voice-dictation-ondevice` | Mic per section, availability/asset handling, audio deletion test, airplane-mode UI test, lag p90 ≤ 2 s on M3. |
| C13 | `ai-extraction-review` | S8, availability fallback, span guard, accept/reject/edit, accept-all only after all viewed, nothing persisted before accept, MDR-boundary tests (no safety/diagnosis fill), eval harness rerun attached. |
| C14 | `symptom-trends` | Optional NRS/ROM settings, S9 charts, empty state, no-interpretation UI inventory. |
| C15 | `export-pdf-gdpr` | Case PDF DE/EN ≤ 3 s, patient export, encrypted full export round-trip, deletion incl. retention warning. |
| C16 | `icloud-sync-optional` | Default off, opt-in flow, `.allowsCloudEncryption` schema test, CloudKit schema load test, delete propagates. Prerequisite: open item E2E/ADP verified. |
| C17 | `v1-hardening` | Accessibility (Dynamic Type, VoiceOver labels), localization review by the first user, perf targets, 1-week dry run with synthetic cases. |

## Stage 2 – Knowledge base (outline)
- C18 `kb-model-editor`: entries with author/reviewer/review date/status, approval by the practising therapist.
- C19 `kb-search`: user-initiated search, no patient link (test: identical results in/out of case).
- C20 `kb-content-batch-1`: first approved entries (tests, techniques, notation) – content PR, review log.

## Stage 3 – Cloud archive (before invoices)
- C21 `backup-strategy`: reliable encrypted backup and restore test.
- C22 `cloud-archive-retention`: immutable, encrypted archive copies of finished cases for the 10-year
  retention duty (GoBD-ready for later invoices); provider and E2E design are open; no cloud processing.

## Stage 4 – Invoices (outline, last)
- C23 `invoice-gebueh`: GebüH positions, numbering, tax fields.
- C24 `invoice-gobd-archive`: invoices into the archive from C22, storno instead of delete, export for tax advisor.

## Open questions (to clarify with the first user / Harald)
1. **"Ausgleichstechniken" / "AGST":** what exactly is meant? Until clarified there is no such technique
   category, only a neutral "custom" chip.
2. **Inspection drawing:** `inspection-body-sketch` uses pins on female and male clinical figures (front, back, and one side). Freehand Apple Pencil drawing is not in that change.
3. **Safe signs on follow-ups:** confirm "unchanged" by default, or re-answer every item each visit?
4. Retention vs. erasure (§630f BGB vs. GDPR Art. 17) – needs a lawyer.
5. iCloud end-to-end details (ADP dependency) before C16/C22.
6. Keyboard dictation vs. own mic button; custom vocabulary; consent text and signature; time-target defaults for exam mode.
