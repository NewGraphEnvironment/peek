# Code-check round 3: branch `3-models-that-show-they-recover-the-truth`, HEAD 479fc9b

Reviewer: a general-purpose subagent, 2026-11-16 01:40Z to 02:12Z. Nothing in the checkout was
changed but this file. Every run below was in a detached worktree of HEAD or a copy of one.

## Checklist read

- `code-check-python.md`: in full (8 headings).
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms`, tables skipped.
  Under "Rules that stand alone", in full: "Do not edit files a long test run is reading",
  "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness",
  "An assertion that matches an interpolated value cannot see the claim around it". Not read
  past the index line: the other 10 standalone rules, 6 Security, 4 Spreadsheets and PDFs.
- `code-check-r.md` (121 headings), 16 in full: "A `data-raw/` script must load the source
  tree, not the installed package", "Tests that silently do not run", "testthat counts an
  uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own
  `test_that()` block", "`tolerance` in testthat is RELATIVE…", "`stats::aggregate()` has three
  separate silent behaviours…", "`$` on a list partial-matches…", "Under `R CMD check`, tests
  run from a temp dir against the INSTALLED package", "A `pkg::` call in a test…",
  "`system2(stdout = TRUE)` warns on a non-zero exit…", "Rscript reads a script as it runs…",
  "Regenerated binaries churn git…", "A library call that dispatches on a global option is not
  a pure function", "`expect_gt()` and friends take no `info` argument", "`R CMD build` ships
  the `.git` FILE…", "`[[` on a named ATOMIC vector…". The other 105 by index line only.
- `code-check-shell.md` (71 headings): "An apostrophe in a comment inside a single-quoted
  program closes the program" in full; the other 70 by index line only.
- `code-check-spatial.md` (94 headings): none in full; the diff has no spatial code.

## Mechanism

Each guard was written from the case in front of its author, and agreement on that case was
taken for the property the sentence beside the guard names. Rounds 1 and 2 are that one
assumption seen eleven times: a p-value's rank standing for a statistic, a column the model
ignores standing for "covariates", number membership standing for "this description is this
design", a grep standing for "pkgdown reads this key", an estimate standing for "the bundle is
current". The second form of it is a fact kept twice, where the copies agree because they were
typed alike on the same day (a description and its arguments, a rule in a comment, a test and
an article). A fix then closes the sampled case and leaves the same property open one axis
over, which is where the next round finds it: five of round 2's seven were inside round 1's
fixes, and three of this round's findings are inside round 2's. The places it still reaches at
HEAD, each measured below: the fingerprint compares 220 fits for identity as if every one were
numerically settled (F1); the factor-level fix keys on "the column is text or a factor", not on
"the level has no data the fit keeps" (F2); every goodness-of-fit bootstrap fixture is a
history with no visit missing (F3); the bundle's currency check lists `bar`, `descriptions` and
`facts` and not `rule` (F4); "a row per guard" is true of the guards its author had in mind
(F5); and five typed copies still agree only by typing (F6).

## What was run

| probe | result |
|---|---|
| `data-raw/recovery_mutate.R` on 9 rows naming `pk_fit_occupancy` (visit-flatten, site-order, helper-column, site-text, visit-text, levels-site, levels-visit, dropped-site-covariates, y-unchecked), in a worktree of HEAD | 9 of 9 noticed, by failures or errors, none by a crash (`r3_mut_fit.log`) |
| every one of the 42 rows applied to a copy, `recovery_fingerprint()` recomputed and compared as the bundle test compares it | all 42 edits found exactly once; 29 seen, 13 unseen (list under "Prose enumeration", C7) |
| `data-raw/recovery_run.R` as committed, 2,000 replicates, with the goodness-of-fit loop cut to 100 surveys x 39 in a renamed copy of the script | `research/recovery.csv`, `recovery_flags.csv` and `recovery_starts.csv` came out byte-identical to the committed ones; `recovery_gof.csv` and the bundle in the new shape |
| on that rebuilt bundle: `data-raw/recovery_tables.R`, `test-recovery-bundle.R`, and a render of `vignettes/occupancy.Rmd` | tables rewritten (4), bundle test 0 failed of 2, article rendered with every `stopifnot()` passing. The script, the test, the article and the tables script agree on the shape |
| the three `bundle-*` rows against the rebuilt bundle | each red: bundle-gof-moved by `now$statistic` alone (198.1 against 228.6), bundle-check-moved by summary, flags and diagnostics, bundle-design-moved by six expectations |
| rule loosened four ways (sites, psi_low, psi_high, detected) | sites: 2 red (the literal, and `small` now meeting the rule); the other three: 1 red each, the literal only |
| each design's `facts` against a survey drawn from its simulator | all 11 agree (sites, visits, psi, p, turnover, missing, and the covariate design's formulas) |
| the README's example at HEAD | output matches the pasted block line for line |
| the 40-survey goodness-of-fit counts in `research/recovery.md` | 0, 15, 4: still what the code gives |

Scratch files are under the session scratchpad, `cc/r3_*`.

## Round 2's fixes, one by one

| fix | defect gone everywhere? | broke anything? | its guard goes red? |
|---|---|---|---|
| (a) fingerprint keeps the statistic | yes for the statistic. The bootstrap's simulate and refit steps are still seen only through one p-value of 19 (gof-no-refit moved it on this fit) | no | yes: bundle-gof-moved, 1 failed, on `now$statistic` |
| (b) text-covariate test uses columns the model uses | yes | no | yes: site-text 5 failed, visit-text 4 failed of 17 |
| (c) designs' numbers in `facts`, read by the article | yes in the article: every survey number in the rendered tables and bullets comes from `b$facts`, `b$rule` or `b$gof`. No for the rule's currency (F4), the note's typed list (F6a) and the harness's contract comment (F6c) | no | yes: facts changed alone, 1 failed, on `bundle$facts` |
| (d) `skip_if_not_installed()` | yes: of 88 `test_that()` blocks, every one that fits a model has it | no | not applicable |
| (e) awk resets the second-level key | yes: 9 config variants, the 2 that should pass do and the 7 that should not do not (macOS awk) | no | yes |
| (f) the closure sentence | yes: it agrees with the closure rows (+0.273 and -0.066) | no | not applicable |
| (g) levels with no kept data dropped | **no**: a factor made in the formula from a visit covariate still carries the level (F2) | no | yes for text and factor columns: levels-site 4 failed, levels-visit 3 failed |

## Guard enumeration

"Row" is a row of `data-raw/recovery_mutate.R` that restores the defect the guard exists to
catch and names a test file that reddens. Verdicts: **row** (id given), **no row** (the test
exists, nothing restores its defect), **n/a** (not a guard a mutation of `R/` can reach).

### `test_that()` blocks: 88, of which 60 have a row and 28 do not

| file | block | defect it catches | row | verdict |
|---|---|---|---|---|
| pk_sim_occupancy | a survey is a sites x visits matrix, truth attached | wrong shape or type, truth missing | none | no row |
| | nothing detected where the species is absent | false positives | sim-absent | row |
| | occupancy and detection come out at the values put in | wrong psi or p | sim-swap | row |
| | psi and p swapped would be noticed | swap | sim-swap | row |
| | p can differ by visit, and by site and visit | a vector p read by site, not by visit | none | no row |
| | psi can differ by site | per-site psi recycled wrongly | none | no row |
| | visits with no effort are NA, at the share asked for | `missing` ignored | none | no row |
| | closure holds unless turnover is asked for | turnover ignored | sim-closure | row |
| | the same seed gives the same survey | hidden state | none | no row |
| | arguments that make no survey are refused | 9 refusals | none | no row |
| fit-object | Wald interval on the logit scale | wrong scale or level | logit-scale, interval-80, interval-90 | row |
| | the interval's level sets its width | fixed level | interval-80, interval-90 | row |
| | a standard error that is not finite gives no interval | NaN interval printed | none | no row |
| | predict(): no new data; new values match unmarked; p uses visit covariates; refusals (4 blocks) | wrong design row, wrong covariance block, lost levels | none | no row |
| | printing a fit | print broken | none | no row |
| pk_fit_occupancy | constant fit as occu() gives it; probability scale; interval is the level asked for (3 blocks) | scale, level | logit-scale, interval-80, interval-90 | row |
| | visits with no effort are left out | NA visits counted | none | no row |
| | site covariate on psi | sites misaligned | site-order | row |
| | visit covariate on p; site and visit together (2 blocks) | visits flattened by column | visit-flatten | row |
| | data that are not a history are refused | bad `y` accepted | y-unchecked | row (1 of 6 refusals) |
| | covariates that do not line up are refused | 9 refusals | none | no row |
| | visit covariate missing where no visit; not left at psi = 1; never worse than occu() (3 blocks) | one start | one-start | row |
| | loglik and AIC | wrong parameter count | none | no row |
| | a covariate may have any name | helper column shadows | helper-column | row |
| | a site with no visit is left out | covariates not subset | dropped-site-covariates | row |
| | text covariates read as factors | unmarked's conversion warning | site-text, visit-text | row |
| | a factor level only where there is no data | dead coefficient | levels-site, levels-visit | row, for columns; **the formula path has no fixture (F2)** |
| pk_diag_boundary | pass; either boundary fails; all-detection survey; missing estimate (4 blocks) | check always passes or always flags | pass-boundary, flag-boundary | row |
| | the distance can be set | limit ignored | bundle-check-moved names `recovery-bundle`, which also sees it | row |
| | only a fit is accepted | `check_fit()` gone | none | no row |
| pk_diag_convergence | converged passes; not converged; Hessian; standard error (4 blocks) | each check always passes | pass-optimiser, pass-hessian, pass-se | row |
| | every visit a detection comes back flagged, not an error | singular covariance raises | vcov-uncaught | row (3 errors) |
| | only a fit is accepted | as above | none | no row |
| pk_diag_sample | ordinary; none detected; one visit; all detections (4 blocks) | each count always passes | pass-detected, pass-revisited, pass-missed | row |
| | only a fit is accepted | as above | none | no row |
| pk_diag_gof | four hand calculations | wrong chi-square | gof-remainder | row |
| | one row with the p-value; not run is a row; every fit carries every check (3 blocks) | row missing | gof-not-run | row |
| | data the model cannot have produced are rejected | always passes; no refit | pass-gof, flag-gof, gof-no-refit | row |
| | same seed same p-value; alpha can be set; printing names failed checks (3 blocks) | seed, alpha, print | none | no row |
| | (no block) a simulated survey has the data's missing visits | **none: F3** | none | **no guard** |
| recovery | unbiased as reported; no interval not covering; flagged stay in totals; the bar (4 blocks) | harness miscounts, bar wrong | harness-drop-flagged, harness-na-covers, bar-reversed, bar-loosened | row |
| | shifted estimate shows its sign; narrow interval shows low coverage; errors counted apart; same seed; designs found by name (5 blocks) | sign flipped, errors miscounted | none | no row |
| recovery-occupancy | the designs are the ones the plan fixed | a design re-marked standard or hard | none | no row |
| | every standard design meets the rule | rule loosened, a hard case made easy | rule-loosened, design-low-p, design-small | row. Three of the rule's four numbers are held by the typed literal alone, which is right for a contract |
| | 6 blocks, one per standard design | bias, coverage, false flags | interval-80, one-start, flag-boundary, sim-closure | row |
| | low_p; small; rare; closure; falling_p (5 blocks) | the hard case made easy | design-low-p, design-small, design-rare, sim-closure, design-falling, pass-boundary | row |
| | goodness of fit rejects rarely where the model holds | no refit | gof-no-refit | row |
| recovery-bundle | built from the designs, the fit and the checks as they are now | stale bundle | bundle-check-moved, bundle-gof-moved, bundle-design-moved | row, and **a proxy: F1, F4** |
| | says where it came from; standard designs meet the bar | bundle content | none can (a mutation of `R/` does not edit the bundle) | n/a |

No row is an equivalent mutation, and no row names a test file that cannot see it: the 32 in
the committed log, the 9 run here and the 3 bundle rows run by hand all redden by a failure
or an error in a named file. Two notes on the script itself, neither a finding: a run that
crashes counts as NOTICED (`recovery_mutate.R:368`; none did), and "none may be skipped" counts
skips from the frame (`:303`), which a skip at a file's top level would escape; no test file
has one.

### `stopifnot()` in `vignettes/occupancy.Rmd`: 21 statements, no rows

None can have a row: the script edits `R/` and runs tests, and no test builds the article.
They fire when the article is built (pkgdown, `R CMD check`). All 21 passed on the rebuilt
bundle.

| lines | holds | verdict |
|---|---|---|
| 21, 32, 36, 44, 53 | the bundle is occupancy's, every design labelled, standard rows meet the bar, `facts` and `rule` have the expected names | sound |
| 71-80 | the answer's four sentences (within the bar, flags on standard designs, high bias outside, which checks flag) | sound |
| 104-108 | the figure's caption: three covariate points in order, two closure points | sound |
| 191-195, 215-218 | the worked example's 100 x 5, psi 0.6, p 0.3, and the cell counts | sound; this is where the example's typed numbers are held |
| 250-255, 279 | intervals hold the truth, nine checks, all pass, check names | sound |
| 312 | occupancy rises with elevation | sound |
| 331 | `1 - 0.7^5` is 0.83 | arithmetic on two literals; it cannot go stale and cannot fail |
| 368-371, 387 | table rows match designs; `elev` and `days_at` are what the row labels say; no failed check behind the table | sound |
| 402, 411-414, 417-424, 449 | goodness-of-fit scenarios by key, two detection values each, the hard cases' signs, the last two rows are one survey | sound |
| (none) | `b$rule` is the package's rule | **no guard: F4** |

### Refusals in the scripts, the workflow job: no rows

| where | refuses | shown red by | verdict |
|---|---|---|---|
| `recovery_run.R:33-36` | a dirty or untracked `R/`, `DESCRIPTION` or the script | round 1 | sound for the file at that path. A renamed copy with different settings runs and records HEAD's commit (done here to cut the goodness-of-fit loop); the header says to run a copy, and the bundle records `datasets` and `nsim`, so nothing is hidden |
| `recovery_run.R:38` | `git rev-parse` failing | reading | sound |
| `recovery_run.R:75-79` | a standard design missing the bar, before any write | not run | sound by reading |
| `recovery_mutate.R:323, 327-330, 333, 345, 355, 379` | unknown id; dirty tree; no worktree; source not found once; tests not clean with no mutation; copy left changed | 345 exercised by the 42-row probe; 355 fired here on the bundle rows at HEAD, as expected | sound |
| `recovery_tables.R:63, 69, 71, 73` | no marker, no end marker, unknown table, no rows | not run red | sound by reading |
| `vignette_bib.R:89, 92, 47` | no citation; a key in neither list; Crossref not 200 | not run | fires only when the script is run: **F6e** |
| `pkgdown.yaml:35-40` | no `noindex: true` under `template: params:`; no top-level `llm-docs: false` | 9 variants here | sound. pkgdown 2.2.0 reads exactly these two keys (`{{#yaml}}{{#noindex}}` in `head.html`; `pkg$meta$`llm-docs``), and the shared workflow deploys only on a non-pull-request event |

## Prose enumeration

Source: **computed** (from the bundle or a fit when the page is built), **facts** (the
designs' `facts` through the bundle), **typed**. For a typed claim, what holds it.

| # | where | claim | source | held by | verdict |
|---|---|---|---|---|---|
| A1 | article, both tables | every survey's sites, visits, psi, p, turnover, share of visits missing | facts | `test-recovery-bundle.R:28` | right; read back from the rendered HTML |
| A2 | article, "The answer", "The range tested" | 60 sites, 3 to 7 in 10, 8 in 10 | `b$rule` | names only (`:53`) | right today; **goes stale silently: F4** |
| A3 | article, "The answer" and bullets | every bias, coverage, share flagged, rejection rate, 5% from the data's start | computed | `stopifnot()` on sign and range | right |
| A4 | article, worked example | 100 sites, 5 visits, 6 in 10, 3 in 10, "all 5 visits" | typed | `stopifnot()` at 191-195 | right, held |
| A5 | article | "95% interval", "95 times in 100" | typed | `test-pk_fit_occupancy.R:28` pins the default level against `confint(level = 0.95)` | right, held by a test |
| A6 | article | "further from the fit than 95 in 100" (alpha 0.05) | typed | `test-pk_diag_gof.R:60` | right, held by a test |
| A7 | article | 199 simulated surveys; nine checks | computed (`formals()`); typed "nine" | `nrow(d) == 9` | right |
| A8 | article | half the sites at 0.6 and half at 0.1; 0.95 and 0.05 | `b$gof` | `length(split_p()) == 2` | right; the scenarios themselves are F6b |
| A9 | article | "1 - 0.7^5 = 0.83" | typed | arithmetic | right |
| A10 | article captions | low and high elevation are one standard deviation from the mean; colours; row order | typed | by construction (`rnorm`), row-order guards | right |
| R1 | README:30-63 | the example's output | typed (pasted) | nothing, accepted | right at HEAD, reproduced |
| R2 | README:14 | "tested on every build against surveys simulated from known values" | typed | the recovery tests | right |
| D1 | roxygen, `pk_fit_occupancy` | default 199; 0.001 margin; two starts; a site with no visit left out with a warning | typed | tests (`formals`, the warning), code | right |
| D2 | roxygen, `pk_diag_convergence`, `pk_diag_boundary`, `pk_diag_gof`, `pk_diag_sample` | `1e-6`, default 0.01, alpha 0.05, "at least 1" | typed | tests on each limit | right |
| D3 | roxygen, `pk_sim_occupancy` | a fit under broken closure "lands between the two" | typed | the closure test (bias > 0.2 against one truth, < -0.03 against the other) | right |
| D4 | `R/pk_fit_occupancy.R:212-216` comment | 46 of 1,000 surveys, median 4.5 below | typed | `research/recovery.md` (46, 4.54) | consistent; neither is re-derived by a script |
| D5 | `R/recovery-occupancy.R:4-6` comment | the rule's four numbers | typed | the literal in `test-recovery-occupancy.R:49` holds the constant, not the comment | right |
| D6 | `R/recovery-occupancy.R:15-17` comment | simulator, truth and description "are all built from" `facts`, "so none can disagree" | typed | by construction; no test compares `facts` with a simulated survey | right for all 11, executed here |
| D7 | `R/recovery.R:3-12` comment | "A design is a list of" five members | typed | nothing | **stale: `facts` is a sixth (F6c)** |
| D8 | `data-raw/recovery_run.R:15` | the fingerprint is held by `test-recovery-<model>.R` | typed | nothing | **wrong: it is `test-recovery-bundle.R` (F6d)** |
| D9 | `data-raw/vignette_bib.R:9-10` | "an article cannot build with a reference missing" | typed | nothing | **wrong for the build (F6e)** |
| D10 | `test-recovery-bundle.R:17` | "a change of platform moves the last digits" | typed | nothing | **not so under a 1e-12 change of start (F1)** |
| N1 | `research/recovery.md:75-83` | the 11 designs' numbers | typed | nothing | **right for all 11 against `facts`; unheld (F6a)** |
| N2 | `research/recovery.md:27-29` | the rule | typed | nothing | right; unheld |
| N3 | `research/recovery.md:87-107` | bias, coverage and flag numbers in the prose | typed | the tables beside them, by eye; the tables script says so | right against the committed CSVs, which the rebuilt run reproduces byte for byte |
| N4 | `research/recovery.md:136` | "four hand calculations" | typed | nothing | right (4 blocks) |
| N5 | `research/recovery.md:147-151` | 0.87; "0, 15 and 4 of 40 for the first, second and last scenario" | typed | re-run here: 0, 15, 4 | right; "first, second and last" rests on F6b |
| N6 | `research/recovery.md:155-165` | 46 fits, 4.54, logit 14.6, 0.001, about 1e-5 | typed | the test at `test-pk_fit_occupancy.R:152-155` for 14.6; the code for 0.001 | consistent |
| N7 | `research/recovery.md:184` | "All 32 were noticed" | typed | accepted, to be rewritten | 42 rows now |
| C1 | CLAUDE.md, the pattern | 1,000 seeded surveys; 0.02 and 90%; 2,000 a design; refuses to write | typed | tests and the script | right |
| C2 | CLAUDE.md:87 | "a row per guard" | typed | nothing | **wrong: F5** |
| C3 | CLAUDE.md:90-91 | the bundle test "fails when a design, a fit or a check has changed" | typed | the 42-row probe (C7) | true of every change that moves a number the bundle holds, except the rule (F4); four changed checks leave it green and leave the bundle's numbers where they were |
| C4 | CLAUDE.md, article bullet | numbers computed and held; sites, visits and true values from `facts`, never typed | typed | read against the article | right |
| C5 | CLAUDE.md | "about 1 survey in 20 of one camera design" | typed | `recovery_starts.csv`: 0.049 on `long_weak` | right |
| C6 | CLAUDE.md, the site | `noindex` and `llm-docs: false`, a job that refuses to deploy without both, the shared workflow deletes CLAUDE.md, refuses an undeclared root page, deploys with `clean: true` | typed | read in `flows` at `v1` | right |
| C7 | (measured) | of the 42 rows, the fingerprint sees 29. Unseen: site-order, helper-column, site-text, visit-text, levels-site, levels-visit, dropped-site-covariates, vcov-uncaught, y-unchecked, pass-detected, pass-revisited, pass-missed, pass-gof (none moves a number the bundle holds), bar-reversed and bar-loosened (caught by the test's other expectations), rule-loosened (**caught by nothing: F4**) | | | |

## Findings

- **[bug] `tests/testthat/test-recovery-bundle.R:18-19`, with `R/recovery.R:103-116`** — the
  bundle test fails on x86-64 Linux against a bundle built on this Mac, with no design, fit or
  check changed. `R-CMD-check.yaml` runs on `ubuntu-24.04`, which is x86-64, with
  `NOT_CRAN=true` and `error-on: "warning"`, so the pull request's check would be red.
  Measured: the fingerprint computed in an x86-64 Linux container (R 4.5.2, OpenBLAS) differs
  from this Mac's (arm64, Accelerate) in `closure`'s `standard_errors` share, 0.15 against
  0.20, and in its coverage, 0.20 against 0.15 and 0.50 against 0.45, so `flags` (tolerance
  1e-8) and `summary` (1e-4) both fail. Every mean agrees to 5e-09, and `diagnostics`, `gof`
  and `statistic` agree. Moving both starting points by 1e-12 on the Mac gives the same
  difference (and by 1e-10; not by 1e-8 or 1e-6).
  The cause: the fingerprint compares 220 fits for identity, and four of the 20 `closure` fits
  (replicates 1, 6, 19, 20) sit at psi = 1 with a smallest Hessian eigenvalue of -8.5e-08,
  -2.1e-07, -6.8e-07 and -7.8e-06. The sign of that number is noise, and it decides whether a
  standard error is finite, which decides the `standard_errors` flag and whether the interval
  counts as covering. `low_p` replicate 5 is 0.0002 inside the boundary limit on a flat
  likelihood, a second place it can flip. The comment at `:17` ("a change of platform moves the
  last digits") is true of the estimates and not of those two discrete outcomes.
  Limits of the measurement, under "x86-64" below: the x86-64 run was emulated, and both
  containers had unmarked 1.5.1 where the Mac has 1.5.2; an arm64 Linux container with the same
  1.5.1 matched the Mac inside every tolerance, so the unmarked version is not the cause.
  Options, not a prescription: fingerprint the standard designs only, or keep the hard designs'
  estimates and leave their flags, standard errors and coverage out of the identity.
  INSIDE round 1's fix (3), the fingerprint, as widened in round 2 (a).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "The probe is broken before the world is"

- **[bug] `R/pk_fit_occupancy.R:172-176, 196-199`** — round 2's defect (g) is still reachable.
  `as_factor()` drops a level with no kept data from a text or factor column; a factor made in
  the formula never passes through it. With a numeric visit covariate carrying a placeholder
  where the visit was not made (observer code 0 at one cell of 240) and `p = ~ factor(obs)`,
  the fit returns terms `(Intercept)`, `factor(obs)1`, `factor(obs)2`, a standard error of
  1.19e+04 on all three, and a failed `hessian` check. The same data with `NA` at that cell, or
  as text, fit cleanly (standard errors 0.29 and 0.56). A site covariate is not affected:
  sites with no visit are dropped before the design is built. The two new mutation rows and
  the new test cover the column path only.
  INSIDE round 2's fix (g).
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile] `R/pk_fit_occupancy.R:354`, `tests/testthat/test-pk_diag_gof.R`** — nothing tests the
  goodness-of-fit bootstrap on a history with a visit missing. Every assertion on a p-value
  uses a complete history; the designs with missing visits run with `nsim = 0`. Deleting
  `sim[is.na(y)] <- NA_integer_` leaves 53 of 53 tests green (`pk_diag*`, `pk_fit_occupancy`,
  `fit-object`) and the bundle test green, and takes the rejection rate where the model holds,
  at a quarter of visits missing, from 3 of 80 surveys to 80 of 80. HEAD is right (3 of 80,
  median p 0.53); the guard is what is missing, on the path most real surveys take, since the
  default fit runs the check. No mutation row.
  Elsewhere.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile] `tests/testthat/test-recovery-bundle.R:12-28`, `vignettes/occupancy.Rmd:51, 84, 335-337`** —
  the article prints the rule from `b$rule`, and nothing holds `b$rule` to
  `peek:::recovery_rule_occupancy`. With the package's rule changed to 50 sites and the
  rebuilt bundle untouched, the bundle test is 0 failed of 2 and the fingerprint does not move,
  so the article would go on saying "at least 60 sites" while the tests hold the designs to 50.
  `bar`, `descriptions` and `facts` each have an identity check in that test; `rule` is the one
  member the article prints that has none.
  INSIDE round 2's fix (c).
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile] `CLAUDE.md:87`** — "Each guard is shown red (`data-raw/recovery_mutate.R`, a row per
  guard)" is not so. Of 88 `test_that()` blocks, 28 have no row that restores their defect
  (the table above names them: `predict()`, the refusals, AIC, the simulator's per-site and
  per-visit arguments, the harness's sign and error count among them), and none of the
  article's 21 `stopifnot()`, the scripts' refusals or the workflow job can have one, since the
  script edits `R/` and runs tests. `research/recovery.md:184-189` lists what the rows cover and
  is accurate; the universal in CLAUDE.md is the sentence the next four models will copy.
  Elsewhere.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile] five typed copies that agree only by typing** — each right today, each unheld.
  (a) `research/recovery.md:75-83`: the 11 designs' numbers, checked here one by one against
  `facts`, all equal; `recovery_tables.R` rewrites tables and not this list.
  (b) The goodness-of-fit scenarios are written three times: `data-raw/recovery_run.R:85-92`,
  `tests/testthat/test-recovery-occupancy.R:156-160` and `tests/testthat/test-pk_diag_gof.R:106`.
  The script's comment says "written once here"; `research/recovery.md:150-151` reads the test's
  counts as the table's "first, second and last scenario".
  (c) `R/recovery.R:3-12` lists five members of a design. `facts` is a sixth, read by
  `recovery_run.R:164`, the bundle test and the article, and `test-recovery.R:103-110` checks
  the five. A model written from that comment gets a bundle of `NULL` facts.
  (d) `data-raw/recovery_run.R:15` names `tests/testthat/test-recovery-<model>.R` as the
  fingerprint's test; it is `test-recovery-bundle.R`.
  (e) `data-raw/vignette_bib.R:9-10` says an article cannot build with a reference missing.
  The stop is in the script. An article citing a key the `.bib` lacks builds and prints
  `(nosuchkey2026?)`, measured with `bookdown::html_vignette2` on this machine.
  (a) is what round 1 (6) left; (b) and (c) are INSIDE round 2's fix (c); (d), (e) elsewhere.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "Documentation Staleness"

## x86-64

The fingerprint at HEAD, computed three ways and compared as `test-recovery-bundle.R` compares
it. Each container installed the package from a copy of HEAD's `R/`, `DESCRIPTION`,
`NAMESPACE` and `inst/`.

| where | R, BLAS, unmarked | against this Mac's |
|---|---|---|
| this Mac | 4.5.2, arm64, Accelerate, 1.5.2 | the reference; computed twice, identical |
| `rocker/r-ver:4.5.2`, linux/arm64 | 4.5.2, OpenBLAS, 1.5.1 | same inside every tolerance; largest difference in a mean 3.1e-09 |
| `rocker/r-ver:4.5.2`, linux/amd64, emulated | 4.5.2, OpenBLAS, 1.5.1 | `summary` and `flags` differ (closure, above); `diagnostics`, `gof`, `statistic` the same; largest difference in a mean 4.7e-09 |

The bundle committed during this review (86e1713, built at 479fc9b, code unchanged) holds 0.2
for `closure`'s `standard_errors` share in its fingerprint: the Mac's value, and the one the
x86-64 run does not reproduce.

What this does not show: the run was on an emulated x86-64, not a GitHub runner, and with the
P3M snapshot's unmarked 1.5.1. The first push of the branch will say whether the runner agrees.
The branch has not been pushed, so no workflow run exists to read.

One side effect on this machine: the x86-64 run pulled the amd64 variant of
`rocker/r-ver:4.5.2` into Docker's image store (about 1.35 GB beside the arm64 one already
there; the tag still resolves to arm64). `docker image rm --platform linux/amd64
rocker/r-ver:4.5.2` refused without `--force`, and the reviewer did not force it. To remove it:
`docker image rm --force --platform linux/amd64 rocker/r-ver:4.5.2`.
