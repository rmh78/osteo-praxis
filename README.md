# Osteo Praxis

<p align="center">
  <img alt="Osteo Praxis app icon" src="OsteoPraxis/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="96">
</p>

Native iPad app for an osteopath to document a session in the order the work happens: patient, appointment, anamnesis, inspection, examination with a working hypothesis, then treatment and the closing conversation.

Speech recognition and the language model run on the iPad. They sort dictated words into fields. The osteopath reviews each field before it is kept. The app documents what the osteopath records. Diagnoses, red-flag alerts, and treatment suggestions stay with the osteopath. That is the EU Medical Device Regulation boundary for this project.

Patient data stays on the device. Development, screenshots, and CI use fictional patients only. The interface ships in German and in English.

## Screenshots

iPad Air simulator. The people in these shots (Ada Beispiel, Theo Müller) are fictional test patients.

<p align="center">
  <img alt="Anamnesis fields filled from an on-device German dictation, each marked Dictated until the osteopath confirms it." src="docs/screenshots/c04/c04-dictated-en.png" width="49%">
  <img alt="Follow-up appointment. The previous anamnesis is read-only above an update-since-last-time field." src="docs/screenshots/c03/appointment-followup-en.png" width="49%">
</p>
<p align="center">
  <em>Dictation sorted into anamnesis fields, waiting for confirmation.</em>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <em>A follow-up keeps the previous visit in view.</em>
</p>

<p align="center">
  <img alt="Inspection step with a male front body sketch, a posture pin on the patient's right, and school-flow fields for direction, posture, breathing, and skin." src="docs/screenshots/inspection-body-sketch/inspection-body-sketch-en.png" width="49%">
  <img alt="Safety checklist on the treatment step. Night pain is marked Yes, and treatment stays locked until the checklist and a decision are complete." src="docs/screenshots/safety-checklist/safety-yes-en.png" width="49%">
</p>
<p align="center">
  <em>Inspection pins on a body sketch.</em>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <em>Safety checklist before treatment.</em>
</p>

More shots, including the German UI, live under [`docs/screenshots/`](docs/screenshots/). Low-fi wireframes are in [`docs/wireframes/`](docs/wireframes/).

## A session

1. **Anamnesis.** Chief complaint, onset, trigger, location, pain, and a free note. A follow-up shows the previous visit and an “update since last time” field.
2. **Inspection.** Pins on a female or male figure (front, back, side), plus posture, breathing, and skin.
3. **Examination.** Findings, and the osteopath’s own working hypothesis. The appointment stays open until that hypothesis is filled in.
4. **Treatment.** What was done, and whether this session left things better, the same, or worse. A safety checklist gates this step.

Around that: a patient list, appointments, and an app lock (biometry or the device passcode).

## Stack

Swift 6 (strict concurrency), SwiftUI, SwiftData, iPadOS 27. Speech uses `SpeechAnalyzer` and `SpeechTranscriber`. Field extraction uses Apple Foundation Models on device, with guided generation into structs. Strings live in a String Catalog (`Localizable.xcstrings`). The Xcode project is generated from `project.yml` with XcodeGen. The app has no third-party runtime dependencies.

## Repository

| Path | Contents |
| --- | --- |
| [`OsteoPraxis/`](OsteoPraxis/) | App source |
| [`openspec/specs/`](openspec/specs/) | Current behaviour, one capability per folder |
| [`openspec/changes/`](openspec/changes/) | One folder per change: proposal, design, tasks, spec deltas |
| [`docs/product.md`](docs/product.md) | Purpose, boundaries, glossary |
| [`docs/screens.md`](docs/screens.md) | Screens and the German / English string keys |
| [`docs/data-model.md`](docs/data-model.md) | Schema sketch |
| [`docs/roadmap.md`](docs/roadmap.md) | Planned changes |
| [`Agents.md`](Agents.md) | Rules for every change in this repo |

## Build

Xcode 27.2. The target device is an iPad Air 11-inch (M3). CI and screenshots use the iPad Air 11-inch (M4) simulator on iPadOS 27.2.

Install XcodeGen 2.47.0, then from the repo root:

```bash
xcodegen generate
xcodebuild -project OsteoPraxis.xcodeproj -scheme OsteoPraxis \
  -destination 'platform=iOS Simulator,name=iPad Air 11-inch (M4),OS=27.2' \
  -resultBundlePath build/OsteoPraxis.xcresult \
  CODE_SIGNING_ALLOWED=NO test
```

A device install needs `Local.xcconfig`. Copy `Local.xcconfig.example` and set `DEVELOPMENT_TEAM`. That file stays out of git. Simulator and CI builds pass `CODE_SIGNING_ALLOWED=NO`.

```bash
OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict
python3 scripts/check-string-catalog.py
sh scripts/check-network.sh
```

Speech and Foundation Models are limited in the Simulator. Dictation tests launch with `-uiTestFixtures` and canned German text. Xcode Cloud setup is in [`docs/xcode-cloud.md`](docs/xcode-cloud.md).

## Status

Version 0.1.0. The documentation flow above is in the app. Calendar, charts, PDF export, optional iCloud sync, a knowledge base, and invoices come later. See [`docs/roadmap.md`](docs/roadmap.md).

Reuse terms are unset until a `LICENSE` file lands. Copyright stays with the author.
