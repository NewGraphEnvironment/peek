# Code-check round 2: branch `13-activity-overlap-that-shows-it-recovers` (14855f3...b444565)

## Checklist read

- `code-check-python.md`: in full (9 headings). Nothing in the diff is Python.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms` (table rows and
  `<!-- evidence -->` blocks skipped); under "Rules that stand alone", "Documentation Staleness",
  "An assertion that matches an interpolated value cannot see the claim around it", "A link to a
  repo-hosted artifact must be *tracked*, not merely present" and "Percent-encode a URL at
  construction, not at consumption". Not read: 10 stand-alone, 6 Security, 4 Spreadsheets and PDFs.
- `code-check-r.md` (130 headings), 28 read, evidence blocks skipped, 102 not read: "Moving prose
  into a code chunk hides it from tools that scan the document"; "A `data-raw/` script must load
  the source tree, not the installed package"; "Regenerated binaries churn git even when nothing
  changed"; "Tests that silently do not run"; "A duplicate knitr chunk label fails the build, and
  reading the diff will not find it"; "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package"; "`expect_false(identical(x, y))` cannot fail when the two are different
  types"; "`tolerance` in testthat is RELATIVE..."; "A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check`..."; "`on.exit()` at a script's top level never
  fires"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()`
  skips only its own `test_that()` block"; "`expect_gt()` and friends take no `info` argument";
  "`$` on a list partial-matches..."; "A `for` loop that builds `aes()` captures the loop variable
  lazily"; "ggplot2 legends and labels..."; "`paste()` with a zero-length argument returns length
  ONE, not zero"; "`strsplit()` drops a trailing empty field..."; "`sort()` and `order()` collate
  by `LC_COLLATE`..."; "A library call that dispatches on a global option is not a pure function";
  "`identical(-0, 0)` is TRUE in R, and the two still digest differently"; "`vapply(..., USE.NAMES
  = FALSE)` strips ALL dimnames..."; "`kable()` with no `format` writes a pipe table..."; "Rscript
  reads a script as it runs..."; "`sample.int(prob =)` without replacement..."; "`system2(stdout =
  TRUE)` warns on a non-zero exit..."; "`c(name = x)` keeps `x`'s own name..."; "`ifelse()` with an
  all-NA test returns a logical vector...".
- `code-check-shell.md` (73 headings): "Git plumbing calls whose default answers a different
  question" (the `git status` and `git rev-parse` calls in the two scripts). 72 not read.
- `code-check-spatial.md` (96 headings): none read; the diff has no spatial code.

Everything below was run in a clone of the checkout at b444565 (`/tmp/peek-r2-review`, removed
when done), with `pkgload::load_all()` or an install into a scratch library. Nothing in the
checkout was touched but this file. `test-recovery-overlap.R` was not run. The article was built
as the brief says (the preview bundle copied in, the branch installed to a scratch library,
`rmarkdown::render()` in a scratch directory); it builds, and every number below that is "printed"
is from that build.

The checkout moved to 28ea142 and b2a81ac while this ran (`data-raw/recovery_tables.R`,
`CLAUDE.md`, planning). Neither is in the diff reviewed and neither was reviewed. No file named in
a finding changed in them, so the line numbers hold at the checkout's HEAD.

## Findings

- **[bug]** `vignettes/overlap.Rmd:370-375` (figure 3's caption) — "The shaded area is what the
  two estimated patterns share, 56.3% of each species' activity". The 56.3% is `est1$estimate`,
  the estimate read at the detections (estimator 4). The area the figure shades is
  `pmin(dens$a, dens$b)`, and it is 57.2%.
  - Ran the article's own chunks (`set.seed(12)`, `pk_sim_overlap(400, 400, night, dusk)`,
    `set.seed(13)`, `pk_fit_overlap(y$a, y$b)`): estimate 0.5625927; `sum(pmin(d$a, d$b)) * 2 *
    pi / 512` on `fit$fitted$density` is 0.57154606. The caption gives the first as the size of
    the second. No `stopifnot()` holds the two together, and they are not the same quantity: with
    50 or more detections the estimate is not an area under the fitted curves, as "What does it
    estimate?" says.
  - **Rule:** code-check.md "A proxy is not the property"

- **[bug]** `vignettes/overlap.Rmd:663-664` — "in the measurement of the smoothing above, all but
  one of the pairs tried were within the bar at 200 detections." The pairs tried are 45
  (line 541 says so). The guard behind the sentence (`rows_200`, lines 521-527) counts only the 25
  pairs in range. Over the 45, two are outside.
  - From `smoothing_overlap.rds`, size 200, c 1.5: by `abs(bias) + 2 * mcse > 0.02`, and by
    `abs(bias) > 0.02` alone, the pairs outside are `dusk_even` x `dusk_wide` (truth 0.794, bias
    -0.027, in range) and `dusk_even` x `dusk_uneven` (truth 0.878, mean 0.840, bias -0.038, out
    of range). The second is the same failure the bullet is about, a high overlap estimated low.
    "24 of the 25 pairs" at line 570 is right as written, because it names the 25.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[bug]** `vignettes/overlap.Rmd:677-680` — "What was not tried? ... And none has a true overlap
  below 22%." The 22% is `min(s$truth)` over the nine designs of the recovery bundle. The article's
  own smoothing measurement simulated surveys below it.
  - From `smoothing_overlap.rds`: 5 of the 45 pairs have a true overlap below 0.2205 (`night_4` x
    `day` 0.067, `morning` x `evening` 0.097, `night_4` x `morning` 0.121, `night_2` x `day` 0.150,
    `night_2` x `morning` 0.214), each simulated 1,000 times at 100, 200 and 400 detections; 17 are
    below 0.40. At 400 detections and c 1.5 their means sit -0.0009 to +0.0039 from the truth. So
    low overlaps were tried, and the sentence says they were not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `R/pk_fit_overlap.R:25-26` (and `man/pk_fit_overlap.Rd:49`),
  `vignettes/overlap.Rmd:538-539`, `:574-575`, `:687-689`, `NEWS.md:15` — "`overlap::overlapEst()`
  gives this estimate with `adjust = 1 / 1.5`", "gives the same number as the `overlap` package",
  "which gives the same number at the same smoothing". That holds only up to 140 detections in
  all. Past `n.grid * 1.1` (128 by default) `overlapEst()` reads estimator 4 off a grid by
  interpolation, and its number differs in the fourth decimal: at every size the estimate is held
  to (400 of each).
  - Ran `pk_fit_overlap(..., nboot = 0)` against `overlap::overlapEst(a, b, adjust = 1 / 1.5, type
    = "Dhat4")` on `night_2` x `dusk_even`: 60 and 70 of each, differences of 2.7e-07 and 1.0e-07;
    75, 100, 141, 200 and 400 of each, -1.8e-04, -1.7e-04, -2.0e-04, -2.4e-04, -1.7e-04. The
    article's own example: peek 0.56259, overlap 0.56269. Over 200 surveys of `high_end`: peek less
    overlap from -4.4e-04 to -4.4e-05. With `n.grid = 1000` overlap gives 0.5195432 where peek gives
    0.5195432, so the difference is overlap's grid and not peek's.
  - The oracle test (`tests/testthat/test-pk_fit_overlap.R:424-426`) is on 130 detections, where
    overlap reads the density at each, and its header comment (lines 396-399) says why. The pages
    state the equality with no such limit.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `vignettes/overlap.Rmd:499-504` — "Coverage clears its bar narrowly ... Part of that
  is the 200 draws a fit was given here". The two numbers offered for it (91.5% at 200 draws, 93.4%
  at 999) are from different surveys, are 1.85 standard errors apart, and nothing holds the second
  above the first.
  - `data-raw/overlap_interval.R:87-89` draws the 1,000 surveys of the 999-draw check after the
    2,000 of the table, so the two coverages are unpaired: 0.9155 (MCSE 0.0062) and 0.934 (MCSE
    0.0079), a difference of 0.0185 with a standard error of 0.0100. The same design at the same
    200 draws covers 0.9245 in the preview of the logged run, 0.9 points from the interval run's
    0.9155 with nothing changed but the seed. The script's header (lines 18-19) gives the check the
    opposite purpose: "to see that the coverage measured at 200 is not a property of 200".
  - The guard (lines 490-493) asserts `check_iv$coverage >= b$bar[["coverage"]]` only, so the
    sentence would print unchanged with 999 draws covering less than 200.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[fragile]** `vignettes/overlap.Rmd:564-568` and `:612` — two verdicts read off one run stand
  under 2 Monte Carlo standard errors from their lines, and the article states both flat, where
  `CLAUDE.md` ("A verdict carries its margin") has it say "narrowly".
  - c = 1.5 over c = 1.25. Three values of c are inside the bar at 400 detections (1.25, 1.5 and
    2: the article's table shows 1.5, 1.3 and 1.7 points), so `recovery_smoothing_choose()` picks
    among them by its tie rule (`R/recovery-overlap.R:59-62`). The tie line is 0.013076 + 2 x
    0.000915 = 0.014907 and c = 1.25's worst pair is 0.015450: 0.59 MCSE clear of a tie, which
    would have gone to 1.25, the nearer to the paper's 1. As a difference of the two worst pairs
    (different pairs, so independent) it is 1.86 standard errors. The script's log prints the
    margin of the floor (7.8 MCSE inside the bar) and none for this, the bundle's `choice` stores
    none, and the article's account of the rule ("the smallest number of detections at which some
    smoothing puts every pair within the bar ...; and that smoothing") leaves out the step that
    chose, as if one smoothing passed.
  - The moved interval reaching 90% on all four. Its lowest coverage is 0.908 (`unequal`), which
    the run's own log gives as 1.2 MCSE above the bar. Line 612 says "Only the last reaches 90% on
    all four".
  - **Rule:** none (the repo's own convention, `CLAUDE.md` "A verdict carries its margin")

## Checked, with nothing to report

- **Commit a8a232b.** `overlap_true()` as `max(0, 1 - sum(abs(f - g)) * step / 2)`: against the old
  `min(1, sum(pmin(f, g)) * step)` the largest difference over the 45 pairs is 1.4e-14, and the
  same against the truths stored in `smoothing_overlap.rds`, where the bundle test's
  `expect_equal()` allows 1.5e-8; `research/recovery_smoothing.csv` and `recovery_interval.csv`
  equal their bundles at the five decimals they keep (540 and 15 rows). A density is refused
  unless it sums to 1 within 1e-8, so the two forms cannot differ by more than that, and "the area
  under the lower of the two densities" holds to the 1e-8 its test states. A pattern against
  itself is exactly 1 for all ten patterns; the same pattern spelled two ways (`mu = 0` and `mu =
  2 * pi`) gives 0.99999999999999989, which no page promises otherwise.
- **The clamps hide nothing.** Estimator 4's ratios are already held in 0 to 1 and its weights sum
  to 1, so `overlap_inside()` there moves only rounding. Estimator 1's densities are trigonometric
  sums of fewer than 512 terms (the concentration read from the moments is capped at 500, which
  keeps the kernel under about 2,700 for fewer than 50 detections), so each sums to 1 on the grid
  and the lower of two cannot pass 1 by more than rounding. Ran bunched detections under 50: `rep(1,
  10)` against itself 1; 20 each within 0.01 rad 0.99335 against 0.99326 on a 65,536 grid; 40 each
  within 0.05 rad 0.95735 against 0.95731.
- **The new exact assertions, on another accumulator.** Reasoned and computed here, not run on
  x86-64. `expect_identical(..., 0)` rests on a sum of 512 lower-of-two rounding terms: the lower
  of two zero-mean errors has a negative mean, so the sum is below 0 (-3e-13 here) and the clamp
  holds it, whichever way a platform rounds each term. `expect_identical(whole$..., 1)` rests on
  60 x fl(1/60): 1.0000000000000013 summed in plain double, which the clamp holds, and exactly 1
  summed exactly (60 x fl(1/60) - 1 is -1.4e-17, an eighth of the gap to the next double below
  1), which is what an 80-bit accumulator returns.
- **The mutation rows.** All 70 overlap rows are found exactly once in their file and parse after
  the edit. Each of the 12 named in the brief (`ovl-truth-upper`, `ovl-delta1-upper`, the six
  `ovl-interval-*` rows on `R/pk_fit_overlap.R` and the four on `R/recovery-overlap.R`) turns a
  test of its named fast file red, in a fresh copy with only that edit: `ovl-truth-upper` 1 test of
  `pk_sim_overlap`; `ovl-delta1-upper` 6 of `pk_fit_overlap`; `-unmoved` 3; `-unclipped` 4; `-none`
  1; `-tail` 2; `-basic` 1; `-reported` 3; `-bar`, `-lowest`, `-tie` and `-run` 1 each of
  `recovery-overlap-designs`. The other 35 rows on the two files a8a232b changed were run the same
  way, in case the new clamp masked one: every one is noticed (1 to 10 red tests).
- **The article, sentence by sentence.** Besides the six findings: every other number printed is
  computed and matches its bundle (the answer's bullets, the three tables of surveys, the smoothing
  table, the interval table, 269 and 96 detections in the six hours round midnight, the widths of
  4 and 1.6 hours at half height, "about 3 times as scattered" from 0.0968 over 0.0282). "Below it
  in every survey" for a truth of 100% has no guard and is true: 2,000 surveys of `identical` at
  the logged run's seed, largest estimate 0.976. The three claims about Ridout and Linkie (the
  first estimator for small samples and the second for large with no count; pooling sites
  overstates overlap; c as a multiplier of the concentration) are in the paper's text, and the
  count of 50 is the overlap package's help page ("recommended if both samples are larger then
  50"). `activity::fitact()` draws at Taylor's rule by default (`adj = 1`), as the article says.
  The rendered page names no private repository, issue number or host, and has no footnote marker.
- **Roxygen.** `pk_fit_overlap()`, `pk_sim_overlap()`, `pk_fit`, `pk_diag_boundary()`,
  `pk_diag_convergence()`, `pk_diag_sample()` and `pk_diag_gof()` read against the code and run:
  nothing false but the overlap-package sentence above. `devtools::document()` leaves the tree as
  it is; `pkgdown::check_pkgdown()` passes.
- **`data-raw/vignette_bib.R`.** Run in the clone against Crossref: every literature entry of all
  four `.bib` files came back as committed, the three other articles' included, and the journal
  with an ampersand as `Computational Statistics \& Data Analysis`, which pandoc renders as "&".
  The one difference was the `peek` entry, which is this clone's folder name and not the script
  (`citation()` finds a package loaded by `load_all()` by its folder; the checkout's file is right).
- **The shared files, the two rules and the two scripts.** `recovery_smoothing_choose()` and
  `recovery_interval_choose()` give the bundles' choices on the bundles' tables; the scripts draw
  the truths before the seed is set and take the 999-draw check after the table; the logged-run
  script with no goodness-of-fit table and the merge script read as round 1 found them.
  `data-raw/bayesian_alignment_check.R` passes (the four rows round 1 found are re-pointed).
- **Fast test files in the clone**: `pk_sim_overlap`, `pk_fit_overlap`, `recovery-overlap-designs`,
  `pk_diag_convergence`, `pk_diag_boundary`, `pk_diag_sample`, `pk_diag_gof`, `fit-object`,
  `recovery`, `names`, `peek-package`: no failure, no error, no skip. `recovery-bundle`: 7 red, all
  the digest tests already known; the interval bundle's test round 1 found red passes.
