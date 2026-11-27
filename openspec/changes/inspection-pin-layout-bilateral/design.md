# Design

## Context

`InspectionPin` already stores one view, one normalized point, one category, and an optional patient side. The pin row laid the category menu on its own line and the four side choices in a two-by-two grid. The sketch drew one icon at `(x, y)` for every side, including bilateral.

Two shapes were compared. Storing a second x lets the two icons drift apart and adds a JSON field. Deriving the mirror from the stored x keeps one point as the visit record. The derived mark is the one to build.

## Data model

`InspectionPin` does not gain a field. `InspectionSketchMark` is a draw value with the pin id, a clamped x, a clamped y, and a role of `stored` or `mirror`.

`InspectionGeometry.marks(for:)` clamps first. A non-finite number becomes 0.

- Front or Back, side bilateral, and the mirror x different from the stored x: two marks. The mirror x is `1 - clamped x`, and y is unchanged.
- Front or Back at clamped x `0.5`: one stored mark. The two points are the same point.
- Side, and any side other than bilateral: one stored mark.

`InspectionGeometry.storedX(forDrag:role:)` clamps the finger x, then returns it for a stored mark and `1 - clamped` for a mirror mark. The grabbed icon stays under the finger.

`InspectionGeometry.showsPairedBadge(for:)` is true for bilateral on Side, and for bilateral on Front or Back when the marks collapse to one. A separated pair does not also draw the badge.

## Screen

The pin editor is one horizontal row. The order is the category menu, then left, right, midline, and bilateral. `ViewThatFits` tries subheadline, caption, then caption2, and a horizontal scroll only if those three overflow. Side labels use one line and do not ellipsize. The visible "Patientenseite" or "Patient side" heading is not a separate row. That string stays the accessibility label of the side group.

Front and Back draw both marks with the category symbol and color. The selection ring is on every mark of the selected pin. Hit testing uses both marks and the existing 28 point threshold. Tapping either mark selects the pin. A drag records the role of the mark that was grabbed.

Side draws the stored mark and, when the pin is bilateral, a paired badge whose accessibility label is the existing bilateral string. The side figure is one profile, so a second x would not be a second body.

## Tests

Unit tests call `marks(for:)`, `storedX(forDrag:role:)`, and `showsPairedBadge(for:)`, including values outside 0...1, a non-finite x, and the midline. UI tests check that the menu and the four side words share one row, that a front bilateral pin has a mark on each side of the sketch, and that Side shows the badge and no mirror. Screenshots use the iPad Air 11-inch (M4) simulator. This Mac has the iOS 27.0 runtime. iOS 27.2 is not installed here.

## Non-goals

No schema change. No suggested pin. No position tabs.
