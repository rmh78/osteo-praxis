# Spec Delta

## ADDED Requirements

### Requirement: Wide safety checklist columns
When the root container is at least 900 pt wide and a follow-up has previous safety answers, the checklist SHALL use two columns. Current items and the four decision cards SHALL sit on the left. Previous answers SHALL sit on the right. Below 900 pt the checklist SHALL stay one column with a maximum width of 720 pt.

#### Scenario: Follow-up landscape
- **WHEN** a follow-up safety checklist opens on a container at least 900 pt wide
- **THEN** the current items SHALL be reachable without scrolling past the previous answers, and the previous answers SHALL sit on the right

#### Scenario: Narrow checklist
- **WHEN** the safety checklist opens on a container narrower than 900 pt
- **THEN** the checklist SHALL stack in one column

#### Scenario: First visit stays balanced
- **WHEN** a first-visit checklist opens on a container at least 900 pt wide
- **THEN** the checklist SHALL stay one balanced column
