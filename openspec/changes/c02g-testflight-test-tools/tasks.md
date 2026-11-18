# Tasks

## 1. Spec

- [x] 1.1 Add this change. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.

## 2. Channel

- [ ] 2.1 Add `DistributionChannel.from(_:)` and cover `.production`, `.sandbox`, `.xcode`, and `.failed` with Swift Testing. The tests pass the read in. They do not call StoreKit.
- [ ] 2.2 Resolve `AppTransaction.shared` once behind an injected reader. On DEBUG, honour `-uiTestDistribution internal` and `-uiTestDistribution hidden` before the first frame. Release ignores that argument.

## 3. Test tools

- [ ] 3.1 Show the test-set button, the spike runner, and the variant B toggle only when the channel is `.internal`. Dictation uses variant A when the channel is `.hidden`. Keep screenshot fixtures DEBUG-only.
- [ ] 3.2 Add a UI test that opens the runner when the launch argument is `internal`, and asserts the runner is absent when the argument is `hidden`. Run it on the iPad Air 11-inch simulator.

## 4. Evidence

- [ ] 4.1 Run unit and UI tests on the iPad Air 11-inch simulator. The string catalog check and the network guard pass. Save screenshots of the test tools under `docs/screenshots/c02g/`. Add the C02g roadmap row.
