## Checklist read

Round 1 of `/code-check branch` on `14-richness-and-coverage-that-show-they-rec`, commit
`f24e4b7`, diff against the merge-base with `origin/main` (`eac8ed0`). Read by a reviewer with
no prior context. Everything run was run in a detached worktree of `f24e4b7` under `/tmp`
(R 4.5.2, iNEXT 3.0.2, testthat 3.3.2, Apple M1 Max), removed afterwards. Nothing in this
checkout was edited or run but this file.

- `code-check-python.md`: in full (9 headings). The diff holds no Python; nothing applies.
- `code-check-r.md` (130 headings): 21 read in full, 109 not read. Read: "Read-back shape must
  match write-back shape"; "A `data-raw/` script must load the source tree, not the installed
  package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`,
  not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`expect_gt()` and
  friends take no `info` argument"; "Inserting a helper between a roxygen block and its function
  rebinds `@export`"; "Base name shadowing in formal args"; "`$` on a list partial-matches, so a
  longer sibling key answers for a missing one"; "Under `R CMD check`, tests run from a temp dir
  against the INSTALLED package"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row
  names included"; "`chk::chk_whole_number()` passes `Inf` and near-whole doubles"; "`tolerance`
  in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "`[[`
  on a named ATOMIC vector with an absent key is an error, not `NULL`"; "`data.frame()` recycles
  a scalar against a zero-length column"; "Rscript reads a script as it runs, so never edit a
  script while a run of it is in flight"; "A `pkg::` call in a test passes `devtools::test()` and
  fails `R CMD check` if `pkg` is undeclared"; "`system2(stdout = TRUE)` warns on a non-zero exit
  instead of raising, so a `tryCatch(error =)` around it never fires"; "`c(name = x)` keeps
  `x`'s own name, so a value from a named vector becomes `name.X`"; "A `function(...)` mock
  hides arguments the real callee no longer accepts"; "`ifelse()` with an all-NA test returns a
  logical vector, whatever `yes` and `no` are".
- `code-check-shell.md` (73 headings): 1 read in full, 72 not read. Read: "Git plumbing calls
  whose default answers a different question" (the scripts' `git status --porcelain
  --untracked-files=all` guard). The diff holds no shell script.
- `code-check-spatial.md` (96 headings): none read, 96 not read. The diff uses no spatial tool.
- `code-check.md` (38 headings): 17 read, 21 not read. The prose of all 14 under
  `## Mechanisms` (table rows skipped), and in full "Do not edit files a long test run is
  reading", "Documentation Staleness" and "An assertion that matches an interpolated value
  cannot see the claim around it". None of `## Security` or `## Spreadsheets and PDFs`: the diff
  holds no credential, network call or document of those kinds.

## Findings

Six. None is a wrong number in what a fit returns: the simulator, the fit, the bar's new
scale, the range rule and the designs did what their comments and the plan's decisions say on
every probe made (listed under "Checked, and not a finding"). Two are in a script's output or
its last step, three are things that break somewhere other than this machine or this commit,
and one is a sentence on the function's public page.

- **[severity: bug]** `data-raw/recovery_run-fits.R:157-165` (the diff edits this script at
  `:106`, and the defect is older than the branch) — the script stops with an error at the
  logged run's count of surveys, for every model, after printing every fit. `logged()` compares
  every column that the bundle's summary and the run's summary both have, apart from `by`,
  with `abs(u - v)`, and `scale` is a column of text in every summary since peek#12 (`990da12`, 2026-11-21;
  `logged()` is `e630e50`, 2026-11-18). Reproduced in the review copy on richness, with a
  bundle built there at 200 surveys and a copy of the script with the bundle's path taken out
  of `depends` (the bundle was uncommitted):

  ```
  $ Rscript fits_cut.R richness six_hundred
  ...
  # share seen_twice 0.01000 of 200
  Error in u - v : non-numeric argument to binary operator
  Calls: say -> paste -> logged -> vapply -> FUN
  Execution halted          (exit 1)
  ```

  The same expression on `recovery_removal.rds`'s own summary gives the same error. A count
  of surveys other than the bundle's takes the "not compared" arm, so a short run does not
  show it. It matters here because the branch adds `inext` to this script's `now` so it goes
  on holding the rebuilt bundles: the next run of it at a bundle's own count ends before the
  line that says whether the logged run's rows were reproduced, the `# finished` line and the
  checksum, so `compare` refuses its output. Compare text with
  `identical(as.character(u), as.character(v))`, as `one_run()` in `recovery_tables.R` does.
  - **Rule:** none

- **[severity: bug]** `data-raw/recovery_tables.R:278` — the range table's column
  `surveys with a failed check` is `pmax(x$flag_coverage, x$flag_seen_twice)`: the larger of
  the two shares, which is the share of surveys with a failed check only where no survey
  fails both or one of the two is 0, and is otherwise below it. Measured on the package's own
  fits (2,000 surveys, seed 1): the camera spread at 15 units fails `coverage` in 0.4235 and
  `seen_twice` in 0.1625, the larger is 0.4235 and the share failing either is 0.4885. In the
  32 cells of the committed `research/recovery_range.csv` two have both shares above 0
  (`camera_62` at 60 units, 0.002 and 0.045; `even` at 100, 0.0355 and 0.0015), so there the
  column would print the larger share, 0.045 and 0.0355, where the share failing either is
  between 0.045 and 0.047 and between 0.0355 and 0.037: small in this run, and not what the
  heading says. The
  script has each survey's two flags in `fits[, 8]` and `fits[, 9]`
  (`data-raw/richness_range.R:109`), so the share failing either can be a column of the run,
  made before the range run is repeated, or the table can show the two shares under their own
  names.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `tests/testthat/test-recovery-richness-designs.R:45`, `:225`,
  `:239` — the file uses iNEXT (`formals(iNEXT::iNEXT)$nboot`, and two fits through
  `d$...$fit(sim)`) and has no `skip_if_not_installed("iNEXT")`, where
  `test-pk_fit_richness.R:8`, `test-recovery-richness.R:13` and the bundle test's richness arm
  each have one. iNEXT is in `Suggests`, so where it is not installed two tests error and the
  suite is red, where the tests that need unmarked, FSA, overlap or activity skip. Reproduced
  with a library holding every package but iNEXT:

  ```
  test-pk_fit_richness.R            tests 0  (skipped whole)
  test-recovery-richness.R          tests 0  (skipped whole)
  test-recovery-richness-designs.R  tests 9  failed 0  error 2  passed 125
     error: the spreads are the ones the rule names, and one of them chooses
     error: a design simulates the survey its facts describe, and its targets are richness and coverage
  ```

  The skip belongs in those two blocks, not at the top of the file: the other seven tests
  (the rule, the range's choice, the designs' facts) need no iNEXT and should go on running.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** `R/pk_fit_richness.R:35-43` (so `man/pk_fit_richness.Rd:58-66`),
  and the header of `tests/testthat/test-pk_fit_richness.R:1-7` — the page says richness has
  "iNEXT's standard error" and the upper end "iNEXT gives, which takes the species not
  observed as log-normal (Chao 1987)". That is two of the three branches of
  `iNEXT::ChaoRichness()` (3.0.2, read in source). In the third, taken where no species is
  detected in exactly one unit, or one is and none in exactly two, the estimate is the
  species observed `D`, the standard error is the square root of another variance
  (`var_obs`), and the upper end is `D / (1 - P) + z * se / (1 - P)`: a normal interval about
  a point the fit does not report. Worked on one species detected once in 10 units: estimate
  1, se 0.468, upper 3.033, which is 1.582 + 1.96 x 0.468 / 0.632. `findings.md` has it ("it
  uses another variance and a normal interval ... which none of the papers read gives"); the
  page does not, and says of this case only that the variance can come out below zero. It is
  not a corner: over 1,000 surveys of each standard design (seed 20261129) the third branch
  is 0.022 of fits at `six_hundred`, 0.105 at `thousand` and **0.760 at `two_thousand`**. And
  in it the interval is short: among those fits whose survey had missed a species, it held
  the truth in 0.18, 0.65 and 0.51 of them. No number the branch reports is wrong by this (the
  bar's coverage counts these fits, and holds), but the page is public, the article will
  describe the same interval, and `writing.md`'s "State each claim by the code's definition"
  is the rule it misses. The third form's test asserts only `expect_gte(est$upper, 5)`.
  - **Rule:** none

- **[severity: fragile]** `DESCRIPTION:34`, with `R/pk_fit_richness.R:119` and `:185`, and
  `data-raw/richness_range.R:181` — `iNEXT` is in `Suggests` with no version, and
  `check_backend("iNEXT")` asks only whether it is installed, but the fit needs iNEXT 3.0.0 or
  later: `estimateD(freq, q = 0, ..., nboot = 0)`. Read in the CRAN archive's sources: 2.0.20
  (CRAN's release from 2020-01-28 until 3.0.0 on 2022-08-29) has
  `estimateD(x, datatype, base, level, conf)`, with no `q` and no `nboot`, and no
  `size_based` anywhere; 3.0.0 has both. With an older iNEXT the fit passes its own check and
  stops inside iNEXT with `unused arguments (q = 0, nboot = 0)`, which names neither the
  package's version nor what to do. `iNEXT (>= 3.0.0)` in `Suggests`, and the floor asked
  where the package is, closes it.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment.md:481-486` (not in the diff) against
  `R/recovery.R` as the branch leaves it — six rows of "The choices" cite a line of
  `R/recovery.R` that this branch moved, so `data-raw/bayesian_alignment_check.R` fails at
  `f24e4b7` on each (`:590-591`, "cites ... but its anchor is at ..."). The check's own
  comparison, replayed over all 53 choices:

  ```
  bar                    cites R/recovery.R:29    anchor now at R/recovery.R:30
  bar_mean_error         cites R/recovery.R:154   anchor now at R/recovery.R:170
  bar_coverage           cites R/recovery.R:149   anchor now at R/recovery.R:165
  bar_mc_error           cites R/recovery.R:155   anchor now at R/recovery.R:171
  bar_errors_left_out    cites R/recovery.R:131   anchor now at R/recovery.R:147
  bar_among_the_rest     cites R/recovery.R:150   anchor now at R/recovery.R:166
  6 of 53 rows would fail      (0 of 53 on origin/main's files, the control)
  ```

  Every anchor is still one whole line found once, so only the six numbers move. The plan's
  Phase 5 lists the check, unticked, and the brief's list of what is still to come does not
  name this file, so it is said here: it is the case CLAUDE.md records from peek#35, one cited
  line moved and the check found failing on `main` by the next branch.
  - **Rule:** code-check.md "One fact derived twice"

## Checked, and not a finding

What was run in the review copy, so a later round need not repeat it.

- **The tests.** `test-pk_sim_richness.R` (47 expectations), `test-pk_fit_richness.R` (157),
  `test-recovery-richness-designs.R` (136), `test-recovery.R` (163) and the live
  `test-recovery-richness.R` (113): no failure, error or skip. `test-recovery-bundle.R` fails
  only as the brief says it will: the digest of every bundle whose sources hold
  `R/recovery.R` (the four models', the samples, smoothing and interval bundles), no
  `recovery_richness.rds`, and a range bundle of an older run (`facts` has no `theirs`, the
  cells no `cover_inext`).
- **The mutation rows.** All 533 rows apply exactly once and the planted file parses. The 67
  rows whose id starts `rich-`, `point-` or `scale-unknown`, with `scale-default-count` and
  `no-gof-unnamed`, run by id (`Rscript data-raw/recovery_mutate.R <ids>`): 69 of 69 noticed,
  each by the tests it names, exit 0, its worktree removed. Of the richness files' tests one
  was turned red by no row: `test-pk_sim_richness.R`, "the same seed gives the same survey",
  a kind of test the script's header already gives a reason for.
- **The logged-run script takes richness with no branch.** A copy of
  `data-raw/recovery_run.R richness 200` wrote its three CSVs and a bundle; the other models'
  rows were untouched (130 lines added, none removed). With that bundle the three richness
  tests of `test-recovery-bundle.R` pass but for `built$reps >= 2000`, and `built`, `list`,
  `designs` and `flags` of `recovery_tables.R` build for richness, the coverage row reading
  "no interval".
- **The range script.** A copy cut to 60 surveys a cell and 12 for `theirs` ran end to end
  and wrote its two CSVs and its bundle; `range` and `range_theirs` of `recovery_tables.R`
  build from them and `same_rows()` holds each. `peek::pk_fit_richness()` after `load_all()`
  is the source tree's: the installed peek has no such function, and the run fitted.
- **`recovery_tables.R` cannot run at `f24e4b7` itself**, for two reasons that end with the
  runs the brief says are being made: `research/recovery_range_theirs.csv` is read at the top
  and no commit holds it yet, and `built` stops on a bundle with no `inext` ("arguments imply
  differing number of rows: 12, 11").
- **The fit on surveys at its edges**: two units; one species; one species detected once;
  every species in every unit; none detected once; one detected once and none twice; 20
  detected once and one twice; levels 0.5 and 0.999; `NaN`, `Inf`, `1 + 1e-12`, a `level` of
  length 2 and `NA`. Each gave what the page says or was refused by name, with no warning.
- **The bar's new scale, the range rule and the rule for a standard design** read against
  decisions 19 to 27 and the range rule as approved: each is what the plan wrote. The floor of
  600 follows from the committed rows by the rule as written (400 units is outside by
  0.0420 + 2 x 0.0052).
- **The live file's margins.** By arithmetic on the numbers in the file's own comments, each
  bound is 4.3 errors or more from what was measured (the Monte Carlo error a comment gives,
  or the binomial error of a share at 1,000 surveys); the nearest is `four_hundred`'s
  `bias > 0.2`, at 1.06 with an error of 0.20.
- **The range bundle test's bound of 0.2 on the mean observed count** has about a 0.9% chance
  of failing by chance on a new seed (from each cell's binomial variance); the committed
  bundle's largest gap is 0.099.
- `devtools::document()` changes nothing; both new examples run; no non-ASCII in the code;
  every package a test reaches with `::` is declared; `pk_sim_richness()` rounds after
  `chk_whole_number()` and refuses `Inf` by `chk_lte()`.

- **The range script's second measurement, replayed** from its own seed (20261128) at its own
  500 surveys and 50 resamples, outside the script: iNEXT's interval for the sample coverage
  held a survey's own coverage in 0.78, 0.73 and 0.70 of surveys at 60, 150 and 600 units,
  and the coverage expected of such surveys in 0.884, 0.902 and 0.962. So the page's "about
  three times in four" stands, and the bundle test's
  `all(holds_own + 2 * holds_own_mcse < 0.9)` will hold on the rows the repeated run writes,
  on this R and iNEXT. The 1,500 calls took about 11 minutes by the clock here, beside other
  runs (8 min 44 s of CPU at 10 min 33 s): a cost of the repeated range run that the plan's
  0.08 to 0.19 s a fit, measured at up to 150 units, understates.

## Not checked

- `R CMD check`, `lintr` and `pkgdown::check_pkgdown()` were not run, and the whole suite was
  not timed: the plan's Phase 5 has each.
- The whole mutation table was not run, only the 69 rows above. The rows of `R/recovery.R`
  that name `recovery-bundle` cannot run until the bundles are rebuilt.
- `data-raw/bayesian_alignment_check.R` itself was not run (it reads two books' PDFs): its
  comparison of cited lines was replayed from its `choices` and the file's table.
- The logs under `data-raw/logs/richness_range/` and the planning files were read for what
  the code is meant to do, not reviewed.
