# Tasks

## 1. License file

- [x] 1.1 Add `LICENSE` at the repo root with the SPDX MIT text and `Copyright (c) 2026 Harald Reinmüller`. Verify by reading `LICENSE`.
- [x] 1.2 Add a `## License` section to `README.md` and remove the status sentence that says reuse terms are unset. Verify by reading `README.md`.
- [x] 1.3 Run `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`. No screen changed, so there is no simulator screenshot.

## Workflow follow-up

- Archive with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 archive add-mit-license --skip-specs --yes` as the last commit.
- Run `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict` again after the archive.
