# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Prompt, schema, summary

- [x] 2.1 Add prompt building, generation options, schema mapping, and the spike summary. Verify with Swift Testing. The model call is a protocol. The tests use a fake.

## 3. DEBUG screen

- [x] 3.1 Add the runner screen, the CSV share sheet, and the DEBUG dictation toggle. Default stays variant A. Verify with a UI test that opens the runner under `-uiTestFixtures`, runs it, and shows a summary. Capture `docs/screenshots/c02f/`.
- [x] 3.2 Run unit and UI tests on the iPad Air 11-inch simulator. String catalog check passes. Add the C02f roadmap row.
