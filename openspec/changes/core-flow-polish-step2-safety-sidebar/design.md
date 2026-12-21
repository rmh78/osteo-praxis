# Design

## Context

`InspectionStep` already splits at `osteoLayoutWidth >= 900`. The left card still stacks figure, view, and six category chips above the sketch. In landscape those chips use a three-column grid, so "Schonhaltung / Bewegung" truncates and the sketch loses height. `SafetyChecklistView` is one vertical stack, so a follow-up shows "Vorherige Angaben" before the current items. `PracticeRoot` puts Settings, Add, and More on the sidebar toolbar, which truncates "Patienten" on iPad Air 11-inch landscape.

## Data shape

Layout ownership stays on the environment.

- `osteoLayoutWidth >= 900` is the wide breakpoint.
- Each affected view reads that width and chooses the wide or narrow arrangement.
- Single-column content keeps `maxWidth: 720`.

Rejected alternative: shrink chip type or keep the three-column chip grid above the sketch. That still crowds the sketch and still truncates the longest German label.

## Step 2

Wide Step 2 keeps the left card for the figure control, the view control, and the body sketch. The sketch uses the remaining card height after those two compact controls, so it occupies most of the card and stays easy to tap. The stepper stays visible.

The six category chips move to a two-column grid at the top of the right column, above pin rows and posture fields. Chip labels wrap. They do not truncate.

Narrow Step 2 keeps the current stack: figure, view, two-column chips, then the sketch.

Pin, marker, figure, view, and category accessibility identifiers stay the same.

## Safety checklist

Wide follow-up uses `OsteoColumns`.

- Left: header, remaining count, confirmation, the four decision cards, and the current items.
- Right: "Vorherige Angaben" when the previous checklist is complete.

A first visit has no previous answers. The wide first-visit checklist stays one balanced column.

Narrow layouts keep the current single-column order, including previous answers above the current items, with a 720 pt maximum.

Decision cards keep the accent border, `osteoAccentSoft` fill, and selected badge.

## Sidebar

The patient-list top bar keeps Add and More. Settings and Archive move into More. `settings.open` stays the Settings identifier. The overflow control is `patient.more`.

## Token guard

`ALLOWLIST` stays empty. New layout code uses existing theme tokens.

## Screenshots

UI tests capture Step 2, the safety checklist, and the patient list in German and English, portrait and landscape. Files land in `docs/screenshots/core-flow-polish-step2-safety-sidebar/`.
