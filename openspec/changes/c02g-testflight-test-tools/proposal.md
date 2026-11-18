# Proposal

## Why

Harald installs the app from TestFlight. That build is a Release archive from Xcode Cloud. The extraction spike, the variant B toggle, and the way those screens are reached today sit behind `#if DEBUG`, so a TestFlight install cannot open them. An App Store build is the same Release configuration, and those test tools must stay hidden there.

## What Changes

- Replace the `#if DEBUG` gates on the C02f extraction spike, its variant B toggle, and the C02e test-set screen with one runtime `DistributionChannel`.
- Resolve that channel once from StoreKit `AppTransaction.shared`. `.sandbox` and `.xcode` are `internal`. `.production` is `hidden`. A thrown read or an unverified transaction is `hidden`.
- Show the test-set screen, the spike runner, and the variant B toggle only when the channel is `internal`. Dictation uses variant A when the channel is `hidden`.
- Keep screenshot fixtures and the `-uiTest*` switches DEBUG-only. A DEBUG launch argument can force `internal` or `hidden` for UI tests. Release ignores that argument.
- Leave free dictation in place for every channel.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ai-structuring`: The spike and the variant B toggle follow `DistributionChannel` instead of a DEBUG compile flag.
- `voice-dictation`: The test-set screen is shown only when `DistributionChannel` is `internal`.

## Impact

- TestFlight and Xcode installs can open the test tools. App Store installs cannot.
- The change does not diagnose, raise a red flag, or suggest treatment. It only shows or hides test tools the osteopath already uses to record extraction trials.
- The only added Apple API is StoreKit `AppTransaction`. The app adds no other network client. Screenshot fixtures stay compiled out of Release. Test data only.
