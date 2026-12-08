# Proposal

## Why

Step 4 can open before the osteopath has recorded the safe signs for this appointment. The checklist has to stay a manual document. It must not score, combine, or fill itself from dictation.

## What Changes

- Ship 12 editable safe-sign items in German and English. New appointments snapshot the active list. Past appointments keep the text and answers they already stored.
- Each item is yes, no, or not assessed. Any yes shows one static hint and requires a decision plus a rationale before Step 4 opens.
- A follow-up shows the previous completed checklist read-only and offers "Confirm unchanged". That action is never pre-selected. It stores the prior appointment id, the confirmation time, and the frozen prior items, then unlocks Step 4.
- Settings can add, edit, and remove items. Dictation of "nachts schlimmer" does not tick or propose an item.
- The checklist header shows the app-addition marker.
- TestFlight builds compile the fictional sample patient. The Release configuration does not, so an App Store archive cannot contain that fixture.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `safety-checklist`: The follow-up choice is explicit, the rationale is required with a yes, and the shipped list is the 12 named items.
- `case-workflow`: Tapping Step 4 while the checklist is incomplete shows the checklist and keeps treatment locked. Completing the checklist unlocks Step 4 immediately.
- `localization`: The new checklist and settings strings exist in German and English.
- `patients`: The fictional sample patient is compiled for Debug and the TestFlight configuration, and omitted from Release.

## Impact

- One JSON column on `Appointment`, default empty. `StoreSchemaMark` stays `c03`.
- The item catalog lives in UserDefaults. It is not patient data.
- UI tests use the fictional seed patients only.

## Non-goals

- Scoring, weighting, traffic-light severity, or region-based automatic items.
- AI or dictation that ticks, suggests, or writes a checklist answer.
- Episodes, exam timers, and a diagnosis or red-flag alert.
