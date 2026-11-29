# Progress — Activity overlap that shows it recovers the truth (#13)

## Session 2026-11-22

- Plan-mode exploration — phases approved by user (three gate questions answered: the split, `a` and `b`, 200 resamples; a model recommendation asked for and added to the plan)
- Created branch `13-activity-overlap-that-shows-it-recovers` off origin/main (`14855f3`), in the worktree `peek-23` on the M1 Max; #13 claimed for it
- Scaffolded PWF baseline from issue #13 with approved phases
- Next: start Phase 1

## Phase 1, 2026-11-22 (open: two decisions before the owner)

- Completed: the machine change (overlap 0.3.9, suntools 1.1.0 on the M1 Max) and `Suggests`; the Plan
  review, returned and verified (`review-13.md`); Ridout and Linkie read in full; the prototype
  against both oracles and the recovery of the proposed designs (`findings.md`).
- Found: the percentile interval is kept by decision 10's rule; the paper's estimator misses
  the 0.02 bar on two of three standard designs; the paper gives no count for small against
  large samples; `pk_diag_boundary()` stops on a fit with no design.
- Commits: `c46a78f` (Suggests), this one (the record).
- Next: Phase 4's shared pieces, which do not depend on the owner's answer; then the question
  (the bias, the small and large count, the split issue's draft); #13's body after the answer.

## Phase 2, 2026-11-22

- Completed: `pk_sim_overlap()` with its tests, red first (56 expectations).
- Commits: `9a11754`.

## Phase 4, 2026-11-22 (before Phase 3, as the review's ordering finding asked)

- Completed: a fit with no optimiser has convergence rows that are not run and say why; a fit
  with no design has no boundary row (it raised) and a `predict()` that says so; the models
  with no goodness-of-fit check are named once (`recovery_no_gof`), read by the logged-run
  script, the fingerprint and the bundle test; the merge script takes overlap's clone.
- The owner's answers (by question): tune the smoothing by a logged run with its rule written
  first (decision 16); switch at 50 (17); the split issue filed as #55 (18).
- Next: the fit (`pk_fit_overlap()`), then `data-raw/overlap_smoothing.R` by the written rule.

## The smoothing run, 2026-11-22

- `data-raw/overlap_smoothing.R` at `061330f` on the M1 Max, 12 minutes: c = 1.5 and a floor of 400
  detections of each species, by the rule written before it (decision 19). 200 stays out on
  one pair of 25. The owner was told the result and the alternative not taken.
- Commits: `061330f` (the fit and the script), this one (the log, the CSV, the bundle, the designs).
- Next: set c, write the designs and their live test, the mutation rows.

## Phases 3, 5 and most of 6, 2026-11-22

- Completed: `pk_fit_overlap()` and its checks (147 expectations, both oracles); c = 1.5 set;
  nine designs and their live test; the interval switched by decision 10's rule to the moved
  percentile (decision 20); 68 mutation rows; `data-raw/overlap_interval.R` with its rule and
  bundle tests; the logged-run script's new branch shown both ways by hand.
- Commits: `061330f`, `f6ccbd1`, `a40b262`, `4e68b90`, `039a4a6`, `391d72a`.
- Running: the interval run (2,000 surveys a standard design) and 64 mutation rows by id.
- Next: read both; `/code-check branch`; lintr, `devtools::check()`, the alignment check; then the M4 Max.

## Phase 6 (code review in flight) and the article's draft, 2026-11-22

- The interval run at `391d72a`: the moved percentile, 0.908 to 0.930 on the standard designs at
  2,000 surveys, 0.934 at 999 resamples. 70 mutation rows run by id, every one noticed.
- A preview of overlap's logged run in a scratch clone on the M1 Max (the logged run's seed): every
  standard design meets the bar; coverage 0.9245, 0.9395, 0.9095, 0.9145.
- `/code-check branch` round 1: five findings, all real, fixed in `a8a232b` (an estimate past
  0 or 1 by rounding; a true overlap a hair under 1 for one pattern twice; a test that
  compared a double with an integer; four alignment rows; an assertion that could not fail).
  Round 2 spawned 2026-11-22T19:08Z.
- The article, NEWS, README and CLAUDE.md drafted; `recovery_tables.R` writes the smoothing and
  interval tables.
- Next: round 2 and on; `devtools::check()`; then the logged runs on the M4 Max.

## Phases 6 to 9, 2026-11-22

- `/code-check branch`: five rounds, ended by enumeration at `ff066a1` (the plan has the
  count by round). Decision 21 came out of round 3: the smoothing's choice is narrow and
  turns on the rule's tie unit; the rule as coded before the run is followed, the owner told.
- The logged runs on the M4 Max at `413bfde` (seven clones, 39 minutes): every standard overlap design
  meets the bar; the other three models' rows identical; the smoothing and interval runs chose
  as on the M1 Max and wrote the same CSVs byte for byte. Bundles, CSVs and logs committed at
  `910b471`, with overlap's section of `research/recovery.md` and its dependency verdict.
- The article: built by pkgdown from an install of the branch, read at 500 px, and the
  rendered page sent to the owner. #56 filed for the review against the two books.
- Running: the full mutation table on the M4 Max at `910b471` (466 rows, started 20:39Z; its baseline
  of 387 tests passed), and `devtools::check()` on the M1 Max.
- Next: the table's paragraph in the research file; the verdict block again; archive; the pull request.

## Phases 8 and 10, 2026-11-23

- The mutation table on the M4 Max at `910b471`: 466 of 466 noticed in 4 h 7 min; 374 of 387 tests
  red; the 13 left each have a reason in the research file.
- `devtools::check()` with every test at `9b0ce3b`: 0 errors, 0 warnings, 0 notes.
- The owner asked for a plainer first sentence of the article (2026-11-22); `f212afe`.
- The alignment check passes after four more rows were re-pointed; `e19c3e6`.
- Next: the pull request.

## The pull request, 2026-11-23

- Opened as #57. `/compact-prep` ran first: the conventions repo's issue 1142 holds the convention candidates.
- Review copy: https://claude.ai/artifact/NezrLJRHygcLCHZkWLymiE (vignettes/overlap.Rmd, login second)
