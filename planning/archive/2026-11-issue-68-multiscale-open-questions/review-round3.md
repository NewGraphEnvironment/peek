# Code-check round 3: the mechanism behind rounds 1 and 2, and every place it reaches

Reviewed `9339d6ac17fe73b26442c9e09402cdfdf4661737` against its merge-base `d13a138`, in a
clone of my own under `$TMPDIR` (in a directory named `peek`), with a worktree of the
merge-base beside it for one comparison. Nothing was edited, staged or run in the checkout
under review; this file is the only write there. Started 2026-11-25T18:42Z, written 19:16Z, on
the Apple M4 Max (R 4.5.2, Accelerate BLAS), the machine the bundles name. No subagent was
spawned.

What was not run, by the brief: `tests/testthat/test-recovery-multiscale.R` whole, the two
rows that name it (`ms-rule-detected`, `ms-design-hard-weak`), the whole mutation table, and
either measurement script at 10,000 surveys. Both scripts were run at 300 surveys, committed in
the clone.

What was read whole: the diff, `R/pk_fit_multiscale.R`, `R/recovery-multiscale.R`,
`R/recovery.R`, both scripts, both log READMEs, the log and
`tests/testthat/test-recovery-multiscale-designs.R`. Read in part: `R/utils.R` (line 30 on),
`R/fit-object.R` (its code, not its help text), `R/pk_diag_convergence.R` (its function and
its hunk), `R/pk_fit_occupancy.R` (its hunks and its calls of the two checks),
`data-raw/recovery_mutate.R` (its header, its driver and every hunk; the other rows were held
by script, below), `tests/testthat/test-pk_fit_multiscale.R` (lines 1 to 40, 352 to 384, 435
to 463 and the hunk at 536 to 717), `tests/testthat/test-recovery-bundle.R` (1 to 60 and 176
to 380), `tests/testthat/test-recovery-multiscale.R` (1 to 230).

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), and 4 of
  the 14 standalone rules ("Do not edit files a long test run is reading", "Documentation
  Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces
  it", "An assertion that matches an interpolated value cannot see the claim around it"). Not
  read: 10 standalone, 6 Security, 4 Spreadsheets and PDFs (20 of 38).
- `code-check-r.md`: 24 of 132 headings, each in full with its evidence: "A `data-raw/` script
  must load the source tree, not the installed package"; "Tests that silently do not run";
  "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips
  only its own `test_that()` block"; "`expect_gt()` and friends take no `info` argument";
  "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A library
  call that dispatches on a global option is not a pure function"; "`identical(-0, 0)` is TRUE
  in R, and the two still digest differently"; "Regenerated binaries churn git even when
  nothing changed"; "Inserting a helper between a roxygen block and its function rebinds
  `@export`"; "A design matrix does not hold everything a formula says"; "`expect_false(
  identical(x, y))` cannot fail when the two are different types"; "`tolerance` in testthat is
  RELATIVE…"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`";
  "`data.frame()` recycles a scalar against a zero-length column"; "testthat's failure
  snapshots land in `tests/`…"; "Rscript reads a script as it runs…"; "A `pkg::` call in a
  test passes `devtools::test()`…"; "`system2(stdout = TRUE)` warns on a non-zero exit…";
  "Forked `parallel::mclapply()` workers segfault…"; "`clusterApply()` returns `NULL` for no
  tasks…"; "`c(name = x)` keeps `x`'s own name…"; "`ifelse()` with an all-NA test…"; "Numeric
  routines that err at their edge, and `round()`". Not read: 108.
- `code-check-shell.md`: 0 of 75 (index only; the diff has no shell script).
- `code-check-spatial.md`: 0 of 98 (index only; the diff has no spatial code).

## The mechanism

The nine earlier findings have one mechanism, and both candidates in the brief are it. Each was
a statement, in a sentence or in an assertion, made from the one case its author had in hand
and worded for every case, along an axis that case could not vary. The checklist has it as
code-check.md "A fixture that cannot reach the failure mode": "samples that all share one value
of a variable cannot say whether it matters", "in a prose argument as much as in a test".

| # | what was stated | the one value its evidence had |
|---|---|---|
| 1 | no survey has the two starts end apart | surveys with theta away from 1 |
| 2 | (no test could see the rows a form is scaled by) | a fixture with every sample taken |
| 3 | a covariate's units never change the fit | formulas with an intercept and two or more columns of full rank |
| 4 | a kind meets where its margin is over 0 | kinds none of which sat on its line |
| 5 | a design with dependent columns has no form | columns exactly dependent |
| 6 | the README describes the script | the script before the branch |
| 7 | the search as written stops 0.2 short | this machine's Accelerate |
| 8 | the whole rule was fixed before any result | the tree before the floor moved |
| 9 | which run the bundle is from | the tree after a run not yet made |

- **Candidate (a) holds** for 1, 3, 6, 8 and 9. Its axis is the population the sentence
  quantifies over (1, 3) or time: the state of the tree, or of a run, when the sentence was
  typed (6, 8, 9). That is why 9 was found inside the fix of 6: a fix types the fact again, at
  a new moment.
- **Candidate (b) holds** for 2, 4, 5 and 7. Its axis is the survey, the kind or the machine's
  arithmetic.
- **It is not two lists that happen to agree.** Where this diff holds one fact in several
  places, a guard compares them, and each guard fired when I planted against it: the twelve
  distances (two scripts, two tests) are held to the harness's verdicts by
  `identical(out$meets, out$margin >= 0)`, and the rule read by the script is held to the rule
  read by the test by `expect_identical(k$in_rule, in_rule)`.

What ends it, by axis: a sentence that states a number or a run reads it from the artifact, or
carries the date and commit it was true at; an assertion's threshold is fixed only after the
axis is moved (a second arithmetic, a move in the last place, 200 surveys of the recipe, the
defect planted). The second half of this file does that for every place the mechanism reaches
in the diff and beside it: 31 places, 25 held, 6 did not. The 6 are the findings.

## Findings

No bug found. Six fragile points, each the mechanism above at a place rounds 1 and 2 did not
reach. The first three were planted or measured; the last three are sentences.

- **[severity: fragile]** `tests/testthat/test-pk_fit_multiscale.R:373` and `:380` — the test
  "scale() in a formula is that of the data the fit keeps, checked by hand" holds two fits'
  coefficients to `tolerance = 1e-8`, which is under the noise of where a search stops. The
  test is outside the diff's hunks, and what it runs is changed by the diff (both fits are now
  searched on a form). Round 2 saw line 380 fail under one other BLAS and left it as outside
  the diff; measured here, the branch moved its odds.
  - What it passes on. Line 373's two designs are identical in every bit on this machine
    (largest difference exactly 0), so it compares a search with itself. Line 380's two fits
    end 6.3e-16 apart and not 0, so its two designs are not the same bits, and the two
    searches happen to end together.
  - The axis moved. The hand-scaled covariate times `1 + k * .Machine$double.eps`, k from 1 to
    60, each fit made again:

    | tree | line 373's fits over 1e-8 apart | largest | line 380's | largest |
    |---|---|---|---|---|
    | this commit | 33 of 60 | 4.7e-08 | 37 of 60 | 5.2e-08 |
    | merge-base `d13a138` | 11 of 60 | 1.2e-08 | 19 of 60 | 6.5e-08 |

  - A second arithmetic. Under R's reference BLAS (one process, by `DYLD_LIBRARY_PATH`;
    nothing on the machine changed) line 380 fails at this commit (5.2e-08: `0.466263985`
    against `0.466263970`) and at the merge-base (6.5e-08). It is the only failure of the
    file's 56 tests there; all 56 pass under `matprod` `default`, `internal` and `blas` on
    Accelerate.
  - It already reads as noise in the mutation table: `ms-start-margin` and
    `ms-search-one-column`, which plant nothing about `scale()`, both turn this test red (run
    by id this round).
  - What the test is for is five orders larger. With `scale()` worked out over every cell, the
    samples not taken included, the coefficients move by 0.94 (relative, summed); with each
    sample counted once and not once a replicate run, by 5.4e-03. A tolerance of 1e-6 is 19
    times the largest gap a last-place move gave at this commit and 5,000 times under the
    smaller defect.
    Whether the runner passes at 1e-8 cannot be told from here: `main` passed at the
    merge-base, and this branch has no run yet.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/multiscale_shared.R:24-26`, `:142-148`, `:257-269` and
  `tests/testthat/test-recovery-bundle.R:372-376` — the control cannot see a fault in either
  thing the script varies, and nothing else measures them. The header says the script stops
  unless the control meets, "so a fault in the draw below cannot read as an effect of
  dependence". The control has `correlation = 0` and `carry = 0`, so `ifelse(copied, upper,
  own)` never takes `upper` and the carried term is multiplied by 0: the two lines that make
  the dependence are the two the control does not run.
  - Planted in the clone, committed, script run at 300 surveys: line 144 as
    `ifelse(copied, 1L - upper, own)`, so the lower site takes the opposite of the upper's
    state. The script exits 0 and writes its bundle. Both shared-water tests then pass every
    expectation but `reps >= 10000` (the same one failure as with no plant).
  - The table it writes says the opposite of the clean one, under the same labels:

    | `correlation` | coverage of psi, clean | planted |
    |---|---|---|
    | 0 (control) | 0.950 | 0.950 |
    | 0.25 | 0.940 | 0.967 |
    | 0.5 | 0.893 | 0.997 |
    | 0.75 | 0.893 | 1.000 |
    | 1 | 0.870 | 1.000 |

  - Also planted on the bundle alone: `correlation` 0.5 written as 0.6, in the kinds and the
    facts. No test notices. `correlation` and `carry` are labels: no column of the table is the
    correlation drawn or the share carried.
  - The test's own comment is worded within what it holds ("the draw the kinds share is
    sound"). The script's header and its stop message are not. What would reach it: keep, per
    kind, the share of pairs whose two states agree and the share of samples holding DNA at a
    lower site that does not hold the species below an upper site that does, write both to the
    table, and stop where either is more than a few Monte Carlo errors from what the kind
    names.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `data-raw/recovery_mutate.R:493-504` — the comment says of the two
  refusals "its own test and each fit's must notice it broken". The rows cannot show that:
  `offset-accepted` and `bar-accepted` name `utils|pk_fit_occupancy|pk_fit_multiscale`, and the
  driver counts a row noticed when any of the three files goes red. At the merge-base there
  were four rows, one a fit and a refusal (`offset-accepted`, `bar-accepted`,
  `ms-offset-accepted`, `ms-bar-accepted`), each naming that fit's test file alone.
  - Planted in the clone, committed: the four lines of `test-pk_fit_multiscale.R` that ask for
    an offset to be refused, removed. `offset-accepted`: NOTICED (red in
    `test-pk_fit_occupancy.R` and `test-utils.R`, not in the multi-scale file).
    `ms-terms-unchecked`: NOTICED (by the `|` expectation that is left). 2 of 2 noticed, with a
    fit's own test no longer asking for the refusal. The merge-base's `ms-offset-accepted`
    named that file alone, and no other test of it gives a formula an offset, so there the
    plant would have left a row unnoticed (derived, not run).
  - With no plant the claim is true today: each of the two rows is red in all three files
    (run by id: `test-utils.R`, `test-pk_fit_occupancy.R`, `test-pk_fit_multiscale.R`).
  - What would hold it: the same edit as three rows, each naming one file. They cost seconds.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/recovery-multiscale.R:31` — "with theta at 0.86". The grid's
  theta at a site detection of 0.96 with two samples is 0.8547 (`theta_for(0.96, 2)`,
  0.85470085), which is 0.85 at two decimals. The log prints it as 0.855, and 0.86 is that
  print rounded again. `planning/active/review-plan.md:174` has the same 0.86. The comment is
  where `research/recovery.md` and the article will take the number from.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `data-raw/logs/multiscale_shared/README.md:25-26` and
  `data-raw/multiscale_shared.R:6-7` — two statements about a log that does not exist yet.
  - The README says the naming holds "from 2026-11-25, the first file here". The directory
    holds only the README. A log's date is UTC at the run's start, so the sentence is true only
    if the run starts before 00:00 UTC on 2026-11-26. It is finding 9's shape: a README naming
    a run before the run.
  - The script's usage line tees to `<yyyymmdd>_multiscale_shared_pairs.txt`, with no `i<N>`,
    where its own README (line 19) gives the name as `yyyymmdd_i<N>_multiscale_shared_pairs.txt`.
    The three scripts written since that convention carry it in their usage lines
    (`overlap_smoothing.R:6`, `overlap_interval.R:6`, `richness_range.R:6`).
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `R/recovery-multiscale.R:10-11` — "That describes the eDNA surveys
  the first-user repo fits." The sentence closes the list whose one number this branch changed, from 0.8
  to 0.96, and was left as it stood. Nothing in this repository holds it, and no file of the
  branch says it was read again at the new floor. By the grid's own numbers the floor now asks
  a survey of two samples a site for a theta of 0.855 or more, and one of three for 0.703 or
  more (3 replicates, p 0.6). Either say which surveys were read against 0.96, or cut the
  sentence. I could not run it: the surveys it names are not here.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Where the mechanism reaches, and what each place did when run

Every row was run in the clone, so these are measurements. "Held" means the statement or the
threshold survived the axis being moved.

### Assertions and guards (candidate b)

| place | what was moved | verdict |
|---|---|---|
| the seven tests the branch adds to `test-pk_fit_multiscale.R` | four arithmetics: `matprod` `default`, `internal`, `blas` on Accelerate; R's reference BLAS (and `internal` on it) | held: 0 of the seven fail under any |
| each of those seven, and the six tests of the floor's rule | the defect put back: 27 rows run by id (`ms-one-start` to `ms-search-forms-unused`, `ms-terms-unchecked`, the ten `ms-floor-*`) | held: 27 of 27 noticed, and each of the 13 tests is red under at least one row |
| "a polynomial … is fitted as poly() of it is", `abs(raw$loglik - top) < 1e-6` | 200 surveys of its recipe; x moved by 1 to 40 units in the last place at both seeds | held: largest 3.6e-07 of 200, none over. The number is the test's own reference search stopping short (5.98e-08 at seed 30, all of it the reference's); the fit is within 9.1e-09 of a polished maximum in all 200 |
| the same test, its other four tolerances | the same moves | held: log-likelihood of the returned coefficients 1.1e-12 at most (limit 1e-8); `predict()` and the estimates 3.2e-08 at most (1e-6); the site states 7.7e-11 at seed 71 (seed 30's were not measured under the moves; the line passes under the four arithmetics) |
| "the search on a design's form gives the coefficients and covariance…", `tolerance = 1e-5` and `1e-4` | covariates moved by 1 to 40 units in the last place at seed 41; 200 surveys of the recipe | held at its seed: 1.68e-07 and 1.27e-06, the first the same to seven digits under every move and the three `matprod` settings, and the test passes on the reference BLAS. Over 200 surveys of the recipe the coefficients are over 1e-5 apart in 5 (largest 1.45e-05), so the room is the seed's, 60 times |
| "where the search from the data ends higher…", `> 3` | four arithmetics | held: 6.23 under the three `matprod` settings, and the test passes on the reference BLAS; theta 0.981, convergence code 1 from zero, no failed check (the nearest is `boundary` for theta, 0.019 against 0.01) |
| the new hard case, `long_weak` | run once, 1,000 surveys, 23 s | held: every number in its comments is the number measured; thinnest room 2.9 Monte Carlo errors (psi), as round 2 had it |
| "every standard design meets the rule", read on one draw | 200 draws of `theta_covariate` | held: site detection 0.982 to 0.990 against 0.96; the other three 0.974, 0.984, 0.986 |
| the six grid kinds that sit exactly on `site_detection >= 0.96` | the script's mean over sites against the test's formula; `shows` moved by 1 unit in the last place either way, the power by 2 | held: exactly 0.96 by both routes, and under each move. It turns at 2 units of `shows` downward with two samples a site |
| the five bundle tests | both scripts run at 300 surveys; then 18 defects planted in the bundles they wrote | held: 16 of 18 noticed. Not noticed, and said not to be by the file's header: a state's coverage error where coverage is not the nearest number. Not noticed, and a finding: a `correlation` relabelled |
| `identical(out$meets, out$margin >= 0)`, round 1's fix | a kind on its line | held: at 300 surveys the grid kind at 0.96 and 35 sites came out with a margin of exactly 0.000 and `meets` TRUE, and the script and both tests passed it |
| the mutation driver, which holds only the rows it is given | all 580 rows held by script: two different strings, the first found once, the planted file parses, a test file matches | held: 0 rows with a problem |
| the control of `data-raw/multiscale_shared.R` | the correlation's sign | **not held**: finding 2 |
| `offset-accepted`, `bar-accepted` | a fit's own expectation removed | **not held**: finding 3 |
| "scale() in a formula…", `tolerance = 1e-8` (beside the hunks) | a last-place move; R's reference BLAS; the merge-base | **not held**: finding 1 |

### Sentences (candidate a)

| place | how it was run | verdict |
|---|---|---|
| help, `pk_fit_multiscale()`: "with an intercept in the formula the units of a covariate do not change the fit" | `~ x` with x and with 1e6 times x | held: log-likelihoods 5.7e-14 apart, the `hessian` row 16.57552 both ways |
| the same help: `~ x + I(x^2)` far from zero "is the fit `~ poly(x, 2)` gives" | x at 30, 100, 300, 700, 1,000, 2,000 and 3,000 standard deviations from zero, 5 surveys each | held where the design has a form (34 of the 35): log-likelihoods within 4e-09. The standard errors of predictions and states drift from `poly()`'s by under 1e-06 at 30, up to 8e-05 at 700 and 2e-02 at 3,000, with no interval lost |
| the same help: "Three formulas are searched as written", the last two "fail the `hessian` check" | a covariate under two names; one in two units; x beside its square at 1e4, 3e4 and 1e5 standard deviations from zero (6 surveys each) and the one survey of six at 3,000 that R reads as dependent | held: 21 of 21 such fits fail the row. Read literally, "a covariate entered twice" as `~ x + x` is one term to R and is searched on a form |
| help, `pk_fit_occupancy()`: columns that move together "can leave it short of the best fit with every check passing" | 40 surveys, `~ x + I(x^2)` against `~ poly(x, 2)` | held: short by more than 0.001 in 40 of 40, with every check passing in 36 |
| help, `pk_diag_convergence()`; the comments on `design_search()`, `multiscale_core()` and in `R/fit-object.R` | against the code and the tests above | held |
| `R/utils.R:57-58`: "Every fit that takes a formula calls this on each" | every `pk_fit_*()` with a formula argument: two fits, five formulas | held |
| `R/recovery-multiscale.R:24-38`, against the log | each number | held but one: finding 4 |
| `R/recovery-multiscale.R:10-11` | not runnable here | **not held as measured**: finding 6 |
| the comments of the new tests (0.47 and 0.56; 0.47 and 0.08; 6.2 and 0.98; "about 300" of 400 cells) | measured again | held: 0.473 and 0.555; 0.473 and 0.076; 6.23 and 0.981; 298 |
| `data-raw/logs/multiscale_samples/README.md` | against the log, the script and the bundle in the tree (built at `050c61d`, 2026-11-23T16:34:32Z, 12 kinds) | held: it now names no run for the bundle |
| `data-raw/logs/multiscale_shared/README.md` | against the directory | **not held**: finding 5 |
| the headers of the two scripts | against the code and the 300-survey runs | held but the control's sentence (finding 2) and the usage line (finding 5) |
| the comments of the rows added to `data-raw/recovery_mutate.R` | the rows run by id | held but "each fit's must notice it broken" (finding 3) |
| `man/`, against the roxygen | `devtools::document()` in the clone | held: no file changes; `tools:::.check_packages_used_in_tests()` reports nothing |
| `research/public.md:18` (beside the diff, and not on the brief's list of what is rewritten after the long runs): "5 standard designs, 17 quantities … 3 hard designs" | against the code and the bundle | true of the bundle in the tree, which that row cites; the code at this commit gives 4 standard, 14 quantities and 4 hard, so the row goes stale when `recovery_multiscale.rds` is rebuilt. Not a finding at this commit: add it to what is rewritten then |
| `tests/testthat/test-recovery-multiscale.R:23`, the test still named "the designs are the ones the plan fixed, each marked standard or hard" | read | as round 2 left it: the comment inside now says one mark is the rule's |

## Not reported, by the brief's conventions

- `tests/testthat/test-recovery-bundle.R` fails at this commit on the digests, the samples
  bundle's missing columns and the shared-water bundle not existing. Expected.
- `data-raw/bayesian_alignment_check.R`, the article, `research/recovery.md`, `NEWS.md` and
  `CLAUDE.md`: not read for this round.
- 22 rows, two of them this branch's, name `recovery-multiscale`, a pattern that also matches
  the new `test-recovery-multiscale-designs.R`. They run it too, for seconds; none plants in
  the floor's rule or its grid, which is all that file tests, so no verdict changes.
