# calendar Specification

## Purpose
A local appointment calendar that the therapist maintains on the iPad, with no server, no online booking and no EventKit sync.

## Requirements

### Requirement: Appointments (planned)
The app SHALL let the user create, move, resize and cancel appointments (patient, start, duration default 60 min,
type first visit/follow-up, status planned/done/cancelled/no-show, note) in day and week views.

#### Scenario: Create in week view
- **WHEN** the user long-presses a free slot in week view and picks a patient
- **THEN** an appointment SHALL be created at that slot with the default duration

#### Scenario: Overlap warning
- **WHEN** a new appointment overlaps an existing one
- **THEN** the app SHALL show a non-blocking warning and still allow saving

### Requirement: Appointment type derived (planned)
New appointments SHALL default to "first visit" when the patient has no documented case in an open episode,
otherwise to "follow-up"; the user can change it.

#### Scenario: Default type
- **WHEN** creating an appointment for a patient with an open episode
- **THEN** the type SHALL default to follow-up

### Requirement: Local only (planned)
The calendar SHALL NOT write to the system calendar (EventKit) or any server in v1.

#### Scenario: No EventKit
- **WHEN** the app is built
- **THEN** it SHALL NOT declare calendar usage descriptions or link EventKit
