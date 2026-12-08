# Design

## Context

Step 3 lived in the appointment form as an examination note, a main symptom, and one hypothesis field. Finish already refused an empty hypothesis and switched the stepper to Step 3, but it did not show the school grid.

Two shapes were compared. Separate JSON columns for systems, tests, chips, and dysfunctions would make every save touch four strings. One `examJSON` document matches `safetyJSON` and `inspectionPinsJSON`: the visit has one exam record, and the screen reads that record. The hypothesis sentence stays on `Appointment.hypothesis`, because completion, the prior-visit snapshot, and the sample patient already use that string.

## Data model

`GeneralExam` holds inspection reviewed, the ten `SystemExamEntry` values in catalog order, test rows, spinal notations, an optional leading system and note, dysfunction rows, and optional time order. `GeneralExam.decode` returns the blank exam for an empty or unreadable string, then inserts any missing system as not assessed. Nothing in that blank exam is a finding.

A system is open when its quick test is blank. `ExamProgress.mark` is empty while the exam and the hypothesis are still the blank, in progress after the first edit until every system has a quick test, every test row has a side, and the hypothesis has text, and done only then. Open systems never disable a step button.

A test row stores system, region, free-text name, optional side, optional result, and result text. Missing side is the incomplete flag. Spinal notation stores segment, `nsr` / `frs` / `ers`, and patient side. The chip text is derived: German `li` / `re` / `bds` / `med`, English `L` / `R` / `B` / `M`. The motion code is not translated.

Dysfunction autocomplete reads `DysfunctionCatalog.patterns` (`ERS`, `FRS`, `NSR`), the static structure list, and names the osteopath saves on purpose. The suggestion function takes those arrays and no appointment.

## Screen

Step 3 uses the same full-width detail as Step 2, with the patient list collapsed. The legend names school flow and app addition. Systems sit in the left column. Tests, the spinal editor, the leading system, and the hypothesis sit in the right column. State names, the long system titles, and the four patient-side words wrap instead of truncating.

The leading-system menu starts on "Keine Auswahl" / "No selection". Dysfunction rows start with no rank. The spinal draft is cleared after a chip is stored.

The appointment form stays short on Step 3 so the exam can use the rest of the iPad. The open-system names sit in a wrapping bar directly under that form, next to the stepper, and stay there after the osteopath leaves Step 3. The bar does not sit inside the short form, where the names would be clipped.

Tapping complete with an empty hypothesis sets the missing message, selects Step 3, and focuses the hypothesis field. A filled hypothesis completes the appointment.

## Tests

Unit tests cover the blank exam, open systems, a test row without a side, both chip languages, the finish result, and suggestions that ignore a string which exists only as patient text. UI tests drive a new appointment for Theo Müller through the grid, one chip, two dysfunction ranks, and the blocked finish, in German and English.

Screenshots use the iPad Air 11-inch (M4) simulator. This Mac has the iOS 27.0 runtime. iOS 27.2 is not installed.

## Non-goals

No template apply, no global sheet, no NRS, no neuro-test block, no anamnesis carry-over, no follow-up confirmation.
