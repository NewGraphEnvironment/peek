# Findings — Consolidate research/recovery.md, one section per model grown to 16,000 words (#65)

## Issue context

**If we do it:** `research/recovery.md` is a document a reader can find a model's verdict in, and adding a sixth model does not add to one 16,000-word file. **If we never do:** each model keeps appending a section with its mutation history in prose, and the research check keeps flagging it.

## Problem

The research check flags `research/recovery.md` for its length: 16,676 words, verified 2026-11-18 (read 2026-11-23); 19,476 words on 2026-11-25, at the head of #68's branch, which added about 2,800 to multi-scale occupancy's section (the floor on site detection, sites that share water, the two starts). It holds one section per model (occupancy, multi-scale occupancy, removal, activity overlap, richness), each with its machine table, designs, results and the history of its mutation runs. Its tables are written by `data-raw/recovery_tables.R` between markers, and `CLAUDE.md`, the articles and the archives cite its sections by heading.

## Proposed Solution

Decide at the gate between a file per model (`research/recovery/<model>.md`, with `research/recovery.md` as the index and the shared bar) and consolidating in place; either way, cut each section's run-by-run history down to the current verdict, keeping the runs in their logs and archives. `data-raw/recovery_tables.R` and every citation by heading move with it, checked by a grep of the repo for each old heading.

Relates to #9

Move 26 of `planning/backlog.md`: read batch 31 there before planning.


## Exploration (2026-12-31, `origin/main` `1f97127`)

- The last whole mutation run is #109's, 2026-12-02: 761 rows, 16 tests under none, named at the end
  of its log. The table has 1,028 rows now; those added since were run by id, each run described in
  `data-raw/logs/recovery_run/README.md`.
- Hand-typed tables, by section: "The boundary" (the probes, 23 lines), "The likelihood" of
  multi-scale (fit times, 7), "The floor on site detection" (7), "How much of a survey needs three
  samples" (5), "The range of occupancy" (7), "Above 0.5" (8), "Sites that share water" (two, 28),
  removal's "Goodness of fit" (the candidates, 7) and richness's "Inside the range, and outside it"
  (one unit a site, 6). 98 lines in all.
- Quoted headings cited from outside: "The two starts", "The floor on site detection" (with "the two
  sections after it"), "What this does not show", "A first measurement, kept", "A penalised fit",
  "Repeat visits", "Each guard shown red", and each model's own title. `research/public.md`,
  `research/README.md`, the alignment reads, `research/dependencies.md`, `research/histories.md`,
  `research/references.md`, two log READMEs and `CLAUDE.md` hold them.
- `research/bayesian_alignment_multiscale.md` cites "The floor on site detection" and "the two
  sections after it", so the order of those sections stays.
- Issues with no archive of their own: #31 and #33 are under #70's, #85 under #93's, #43, #49 and #50
  under #68's, #88 to #91 under #92's, #102 and #105 under #109's, #59 under #131's.

- Facts cited from outside that a cut could take, found at the plan review: 12 of 12 rejected
  (`tests/testthat/test-recovery-occupancy-hard.R` 171), the stopping pattern's edges
  (`research/bayesian_alignment.md` 240), both starts short and the Hessian check failing in 120 fits
  (`research/bayesian_alignment_multiscale.md` 125), the gradient search on removal's floor design
  (`research/bayesian_alignment_removal.md` 244), a code of 0 at an occupancy of 1
  (`research/references.md` 161), and that the two machines differ in OS and CPU (`R/recovery.R` 329).

## Errors met

None yet.

## Phase 1 (2026-12-31)

- **The old text is `origin/main` at `d7df1aa`**, merged as `3fae784`: every check reads
  `research/recovery.md` from it. Since the park only #56 landed; it left `recovery.md`, `R/` and
  `tests/` alone, and added `research/bayesian_alignment_overlap.md`, whose line 9 cites the notes
  (added to Phase 4).
- The move: 49 sections into ten files; `recovery_check.py --moved` finds 35 marked tables, 10
  typed ones (98 lines), and 57 bodies and list points, each in one new file once. Red on a changed
  typed line, a lost marker, a table in two files, a changed section and a changed list point.
- `data-raw/recovery_tables.R` rewrites 35 tables in 7 files with no byte changed. Its stops, on a
  copy: a marker doubled across two files, and a missing end marker in a file's last table and in
  an earlier one, each with nothing written; a stale value with neither defect is rewritten.
