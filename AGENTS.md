# osteo-praxis

Native iPad app (SwiftUI, iPadOS 26) for an osteopath to document patients, sessions, findings, a working hypothesis, and treatment.

## OpenSpec 2.1

Current specs live in `openspec/specs/<capability>/spec.md`.

Put each change in `openspec/changes/<id>/` with `proposal.md`, `design.md`, `tasks.md`, and delta specs. After the PR merges, move that change to `openspec/changes/archive/`.

## Hard rules

These rules apply to every change.

- Use test data only. Never put real patient data in the repo, in screenshots, or in CI.
- Do not send patient data over the network. AI and speech stay on device.
- The app does not generate diagnoses, red-flag alerts, or treatment suggestions. That is the EU MDR boundary. The app documents what the osteopath records.
- Each change is one small PR. The build and tests are green, and the PR includes iPad Simulator screenshots of every screen that changed.
- Ship every app string in German and in English.
- Write code, specs, and PR text in English.
