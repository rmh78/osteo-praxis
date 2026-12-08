# Spec Delta

## ADDED Requirements

### Requirement: Spike summary heading states the pass rule
The spike summary heading SHALL have a German value and an English value. Both values SHALL say that a pass is a match or an expected empty field.

#### Scenario: Catalog
- **WHEN** the string catalog is checked
- **THEN** the summary heading key has a translated German value and a translated English value, and each value names that pass rule
