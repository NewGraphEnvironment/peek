# Progress — Richness and coverage that show they recover the truth (#14)

## Session 2026-11-23

- Plan-mode exploration — phases approved by user
- Created branch `14-richness-and-coverage-that-show-they-rec` off origin/main
- Scaffolded PWF baseline from issue #14 with approved phases (`aecffaf`)

## Phase 1, 2026-11-23

- Completed: the gate's decisions in #14's body; #59 filed for the step from records to the
  species x units matrix and attached to #9's track; five of six papers read, with iNEXT's
  source; the camera spread read on the M4 Max and each design's expected coverage computed
  from its facts; the prototype (`findings.md`).
- The plan review (`review-14.md`), run beside it, measured the same miss on its own.
- What the prototype found went to the owner by question: iNEXT's richness interval misses
  90% on every standard design and falls with more units; the estimate runs high from about
  150 units; iNEXT's coverage interval holds a survey's own coverage in three surveys in four.
  Decisions 19 and 20, then the range rule, approved before its run.
- Commits: `5e9af01`, `35f5d53`, `1d3f7d5`, `e3aa229`
- Next: the fit as the two answers ask.

## Phase 2, 2026-11-23

- Completed: `pk_sim_richness()` (7 tests) and `pk_fit_richness()` (14 tests), each shown
  red first; iNEXT in `Suggests`; then the fit after the prototype, with its interval from
  the species observed and coverage with no interval, 7 of 12 tests red against the fit as it
  was.
- Commits: `42cb8fc`, `98996f9`, `8fe9855`
- Next: the range run.

## Phase 3, 2026-11-23

- Completed: the `"point"` scale in `recovery_meets_bar()`; the spreads, the rule as code and
  `data-raw/richness_range.R`; the run on the M1 Max, which chose 600 to 2,000 units
  (decision 25), with a floor of 150 named as not taken; the sample check reduced to the
  one informative row the run showed it should be (decision 27); thirteen designs, the three
  standard ones meeting the bar on their first run; the bundle tests, the tables and the
  merge script; the logged-run script taking richness with no new branch (200 surveys in a
  throwaway clone, 17 s).
- The range run was made three times at one seed, with the same cells each time: before the
  designs (`_i14_`), on the final fit and designs (`_02_`), and with iNEXT's own two
  intervals measured beside the fit's (`_03_`).
- Two rule tests, on the range rule and on the new sample check, were written with their
  code and not run red against its absence; the mutation rows turned both red.
- Commits: `28c52ed`, `155998a`, `e5f3483`, `603e3a3`, `bc10cc6`, `3b70651`, `32b56d4`,
  `3e93261`, `530058f`
- Next: mutation rows by id.

## Phase 4, 2026-11-23

- Completed: 67 rows for richness in `data-raw/recovery_mutate.R` and the one stale row
  repaired; run by id at `93a36af`, 66 of 67 noticed in 8 minutes. The miss, the range
  rule's margin for the interval taken in the mean's error, was a made-up table whose two
  errors had one value; fixed and held by the row since. Two tests no row turned red got one.
- Commits: `93a36af`, `f24e4b7`
- Next: `/code-check branch`, the merge of `main`, the logged runs on the M4 Max.

## Phase 5, 2026-11-23

- `lintr::lint_package()` per file, linter and line against a worktree of `origin/main`, both
  resolved against an install of the branch in a scratch library: 8 on each side, the same
  set. The branch adds none.
- `/code-check branch`: round 1 at `f24e4b7` (six findings, fixed in `af464b5`); round 2 at
  `8b2998a` (six, two inside round 1's fixes, fixed in `220dc5d`); round 3 at `220dc5d`, asked
  for the mechanisms and an enumeration (117 rows; six that did not hold, all prose and one
  rule, fixed in `eca0dd1` with every model's code digest unchanged); round 4, narrow, on
  `eca0dd1` alone, spawned 17:04Z. Two defects in `data-raw/recovery_run-fits.R` older than
  the branch were fixed on the way and shown by hand in a scratch clone: its run mode
  reproduces the logged rows for `sixty`, and its compare mode reads a fit with no likelihood.
- `origin/main` had not moved since the branch was cut (checked 16:32Z and 17:19Z): nothing
  to merge.
- The alignment check passes at `af464b5` with six citations renumbered
  (`data-raw/logs/bayesian_alignment/20261123_i14_*`).
- The rows added or changed after the first by-id run: 7 of 7 noticed at `8b2998a`.
- The logged runs on the M4 Max at `050c61d`, nine clones side by side, 16:34Z to 17:16Z (42
  minutes). The first launch, at `220dc5d`, stopped itself before any run: a planning commit
  pushed while it was cloning moved the branch tip, and its check of each clone's commit
  caught it. Every standard design of every model meets its bar; the three choices made by
  rule are unchanged. Copied back by `tar` over ssh, 181 files, `md5` equal at both ends.
- The other models' rows, compared with `origin/main`'s by
  `git show origin/main:research/<file>` read as text beside `research/<file>`, column by
  column over the rows whose model is not richness: `recovery.csv` (73 rows, 18 columns),
  `recovery_flags.csv` (324, 5) and `recovery_designs.csv` (34, 4) identical in every column
  main has; `git diff --stat origin/main` empty for the goodness-of-fit, starts, states,
  smoothing, interval and penalised CSVs; `git diff --stat HEAD` empty for the range run's
  two CSVs against the M1 Max run's.
- All 24 bundle tests pass (432 expectations). Commit: `115ab9c`.
- Running: the whole mutation table on the M4 Max at `115ab9c` (536 rows, started 17:20Z),
  and `devtools::check()` here.

## Phase 6, in flight

- `research/recovery.md`, "Richness and coverage", with its tables from
  `data-raw/recovery_tables.R`; `research/dependencies.md` and its table; the research index.
- The article renders from an install of the tree with the logged run's bundles, every guard
  passing; `pkgdown::check_pkgdown()` finds no problems.
- Owed here: the mutation table's paragraph, the second code check's end, the article sent
  to the owner as a page that opens on a phone.

## Phase 5 and 6, continued, 2026-11-23

- Round 4 (on `eca0dd1` alone, 37 rows): two findings inside round 3's fixes and two
  siblings in `research/recovery.md`; fixed in `b02e2b5`, with `review-enumeration.md`.
- `devtools::check()` at `115ab9c` on the M1 Max, 17:20Z to 17:48Z: 0 errors, 0 warnings, 1
  note (unable to verify current time). 27 minutes 48 seconds, 26 of them the tests, with a
  reviewer's runs on the same machine. `pkgdown::check_pkgdown()`: no problems.
- Round 5, the plan's second review, on what was committed after `eca0dd1` (90 rows of the
  research section, round 4's 11 re-run): eight findings, all fragile, one inside round 4's
  fix (an article guard that held at the logged seed only and would stop the build at 6 of 24
  seeds). Fixed with this entry; the enumeration has a row for each sentence changed.
- `git fetch origin`: `main` has not moved since the branch was cut, so there is nothing to
  merge.
- The rendered article was sent to the owner at 17:33Z, as a copy with one added style rule
  so its figures fit a phone: the standalone page's first figure overflowed at 520 px. The
  site styles images itself. The fixed copy was not screenshotted (headless Chrome hung).
- Agents in this task: 7 (plan review, one web fetch, five review rounds).
- Running: the whole mutation table on the M4 Max at `115ab9c`, started 17:20Z.

## Where the run stands, 2026-11-23 18:45Z

- `main` moved at 18:08Z (the pull request for #8: `data-raw/public_scan.py`,
  `research/public.md`, its archive). Merged in: no file under `R/`, no recovery source and
  no bundle is touched, so the logged runs and the mutation table stand. `research/public.md`
  counts what turns public at the flip; this branch adds an article, a help page and NEWS
  text it did not count.
- The review ended by enumeration after five rounds (`review-verdict.md`,
  `review-enumeration.md`).
- **Running:** the whole mutation table on the M4 Max, in a clone at `115ab9c` under
  `/tmp/peek-14-mutate.1EfyMa` there (`mutate.log`, and `mutate.rc` when it ends), started
  17:19:57Z; 113 of 536 rows at 18:41Z, so about 6.5 hours in all at that rate. Since
  `115ab9c` only comments, roxygen, prose and one article guard changed.
- **Left, in order:** (1) when `mutate.rc` is 0, copy `mutate.log` back with checksums into
  `data-raw/logs/recovery_mutate/` under an `i14` name as its README says, read the list of
  tests no row turned red, and give each a reason or a row; (2) replace "The whole table is
  run on the Apple M4 Max ... its result is added here when it ends" in
  `research/recovery.md`, "Each guard shown red", with the counts, and tick the box; (3)
  remove the clone on the M4 Max in a command of its own; (4) run the verdict block again if
  anything outside `planning/` was committed after it; (5) `/planning-archive`, its README
  with `Measurement`, `Evidence` and `Owed`; (6) `/gh-pr-push`; (7) one report, with the
  list below.

## For the final report (kept here so a compaction cannot lose it)

- **A weakness of the interval, to tell the owner, not decided for them.** Where iNEXT's
  estimate adds no species (none detected in exactly one unit, or one and none in exactly
  two) the fit's upper end is iNEXT's own short normal one, kept because decision 19 says "to
  iNEXT's upper end". Code review round 1 measured that branch as 0.022, 0.105 and 0.760 of
  fits at `six_hundred`, `thousand` and `two_thousand` (1,000 surveys each, seed 20261129),
  and among those fits whose survey had missed a species the interval held the truth in 0.18,
  0.65 and 0.51. The bar still holds overall (0.9485 to 0.967). No `data-raw/` script
  measures it, so the article states it without a number (`review-round1.md`).
- **Not taken, the owner's alone:** a floor of 150 units (or 100 with no errors to spare);
  the rule gave 600 because 400 is half a Monte Carlo error short (decision 25).
- **Two defects in `data-raw/recovery_run-fits.R` older than the branch** were fixed and
  shown by hand for richness only; overlap's outputs were not re-run through it.
- **CI time:** the live richness file adds 78 s on the M1 Max; `R-CMD-check` took 35 to 58
  minutes of a 90-minute limit before this branch. Read `devtools::check()`'s time here.
- **Owed after the merge, each drafted and shown first:** (1) an issue in the first-user repo moving
  `wi_models.R` and the fish-detection course file from `iNEXT::iNEXT()` to
  `pk_fit_richness()`: its units are site-years or site-seasons (repeat visits, taken as
  independent), its sets have 565 and 1,255 units (the first just under the floor of 600),
  `AsyEst`'s interval is symmetric and went below the observed count on a test survey (18.4
  to 38.0 around 26 observed), and the fit reports no interval for coverage. (2) "Read
  richness against Statistical Rethinking and BDA3" (as #39, #52, #56), adding `richness` to
  the alignment check's `models`: no model fitted, an interval whose lower end was replaced
  on a measurement, a range chosen by a rule on simulated results, coverage with no interval,
  and the truth being the community, not the species at the sampled sites.
- Agents spawned in this task: 6 (plan review, one web fetch, four review rounds), past the
  working bound of five; round 4 is narrow, on the one commit that fixed round 3.


## The whole mutation table, 2026-11-23

- 536 of 536 noticed at `115ab9c` on the M4 Max, 17:19:57Z to 21:30:28Z (4 hours 10
  minutes); 420 of 436 tests turned red. Of the 16 that did not, 14 are the kinds already
  given reasons; 2 were richness's with none, and each got a row: `rich-design-coverage-truth`
  now runs the bundle tests (the fingerprint of the standard designs), and
  `rich-range-theirs-resamples` is new. Run by id at `51552a4`: both noticed, each turning its
  test red. Log copied back by `scp`, `md5` equal at both ends; the clone on the M4 Max removed.
- The table is uneven: the 50 rows naming occupancy's and multi-scale's live files took about
  90% of its time, so an estimate from its progress overstated the end by hours. Filed #63 to
  run rows side by side.
- In measuring that, the script was `source()`d here by mistake, which started a run; stopped
  within two minutes and its worktree removed. Nothing in the repo changed.
- A backlog sweep was run while the table ran and reported to the owner; nothing written or
  filed until the go.

## The review of what came after, 2026-11-23

- `/code-check` over `fe53349..HEAD` (the whole table's log, two rows, its paragraph): round 6
  (two findings: a row count left at 70, and the widened row's verdict read from its `red:`
  lines with nothing saying so; `b2b228e`), round 7 (two inside that fix: the test named by a
  paraphrase that fits another, and "any edit reddens the digest test"; `1c6422f`), round 8
  clean with an enumeration of 14 claims. Verdict rewritten at `1c6422f`.
- Since `115ab9c`, where `devtools::check()` and the table's baseline passed, `R/` and
  `tests/` changed only in comments and roxygen; `devtools::document()` writes nothing.
- Left outside the diff, noted by round 8: #35's comment above `machine-no-cpu` still says
  "Any edit to R/recovery.R moves the code digest", the wording round 7 corrected here; it
  predates the branch.
- The backlog pass landed on `main` (`2521095`): moves #66 to #71, research issues #64 and
  #65. Move 2 (#67) waits on this branch's pull request; its state is rewritten to name the PR
  once it is open.
- Agents in this task: 10 (plan review, one web fetch, eight review rounds), past the bound of
  five; rounds 6 to 8 were narrow, on two commits.

## The article after PR #72 opened, 2026-11-24

- Asked by the owner: a unit's definition with its length and independence; Chao2's three forms
  as bullets; an interval defined; figure 3's example visible. #59 gained two tasks (keep the
  definition in step with what a unit is; measure pooled visits with a kept script). Decided by
  question: the repeat-visit surveys are described as counting visits as units, and pooling is
  measured in #59, not here.
- Review rounds 9 to 11 on the article, each fixing what the last found; rounds 10 and 11 each
  found a defect inside the previous fix (the definition paraphrased as asking for pooled
  visits). Ended on an enumeration (`review-enumeration-2.md`). Agents in this task: 13.
- Round 12, after the owner saw no reasons in the checks table: a column of the fit's own notes, in this article and the overlap article; ended on an enumeration. Pushed with `[skip ci]`: R CMD check passed at `847a88d`, and the change is two articles rendered here from an install of the branch; main runs the full check after the merge. Agents in this task: 14.
- Review copy: https://claude.ai/artifact/XMr5gU5uz44wXNrUgh2udu (vignettes/richness.Rmd, login second)
