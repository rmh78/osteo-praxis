# Proposal

## Why

The repository has no `LICENSE` file. The README says reuse terms stay unset until that file exists.

## What Changes

- Add a root `LICENSE` file with the SPDX MIT license text and the copyright line `Copyright (c) 2026 Harald Reinmüller`.
- Replace the README status note that reuse terms are unset with a `## License` section that points at `LICENSE`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This change sets `skip_specs: true`. It does not change a requirement.

## Impact

- This change does not touch the MDR boundary. No app code changes. The app still documents what the osteopath records. It does not generate a diagnosis, a red-flag alert, or a treatment suggestion.
- No patient data is added. No screen changes, so this pull request has no simulator screenshots.
- `docs/roadmap.md` has no item for this change.
- `project.yml` has no license field. No package manifest is present.
