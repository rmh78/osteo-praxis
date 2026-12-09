# Design

## Context

C03 stores every visit on one `Appointment` row. Step 2 is `visualFindingsNote` plus a sentence that a body sketch comes later. C04 added more string columns on that same row and left `StoreSchemaMark` at `c03`.

Two shapes were compared. A child `Inspection` model with a pin relationship gives the sketch its own delete rule and makes Step 2 assemble two objects. Columns on `Appointment` keep one row as the visit, which is how the note already works, and SwiftData defaults open an older store. The column shape is the one to build.

## Data model

`InspectionPin` is a value.

- `id: UUID`
- `view`: `front`, `back`, or `side`
- `x` and `y`: `Double` in `0...1`, clamped when the pin is created and when JSON is decoded. A non-finite number becomes 0.
- `category`: posture and asymmetry, scar, skin change, swelling and edema, tissue and relief, or guarding and movement
- `side`: `left`, `right`, `bilateral`, `midline`, or unset
- `note`: `String`, empty when omitted

`InspectionGeometry.suggestedSide` reads the clamped `x`.

- Front: below 0.42 is the patient's right, above 0.58 is the patient's left, and the band between them is midline.
- Back: below 0.42 is the patient's left, above 0.58 is the patient's right, and the band between them is midline.
- Side: always unset. The screen shows "Patientenseite wählen" or "Choose patient side" until the osteopath picks a side.

The six categories live in one registry. Each entry has a string key, an SF Symbol, and a fixed color. The symbol and the color both differ, so the category is not told by hue alone.

## Persistence

New `Appointment` columns use SwiftData defaults. `StoreSchemaMark.current` stays `c03`.

- `breathing` and `skin`, default `""`
- `inspectionDirectionRaw`, default `""`, read as `feetToHead`, `headToFeet`, or unset
- `inspectionFigureRaw`, default `""`. An empty or unknown value is female. Stored values are `female` and `male`.
- `postureTypeRaw`, default `""`, read as `unremarkable`, `anterior`, `posterior`, or unset
- `inspectionPinsJSON`, default `"[]"`

`InspectionPins.decode` returns an empty list for empty or invalid JSON. `visualFindingsNote` is still a plain string and is not rewritten. The follow-up snapshot does not gain the new fields.

## Screen

`InspectionStep` replaces the placeholder. A regular width class puts the sketch on the leading side and the fields in a scroll view on the trailing side. A compact width stacks the sketch above the fields.

The sketch draws one template image for the selected figure and view. The six images are female and male, each with Front, Back, and Side. They share one canvas aspect, so a pin keeps its normalized point when the figure changes. Patient sex is not stored on the patient record, so a new or older appointment starts on the female figure. Front labels the left edge R and the right edge L. Back swaps those letters. Side draws no letters.

The six categories sit in a chip bar above the sketch. Each chip shows the color, the symbol, and the category name. The figure control is a segmented bar for Frau and Mann, or Female and Male. The view control is a separate segmented bar with a divider between Front, Back, and Side.

Opening an appointment hides the patient list (`NavigationSplitViewVisibility.detailOnly`). The sidebar button in the navigation bar brings it back. Leaving the appointment shows the patient list again.

A tap on empty canvas creates a pin for the active view, using the selected category and the suggested side, then selects that pin. A tap on a pin selects it. A drag moves it and clamps the point. The row edits category, patient side, and note, and deletes the pin. Tapping the selected posture chip clears it. Direction stays unset until chosen.

Direction, breathing, and skin carry the caption "Schulablauf" or "School flow". The posture chip and the general note do not.

The appointment header stays in the form. Step 2 itself sits under that form so the sketch gets the remaining height.

## Tests

Unit tests call `InspectionGeometry`, `InspectionPins`, and an in-memory `Appointment`. UI tests place a pin, switch to Side, choose a patient side, edit breathing and skin, and delete a pin. Screenshots use the iPad Air 11-inch (M4) simulator. This Mac has the iOS 27.0 runtime. iOS 27.2 is not installed here.

## Non-goals

No position tabs. No pencil drawing. No score and no suggested pin.
