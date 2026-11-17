# Data model (SwiftData-style, draft)

Not app code: a schema sketch. CloudKit-compatible rules apply to all `@Model`s: no `@Attribute(.unique)`,
every attribute optional or defaulted, relationships optional with explicit inverses, patient-data strings/data
marked `.allowsCloudEncryption` (see icloud-sync). IDs are `UUID` set at creation. All entities carry
`createdAt`, `updatedAt` (omitted below). [school-configurable] = catalog data, not schema. `// school` = field of the six-point school session structure,
`// +` = app addition (drives the origin marker in the UI).

## Core entities

```
Patient
  id: UUID
  firstName, lastName: String            // encrypted
  dateOfBirth: Date?
  sex: Sex?                              // female, male, diverse, unspecified
  phone, email, address, occupation, notes: String?
  isArchived: Bool = false
  consents: [Consent]        (cascade)   ↔ Consent.patient
  episodes: [Episode]        (cascade)   ↔ Episode.patient
  appointments: [Appointment](cascade)   ↔ Appointment.patient

Consent
  id, patient: Patient?
  grantedAt: Date, textVersion: String, method: ConsentMethod   // paper, signedOnDevice
  signaturePDF: Data?  (externalStorage)
  revokedAt: Date?

Episode                                  // one complaint (Beschwerdebild)
  id, patient: Patient?
  title: String                          // e.g. "LWS-Schmerz"
  startedAt: Date, closedAt: Date?
  cases: [Case] (cascade) ↔ Case.episode

Appointment
  id, patient: Patient?
  start: Date, durationMinutes: Int = 60
  kind: AppointmentKind                  // firstVisit, followUp
  status: AppointmentStatus              // planned, done, cancelled, noShow
  note: String?
  case: Case? (cascade) ↔ Case.appointment   // 0..1

Case                                     // Behandlungsfall = one appointment's documentation
  id, appointment: Appointment?, episode: Episode?
  isBaseline: Bool                       // true for first case of episode
  previousCase: Case?                    // follow-up delta reference
  stepStatus: [StepStatus]               // 4 entries: empty, inProgress, done
  anamnesis: Anamnesis? (cascade)        // step 1
  inspection: Inspection? (cascade)      // step 2
  exam: Examination? (cascade)           // step 3a
  hypothesis: WorkingHypothesis? (cascade)  // step 3b, required to finish
  safetyCheck: SafetyCheck? (cascade)    // gate for step 4
  treatment: Treatment? (cascade)        // step 4a
  closing: ClosingConversation? (cascade)   // step 4b
  measurements: [Measurement] (cascade)
  dictations: [Dictation] (cascade)
  audit: [AuditEntry] (cascade)
  completedAt: Date?                     // set only if hypothesis filled + gates complete
```

Step-to-school mapping (data, [school-configurable]): `StepMapping { step: 1...4, schoolPoints: [Int], timeTargetMinutes: Int? }`
default: 1→[1], 2→[2], 3→[3,4], 4→[5,6]; time targets are user-editable and only used in exam mode.

## Step 1 – Anamnesis

```
Anamnesis                                // baseline; in follow-ups only `updateSinceLast` + deltas
  mainProblem: String?                   // school, required
  secondaryProblem: String?              // school
  differentialDiagnosis: String?         // school (as reported / considered by therapist)
  medication, operations, imaging: String?   // school
  traumas: String?                       // school, incl. emotional
  systemReview: [SystemReviewEntry]      // school
  shortSummary: String?                  // school, soft limit 300 chars
  onset, trigger, betterWith, worseWith: String?   // +
  priorDiagnosticsAndEffect: String?     // +
  symptoms: [SymptomArea]
  updateSinceLast: String?

SymptomArea
  region: String, side: Laterality?, text: String?
  isRadiating: Bool = false              // user checkbox; triggers neuro-tests block in step 3

SystemReviewEntry
  system: BodySystem        // craniosacral, parietal, visceroAbdominalUrogenital, venolymphatic, immune,
                            // endocrine, psychoEmotional, neurovegetative, metabolic, cardiopulmonary
  state: ReviewState        // notAsked, unremarkable, finding
  text: String?
```

## Step 2 – Inspection

```
Inspection
  direction: InspectionDirection?        // feetToHead, headToFeet (school)
  breathing: String?                     // school
  skin: String?                          // school
  note: String?
  pins: [BodyPin]
  sketches: [BodySketch]                 // optional Pencil drawing (open question)

BodyPin
  view: SketchView                       // front, back, side
  position: ExamPosition?                // standing, sitting, supine – optional (+)
  x, y: Double                           // normalized 0...1
  markerKey: String                      // catalog, e.g. "shoulderElevated"
  laterality: Laterality                 // mandatory, patient side
  delta: DeltaKind, origin: ValueOrigin, sourceSpan: SourceSpan?
```

## Step 3 – General exam and working hypothesis

```
Examination
  inspectionReviewed: Bool = false       // school
  systems: [SystemExamEntry]             // school: no system forgotten
  leadingSystem: BodySystem?             // school, by inhibition test; never preselected
  leadingSystemNote: String?
  findings: [FindingItem]
  neuroTests: NeuroTestBlock?            // present only if any SymptomArea.isRadiating
  globalSheet: GlobalExamSheet?          // optional template (+)

SystemExamEntry
  system: BodySystem, state: ReviewState
  quickTest: String?                     // at least one per system (completeness)
  note: String?, delta: DeltaKind

FindingItem                              // test/finding row
  id, system: BodySystem, region: String, testKey: String?
  laterality: Laterality                 // mandatory
  result: FindingResult                  // positive, negative, restricted, other
  text: String?, fromSymptomArea: SymptomArea?
  notation: SpinalNotation?              // + (regional coursework), e.g. L4 FRS re
  delta: DeltaKind, supersedes: FindingItem?
  origin: ValueOrigin, sourceSpan: SourceSpan?

SpinalNotation { segment: String, type: NotationType /* nsr, frs, ers */, side: Laterality }

NeuroTestBlock
  tests: [String], result: String?
  notDoneReason: String?                 // required if tests empty

GlobalExamSheet                          // [school-configurable], off by default
  bodyType: BodyType?, balanceTest: Int?, fascialPattern, listening, abdominalTone,
  diaphragmTone, further: String?

WorkingHypothesis                        // school, required to finish the case
  text: String                           // own words, required; never AI-generated
  dysfunctions: [Dysfunction]
  timeOrder: String?                     // optional time hierarchy of symptoms
  confirmedUnchangedFrom: Case?          // follow-up confirmation

Dysfunction
  system: BodySystem, structure: String, pattern: String, side: Laterality?, direction: String?
  rank: DysfunctionRank                  // primary (leading), secondary
  origin: ValueOrigin, sourceSpan: SourceSpan?
```

## Safety gate and step 4

```
SafetyCheck                                   // + (app addition)
  completedAt: Date?, confirmedUnchangedFrom: Case?
  answers: [SafetyAnswer]
  decision: SafetyDecision?                   // treat, treatModified, refer, postpone
  decisionNote: String?

SafetyAnswer
  itemKey: String, itemTextSnapshot: String   // frozen at answer time
  answer: TriState                            // yes, no, notAssessed

Treatment                                     // school point 5
  entrySystem: BodySystem?, entryReason: String?   // school
  items: [TreatmentItem]
  comparisonInspection: String?               // school
  retests: [Retest]
  changeAssessment: ChangeAssessment?         // + better, same, worse
  changeNote: String?                         // +

TreatmentItem
  techniqueKey: String                        // met, hvt, fascial, visceral, craniosacral, custom:<name>
  region: String?, side: Laterality           // side mandatory
  dysfunction: Dysfunction?                   // shows its primary/secondary rank
  techniqueChanged: String?                   // optional (+)
  reaction: String?                           // school: watch patient reactions
  copiedFrom: Case?
  origin: ValueOrigin, sourceSpan: SourceSpan?

Retest
  finding: FindingItem?, before: FindingResult, after: FindingResult?, text: String?

ClosingConversation                           // school point 6
  explanationNote: String?
  recommendations: [Recommendation]
  nextVisitDate: Date?, nextVisitReason: String?   // both required if a next visit is planned
  questionsInvited: Bool = false

Recommendation { kind: RecommendationKind /* nutrition, movement, other */, text: String, reason: String }

Measurement                                   // optional, not part of the school scheme
  kind: MeasurementKind     // nrsPain (0...10), rom
  step: Int                 // 1 or 4
  movement: String?, side: Laterality?, value: Double, unit: String
```

## Dictation and AI

```
Dictation
  section: String           // e.g. "anamnesis.mainProblem", "closing.explanationNote"
  locale: String            // "de-DE"
  transcript: String        // encrypted
  audio: Data?              // only if keepAudio, externalStorage
  createdAt: Date
  proposals: [ExtractionProposal]

ExtractionProposal          // never visible in case until accepted
  targetField: String, value: String
  sourceSpan: SourceSpan
  state: ProposalState      // pending, accepted, rejected, edited
  viewedAt: Date?           // "accept all" enabled only when all proposals of the sheet are viewed

SourceSpan (Codable struct) { dictationID: UUID, lowerBound: Int, upperBound: Int }
```

## Settings, catalogs, audit

```
Template                    // user-defined
  name, appliesTo: AppointmentKind?, step: Int
  items: [TemplateItem]     // field/test keys in order
  isShippedDefault: Bool    // "School anamnesis", "Global exam sheet" [school-configurable]

ChecklistDefinition         // safety items and user checklists
  kind: ChecklistKind       // safety, custom
  items: [ChecklistItemDef] { key, textDE, textEN, isActive, order }

CatalogEntry                // tests, techniques, patterns, regions [school-configurable]
  kind: CatalogKind         // test, technique, pattern, region
  key, labelDE, labelEN, system: BodySystem?, isCustom: Bool, isActive: Bool

AuditEntry
  timestamp: Date, entity: String, field: String, oldValue: String?, newValue: String?

AppSettings (UserDefaults, non-patient)
  lockTimeout, uiLanguage, syncEnabled, keepAudio, enableNRS, enableROM, examMode = false, retentionYears = 10, schemeID = "school-default"
```

## Later stages (outline only)
- `KnowledgeEntry { title, bodyMarkdown, kind, author, reviewer, reviewedAt, status }`; no relation to any patient entity.
- `ArchiveExport` (cloud archive stage, before invoices): immutable, encrypted retention copies of finished cases (GoBD / 10-year duty); design open.
- `Invoice`, `InvoiceLine (GebüH)`: append-only, immutable after issue, cancellation by storno document (GoBD); requires backup design first.
