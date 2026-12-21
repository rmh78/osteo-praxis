# Proposal

## Why

Step 2 currently stores a Frau or Mann figure on the appointment and shows a switcher above the body sketch. Gender belongs on the patient record. The osteopath should set it once in master data, and the sketch should follow that value.

## What Changes

- Add gender to the patient record with three values: Female (`Frau` / `Female`), Male (`Mann` / `Male`), and Not specified (`Keine Angabe` / `Not specified`).
- Show that field in `PatientEditor` for create and edit, in German and English, with Direction A controls.
- Drive the Step 2 body sketch from the active patient's gender. Female uses the female sketch. Male uses the male sketch. Not specified uses the female sketch.
- Remove the Step 2 Frau / Mann switcher and the per-appointment figure override.
- Set the synthetic seed patients: Ada Beispiel is Female, Theo Müller is Male.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `patients`: Patient master data includes gender. The editor exposes the three localized values.
- `examination-findings`: Step 2 picks the sketch from the patient's gender and has no figure switcher.
- `case-workflow`: Wide Step 2 keeps only the view control above the body sketch.
- `localization`: Patient gender strings exist in German and English.

## Impact

- Gender is documentation master data. The app does not diagnose, score, or recommend treatment from it.
- There are no production patients. The schema change needs no migration shim.
- Screenshots use the synthetic seed patients Ada Beispiel and Theo Müller, plus a created Not specified patient in tests.

## Non-goals

- A gender-neutral body sketch asset.
- Showing gender on the patient list or detail beyond the editor.
- Network calls, real patient data, or MDR-regulated suggestions.
