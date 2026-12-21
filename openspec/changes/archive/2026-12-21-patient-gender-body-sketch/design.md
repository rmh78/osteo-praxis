# Design

## Context

`Patient` stores name, date of birth, and contact note. `Appointment.inspectionFigureRaw` stores the Step 2 figure. `InspectionStep` binds a Frau / Mann `OsteoSegmentedControl` to that appointment field. An empty raw value renders the female sketch.

## Data shape

Gender lives on `Patient`.

- `PatientGender` has `female`, `male`, and `notSpecified`.
- New patients default to `notSpecified`.
- `PatientGender.bodyFigure` maps `female` and `notSpecified` to `InspectionBodyFigure.female`, and `male` to `InspectionBodyFigure.male`.
- `InspectionStep` reads `appointment.patient?.gender.bodyFigure`. A missing patient falls back to the female sketch.
- `Appointment.inspectionFigureRaw` is deleted. Step 2 has no figure binding.

Rejected alternative: keep the appointment override and hide the switcher. That leaves two sources of truth.

Rejected alternative: add a third neutral silhouette. The app has female and male assets only. Not specified uses the existing female default and the design records that mapping.

## Patient editor

`PatientEditor` adds a labeled `OsteoSegmentedControl` with the three gender values. Create and edit both save the selection. The control uses existing theme tokens.

## Step 2

The left card keeps the view control and the body sketch. The figure switcher is gone. Pins stay on the appointment. Changing gender in the editor changes the sketch on the next Step 2 open. Pins keep their normalized coordinates.

## Seed

`Ada Beispiel` is Female. `Theo Müller` is Male. Both remain fictional test data.

## Token guard

`ALLOWLIST` stays empty. New editor code uses existing theme tokens.

## Screenshots

UI tests capture `PatientEditor` with the gender field, Ada's female Step 2 sketch, and Theo's male Step 2 sketch, in German and English, portrait and landscape. Files land in `docs/screenshots/patient-gender-body-sketch/`.
