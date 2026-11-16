# Code-check round 1, #19 (branch diff against `603aeb5`, reviewed at `262707b`)

## Checklist read

- `code-check-python.md`: in full (nothing in the diff is Python).
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (tables skipped), plus
  "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion
  that matches an interpolated value cannot see the claim around it". 21 headings not read
  (the rest of "Rules that stand alone", Security, Spreadsheets and PDFs).
- `code-check-r.md`: 12 headings read in full: "A `data-raw/` script must load the source
  tree", "Tests that silently do not run", "testthat counts an uncaught error under `error`",
  "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take
  no `info` argument", "A duplicate knitr chunk label fails the build", "Under `R CMD check`,
  tests run from a temp dir against the INSTALLED package", "`expect_false(identical(x, y))`
  cannot fail", "`tolerance` in testthat is RELATIVE", "`data.frame()` recycles a scalar
  against a zero-length column", "A `pkg::` call in a test", "`ifelse()` with an all-NA test".
  110 not read.
- `code-check-shell.md`: none read, 72 not read (the diff has no shell).
- `code-check-spatial.md`: none read, 94 not read (the diff has no spatial code).

## What was run (in a detached worktree of HEAD, since removed)

- `test-pk_diag_boundary.R`, `test-fit-object.R`, `test-pk_fit_occupancy.R` with
  `NOT_CRAN=true`: 12, 10 and 31 blocks, 0 failed, 0 errors, 0 skipped.
- Both `?pk_diag_boundary` examples do what their comments say (psi 0.99998 with `NA` se and
  interval; seed 1 split: slope 171.5, SE 173.7, `boundary_fitted` 0.94 against 1.96, fails).
- `recovery_code_digest("occupancy")` is `5ecd7696...`, equal to the bundle's `digest` and the
  log's, so no code in `recovery_sources` moved after the logged run.
- All 91 rows of `data-raw/recovery_mutate.R`: every edit's source text occurs exactly once in
  its file, no duplicate id. (The table itself was not run, as instructed.)
- `roxygen2::roxygenise()` leaves `man/` unchanged; no duplicate chunk label in the article;
  `tools:::.check_packages_used_in_tests()` is empty; no `expect_gt/lt(..., info =)`.
- Edge probes of `pk_diag_boundary()`: a site covariate on `p` with missing visits and a site
  with no visit; `~ 0 + elev`; psi at the boundary with a covariate on `p` only; `distance` 0
  and 0.5; a flagged fit with `nsim = 9` and its print. No wrong answer and no error.

No defect found in `R/`. Every finding below is in `research/`, the article's prose or the
tests' margins.

## Findings

- **[severity: bug]** `research/recovery.md:206` — "3 of 460 sound ones". The table above it
  has eight sound rows: seven of 60 fits and the quadratic's 100, which is 520, not 460 (the
  3 is right: 2 + 1; so is 649 of 660). 460 is the total without one 60-fit row, so a row
  was probably added after the sentence. `planning/active/progress.md` carries the same
  "3 of 460". The number is typed, not computed, in the file that is the durable verdict.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** `research/bayesian_alignment.md:215` — "(`R/pk_fit_occupancy.R:324`,
  `:286`)". The branch added six lines above both; the first reference was moved (318 to 324)
  and the short form `:286` was not. Line 286 is now `n_p <- ncol(d$p$x)`; the start from the
  data is at 292, which is what the table row `start_from_data` in the same file says. The
  check passes, so it does not read the `:NNN` short form; the other short forms on that line
  (`R/pk_diag_convergence.R:44`, `:35`, `:46`) are in an unchanged file.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/bayesian_alignment.md`, "In brief" (hunk at old lines
  57-64) — the paragraphs "**What to measure.**" and "**What this is not.**" are deleted from
  the summary. Nothing in `task_plan.md` asks for that, the body still has `## What to
  measure` (line 496), the header still says "one measurement as #23", and
  `research/README.md` still describes the file as holding "what should change and what to
  measure". It reads as an edit that replaced the end of the "What should change" paragraph
  and took the two paragraphs after it. If it was meant, the plan and README should say so;
  if not, restore them.
  - **Rule:** none

- **[severity: fragile]** `research/bayesian_alignment.md:535-541`, "#11, multi-scale
  occupancy" — still says what the headline row reports and what the boundary check reads
  "should be settled before it copies them", and that its hard case "is a boundary
  (`se_delta`)", with nothing saying #19 settled all three. `task_plan.md` Phase 5 ticks
  "'What should change' and #11's paragraph say what is settled"; only the first half landed.
  `CLAUDE.md` sends #11's plan to this paragraph before anything else, so a session starting
  #11 reads the questions as open. (The copy owed to #11's issue body is listed as owed; this
  is the file's own paragraph.)
  - **Rule:** none

- **[severity: fragile]** `research/recovery.md:216-218`, "Produced by" — says the two
  probes' "code and full output are in the issue's findings". `planning/active/findings.md`
  holds the code of the gate probe only. The second probe, which produced the table in
  `research/recovery.md` (the factor, `~ 0 + hab`, quadratic and 2,000-site rows, 649 of 660),
  is there as a table and a list of seeds with no code, so the kept rule's evidence cannot be
  re-run from what is committed. Add the script to `findings.md` before the archive, or
  correct the sentence.
  - **Rule:** none

- **[severity: fragile]** `vignettes/occupancy.Rmd:513` — "the species is at every site above
  the mean elevation and at none below". The design is `elev > splits$elev_above` with
  `elev_above = 0` and `elev` drawn by `rnorm()`; the description and `research/recovery.md`
  say "elev above 0". Zero is the mean of the distribution, not of a survey's 80 elevations,
  and the guard beside it (`f$split$elev_above == 0`) pins the 0, not the word "mean": the
  facts do not carry the distribution. Public prose, so say "above an elevation of zero (the
  middle of the range drawn)" or put the mean in `facts` and guard it.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: fragile]** `research/bayesian_alignment.md:314`, `:386`, `:458`, `:461`
  (`recovery_gof_off`, `recovery_false_alarm`, the closure paragraph) — "eight checks of
  nine", "one of the eight checks that run". The summary at line 23 was updated to "nine
  checks ... and one more for each parameter with a covariate", these were not: on the
  standard designs `covariates` and `falling_p_by_pass` the 0.05 limit is now over ten and
  nine checks that run (`research/recovery_flags.csv` has their `boundary_fitted` rows).
  - **Rule:** none

- **[severity: fragile]** `tests/testthat/test-pk_diag_boundary.R:118` and
  `tests/testthat/test-pk_fit_occupancy.R:565-570` — assertions on where the optimiser stops,
  measured on one platform. (a) The units test compares the ratio at `scale = 1` and
  `scale = 10` with `tolerance = 1e-3` (relative); measured here 4.55723 against 4.557628, a
  difference of 8.7e-5, so the margin is about 11 times on macOS and unmeasured on the CI
  runners. (b) The split test asserts `flagged(first)` and the `NA` interval on one seeded
  fit, under a comment saying where the search stops differs by platform and that 199 of 200
  were flagged; the count assertion (`>= 18` of 20) has that slack, the single fit does not.
  `R/recovery.R:114-118` records this class turning CI red with nothing changed. Not a
  failure seen; worth one CI run on all three platforms before the merge, or the single-fit
  assertions moved onto a fit chosen as flagged (`first` = the first flagged fit).
  - **Rule:** code-check-r.md "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks" (a) ; none (b)

- **[severity: fragile]** `R/pk_fit_occupancy.R:121` against `R/fit-object.R:206-228` — the
  two halves of "a flagged parameter has no interval" live in different places: `predict()`
  blanks in the shared method, `fit$estimates` is blanked by one line in occupancy's own fit
  function. A model that starts from occupancy's files and misses the line returns
  `fit$estimates` with an interval and `predict(fit)` without one, and the test that holds
  them equal (`test-fit-object.R`, "predict() with no new data returns the estimates row at a
  boundary too") fits occupancy only. Nothing is wrong for occupancy. `CLAUDE.md`'s "A fit is
  a `pk_fit`" bullet does not yet name the rule; either move the blanking beside
  `diagnostics_all()` in shared code or add it to the pattern text when the plan is archived.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"
