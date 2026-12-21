# Spec Delta

## ADDED Requirements

### Requirement: Wide Step 2 sketch and category chips
When the root container is at least 900 pt wide, Step 2 SHALL keep only the figure and view controls above the body sketch in the left card. The six category chips SHALL sit in a two-column grid at the top of the right column. Every category label SHALL remain fully visible. The stepper SHALL stay visible. Existing pin and marker identifiers SHALL stay unchanged.

#### Scenario: Landscape sketch
- **WHEN** the root container is at least 900 pt wide and Step 2 is open
- **THEN** the left card SHALL show the figure and view controls above a large body sketch, and the category chips SHALL sit on the right

#### Scenario: Category labels stay complete
- **WHEN** Step 2 is open in German or English, in portrait or landscape
- **THEN** every pin-category chip SHALL show its full label, including "Schonhaltung / Bewegung" and "Guarding / Movement"
