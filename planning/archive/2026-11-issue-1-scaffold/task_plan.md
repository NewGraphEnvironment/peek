# Task: Scaffold peek to NGE package conventions (#1)

`peek` exists as an empty private repo (the first-user repo's issue 48). Before the first-user repo's issue 44 (the core pipeline) starts, it needs the package skeleton our conventions expect.

## Context

`NewGraphEnvironment/peek` was a private, **completely empty** repo at the start: no commits, so
there was no `origin/main` (`git ls-remote` returned nothing). `/planning-init` step 1b cannot
fetch a `main` that does not exist, so Phase 0 made a root commit on `main` first, giving the
branch and the PR a base. The issue has no comments.

Cross-reference footprint of the first-user repo's issue 44–#47 at the gate: the first-user repo issue bodies #43–#48 (bare
`#44…` in #48, qualified elsewhere), the first-user repo `CLAUDE.md` (one line), peek#1 body, and the memory
file. The conventions repo, the governance repo, knowledge tracked files: none.

## Decided at the gate (owner, 2026-11-15, plan approval)

1. **Root commit straight to `main`** holding only the `planning/` structure (no-args
   `/planning-init`), pushed to origin. Everything else goes through branch
   `1-scaffold-peek-to-nge-package-conventions` and a PR.
1b. **No "Protect main" ruleset on peek.** `r-packages.md` asks for one, but 14 of 29 tool
   repos have it, 15 don't. As written it lets repo admins bypass every time
   (`current_user_can_bypass: always` on link; the only collaborator is the org admin, and every
   session pushes as that admin), so it blocks nothing. The conventions repo's issue 867 sets out the
   findings and the options for a later decision.
2. **DESCRIPTION:** `Version: 0.0.0.9000`, `Date: 2026-11-15`, MIT + NGE Ltd., `Authors@R` as
   flooded (Irvine aut/cre with ORCID; NGE Ltd. cph/fnd).
   `Title: Turn Detection Records into What Was There and How Often It Was Missed`;
   `Description` opens with the tagline. (`URL` carries the pkgdown site too: see 3.)
3. **pkgdown builds in CI but never deploys:** caller passes `deploy: false`; GitHub Pages stays
   off. (Amended in Phase 2: `url:` is set in `_pkgdown.yml` and DESCRIPTION after all, because
   `pkgdown::check_pkgdown()` aborts without it in both; it is metadata and publishes nothing.)
4. **No functions, no prefix yet.** Only `R/peek-package.R` (package doc). The prefix and first
   tests land with #44.
5. **The no-upstream rule moves into peek's `CLAUDE.md`** (above the conventions repo's marker, same text as
   the first-user repo's 4a9d8d4, issue numbers updated), and the memory file + its `MEMORY.md` line are
   deleted once the repo holds it.
6. **Transfer the first-user repo's issue 44–#47 before opening the PR**, in order, so they become peek#2–#5.
7. **The conventions repo's row goes through its own small conventions-repo PR** from a worktree.

## Phase 0 — Base for the branch (done at baseline)

- [x] Root commit on `main`: `planning/` structure only; pushed; `origin/main` at 28a042f
- [x] File the conventions repo issue on the "Protect main" convention (decision 1b): the conventions repo's issue 867
- [x] Branch `1-scaffold-peek-to-nge-package-conventions` from `origin/main`; PWF baseline commit

## Phase 1 — Package skeleton

- [x] `DESCRIPTION` (decision 2), `Config/testthat/edition: 3`, `Roxygen: list(markdown = TRUE)`, `Depends: R (>= 4.1)`, `Suggests: testthat (>= 3.0.0)`
- [x] `LICENSE` + `LICENSE.md` via `usethis::use_mit_license("New Graph Environment Ltd.")`
- [x] `R/peek-package.R` (`"_PACKAGE"`); `NAMESPACE` + `man/` from `devtools::document()`
- [x] `tests/testthat.R` via `usethis::use_testthat(edition = 3)`
- [x] `.Rbuildignore` (flooded's list, incl. `^research$`, `^planning$`, `^\.claude$`, `^CITATION\.cff$`, `^pkgdown$`, `^dev$`, `^data-raw$`), `.gitignore`, `.lintr` (r-packages.md config), `peek.Rproj`
- [x] `NEWS.md` (`# peek 0.0.0.9000` — package scaffold)
- [x] `README.md` per `readme.md`: what it is (tagline + one or two sentences on the decision it informs), status (private, under development; goes public on a well-tested release), install via `pak::pak("NewGraphEnvironment/peek")`
- [x] `dev/dev.R` recording each setup step; `data-raw/make_hexsticker.R` from the conventions repo's template, run → `man/figures/logo.png`

## Phase 2 — CI and pkgdown, not published

- [x] `.github/workflows/R-CMD-check.yaml` from the conventions repo's template (flows `@v1`)
- [x] `.github/workflows/pkgdown.yaml` from the conventions repo's template with `with: deploy: false` and a comment saying why (private until a well-tested release, owner 2026-11-14)
- [x] `_pkgdown.yml`: `template: bootstrap: 5`, `url:` set (decision 3, amended)
- [x] Confirm Pages is off: `gh api repos/NewGraphEnvironment/peek/pages` → 404

## Phase 3 — Citation

- [x] `/citation-cff`: `CITATION.cff` from DESCRIPTION (no DOI: Zenodo needs a public repo), `inst/CITATION`, and `.github/workflows/update-citation-cff.yaml` (flows caller)

## Phase 4 — CLAUDE.md and visibility

- [x] `.claude/visibility` = `internal`
- [x] `/claude-md-init`, with the no-upstream rule above the marker (decision 5)
- [x] Delete memory `no-course-instructor-contact.md` and its `MEMORY.md` line

## Phase 5 — the conventions repo's `ecosystem.yml` row (the conventions repo's PR)

- [x] Worktree off the conventions repo's `origin/main`; add `- repo: peek`, `kind: tool`, `tagline: "Turns detection records from any survey into what was there and how often it was missed"`, `status: active` (no `showcase`/`readme`: private)
- [x] `uv run --script scripts/ecosystem/ecosystem_registry.py check` passes; PR opened: the conventions repo's issue 868

## Phase 6 — Transfer the first-user repo's issue 44–#47 and repoint

- [x] `gh issue transfer` 44, 45, 46, 47 → `NewGraphEnvironment/peek` in order; new numbers 44→#2, 45→#3, 46→#4, 47→#5
- [x] Repoint references to the new numbers: the four transferred bodies (each other: `the first-user repo's issue 4x` → `#N`; keep the first-user repo's issue 43/#6/#15/#48 qualified), the first-user repo's issue 43 and #48 bodies (bare `#44…` → `NewGraphEnvironment/peek#N`), peek#1 body, the first-user repo `CLAUDE.md` (one commit in a first-user repo worktree, pushed), and the PWF files here
- [x] Re-search: no remaining `the first-user repo's issue 4[4-7]` in issue bodies or tracked files of peek, the first-user repo, the conventions repo, the governance repo, knowledge

## Owed at the end (reported, done after merge)

- [ ] the conventions repo's `ecosystem.yml` PR merged
- [ ] Post-merge CI on peek `main`: R-CMD-check, pkgdown build (no deploy), update-citation-cff all green

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`): 3 rounds + enumeration
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:
- `devtools::document()`, `devtools::test()`, `devtools::check()` → 0 errors, 0 warnings, notes explained
- `lintr::lint_package()` clean
- `pkgdown::check_pkgdown()` and a local `pkgdown::build_site()` into the scratchpad succeed (the package-doc topic is either indexed or not required)
- PR checks: R-CMD-check and pkgdown green; the pkgdown run shows the deploy step skipped
- Pages API 404; the conventions repo issue on main protection filed and linked (the conventions repo's issue 867)
- Transfers verified with `gh issue view` on peek#2–#5; re-search for old references returns nothing
- README/DESCRIPTION name no course instructor (memory rule)
