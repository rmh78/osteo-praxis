# Spec Delta

## ADDED Requirements

### Requirement: New patient selection
Saving a newly created patient SHALL set `selectedPatientID` to that patient's `patientID`, so patient detail opens without a second tap.

#### Scenario: Save selects the new patient
- **WHEN** the user creates a patient named "Nora Beispiel" and taps Save
- **THEN** the list SHALL show Nora Beispiel and patient detail for Nora Beispiel SHALL be visible

### Requirement: Save and start first appointment
The create-patient editor SHALL offer **Save & Start First Appointment**. That action SHALL create the patient, select the patient, create an in-progress first appointment starting now, and open Step 1.

#### Scenario: Start first appointment from the editor
- **WHEN** the user enters a name and taps Save & Start First Appointment
- **THEN** Step 1 of a first appointment SHALL open for that patient
