# osteo-praxis – spec (draft)

Native iPad app (SwiftUI) for osteopaths: patient, anamnesis, inspection, general exam with working
hypothesis, treatment and closing conversation. On-device AI only, extraction with per-field review,
documentation only (not a medical device). Repository: https://github.com/rmh78/osteo-praxis

Spec format: **OpenSpec 2.1.0** (`@fission-ai/openspec`, schema `spec-driven`).

```
openspec/
  config.yaml            # project context + artifact rules (replaces legacy project.md)
  specs/<capability>/spec.md
  changes/               # one folder per change (proposal.md, design.md, tasks.md, delta specs)
  changes/archive/
docs/
  product.md             # product overview, boundaries, stack, conventions, glossary
  data-model.md          # schema sketch (not code)
  screens.md             # screens, flow, DE/EN string keys
  roadmap.md             # changes C00…C24, open questions
  wireframes/*.png       # low-fi wireframes, 2026-11-17
```

Validate: `npx @fission-ai/openspec@2.1.0 validate --all --strict --no-interactive`

## Build

The app targets iPadOS 27 and builds with Xcode 27.2. CI runs on the `xcode-27` image and selects `/Applications/Xcode_27.2.app`. A local build needs the same Xcode. The test iPad is an iPad Air 11-inch (M3) on iPadOS 27. The screenshot simulator is iPad Air 11-inch (M4). Speech and Foundation Models are limited in the Simulator. The dictation test uses canned German text when the app launches with `-uiTestFixtures`.

Copy `Local.xcconfig.example` to `Local.xcconfig` and set `DEVELOPMENT_TEAM` before installing on that iPad. The file is gitignored. CI passes `CODE_SIGNING_ALLOWED=NO`. Xcode Cloud steps are in `docs/xcode-cloud.md`. Pull requests run the Linux checks. The macOS GitHub job starts only from `workflow_dispatch`.

The 20 fictional German dictations for the C00 test sit in `docs/c00-dictation-set.md`.

Capabilities: case-workflow, examination-findings, safety-checklist, working-hypothesis, treatment-result,
ai-structuring, voice-dictation, patients, calendar, symptom-trends, data-export-deletion, app-security,
icloud-sync, localization, knowledge-base (later).

Field origin markers: **school flow** (six-point school session structure) vs **app addition**.
Test data only.
