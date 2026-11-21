# Code-check round 2: branch `11-multi-scale-occupancy-for-edna-that-show`

Reviewed `git diff 9d854e8...7bd4c06` and, hardest, the round-1 fixes (`git diff e87e84e..7bd4c06 -- R tests
data-raw`). Written 2026-11-18T17:25Z. Every probe ran in a detached worktree of `7bd4c06` under the session
scratchpad, or in two independent clones of it (for the mutation script, which needs a clean tree and commits of
its own); all three are removed. Nothing in the checkout was edited but this file. Another session's worktrees
(`lint_base`, `prov`, and a live `peek_mutate` at `e87e84e`) were left alone.

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python.
- `code-check-r.md`: by heading, 28 of 122 read in full, evidence blocks included; 94 not read. Read:
  "Read-back shape must match write-back shape"; "Moving prose into a code chunk hides it from tools that scan
  the document"; "A `data-raw/` script must load the source tree, not the installed package"; "Regenerated
  binaries churn git even when nothing changed"; "Tests that silently do not run"; "testthat counts an uncaught
  error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`expect_gt()`
  and friends take no `info` argument"; "A duplicate knitr chunk label fails the build, and reading the diff will
  not find it"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`paste()`
  with a zero-length argument returns length ONE, not zero"; "`strsplit()` drops a trailing empty field, so a
  trailing separator vanishes"; "`identical()` on two reader results tests the reader, not the file"; "Under
  `R CMD check`, tests run from a temp dir against the INSTALLED package"; "CSV whitespace: `trim_ws` and
  `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by `LC_COLLATE`, so a
  canonical form is locale-dependent"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names
  included"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`tolerance` in
  testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "`[[` on a named ATOMIC
  vector with an absent key is an error, not `NULL`"; "`data.frame()` recycles a scalar against a zero-length
  column"; "`on.exit()` at a script's top level never fires"; "`tempfile()` lives in the session tempdir, so a
  path printed in an error names a file R is about to delete"; "Rscript reads a script as it runs, so never edit
  a script while a run of it is in flight"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of
  raising, so a `tryCatch(error =)` around it never fires"; "`c(name = x)` keeps `x`'s own name, so a value from
  a named vector becomes `name.X`"; "`read.delim()` quotes by default, so a `"` in a field silently swallows
  rows"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are".
- `code-check-shell.md`: by heading, 2 of 72 read in full, 70 not read: "A destructive setup and its undo must
  not share one timeout-able command" and "`git worktree prune` deregisters every missing worktree in the repo,
  not only yours", both for this round's own worktrees. The diff adds no shell.
- `code-check-spatial.md`: by heading, 0 of 94 read in full. The diff holds no spatial code.
- `code-check.md`: by heading, 17 of 38 read, 21 not read. The prose of all 14 H3 under `## Mechanisms` (table
  rows skipped), and in full "Do not edit files a long test run is reading", "Documentation Staleness" and "An
  assertion that matches an interpolated value cannot see the claim around it".
- Every index line of all five files was checked against the diff.

## Findings

- **[severity: bug]** `vignettes/multiscale.Rmd:681-682` — the article says "In
  `r pct(flag("theta_high", "boundary: theta"))` of these surveys every sample at a site with a positive had
  one, and DNA in a sample is fitted at 1." The number is the share of fits whose `boundary` row fails for
  `theta`. Nothing computes "every sample at a site with a positive had one", no `stopifnot()` holds it, and it
  is not what happens. Reproduced: 300 surveys of the `theta_high` design (`set.seed(20261115)`, the design's
  own `simulate()` and `fit()`): 31.7% flagged, and in 0 of 300 did every sample at a site with a positive have
  one. The flagged surveys had 1 to 11 empty samples at sites with a positive (median 7), and `theta` fitted
  between 0.990 and 0.9999997. The fit goes to the boundary when those empty samples are no more than the
  replicates alone would leave (a sample that holds the DNA shows nothing with probability 0.4^3 = 0.064), not
  when there are none. With 40 sites, 5 samples, `psi` 0.5, `theta` 0.97 and `p` 0.6, a survey where every such
  sample is positive is about 1 in 5,000 (`(0.5 + 0.5 * (0.97 * 0.936)^5)^40`). The same number is called "fitted at 1" at `:136-137` and, for `low_p`, at
  `:688-689`; it is the share within the check's 0.01 of a boundary, which here is always the upper one (all
  flagged `low_p` fits of 300 were above 0.99), so those two read correctly to two decimals. Not inside a
  round-1 fix.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `vignettes/multiscale.Rmd:603-607` — three bounds are printed rounded to the nearest
  unit: "within `r sprintf("%.3f", sts_bias)`", "at `r pct(sts_cover)` of a survey's sites or samples or
  more", "to within `r sprintf("%.3f", sts_calibration)`". The guards at `:593-598` hold the values to the bar,
  not to what is printed, so whenever a value rounds the wrong way the sentence states a bound the bundle does
  not meet: a largest
  bias of 0.0034 prints "within 0.003", a lowest coverage of 0.9451 prints "95% ... or more". Reproduced on a
  bundle built by the script at 40 surveys a design: lowest coverage 0.8673, printed "87% ... or more". The
  opening paragraph already rounds its bound outward for this reason (`:130`,
  `ceiling(worst_bias * 1000) / 1000`). Not inside a round-1 fix.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `data-raw/recovery_run.R:177-188` (`keep_others()`) — the rows of the other models
  are written first and the model just run last, so the order of the blocks in all six CSVs is whichever model
  ran last. The comment the round-1 fix added says "a file read and written again with nothing changed is the
  same file": that holds for the same model run twice (reproduced, `cmp` clean on all six), and not once the
  other model runs in between. Reproduced with a cut-down copy of the script: multiscale, occupancy, multiscale
  leaves all six files it writes different by `cmp` from the state after the occupancy run, and the same set of
  lines when sorted. The rule (others first) is the base's; it could not show with one model. Both
  bundles have to be rebuilt after this branch (the shared sources changed), so the committed diff of the CSVs
  will move one model's whole block and say nothing about whether its numbers moved. Nothing reads the files by
  position: `data-raw/recovery_tables.R` filters by model and `research/recovery.md` came out unchanged. Beside
  the round-1 fix, not in the line it changed.
  - **Rule:** code-check-r.md "Regenerated binaries churn git even when nothing changed"

- **[severity: fragile]** `vignettes/multiscale.Rmd:716-717` and `:344-345` — two sentences whose guard covers
  less than they say; both are true of the code today.
  `:716-717`: the caption says every row's surveys are "each of `g$sites[1]` sites, `g$samples[1]` samples and
  `g$replicates[1]` replicates", read from the first scenario; the guard at `:630` holds only `datasets` equal
  across rows. All four multi-scale scenarios share one `base`, so it holds; occupancy's scenarios already
  differ in size (`differs_strongly` is 200 sites and 5 visits), which is the shape a fifth scenario here would
  take, and the caption would then describe row 1.
  `:344-345`: "`Where does it break?` has surveys that pass the checks and still run high" is about occupancy
  among the fits with no failed check, `low_psi$bias_rest`. The article guards `low_psi$bias > 0.02` over all
  fits and `low_theta$bias_rest < 0`, and never reads `low_psi$bias_rest`. The test holds it at 1,000 surveys
  (`psi$bias_rest > 0.015`, measured +0.035), so the claim is true; the bundle at 2,000 is what the article
  prints from. Not inside a round-1 fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The round-1 fixes

Each was run, and none reproduces its defect.

- `na.strings = c("NA", "")` on both `read.csv()` calls: all seven `research/recovery*.csv` read `identical()`
  with and without it, and none holds a text field that is `""` or `NA` (`recovery_penalised.csv` included).
  `Rscript data-raw/recovery_tables.R` on the tree as committed leaves `research/recovery.md` unchanged
  (`git status` clean), and again after a multi-scale run has added its rows and four columns to
  `recovery_gof.csv`: occupancy's goodness-of-fit table gains no `theta`.
- The mutation script's file gate (`wanted`, `stems`, `silent`), both known answers, in a clone:
  with the tree as it is, `ms-rows-named ms-state-inputs-own` passes the gate and both are NOTICED (2 failed
  of 15 in `pk_history_build`; 1 failed of 49 in `pk_fit_multiscale`, the red test being the one round 1's
  second finding asked for); with a committed `tests/testthat/test-pk_history_build_whole.R` that opens with
  `skip()`, the run prints `no test ran in: test-pk_history_build_whole.R` and stops with status 1, its
  worktree removed. testthat 3.3.2 strips `^test[-_]` and the extension (`context_name()`), and the script
  strips `^test-?`: they differ only for a file not named `test-*.R`, and all 21 test files are, each holding
  a `test_that()`. `r$file` is the base name `list.files()` gives. So the gate stops no run that is fine.
- The new test "a detection that is stuck takes the interval of every sample that ran it, beside a positive or
  not": its survey reaches the arm (52 empty samples beside a positive that ran the tenth replicate, all
  without an interval; 22 that did not, all with one; the premise `> 20` holds by 2), and it is the test that
  goes red under `ms-state-inputs-own`. Its name says "beside a positive or not" and its assertions read only
  the samples beside a positive. The code does the other half (100 of 100 empty samples at a site with no
  positive that ran it have no interval, 72 of 72 that did not have one; 25 of 25 and 18 of 18 sites), and
  `ms-state-inputs-via-site` is noticed elsewhere, so this is a name wider than its assertions, not a gap in
  what the suite catches.
- `unname(which(sampled))` and the two added assertions in `test-pk_history_build.R`: red under `ms-rows-named`.
- The rename to `recovery_gof_sim_<model>`: no caller of the old multi-scale name is left; the logged run finds
  both models' simulators (run end to end, below).

## Probed, nothing found

So the next round need not repeat them. Each was run, not read.

- `states_multiscale()` against a full enumeration of every site state and every pattern of samples, at the
  simulated values, on `theta_covariate` (a theta per sample, replicates missing), `stop_after_positive`,
  `balanced` with a sample, two replicates and a whole site removed, and `low_p`: every site and sample truth
  equal to 2e-16, `occupied` the simulator's `z`. Written from the model, not from `R/pk_fit_multiscale.R`.
- `recovery_stop_multiscale()` against a loop over samples, with replicates already missing, and with one
  replicate (unchanged); the `truth` attribute survives it.
- `meets_rule()`: each design's six answers by hand arithmetic from its facts agree with what the test asserts.
- `tests/testthat/test-recovery-multiscale.R`, whole, `NOT_CRAN=true`, at `7bd4c06`: 13 tests, 0 failed, 0
  errors, 0 skipped.
- `data-raw/recovery_run.R` end to end for both models, from a copy cut down to 40 (30) surveys a design and 6
  goodness-of-fit surveys of 9, with its two refusals turned into warnings: multiscale, multiscale again,
  occupancy, multiscale. Each ran to `finished` and wrote the six CSVs and its bundle. Rows of the other model
  came through byte for byte each time. Every table function of `data-raw/recovery_tables.R` builds for
  `multiscale` from those CSVs. The digest, the fingerprint, `get0()` of the rule and the bundle's `gof` (text
  `p` and `theta`, logical `stop`) are as `test-recovery-bundle.R` reads them.
- `data-raw/recovery_mutate.R`: all 319 rows' edits are found exactly once and parse after the edit; every part
  of every `tests` filter is a test file's stem. Of the 97 rows this branch added or changed, the 75 round 1
  read and did not run: 58 run by the script itself (58 of 58 NOTICED), and the 17 that name a recovery test
  held to the quick tests alone (`NOT_CRAN=false`, so the 1,000-survey tests skip): all 17 red.
- `vignettes/multiscale.Rmd`: every chunk and every inline expression evaluated in order against the 40-survey
  bundle. The only failures were numeric thresholds that 40 surveys cannot meet; no object, column, name or
  shape was missing, and every guard of the worked examples (the survey, the fit, the eleven checks, the
  covariate, the two assays, the states) passes. Chunk labels are unique; the six keys cited are in
  `multiscale.bib`; no client, project, private repository or course is named. "The fit returns the same value
  for both" (one sample a site): largest gap between `psi` and `theta` over 300 fits 6e-15.
- `data-raw/multiscale_time.R`, from a copy with 2 fits and `goccu()` at 8 samples only: runs to `finished`;
  `goccu()` agrees (coefficients within 1.1e-04, log-likelihood within 6.2e-08) and is reported as not run at
  23 samples under unmarked 1.5.2. `data-raw/logs/multiscale_time/` holds its README and no log yet.
- `pkgdown::check_pkgdown()`: no problems. README, NEWS and CLAUDE.md: no claim the code does not support was
  found ("in milliseconds" for 23 samples a site: tens of them on a busy machine).
