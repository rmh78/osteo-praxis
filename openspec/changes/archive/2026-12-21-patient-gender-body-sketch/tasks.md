# Tasks

## 1. OpenSpec

- [x] 1.1 Write the patients, examination-findings, case-workflow, and localization deltas.

## 2. Model and editor

- [x] 2.1 Add `PatientGender` and store it on `Patient`. Default new patients to Not specified.
- [x] 2.2 Expose the three localized values in `PatientEditor` for create and edit.
- [x] 2.3 Set Ada Beispiel to Female and Theo Müller to Male in the synthetic seed.

## 3. Step 2

- [x] 3.1 Drive the body sketch from the active patient's gender.
- [x] 3.2 Remove the Step 2 figure switcher and `Appointment.inspectionFigureRaw`.

## 4. Guard and verification

- [x] 4.1 Add unit and UI tests for editor save, Ada female sketch, Theo male sketch, Not specified default sketch, and absence of the Step 2 switcher.
- [x] 4.2 Capture DE and EN portrait and landscape screenshots. Run the build, unit tests, UI tests, string catalog check, network guard, theme token guard, and `openspec validate --all --strict`.
