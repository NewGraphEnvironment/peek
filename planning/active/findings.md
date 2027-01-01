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

## Facts something outside the notes sends a reader here for (2026-12-31)

Found by reading every line outside the notes that names the file. Each stays, whatever Phase 3
says of the passage round it.

| fact | sent by | the file that must hold it |
|---|---|---|
| each model's standard and hard designs, all inside | `research/public.md` 17 to 21 | its model's file |
| why each test no row turns red has no row, the `.bib` test's included; the serial and side-by-side runs | `research/public.md` 24, `CLAUDE.md`, `data-raw/recovery_mutate.R` 27 | `recovery_guards.md` |
| what the boundary rule was measured to catch | `research/bayesian_alignment.md` 129, 373, `CLAUDE.md` | `recovery_occupancy.md` |
| where the stopping pattern shows in a sound survey, and 12 of 12 rejected | `bayesian_alignment.md` 242, `R/pk_fit_occupancy.R` 573, `R/pk_fit_multiscale.R` 753, `test-recovery-occupancy-hard.R` 172 | `recovery_occupancy.md` |
| the two starts, and a fit stopping at psi 1 with a code of 0 | `bayesian_alignment.md` 375, `references.md` 161 | `recovery_search.md` |
| the penalised measurement and its tables | `bayesian_alignment.md` 439, `references.md` 157 | `recovery_penalised.md` |
| both starts short and the Hessian check failing in all 120 fits | `bayesian_alignment_multiscale.md` 126 | `recovery_search.md` |
| with DNA in few samples, occupancy missed at 40 and at 100 sites | `bayesian_alignment_multiscale.md` 163 | `recovery_multiscale_rule.md` |
| the floor, the share with three samples, the range, in that order; half-the-sites surveys only at psi 0.5 | `bayesian_alignment_multiscale.md` 178, 186 | `recovery_multiscale_rule.md` |
| the gradient search on removal's floor design; what the papers are said to say | `bayesian_alignment_removal.md` 244, 300 | `recovery_removal.md` |
| iNEXT's two intervals not passed on as given | `research/dependencies.md` 228 | `recovery_richness.md` |
| a site as the unit, its numbers | `research/histories.md` 91 | `recovery_richness.md` |
| how far the grid moves the overlap estimate | `test-pk_fit_overlap.R` 168 | `recovery_overlap.md` |
| 579 of 2,000 fits differ on `split`; the two machines differ in OS and CPU | `R/recovery.R` 244, 329 | `recovery_occupancy.md` |

## Phase 2 (2026-12-31)

- 276 old blocks read by `recovery_check.py`. Red on a copy for each condition: a dropped row, a
  mistyped heading, a changed `kept` block, a cut with no `path::text`, one whose text is absent, a
  decision cut with no `hand:` reason, an owner's date lost, a heading no row names, a table in two
  files, a typed table's line changed, a lost marker, a block with two rows.
- **What the guards file dropped** that the check lists as lacking: each earlier whole run's commit,
  counts, minutes and log name, now a row of `data-raw/logs/recovery_run/README.md` ("Whole runs of
  the mutation table"), each count read from its log. One fact is overtaken and in neither: the
  workflow's `noindex` job, shown red by hand, was removed at the flip (`9d6877c2`, peek#8).

## Filed by the capture after the compaction (2026-12-31)

- `research/public.md` said removal has 2 hard designs; the designs table lists three
  (`two_pass_low_p`, `falling_p`, `p_differs`). Fixed on this branch.
- The research check also flags a file with three or more headings of level 2 to 6 that name an
  issue, so no heading of the new files names one.
- Phase 3 under way: occupancy at 2,738 words and search at 1,574, uncommitted until the ledger
  has their rows. Richness (3,083) is the other file over 3,000.

## Phase 3 (2026-12-31)

`recovery_check.py` is green: 276 old blocks, 185 kept, 75 condensed, 16 cut, 6 new. The numbers
and names it lists as lacking from a condensed block's target, read one by one:

- **Runs before a change** ("until #N"): split's shares before #85 and the numbers the #85 run
  moved; low detection's coverage before #19 (0.9165); removal's `optimiser` row before #95 and
  its reason before #98.
- **Runs made twice with one result:** richness's three range runs; the penalised run of
  2026-11-16 (its log is in the log folder's README).
- **How a probe was run:** seeds 71 and 72, the scan by hand's 46 and 86, a plan review's +0.019
  forecast, the two machines' comparison by design (its verdict and logs stay).
- **Help pages and files** that a condensed block no longer names: `?pk_fit_occupancy` and
  `?pk_fit_multiscale` are now "the help page of each".
- **The guards file:** in `data-raw/logs/recovery_run/README.md`, or the `noindex` job, overtaken.
