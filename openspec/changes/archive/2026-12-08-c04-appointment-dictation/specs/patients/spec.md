# Spec Delta

## ADDED Requirements

### Requirement: Archive instead of swipe delete
The patient list SHALL NOT delete a patient from a destructive full swipe. Trailing swipe SHALL archive the patient. Archive MAY complete as a full swipe because it is reversible. A toolbar toggle SHALL switch the list to archived patients.

#### Scenario: Archive hides the patient
- **WHEN** `showArchived` is false and a patient has `archivedAt` set
- **THEN** `PatientListFilter.visible` SHALL omit that patient

#### Scenario: Unarchive
- **WHEN** an archived patient is unarchived
- **THEN** the patient SHALL appear in the default list and SHALL NOT appear in the archived list

#### Scenario: Archived list
- **WHEN** `showArchived` is true
- **THEN** the list SHALL show only archived patients and search SHALL still apply

### Requirement: Confirmed patient delete
Patient detail SHALL present Delete. Confirming SHALL cascade-delete the patient's appointments. The confirmation text SHALL include `PatientDeletion.appointmentCount`.

#### Scenario: Count in the dialog
- **WHEN** the osteopath deletes Ada Beispiel, who has two appointments
- **THEN** the confirmation dialog is `patient.delete.confirm`, the action is `patient.delete.confirm.action`, and the label contains `2`

### Requirement: Confirmed appointment delete
The appointment screen SHALL present Delete with a confirmation. Confirming SHALL delete that appointment row only. The appointment list SHALL NOT offer instant swipe delete.

#### Scenario: Delete one appointment
- **WHEN** the osteopath confirms appointment delete
- **THEN** that row is gone and the patient remains
