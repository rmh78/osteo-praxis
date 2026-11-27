# Spec Delta

## ADDED Requirements

### Requirement: Sample patient build flag
A TestFlight build SHALL compile the fictional seed patients and SHALL install them when the store is empty.
An App Store build SHALL NOT contain that fixture. The fixture SHALL be compiled only when the build
configuration defines `SAMPLE_PATIENT`. The Release configuration SHALL NOT define that flag.

#### Scenario: TestFlight store is empty
- **WHEN** a TestFlight build launches with an empty store
- **THEN** the fictional sample patient and the example appointment data SHALL be present

#### Scenario: App Store archive
- **WHEN** the app is archived with the Release configuration
- **THEN** the sample patient fixture SHALL NOT be part of the binary
