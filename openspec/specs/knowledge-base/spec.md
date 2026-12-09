# knowledge-base Specification

## Purpose
A self-authored, reviewed knowledge base that the user searches on her own initiative and that is never linked to patient data. Later stage, not in v1.

## Requirements

### Requirement: Self-authored reference (planned)
Entries (structures, tests, techniques, notation) SHALL be authored by the team; each entry SHALL have author,
reviewer, review date and status (draft / approved). Only entries approved by the practising therapist SHALL be visible in the
practice view. Drafts by any helper, human or AI, count as drafts, never as approval.

#### Scenario: Unapproved hidden
- **WHEN** an entry has status draft
- **THEN** it SHALL NOT appear in search results outside the editor

### Requirement: User-initiated search, no patient link (planned)
Search SHALL be started only by the user typing or tapping a term. Results SHALL NOT be filtered, ranked or
triggered by patient data, and entries SHALL NOT be stored in or linked to cases.

#### Scenario: From a case
- **WHEN** the user opens search while in a case
- **THEN** the search field SHALL be empty and results SHALL be identical to a search outside the case
