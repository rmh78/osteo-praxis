# Spec Delta

## ADDED Requirements

### Requirement: Patient list toolbar title
The patient-list title SHALL render fully as "Patienten" in German and "Patients" in English, in portrait and landscape. The top bar SHALL keep Add and More. Settings SHALL open from More.

#### Scenario: Landscape title
- **WHEN** the patient list is visible on iPad Air 11-inch landscape
- **THEN** the sidebar title SHALL show "Patienten" or "Patients" in full

#### Scenario: Settings from More
- **WHEN** the user opens More on the patient list and taps Settings
- **THEN** the settings screen SHALL open
