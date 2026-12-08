# Design

## Context

C02e adds the test-set list on the free-dictation screen. C02f adds the spike runner and the variant B toggle on that same screen, both wrapped in `#if DEBUG`. `ExtractionSelection.dictationVariant()` also reads the toggle only inside `#if DEBUG`. TestFlight archives the Release configuration, so those branches are absent. App Store builds are Release too, so a compile flag cannot show the tools in TestFlight and hide them in the App Store.

## Goals

- One `DistributionChannel` decides whether the test-set screen, the spike runner, and the variant B toggle are reachable.
- Resolve that channel once from `AppTransaction.shared`.
- Default to `hidden` when verification fails.
- Let unit tests supply the environment, and let a DEBUG launch argument supply the channel for UI tests.
- Keep `FixtureSpikeModel`, fixture speech, and the other `-uiTest*` switches DEBUG-only.

## Non-goals

- Hiding free dictation, the trial list, or the app lock.
- Changing variant A or variant B prompts, schemas, or sampling.
- Parsing a receipt file by hand.
- A second build configuration for TestFlight.

## Decisions

- `DistributionChannel` has two cases, `internal` and `hidden`. `internal` is the Swift keyword, so the case is written with backticks.
- `DistributionRead` is the value the rest of the app sees. `environment(StoreEnvironment)` carries `.production`, `.sandbox`, or `.xcode`. `failed` covers a thrown `AppTransaction.shared` and an unverified result.
- `DistributionChannel.from(_:)` is a pure function. `.sandbox` and `.xcode` return `.internal`. `.production` and `.failed` return `.hidden`. An unknown StoreKit environment becomes `.failed` in the adapter, so it also returns `.hidden`.
- `StoreKitDistribution.read()` is the only call to `AppTransaction.shared`. It maps `AppStore.Environment` into `DistributionRead` and returns `.failed` on `catch` or `.unverified`.
- `DistributionGate` holds the channel. `resolveOnce()` runs the reader at most once and then keeps that channel. Until that finishes, the channel stays `.hidden`, so an App Store launch never flashes the tools.
- In DEBUG, `-uiTestDistribution internal` or `-uiTestDistribution hidden` sets the channel before the first frame and skips StoreKit. Any other value, or a Release build, does not read that argument.
- The dictation screen shows `testset.open` and `spike.open` only when the channel is `.internal`. The spike screen, including `spike.useImproved`, is shown only from that button.
- `ExtractionSelection.dictationVariant(channel:useImprovedPrompt:)` returns `.improved` only when the channel is `.internal` and the toggle is on. Otherwise it returns `.current`.
- `SpikeComposition.makeClient()` still returns `FixtureSpikeModel` only inside `#if DEBUG` when `-uiTestFixtures` is set. Release always uses `SystemAnamnesisModel`.

## Risks

- A compile-time `TESTFLIGHT` flag was rejected. Xcode Cloud ships one Release archive, and that archive cannot tell TestFlight from the App Store.
- `AppTransaction.shared` can talk to StoreKit. The network guard still forbids `URLSession` and the other clients it already lists. No second network path is added.
- The first frame stays `.hidden` while StoreKit resolves. A TestFlight install may show the test-tool buttons a moment later. UI tests that pass `-uiTestDistribution` do not wait on StoreKit.
