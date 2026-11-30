# Findings — Scaffold peek to NGE package conventions (#1)

## Issue context

**If we do it:** the package starts with the structure, checks and docs every NGE package carries, so the pipeline functions from the first-user repo's issue 44 land in a working package. **If we never do:** each convention gets added by hand as it's missed, and the first function PR also carries the setup.

### Problem

`peek` exists as an empty private repo (the first-user repo's issue 48). Before the first-user repo's issue 44 (the core pipeline) starts, it needs the package skeleton our conventions expect.

### Proposed Solution

- Package skeleton per the conventions repo's `conventions/r-packages.md`: DESCRIPTION (with the tagline), NAMESPACE, `R/`, testthat, `.Rbuildignore` (including `^research$` and `^planning$`), LICENSE, README, NEWS.md
- `planning/` structure, `CLAUDE.md` through `/claude-md-init`, `.claude/visibility` set to `internal` until it goes public
- CI and pkgdown set up but not published: the repo stays private until a well-tested release (owner, 2026-11-14)
- CITATION.cff
- A `peek` row in the conventions repo's `ecosystem.yml` (kind `tool`, status `active`)
- Transfer the first-user repo's issue 44, the first-user repo's issue 45, the first-user repo's issue 46 and the first-user repo's issue 47 here, then repoint their cross-references to the new numbers

Relates to the first-user repo's issue 48

## Exploration (2026-11-15)

- The repo was empty on origin and locally (no commits); root commit 28a042f made `main`.
- Reference package: flooded (DESCRIPTION, `.Rbuildignore`, `.lintr`, `dev/dev.R`).
- The conventions repo `templates/`: `R-CMD-check.yaml`, `pkgdown.yaml` (both call `NewGraphEnvironment/flows` `@v1`), `make_hexsticker.R`.
- flows `r-pkgdown.yaml@v1` takes `deploy: false` (build and check only). flows is public, so a private repo can call it.
- `pkgdown-publishing.md`: Pages from a private repo is public, so the site must not deploy until the package goes public.
- Main protection: 14 of 29 tool repos carry "Protect main", 15 do not, and the ruleset's admin bypass makes it inert for every session. Filed as the conventions repo's issue 867; peek gets none for now (owner).
