# Code-check round 3: branch `13-activity-overlap-that-shows-it-recovers` (14855f3...6f0e237)

## Checklist read

- `code-check-python.md`: in full (9 headings). Nothing in the diff is Python.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms` (table rows and
  `<!-- evidence -->` blocks skipped); under "Rules that stand alone", "Documentation Staleness"
  and "An assertion that matches an interpolated value cannot see the claim around it" (the
  second with its evidence block). Not read: 12 stand-alone, 6 Security, 4 Spreadsheets and PDFs.
- `code-check-r.md` (130 headings), 28 read with evidence blocks skipped, 102 not read: "Read-back
  shape must match write-back shape"; "Moving prose into a code chunk hides it from tools that
  scan the document"; "A `data-raw/` script must load the source tree, not the installed
  package"; "Regenerated binaries churn git even when nothing changed"; "Tests that silently do
  not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()`
  skips only its own `test_that()` block"; "`expect_gt()` and friends take no `info` argument";
  "A duplicate knitr chunk label fails the build, and reading the diff will not find it";
  "Inserting a helper between a roxygen block and its function rebinds `@export`"; "`$` on a list
  partial-matches..."; "A `for` loop that builds `aes()` captures the loop variable lazily";
  "ggplot2 legends and labels..."; "`paste()` with a zero-length argument returns length ONE, not
  zero"; "`identical()` on two reader results tests the reader, not the file"; "Under `R CMD
  check`, tests run from a temp dir against the INSTALLED package"; "CSV whitespace: `trim_ws` and
  `strip.white`..."; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames..."; "`kable()` with no
  `format` writes a pipe table..."; "`expect_false(identical(x, y))` cannot fail when the two are
  different types"; "`tolerance` in testthat is RELATIVE..."; "`data.frame()` recycles a scalar
  against a zero-length column"; "Rscript reads a script as it runs..."; "A `pkg::` call in a test
  passes `devtools::test()` and fails `R CMD check`..."; "`sample.int(prob =)` without
  replacement..." (its rule and first paragraph; the tail of the second, on `useHash`, not);
  "`system2(stdout = TRUE)` warns on a non-zero exit..."; "`c(name = x)` keeps `x`'s own
  name..."; "`ifelse()` with an all-NA test returns a logical vector...".
- `code-check-shell.md` (73 headings): "Git plumbing calls whose default answers a different
  question" (the `git status` and `git rev-parse` calls in the two scripts). 72 not read.
- `code-check-spatial.md` (96 headings): none read; the diff has no spatial code.

Everything below was run in a clone of the checkout at 6f0e237 under `/tmp` (removed when
done), with `pkgload::load_all()` or an install into a scratch library. Nothing in the checkout
was touched but this file. `tests/testthat/test-recovery-overlap.R` was not run. The article was
built as the brief says and every number given as "printed" is from that build.

## The mechanism

**A sentence and its guard are two derivations of one fact, made from different populations,
and review has been moving one of the two at a time.**

A guard is written for the case that was on screen: one fit, one pair of smooth patterns, one
design at 400 detections, the worst cell of one run, the pairs in range. The sentence beside it is
then written in the general register: "every", "never", "is what two species give", "to three
decimals", "more than 2 points at every number". The guard pins the value the sentence quotes.
Nothing pins the set, the unit or the direction the sentence gives that value
(`code-check.md`, "An assertion that matches an interpolated value cannot see the claim around
it": "pinning a figure to its producer checks the value; check the population the sentence
names").

Round 1 re-pointed tests and round 2 re-worded sentences, and each new wording became a claim of
its own that nobody enumerated: "to three decimals" was measured on one pair of patterns no
sharper than a concentration of 3, and "narrowly: 1.9 standard errors apart" was computed in a
unit the rule does not decide in. The lists that happen to agree today are three:

1. the set a sentence names, and the set its guard iterates;
2. the unit a rule decides in (2 of the larger Monte Carlo error), and the unit its margin is
   reported in (the standard error of a difference);
3. the fixtures of the oracle test (night against dusk, concentrations 2 and 3), and the nine
   designs the article lists (one has peaks of concentration 30).

Where it reaches: I walked every prose sentence and caption of `vignettes/overlap.Rmd` against
the rendered page, its `stopifnot()`s and the three bundles; the roxygen of
`R/pk_fit_overlap.R`, `R/pk_sim_overlap.R` and the five shared pages the diff edits; `NEWS.md`;
the README's added lines; `CLAUDE.md` above "# Agent Operating Rules"; the head comments of
`data-raw/overlap_smoothing.R`, `data-raw/overlap_interval.R`, `R/recovery-overlap.R` and the
constants of `R/pk_fit_overlap.R`; and the names and comments of the seven overlap test files.
The findings below are the claims that are false, hold on a narrower set than the sentence
names, or are stated flat within 2 Monte Carlo standard errors of their line. Everything else
walked is true of the code and the bundles; "Walked, with nothing to report" lists what was
checked by running it.

## Findings

- **[bug]** `vignettes/overlap.Rmd:530-531` and `:587-589`,
  `data-raw/overlap_smoothing.R:125-128`, against `R/recovery-overlap.R:61` — the margin of
  c = 1.5 over c = 1.25 is printed in a unit the rule does not use, and in that unit the rule
  would have chosen 1.25.
  - The rule ties two values of c where the second's worst pair is within `2 *
    pmax(mcse, mcse[best])` of the best. The article and the script divide the same gap by
    `sqrt(mcse_a^2 + mcse_b^2)`. Ran both on the bundle's `scores`: gap 0.002374; the rule's tie
    line is 0.001831, so the gap is 2.59 of the larger Monte Carlo error and 0.59 clear of a
    tie; by the standard error of the difference it is 1.86, and twice that standard error is
    0.002556, which is more than the gap.
  - The article prints "a near tie going to the one nearest the paper's ... That choice was made
    narrowly: the next, 1.25, has a worst pair 1.5 points off, and the two are 1.9 standard
    errors apart." A reader who holds the rule to 2 standard errors (the plan's "where two are
    within 2 MCSE", the function's comment) reads 1.9 as a near tie, which goes to 1.25, the
    nearer to the paper's 1. So the sentence contradicts the choice it explains, and the
    package's constant (`overlap_smooth[["delta4"]]`) is 1.5 or 1.25 by which reading of "2
    MCSE" is meant. The plan does not say which. "Narrowly" is right in either unit; the
    number is not the rule's.
  - **Rule:** code-check.md "One fact derived twice"

- **[bug]** `vignettes/overlap.Rmd:696-698` — "An estimate in the nineties with an interval that
  stops short of 100% is what two species with the same pattern give." That is the one design
  measured, 400 detections of each from one single-peaked pattern. With fewer detections the same
  pattern twice gives estimates in the eighties, so a reader with 100 detections of each who
  sees 88% is told by this sentence that the patterns differ.
  - Ran 300 surveys each of `night_2` against itself, `nboot = 0`: mean estimate 0.808 at 25
    detections of each, 0.839 at 50, 0.884 at 100 (62% of surveys below 0.90), 0.912 at 200
    (28% below), 0.933 at 400 (6% below). `dusk_even` against itself: 0.803 at 50, 0.855 at 100,
    0.919 at 400 (15% below 0.90).
  - The answer's bullet says it rightly ("they average 93.3% at 400 detections of each"). No
    `stopifnot()` holds the generalisation, and the bundle has one number of detections.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `R/pk_fit_overlap.R:25-28` (and `man/pk_fit_overlap.Rd:49-52`),
  `vignettes/overlap.Rmd:552-553`, `:594-595`, `:718-721`, `NEWS.md:15` — "to three decimals"
  holds for the smooth patterns it was measured on and not for sharp peaks, one of the article's
  own nine kinds of survey.
  - Ran `pk_fit_overlap(..., nboot = 0)` against `overlap::overlapEst(a, b, adjust = 1 / 1.5,
    type = "Dhat4")`, 60 surveys each: on the `sharp_peaks` design peek less overlap runs from
    -8.1e-04 to -2.8e-04, at or past 5e-04 in 32 of 60, and the two numbers printed to three
    decimals differ in 28 of 60; two patterns with peaks of concentration 30 an hour apart, 400
    of each: -2.8e-03 to -1.8e-03 (one survey: peek 0.49385, overlap 0.49566, overlap at
    `n.grid = 2048` 0.49385); `night_4` against itself at 2,000 of each: up to -6.3e-04. On the
    standard designs the range is -4.0e-04 to -5.9e-05, and at 141 detections in all -4.2e-04,
    outside the 1.7e-04 to 2.4e-04 the wording was accepted on.
  - The test that holds it (`tests/testthat/test-pk_fit_overlap.R:427-432`) is one survey of
    `night` against `dusk` (concentrations 2 and 3), where overlap's 128-point interpolation
    costs least. The difference grows with the kernel's sharpness, which that fixture does not
    vary. The 5e-04 tolerance is the accepted tradeoff; the set the sentence covers is not.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** four verdicts read off one run stand within 2 Monte Carlo standard errors of
  their line and are stated flat, where `CLAUDE.md` ("A verdict carries its margin") has the
  article say "narrowly".
  - `vignettes/overlap.Rmd:555-556` ("It also misses the bar above") and `:577-578` ("the worst
    pair is more than 2 percentage points off at every number of detections tried"; guard `:540`,
    `all(paper$worst > sm$bar[["bias"]])`); `R/pk_fit_overlap.R:22-23` and `:168-169`,
    `man/pk_fit_overlap.Rd:46-47`, `NEWS.md:15` ("more than 0.02 above the truth ... at 100, 200
    and 400", "at every number of detections tried"). At 400 detections the paper's c puts two
    pairs past 0.02: `night_2` x `dusk_uneven` at 0.02056 (MCSE 0.00092, 0.61 past the line) and
    `night_2` x `dusk_even` at 0.02006 (0.07 past). At 100 and 200 the claim is clear (4.1 and
    4.3 MCSE). The conditions start at 400, so "misses the bar above" rests on the narrow cell.
  - `vignettes/overlap.Rmd:635` ("Only the last reaches 90% on all four, narrowly"; guard
    `:609`, `lowest[["basic"]] < iv$bar[["coverage"]]`). "Narrowly" is the moved interval's pass.
    The reflected interval's exclusion is as narrow and unsaid: 0.8885 and 0.8865 on its two low
    designs, 1.63 and 1.90 MCSE below 0.90. It decides: ran `recovery_interval_choose()` on the
    bundle's table with those two cells at 0.900 and it keeps `basic`, since the two are then
    tied and the simpler wins.
  - `vignettes/overlap.Rmd:675-676` ("With 25 detections of each species the average is close to
    the truth"). No `stopifnot()` is behind it (`hard-guards`, `:642-645`, holds only the
    coverage). In the preview the average is 53.4% where the truth is 51.5%: 0.0183 high, MCSE
    0.0022, 0.8 inside the 2-point bar the article calls "right on average". The live test's own
    comment says "not told from its edge" (`tests/testthat/test-recovery-overlap.R`, the `few`
    block).
  - `vignettes/overlap.Rmd:510-511` ("The two sets differ by no more than chance could give";
    guard `abs(draws_apart) < 2`). They are 1.85 standard errors apart, 0.15 from the article's
    own line. The weakest of the four: the sentence claims no effect, and says so only by the
    guard's cut.
  - **Rule:** none (the repo's own convention, `CLAUDE.md` "A verdict carries its margin")

- **[fragile]** `vignettes/overlap.Rmd:577-579` — "the worst pair is more than 2 percentage points
  off at every number of detections tried: the patterns come out too smooth, which makes two
  different species look more alike than they are." The explanation is of an estimate that runs
  high. At 100 detections the worst pair, the table's 2.9, runs low: `dusk_even` x `dusk_wide`,
  bias -0.0292. It is the worst pair that runs high only at 200 and 400. (A pair does run 2.7
  points high at 100, `night_2` x `dusk_even`, but it is not the one the table and the sentence
  name.) The guard compares `worst`, an absolute value, so it cannot see the direction.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[fragile]** `vignettes/overlap.Rmd:422-424` — "each kind of survey in the next two tables was
  simulated 2,000 times from known patterns and fitted each time, with 200 bootstrap draws a
  fit." The next two tables on the page are Table 2 (the surveys that meet the conditions) and
  Table 3 (the smoothing run: 45 pairs, 1,000 surveys, no bootstrap). The sentence means Tables
  2 and 5; the two subsections with Tables 3 and 4 sit between them. "The two tables" at
  `:709` is saved by "nine kinds of survey"; this one names a count and a number of draws that
  are false of the table it points at.
  - **Rule:** none

- **[fragile]** `tests/testthat/test-recovery-overlap.R:90` — the test is named "a true overlap of
  1 is estimated low, its interval never reaches it, and no check sees it". Its own comment five
  lines down says "6 of 1,000 intervals cover it", it asserts `expect_lt(s$coverage, 0.05)`, and
  the preview bundle has 0.0035. The moved upper end is held at 1, so an interval that would
  pass 1 covers a truth of 1. "Never" is not what is measured or asserted.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `tests/testthat/test-pk_fit_overlap.R:293-294` ("in a fit the resamples sit below
  the estimate, so the move is upward and does not reach it"), `R/pk_fit_overlap.R:39-41` ("so
  the draws' estimates sit below the estimate itself"), `vignettes/overlap.Rmd:349-351` — true
  away from 0 and not near it, where the move is downward and the lower end is held at 0 in a
  fit.
  - Ran `pk_fit_overlap(y$a, y$b, nboot = 200)` on `pk_sim_overlap(60, 60, list(mu = 0, kappa =
    6), list(mu = pi, kappa = 6))`, survey seeds 1 to 6, fit seed 1: in all six the resamples'
    mean is above the estimate (+9.0e-11 to +1.1e-05), the lower end before the hold is below 0
    (-1.8e-06, -1.1e-05, -9.0e-11, -4.7e-06, -2.0e-06, -6.1e-06) and the fit reports 0. Over 40
    surveys of two patterns that never meet (concentration 50, 100 of each) the resamples' mean
    is above the estimate in 35. At a true overlap of 0.07 to 0.22 it is below in 38 to 40 of 40.
  - The sizes are negligible, so nothing a user reads is wrong by more than 1e-05. What it
    changes is the reason given for the accepted tradeoff: the hold at 0 can be reached in a
    fit, so it can be tested in one.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `R/pk_diag_gof.R:19-20` (and `man/pk_diag_gof.Rd`) — "its row is not run, at any
  `nsim`, and says so." At `nsim = 0` the row does not say so.
  - Ran `pk_diag_gof(fit, nsim = n)` on an overlap fit: at 1 and 99 the note is "not run: the
    estimate has no model of the detections behind it, so there is no survey to simulate"; at 0
    it is "not run (nsim = 0)", which reads as a check a larger `nsim` would run.
    `pk_fit_overlap()` passes `nsim = 1` for this reason; a user calling the check does not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `data-raw/overlap_smoothing.R:8-9` ("equals the overlap and activity packages"),
  `R/recovery-overlap.R:9-10` ("equals both packages it was written against"), `CLAUDE.md:255`
  ("an estimator that equals its oracle to rounding") — round 2's fix gave the pages "to three
  decimals" and left these three saying the equality flat. Each is about the smoothing run, whose
  smallest survey has 200 detections in all: every survey in it is past the 140 at which
  overlap reads its grid, so none of them is where the equality holds to rounding.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[fragile]** `vignettes/overlap.Rmd:594-595` — "So this package's estimate is not the number
  the `overlap` package gives by default." True with 50 or more detections of each. Below that
  the fit is estimator 1 at the paper's 1.25, which is overlap's default: ran 40 and 30
  detections, peek 0.53042 and `overlapEst(type = "Dhat1")` 0.53033. And at `:554` "that
  package" follows `activity`, so the sentence about 128 times of day reads as activity's; it is
  overlap's.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Walked, with nothing to report

- **`data-raw/recovery_tables.R`.** Run in the clone as committed: "rewrote 21 tables" and
  `git status` clean. With `<!-- table: overlap smoothing -->` and `<!-- table: overlap interval
  -->` appended to the clone's `research/recovery.md`: 23 tables, 12 smoothing rows whose pair
  and "inside the bar" equal the bundle's `worst` row for row, 15 interval rows. `same_rows()`
  stopped on each of four plants: one mean moved by 1e-05, one `in_range` flipped, the three
  check rows dropped, one coverage blanked (that one by an `NA` in `if`, not by its own
  message). After `read.csv` the columns are logical against logical (`in_range`), integer
  against double (`size`, `reps`, `resamples`, compared as numbers) and character against
  character, so it does not stop on the committed files.
- **`recovery_smoothing_choose()` and its `scores`.** The function gives the bundle's choice on
  the bundle's table, and `scores` is the three values of c inside at 400 with their worst
  cells. The margin is the first finding.
- **Commit 6f0e237 as code.** Every edit of the 465 mutation rows (70 of them overlap's) is found
  exactly once in its file at HEAD, read by parsing the script's list. `data-raw/bayesian_alignment_check.R`
  passes at HEAD; no row cites a file the commit moved. Fast test files (`pk_sim_overlap`,
  `pk_fit_overlap`, `recovery-overlap-designs`, `pk_diag_convergence`, `pk_diag_boundary`,
  `pk_diag_sample`, `pk_diag_gof`, `fit-object`, `recovery`, `names`, `peek-package`): no
  failure, no error, no skip. `recovery-bundle`: 8 red, all known (seven digests and the
  smoothing bundle's `scores`).
- **`CLAUDE.md`'s own part.** "Three models and one estimator", the paragraph "What peek#13
  added" and the names line read against the code and the planning files: the count of 50 as a
  help page (decisions 9 and 17), a floor of 400 and not 200 (decision 19), `recovery_no_gof`
  read by the logged-run script, the fingerprint and the bundle test, 9,000 fits in the live
  file, and the hard case that failed at its margin (`findings.md`) are as recorded. The one
  sentence that is not is in the tenth finding.
- **The paper and the packages.** In the paper's text: estimator 1 for small samples and 4 for
  large with no count, pooling sites overstating overlap, and the best c rising with the number
  of detections. overlap 0.3.9's help page gives 50, and `overlapEst()` reads its grid past
  `n.grid * 1.1` (the difference is -4.1e-08 at 140 detections in all and -4.2e-04 at 141).
- **The article otherwise.** Every other number printed matches its bundle or the fit; the four
  rows not run each carry a reason; no chunk label is repeated; no footnote marker.
