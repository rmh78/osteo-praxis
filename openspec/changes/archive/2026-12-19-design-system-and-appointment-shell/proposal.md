# Proposal

## Why

The appointment screen spends vertical space on a capped `Form`, a 2×2 step grid, and a permanent date card. Portrait titles get crushed. There is no shared color, spacing, or control language, so later step redesigns would keep inventing local styles.

## What Changes

- Add Direction A tokens (`OsteoTheme`, "Klinische Ruhe: Salbei & Papier") in the asset catalog, with Light, Dark, and High Contrast variants.
- Add shared opaque primitives: `OsteoCard`, `OsteoTextField`, `OsteoSegmentedControl`, `OsteoChoiceChips`.
- Replace the appointment `Form` cap and custom metadata block with native toolbar chrome, a date and status popover, a prominent Complete action, and Delete in an overflow control.
- Replace the 2×2 step grid with one row of four steps.
- Measure root container width with `onGeometryChange` and collapse the split-view sidebar below 900 pt.
- Add a token guard that fails on new raw `Color(red:`, `Color(hex:`, or `.font(.system(size:` outside the theme, with an allowlist for Step 1–4 and Safety Checklist files that PR 2 will migrate.

## Capabilities

### New Capabilities

- `design-system`: Semantic tokens, opaque content primitives, layout-width breakpoint, Liquid Glass restricted to system chrome, and the token guard.

### Modified Capabilities

- `case-workflow`: The appointment shell uses native toolbar chrome and a single-row four-step selector. The stepper does not repeat a second step title.
- `localization`: New appointment-shell strings exist in German and English.
- `working-hypothesis`: The finish gate names the shortened Complete action.

## Impact

- Appointment documentation, gates, dictation, and persistence stay the same.
- Step 1–4 and Safety Checklist internals stay as they are, hosted in the new shell.
- UI tests keep the existing accessibility identifiers. Status and kind stay queryable on the appointment screen.
- This change stays documentation-only. It does not generate diagnoses, red-flag alerts, or treatment suggestions.

## Non-goals

- Restyling the internal contents of Steps 1–4 or the Safety Checklist.
- Liquid Glass on cards, inputs, sheets, or popovers.
- Network calls, real patient data, or MDR-regulated suggestions.
