# Spec Delta

## ADDED Requirements

### Requirement: Test-set screen follows the distribution channel
The test-set list SHALL be reachable from free dictation only when `DistributionChannel` is `internal`. When the channel is `hidden`, free dictation SHALL stay available and the test-set control SHALL be absent. The test-set sentences stay the bundled fictional set.

#### Scenario: Internal channel opens the list
- **WHEN** the channel is `internal` and the osteopath opens the test set
- **THEN** the test-set list is shown

#### Scenario: Hidden channel has no test-set control
- **WHEN** the channel is `hidden`
- **THEN** the test-set control is absent and free dictation remains available
