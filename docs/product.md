# Product overview: osteo-praxis (iPad app for osteopaths)

Status: DRAFT v0.2, 2026-11-17. Repository: github.com/rmh78/osteo-praxis. Owner: Harald Reinmüller.
Spec format: OpenSpec 2.1 (`openspec/config.yaml`, `openspec/specs/`). This file is background, not a spec.

## Purpose
A native iPad app that lets an osteopath document a session in the order she actually works
(patient → appointment → 4 steps: anamnesis, inspection, general exam with working hypothesis, treatment & closing conversation), fast enough to
use between patients, with voice dictation and on-device AI that only *sorts what was dictated*
into fields. Later the app grows into a small practice app (calendar now, knowledge base later,
invoices last). Patient data never leaves the device except through the user's optional,
encrypted iCloud sync and explicit exports.

## Users
- **Primary (v1):** one osteopath in her final training year, opening her own practice. Her school's
  session structure is the reference; anything school-specific is configurable data.
- **Not in scope (v1):** multi-therapist practices, patient self-service, online booking,
  insurers, billing offices.

## Product boundaries (binding)
1. **Not a medical device (MDR).** The app documents; it never derives, weights, ranks or
   suggests diagnoses, red flags, tests or treatments from patient data. AI output is limited to
   extracting content that was dictated. Trends only show documented values. Knowledge base is
   never linked to patient data. Any feature crossing this line requires a separate decision.
   **Allowed assistive features:** user-initiated knowledge base search; showing the patient's own
   prior documented findings/hypotheses/techniques; user-defined templates and checklists;
   completeness prompts triggered only by the user's own entries (e.g. radiating → neurological tests block).
   **Never:** system-generated diagnosis, red-flag or treatment suggestions derived from patient data.
2. **No cloud processing of patient data.** Speech recognition and AI structuring run strictly
   on device. Never Private Cloud Compute, never a third-party API. iCloud is used only for
   optional, user-toggled sync/backup.
3. **No server.** No backend, no analytics, no crash reporting SDK that transmits content.
4. **Test data only** in development, CI, screenshots and PRs. Never real patient data.

## Constraints
- Platform: iPadOS 27.0+, iPad only, landscape + portrait, Apple Pencil optional.
- Target device: iPad Air 11" (M3). Simulator for screenshots and CI: "iPad Air 11-inch (M4)" on iOS 27.2. The M4 simulator is the stand-in, not the device.
- Apple Intelligence (Foundation Models) required for AI structuring; app fully usable without it.
- Languages: German (primary, development language) and English, UI and PDF.
- Privacy: GDPR Art. 9 (health data). Consent record per patient, export, deletion.
  Retention duties (e.g. 10 years for treatment records, §630f BGB) conflict with deletion → open item.
- Performance (on iPad Air 11-inch (M3)): app cold start < 2 s; patient list with 2 000 patients scrolls
  at 60 fps; saving a step < 200 ms.

## Tech stack
- Swift 6 (strict concurrency), SwiftUI, Observation, SwiftData (local store; optional CloudKit).
- Speech: `SpeechAnalyzer` + `SpeechTranscriber` (on-device, locale de-DE / en-US), assets via
  `AssetInventory`, file audio via `AssetInputSequenceProvider` on iPadOS 27.
- AI: Foundation Models framework, `SystemLanguageModel.default` (on-device model only),
  guided generation (`@Generable`) into extraction structs.
- Security: Data Protection `.complete` on store and files, LocalAuthentication (the device biometry or the passcode),
  CryptoKit only if field-level encryption is needed beyond file protection.
- Charts: Swift Charts. PDF: `ImageRenderer` / PDFKit.
- Localization: String Catalog (`Localizable.xcstrings`), keys as in `screens.md`.
- Tests: Swift Testing (unit), XCUITest (flows, screenshots). Lint: SwiftLint + swift-format.
- No third-party runtime dependencies without an explicit decision.

## Conventions
- OpenSpec 2.1, schema `spec-driven`: capability specs in `openspec/specs/<capability>/spec.md`
  (`## Purpose`, `## Requirements`, `### Requirement:` ≤ 500 chars, `#### Scenario:` with **WHEN**/**THEN**).
  Each implementation PR is one change from `roadmap.md` in `openspec/changes/<change-id>/`
  (`proposal.md`, `design.md`, `tasks.md`, delta specs with `## ADDED|MODIFIED|REMOVED|RENAMED Requirements`).
  Validate with `openspec validate --all --strict`.
- **Definition of done per PR:** build green, all tests green, new behaviour covered by tests,
  Simulator screenshots (iPad Air 11-inch, DE and EN) of every changed screen attached to the PR,
  no new strings without DE+EN, no network-capable code paths touching patient data.
- Field origin: **school flow** = part of the six-point school session structure; **app addition** =
  added by the app. Items marked **[school-configurable]** are catalog data switchable in
  Settings → Documentation scheme.
- Naming in UI: "HVT" (not HVLA), "Safe Signs / Ärztliche Abklärung".
- Branches `change/<change-id>`; Conventional Commits.

## Glossary
- **Case (Behandlungsfall):** documentation of one appointment in 4 steps:
  1 Anamnesis · 2 Inspection · 3 General exam (palpation/tests + working hypothesis) · 4 Treatment & close
  (treatment + closing conversation).
- **School session structure (6 points):** anamnesis → inspection → palpation/tests → working hypothesis →
  treatment (with retest) → closing conversation. Mapped beneath the 4 steps.
- **Working hypothesis (These):** the therapist's own link between dysfunctions and symptoms; required.
- **Baseline / delta:** the first case of an episode holds the full baseline; follow-ups store only changes.
- **Episode (Beschwerdebild):** groups cases of one complaint.
- **Exam mode:** optional per-step timer for exam practice, off by default.
