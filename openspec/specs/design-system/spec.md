# design-system Specification

## Purpose
Shared visual tokens, opaque content controls, and the appointment layout breakpoint. Content stays opaque. Liquid Glass stays on system navigation and toolbar chrome.

## Requirements

### Requirement: Semantic theme tokens
The app SHALL expose Direction A semantic colors for canvas, card, subtle surface, hairline border, primary text, secondary text, accent, accent soft, accent ink, and destructive. Each color SHALL have Light, Dark, and High Contrast variants in the asset catalog. Views SHALL read those colors through the theme, not through raw `Color(red:)` or `Color(hex:)` values.

#### Scenario: Light canvas
- **WHEN** the appointment shell is shown in Light mode
- **THEN** the content canvas SHALL use `#F5F7F6` and cards SHALL use `#FFFFFF`

#### Scenario: Dark canvas
- **WHEN** the appointment shell is shown in Dark mode
- **THEN** the canvas, card, text, and accent colors SHALL come from the Dark variants of the same token names

### Requirement: Shared opaque primitives
The app SHALL provide `OsteoCard`, `OsteoTextField`, `OsteoSegmentedControl`, and `OsteoChoiceChips`. Cards and inputs SHALL be opaque. Interactive controls SHALL keep a minimum height of 44 pt, scaled with Dynamic Type where the control is a layout metric.

#### Scenario: Card surface
- **WHEN** appointment content is shown on the canvas
- **THEN** the content SHALL sit on an opaque card with a hairline border

### Requirement: Liquid Glass stays on system chrome
Liquid Glass SHALL apply only to system navigation and toolbar chrome. Content cards, inputs, chips, and the step selector SHALL NOT use `.glassEffect` or translucent materials. The app SHALL NOT paint custom backgrounds behind navigation bars or toolbars, and SHALL NOT set `.presentationBackground` on sheets or popovers.

#### Scenario: Appointment content
- **WHEN** an appointment is open
- **THEN** the stepper and content cards SHALL be opaque, and the toolbar SHALL keep the system chrome

### Requirement: Container width breakpoint
The root container width SHALL be measured with `onGeometryChange` and published as `osteoLayoutWidth`. A width of 900 pt or more SHALL count as a wide layout. Below 900 pt, opening an appointment SHALL collapse the split-view sidebar, and single-column content SHALL use a maximum width of 720 pt.

#### Scenario: Portrait appointment
- **WHEN** the root container is narrower than 900 pt and the user opens an appointment
- **THEN** the sidebar SHALL collapse and the appointment title SHALL remain readable

#### Scenario: Wide appointment
- **WHEN** the root container is at least 900 pt wide and the user opens an appointment
- **THEN** the split-view sidebar MAY remain visible

### Requirement: Token guard
CI SHALL fail when a Swift view file outside `OsteoTheme` introduces `Color(red:`, `Color(hex:`, or `.font(.system(size:`. The token guard SHALL NOT keep an allowlist of unmigrated Step 1–4 or Safety Checklist files.

#### Scenario: New raw color
- **WHEN** a new appointment-shell file contains `Color(red:`
- **THEN** the token guard SHALL fail

#### Scenario: Empty allowlist
- **WHEN** the token guard runs
- **THEN** it SHALL scan `InspectionStep.swift`, `GeneralExamStep.swift`, and `SafetyChecklistView.swift`

### Requirement: Migrated documentation surfaces
Steps 1–4, the safety checklist, and the patient editor SHALL use opaque Direction A cards and fields. Content SHALL NOT use frameless `TextField`s. Wide layouts of 900 pt or more SHALL use two columns. Narrow layouts SHALL use one column with a maximum width of 720 pt. Wide Step 2 SHALL keep the body sketch on the left and the category chips on the right. A wide follow-up safety checklist SHALL keep current answers on the left and previous answers on the right.

#### Scenario: Wide step 3
- **WHEN** the root container is at least 900 pt wide and Step 3 is open
- **THEN** the system check SHALL sit in a left card and each system SHALL offer its three states in one segmented row

#### Scenario: Narrow step 1
- **WHEN** the root container is narrower than 900 pt and Step 1 is open
- **THEN** dictation, prior visit, and anamnesis fields SHALL stack in one column

#### Scenario: Wide step 2
- **WHEN** the root container is at least 900 pt wide and Step 2 is open
- **THEN** the body sketch SHALL sit in the left card and the category chips SHALL sit on the right
