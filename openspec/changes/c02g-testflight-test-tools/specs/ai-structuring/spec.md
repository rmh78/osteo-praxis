# Spec Delta

## ADDED Requirements

### Requirement: Distribution channel mapping
The app SHALL resolve one `DistributionChannel` from StoreKit `AppTransaction.shared` and SHALL keep that channel for the rest of the launch. A verified `.sandbox` or `.xcode` environment SHALL be `internal`. A verified `.production` environment SHALL be `hidden`. A thrown read, an unverified transaction, or an unknown environment SHALL be `hidden`.

#### Scenario: Sandbox is internal
- **WHEN** the verified app transaction environment is sandbox
- **THEN** the channel is `internal`

#### Scenario: Xcode is internal
- **WHEN** the verified app transaction environment is xcode
- **THEN** the channel is `internal`

#### Scenario: Production is hidden
- **WHEN** the verified app transaction environment is production
- **THEN** the channel is `hidden`

#### Scenario: Failed verification is hidden
- **WHEN** `AppTransaction.shared` throws or the transaction is unverified
- **THEN** the channel is `hidden`

### Requirement: Spike follows the distribution channel
The extraction spike and the variant B toggle SHALL be reachable only when `DistributionChannel` is `internal`. When the channel is `hidden`, dictation SHALL use variant A.

#### Scenario: Internal channel shows the spike
- **WHEN** the channel is `internal`
- **THEN** the spike runner is reachable

#### Scenario: Hidden channel hides the spike
- **WHEN** the channel is `hidden`
- **THEN** the spike runner is absent

#### Scenario: Variant B stays off when hidden
- **WHEN** the channel is `hidden` and the variant B toggle value is on
- **THEN** dictation uses variant A

#### Scenario: Variant B is selectable when internal
- **WHEN** the channel is `internal` and the variant B toggle is on
- **THEN** dictation uses variant B

### Requirement: Debug launch override
A DEBUG build SHALL accept a launch argument that sets the channel to `internal` or `hidden` before the first frame and SHALL skip `AppTransaction.shared` in that case. A Release build SHALL ignore that argument.

#### Scenario: UI test forces the channel
- **WHEN** a DEBUG build launches with the internal test argument
- **THEN** the spike runner is reachable without a StoreKit read
- **WHEN** a DEBUG build launches with the hidden test argument
- **THEN** the spike runner is absent
