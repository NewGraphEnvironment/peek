# Task: Function names, families and boundaries, and a survey of the packages peek could build on (#7)

Nothing in peek says how functions are named or grouped, where peek stops and the rest of the ecosystem starts, or how candidate packages are chosen. The first-user repo's issue 48 step 8 checked only four packages (knowledge, ngr, chef and fpr) against what peek might repeat. Two of those are on their way out under the conventions repo's issue 605: ngr is retiring and fpr is going back to fish passage only. #3 also says fits are "wrapped rather than rewritten", which decides the build-or-wrap question before anything has been measured.

## Context

peek is a scaffold with no functions. peek#2 (core pipeline) and peek#3 (models) both wait on
this issue: without it they would start in parallel and each pick its own names, its own idea
of a "survey", and whichever model package its author knows. This issue fixes the naming scheme
and the package boundary, and measures every candidate dependency against its alternatives
(including writing our own) so each one is taken on evidence. It is the first worked example of
The conventions repo's issue 869. The issue has no comments.

What exploration found:

- Siblings put a noun stem straight after the prefix (`crt_schema_*`, `crt_receipt_*`,
  `frs_habitat_*`, `fl_valley_*`, `dft_rast_*`). No sibling uses `pk_`.
- the first-user repo's scripts hold the functions that will move: `wi_bundle_read.R`, `wi_checks.R`,
  `wi_course_tables.R`, `fdis_passes.R`, `fdis_functions.R`, `goby_occupancy.R`,
  `pike_occupancy.R`, `wi_models.R`. They already call unmarked (11 uses), activity (7), rgbif (6),
  iNEXT (4), spOccupancy (3), plus Hmsc, vegan, lme4 and MuMIn, which the issue's candidate list
  does not name.
- crate holds schemas as registry rows read through `crt_schema_*` and `crt_ingest()`; it is public.
- Installed here: unmarked, spOccupancy, activity, iNEXT, chk, crate, gh, httr2, jsonlite. Not
  installed: every Poisson package, ubms, overlap, camtraptor, camtrapR, wildrtrax, bag. The survey
  needs none of them installed.
- `research/` does not exist yet; `^research$` is already in `.Rbuildignore`.
- flick has no repo yet; bag is public; chef is private.

## Decided at the gate (owner, 2026-11-15)

1. **Prefix: `pk_`.**
2. **Word order: the family stem comes second**, `pk_<family>_<detail>`. Stems: `records`
   (read and check), `events`, `effort`, `history`, `fit`, `sim`, `diag`. So `pk_records_read()`,
   `pk_fit_occupancy()`, `pk_sim_occupancy()`, `pk_diag_gof()`.
3. **The detection-record schema lives in crate**, beside flick's photo-table schema. peek reads
   to that shape with crate's functions. The columns are fixed in peek#2 and registered then.
4. **Fitting candidates are shortlisted here and decided in peek#3.** This issue measures
   maintenance, build quality and licence with nothing installed. Each fitting row gets a
   provisional use, wrap or build, marked as confirmed by peek#3's recovery test.

Mine, not asked (mechanism): no package is installed and no machine change is made; the survey
reads CRAN, r-universe and GitHub over HTTP. Nothing is posted outside our repos. Where a
conversation with Poisson Consulting would settle a question faster than measuring, the survey
says so and the owner decides whether to have it.

## Phase 1: Names and families

- [x] Add `tests/testthat/test-names.R`: every export starts with `pk_` and its second token is
      one of the family stems. Show it red with a temporary bad export (`pk_bogus_x`), then remove
      the export.
- [x] Hold the stems in one internal vector in `R/peek-package.R`, which the test reads.
- [x] Add one `reference:` section per family to `_pkgdown.yml`, selected by
      `starts_with("pk_<stem>_")`. Run `pkgdown::check_pkgdown()`. If a selector that matches no
      topic fails the check, leave the sections out, record them in CLAUDE.md, and say in peek#2
      and peek#3 that each family's first function adds its section.
- [x] Write "Names and families" above CLAUDE.md's marker: the prefix, the rule, the stem table
      with what each family holds, and one example per stem.

## Phase 2: The boundary

- [x] Walk every `kind: tool` row of the conventions repo's `ecosystem.yml` (origin/main) and the conventions repo's issue 605's planned
      packages (bag, chef, flick). For each, read its exports and the above-marker part of its
      CLAUDE.md where one exists, and record whether peek would repeat anything. The first-user repo's issue 48 step 8
      checked four packages only.
- [x] Write `research/boundary.md`: one row per tool with the verdict (no overlap, peek reads
      from it, peek hands to it), and the one-subject statement.
- [x] Write "Boundary" above CLAUDE.md's marker:
  - in: files on disk (fetching is bag's, images and their metadata are flick's);
  - interface: one detection-record table, source-blind downstream, schema in crate;
  - out: tidy tables and fit objects carrying their diagnostics, never formatted tables, maps
    or prose (chef, gq, another repo's report assembly);
  - covariates: read from link, fresh, wet, flooded, drift and knowledge, with each source's
    provenance.
- [x] Update the "Scaffold only" line in CLAUDE.md's Repository Context to match.

## Phase 2b: Where the first-user repo's functions go (added by the plan review, G1)

- [x] Add a function-to-stem map to `research/boundary.md`: each group of the first-user repo's functions
      goes to a stem, out of peek, or to the owner as a question. No stem is added here.
- [x] Say in CLAUDE.md that a documented topic outside the seven sections fails
      `check_pkgdown()` (Ac2), and that flick's schema in crate is planned (A3).

## Phase 3: Measure the candidates

- [x] `data-raw/dependencies_candidates.csv`: one row per candidate with its role (reading,
      fitting, simulation, argument checks, our own) and source repo. Start from the issue's list.
      Add Hmsc, vegan, lme4 and MuMIn (already used in the first-user repo), and the alternatives a search per
      role turns up (for example camtrapdp, FSA for removal, eDNA occupancy packages, rlang and
      checkmate beside chk). Every role also gets a "build our own" row.
- [x] `data-raw/dependencies_measure.R`, one process looping over the CSV, writing
      `research/dependencies.csv` and a log under `data-raw/logs/dependencies_measure/` (with its
      README). Per candidate:
  - **activity:** commits in the last 12 months by people, with bot authors dropped and with any
    day on which the same organisation pushed many of its repos counted separately; releases and
    tags with dates; median time to first response on issues and pull requests;
  - **real home:** GitHub's fork flag, and whether DESCRIPTION's URL and BugReports name this repo;
  - **use:** on CRAN or r-universe, downloads over the last year, reverse dependencies;
  - **build quality:** CRAN check results by platform, test files present and their count,
    published coverage where there is any (else "not published"), `SystemRequirements`,
    `LinkingTo` and `NeedsCompilation` (JAGS, Stan, TMB);
  - **licence** and its fit with MIT.
- [x] Read NEWS by hand for breaking API changes, for the candidates recommended use or wrap
      (review S1: not all 51), and record what was read.
- [x] Add what the review found missing (G2, G4): r-universe presence and reverse dependencies,
      codecov's stamp, system requirements through hard dependencies, repo visibility.
- [x] Reproduce the Poisson same-day push (26 repos on 2026-10-13) from the script's own output,
      as the check that the sweep rule works.
- [x] Spot-check three candidates' rows by hand against their CRAN and GitHub pages.

## Phase 4: Recommend

- [x] Write `research/dependencies.md`: provenance header (verified date, issues, produced by
      `data-raw/dependencies_measure.R`), how to re-measure, then one row per candidate with its
      measurements and a use, wrap or build recommendation with the reason. Fitting rows are
      provisional and say which peek#3 simulation confirms them. Rows a conversation with Poisson
      would settle faster say so.
- [x] Write `research/README.md`: index of the two files and the naming line.
- [x] Add a pointer to `research/README.md` above CLAUDE.md's marker.

## Phase 5: Carry the decisions to the issues that depend on them

- [x] Edit peek#2's body: names follow the scheme; the schema is registered in crate.
- [x] Edit peek#3's body: each fitting candidate's provisional recommendation, and the recovery
      test as the step that confirms or replaces it.
- [x] Draft the crate issue, "Detection-record schema: one row per detection". crate is public
      (review B1), so the draft names nothing private, is shown to the owner in the final report,
      and is filed with peek#2 once the columns exist. Not filed here.
- [x] Point peek#5 at the reading rows it shares with this survey, and peek#8 at the
      visibility column (review G4).
- [x] Edit the conventions repo's issue 605's peek rows (prefix `pk_`, schema home settled) and point the conventions repo's issue 869 at
      `research/dependencies.md` as its worked example.
- [x] Update peek#9's member table.

## Owed at the end (reported, done after merge)

- [ ] The three function groups with no family (covariates, writing records out, tables made from
      a fit): the owner's call, asked in the final report and carried in #3, #4 and #5.
- [ ] The crate issue for the detection-record schema: drafted, shown to the owner, filed with #2.
- [x] flick's scaffold (owner, 2026-11-15: flick will exist soon, and the conventions repo's issue 605 holds its
      planning): written into the conventions repo's issue 605's member table as three rows, the scaffold first.
- [ ] `data-raw/dependencies_candidates.csv` gains flick's repo once it exists, and the survey is
      measured again.
- [ ] The CRAN check clause of the rule counts a one-day ERROR: change it to one that persists
      (said in `research/dependencies.md` and the conventions repo's issue 869).

- [ ] Any Poisson conversation the survey flags: the owner's call.
- [ ] `crate` goes into `Imports` with the first function that reads the schema (peek#2), not
      here: an unused import is a check NOTE.
- [ ] `research/` is reviewed for what it names before peek goes public (peek#8, step 1).

## Plan review (2026-11-15)

`planning/active/review-plan.md` holds the Plan agent's findings and what each changed. The
decision rule it asked for (G3) is in `findings.md`, written before any measurement was read.
Issue bodies edited before the merge name `research/dependencies.md` by path, with no link to
main (O1).

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **Naming test:** red with a bad export restored, green without it.
- **pkgdown:** `pkgdown::check_pkgdown()` clean.
- **Package:** `lintr::lint_package()` 0 lints; `devtools::test()`; `devtools::check()` 0 errors,
  0 warnings, 0 notes, as the scaffold left it.
- **Survey:** the script runs end to end in one process; a second run reproduces every field
  that is not time-dependent; three rows agree with a hand check; the Poisson sweep is found.
- **Boundary:** `research/boundary.md` has one row for every `kind: tool` row in `ecosystem.yml`
  plus the planned packages, counted against the file.
- **CLAUDE.md:** nothing below the marker moved (`git diff` of the part below it is empty).
- **Issues:** each edited body re-read from GitHub after the edit.

