# Code-check round 5: the fixes of rounds 3 and 4 (`867fa09`, `87242be`), and a claim-by-evidence list

Reviewed at `87242be`, in a clone under `$TMPDIR/peekreview.0N83CV/peek`, with a second clone
of it (`…/plant/peek`) for everything planted or committed. Nothing was edited, staged or run
in the tree under review; this file is the one thing written there. No subagent was spawned.
Started 2026-11-25T20:45Z, written 21:16Z, on the Apple M4 Max at a load of about 5.6.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and
  "An assertion that matches an interpolated value cannot see the claim around it" and
  "Documentation Staleness" in full. Not read beyond the index: 22 headings of its 38.
- `code-check-r.md`: "`tolerance` in testthat is RELATIVE, so it pins a published figure far
  more loosely than it looks", "Numeric routines that err at their edge, and `round()`",
  "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`", "A
  `data-raw/` script must load the source tree, not the installed package", "A design matrix
  does not hold everything a formula says", "testthat counts an uncaught error under `error`,
  not `failed`", "Rscript reads a script as it runs, so never edit a script while a run of it
  is in flight". Not read beyond the index: 125 headings of its 132.
- `code-check-shell.md`: none read beyond the index (75 headings): the two diffs have no shell.
- `code-check-spatial.md`: none read beyond the index (98 headings): nothing spatial.

## What was run

| what | result |
|---|---|
| `R CMD INSTALL --library=<scratch> .`, the article rendered with `R_LIBS=<scratch>` and read from its knitted Markdown | renders (rc 0); every article number below is from that page |
| the three bundles printed whole (`recovery_multiscale`, `samples_multiscale`, `shared_multiscale`); each kind's twelve distances recomputed from its columns | equal to every `margin` and `nearest` in the samples bundle; findings 2, 4, 5 |
| the multi-scale bundle and the samples bundle at the merge-base (`d13a138`) against HEAD's, part by part | seven designs identical in every number; `theta_covariate` moved by at most 1.23e-8 (summary) and 1.9e-9 (states); `long_weak` differs in `kind` alone; the twelve table kinds identical in every column both bundles have but `margin` and `in_rule` |
| a script reading the three Markdown tables of "The floor on site detection" and "Sites that share water" against the bundles | 30 of 30 grid cells, 5 of 5 and 3 of 3 rows equal as printed |
| `data-raw/multiscale_shared.R` at 400 surveys a kind, committed in the plant clone: as it is, and with four faults planted one at a time | as it is: runs to its end (9 s). Reversed correlation, half the share carried: both stop with the guard's message. Two more faults in the carried draw run to the end: finding 1 |
| 2,000 draws of the script's own pair correlation at 20,000 pairs, by correlation | its spread is 1.01, 1.07, 1.14, 1.50 and 2.35 times the script's allowance per error at 0, 0.25, 0.5, 0.75 and 0.9: finding 6 |
| `devtools::test(filter = "recovery-bundle")` at HEAD, then on a bundle with `pair_correlation` set to -0.5 at a correlation of 0.5, then with `carried` set to 0.25 at a share of 0.5 | 27 tests, 0 failed; each doctored bundle turns "the shared-water bundle's kinds are its facts'…" red |
| `Rscript data-raw/recovery_mutate.R` by id: the six term rows and the two that drop each fit's call | 8 of 8 noticed, each by the one test file it names (`test-utils.R`, `test-pk_fit_occupancy.R`, `test-pk_fit_multiscale.R`) |
| the same six rows with occupancy's two offset expectations and multi-scale's `\|` expectation deleted (committed in the plant clone) | `offset-accepted` and `ms-bar-accepted` UNNOTICED, the other four noticed: a row now answers for one test |
| `ms-design-theta-all`, `ms-design-p-all` by id | both noticed, and both turn the `scale()` test red at its new 1e-6 |
| the `scale()` test's two defects worked by hand on its survey | finding 8 |
| the article rendered against a doctored copy of the installed bundles, five times | four new guards each stop the render on their plant; a fifth plant renders: finding 4 |
| `recovery_run("multiscale", "long_weak", reps = 1000, seed = 20261115)` | site state +0.01545 (0.00228), calibration +0.0164, psi +0.0074, coverage 0.954 to 0.966, no fit flagged |
| the survey of seed 1607, each search by a direct `optim()` | from zero: code 1, theta 1.000; from the data: code 0, theta 0.981, 6.231 higher; the fit keeps `data` and fails no check |
| the gate's 120 quadratic surveys refitted at HEAD with `predict()` at nine values of x | finding 3 |
| a scan of 600 surveys on round 1's 24 settings, seeds of my own | the data's start ahead in 44 (13 with no failed check), the start of zeros in 80; where the data's is ahead the search from zero ends at theta 1 in 44 of 44 with code 0 in 39; where zero's is ahead the search from the data ends at theta 1 in 80 of 80 |
| `Rscript data-raw/recovery_tables.R`; `Rscript data-raw/bayesian_alignment_check.R` | "rewrote 33 tables", `git status` empty; PASS, and the research file's md5 is the one the committed log names |
| `devtools::test()` on `references`, `recovery-multiscale-designs`, `utils`, `names`, `peek-package` | 268, 31, 21, 4 and 1 expectations, 0 failed, 0 errors, 0 skipped |
| `gh issue view` for #40, #43, #44, #49, #50, #85, #86 | each exists and is about what the file says of it |

## Findings

Eight, all fragile: no bug. Numbered in the order given.

- **[severity: fragile]** `data-raw/multiscale_shared.R:169-175`, `:234`, `:290-303`;
  `tests/testthat/test-recovery-bundle.R:377-383`; `research/recovery.md:1177-1178` — the new
  record of what was drawn reads one of the three places the carried draw acts, so two faults
  in that draw run to the end. `carried` counts samples that held DNA at a lower site
  **without** the species below an upper site with it. The script's formula,
  `1 - (1 - theta * z_lower) * (1 - carry * theta * z_upper)`, also sets what a lower site
  that **holds** the species gets below an upper one that holds it (a second source), and that
  an upper site gets nothing. Planted at 400 surveys a kind, each committed and run:
  - `above <- rep(upper, each = 2L)` (carried DNA added at the upper site too): the script
    ran to "wrote inst/vignette-data/shared_multiscale.rds". `carried` read 0.254, 0.509 and
    0.993, as with no fault. The mean of theta at a share of 0.25, 0.5 and 1 was 0.601, 0.636
    and 0.749, where with no fault it was 0.574, 0.586 and 0.653.
  - `holds <- pmax(theta * z, carry * theta * above)` (no second source where the lower site
    holds the species): ran to the end, `carried` the same, theta 0.560, 0.559 and 0.603.

  Both leave the control, `pair_correlation`, `carried` and `false_presence` (0.120, 0.170,
  0.198 against 0.120, 0.171, 0.199) where they were. The numbers they move are ones the
  article has printed since the fourth round's fix ("DNA in a sample moves too, either way: it
  averages 57.2% to 65.1%"), and the place the second fault sits is the one that round's
  finding 3 was about. The two faults the commit names do stop it: with the correlation
  reversed and with half the share carried the script ends in "a kind's surveys were not
  drawn with the correlation or the carried share it names". What the guard says of itself is
  wider than that: the header ("the script stops unless that is what the kind names"), the
  test's comment ("each kind's surveys were drawn with the dependence it names … these can")
  and `recovery.md` ("the script stops unless each kind's surveys were drawn with the
  dependence it names"). The share of samples holding DNA in each state of a pair, at the
  upper and at the lower site, against the formula would hold the formula.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `research/recovery.md:1135-1136` — the sentence the fourth round's
  fix put in: "Until #68 it left coverage out: no verdict then measured turned on one, each
  kind that missed having a bias further outside its line." The first clause holds: of the
  twelve kinds of `20261120_04`, each of the nine that missed has a bias or a calibration
  outside 0.02, and each of the three that met has every coverage 24 errors or more inside.
  The second does not hold of two of the nine. Two samples a site with theta 0.3: occupancy's
  coverage is 50.2 of its errors outside its line and the worst bias (the site state's) 40.6.
  Three samples at 12 sites with theta 0.3: 52.3 and 37.0. The bundle's `nearest` is
  `psi_coverage` for both, and their margins were -40.6 and -37.0 in the merge-base's bundle
  and are -50.2 and -52.3 now. That is what round 4's finding 10 measured ("for two kinds …
  occupancy's coverage is the number farthest outside"), and the fix states it the other way
  round. In the other seven a bias or a calibration is the farthest. What holds of all nine:
  a bias or a calibration was outside its line, so no verdict needed a coverage.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:1096` — "`predict()` from the two formulas
  agrees to 2.5e-8", in the list headed "Measured on the same 120 surveys". 2.5e-8 is the
  estimate. Refitted here at HEAD, seeds 1 to 120, `predict()` at x from 28 to 32 by 0.5: the
  estimate differs by at most 2.48e-8, the standard error by 1.09e-8, the upper bound by
  2.76e-8 and the lower bound by 3.66e-8 over the 101 where `poly` fails no check (3.84e-8
  over all 120). `findings.md:352-353` has both ("at most 2.5e-8 apart in the estimate and
  3.7e-8 in a bound"), and the population (the 101, at nine values of x); the sentence kept
  the smaller number and dropped both conditions. It is the shape of round 4's finding 4 (8.8e-9
  was the shortfall alone), three bullets above it in the same list, which the fix corrected.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `vignettes/multiscale.Rmd:939-949` — the new guard for "What comes
  nearest a bar is the answer to 'was it here?'" (`:1012`) says in its comment that the site
  state is nearest "of every number this survey is held to", and reads ten of the twelve. The
  sample state's calibration and its coverage are on neither side of the comparison. Planted
  in a copy of the installed bundle: `long_weak`'s sample state given a calibration of 0.0199
  (error 0.0005, so 0.2 errors inside) and a coverage of 0.9005. The article rendered, rc 0,
  with the sentence as it is. (Today the two are 248 errors inside and 0.959.) The three
  coverages it does read are held as `> 0.95`, not in Monte Carlo errors as the comment has
  it; at 2,000 surveys 0.95 is 10 errors, so that part holds what it means while the site
  state stays under 10. With the estimates' bias planted nearer (psi's set to 0.0199) the
  guard does stop the render.
  Beside it, and older than the fix: the distance this guard now computes is 1.37 errors
  (calibration) and 1.51 (bias), under the 2 the article calls "narrowly" (`:1058-1060`) and
  `recovery.md:981-984` calls one seed's reading. The article says of this survey "meets the
  bars all the same" (`:316`) and "meets both bars" (`:1009`) with no "narrowly", and
  `weak_site$meets_rule` (`:938`) and `weak_site$bias <= b$bar[["bias"]]` (`:941`) are guards
  held by those 1.4 to 1.5 errors.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `vignettes/multiscale.Rmd:1290-1291`, for the sentence at
  `:1349-1351` — two of the four new guards on "within 2 percentage points" hold by about one
  Monte Carlo error. From the bundle's own columns: at a correlation of 1 the site state's
  coverage is 1.64 points under the control's and the sample state's 1.70; the difference of
  two kinds has an error of 0.33 and 0.25 points; so the room to 2 points is 1.1 and 1.2
  errors (1.4 for the site state at 0.75). Theta's and p's hold by 3.8 errors or more. The
  bundle's seed is fixed, so a rebuild reads the same. A run at another seed or size, were the
  bundle's values the truth, puts one of them over 2 points about one time in four (0.14,
  0.12 and 0.08 for the three), and the render stops on a sentence that is then untrue as
  printed. The repo's own rule is "An article's guard is held well inside what it measured, as
  a hard case is" (CLAUDE.md, peek#14). Three points holds by 4 errors or more.
  - **Rule:** none

- **[severity: fragile]** `data-raw/multiscale_shared.R:290-294` — "within six of its Monte
  Carlo standard errors: a correlation's error over the pairs drawn". `(1 - rho^2) / sqrt(n)`
  is the error of a correlation between two normal variables. Between two states that are 0
  or 1 it is `sqrt(1 - rho^2) / sqrt(n)`. Drawn 2,000 times with the script's own draw and
  its own estimator, 20,000 pairs each: the spread over the script's error is 1.01, 1.07,
  1.14 and 1.50 at a correlation of 0, 0.25, 0.5 and 0.75, and 2.35 at 0.9. So the six is 4.0
  at 0.75, and it would be 2.6 for a kind added at 0.9 and 1.9 at 0.95, where a sound run
  would stop after its nine minutes with "were not drawn with the correlation". At today's
  kinds the chance is about 7 in 100,000, and the logged run sits 0.6 true errors off at
  0.75. The bundle test's and the article's fixed 0.01 are not affected.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `vignettes/multiscale.Rmd:1355-1357` — one sentence above the
  caption the fourth round's fix corrected: "at a half, a sample from a lower site without
  the species, below an upper site with it, carries DNA half as often as a sample from a site
  that holds the species." It is the caption's noun before the fix (round 4, finding 3). In
  these surveys at a half, a sample from a site that holds the species carries DNA 63% of the
  time (0.5 x 0.6 for the upper sites, 0.25 x 0.72 and 0.25 x 0.6 for the lower, by the
  script's formula; round 4 simulated 63.0%), and the lower site's sample 30%: 0.48 of it. It
  is half of what "a site's own DNA" gives, the words the caption now uses.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: fragile]** `tests/testthat/test-pk_fit_multiscale.R:376` — the new comment,
  "The defects this test is for move a coefficient by 0.005 or more". Worked on the test's
  survey: the smaller defect (each sample counted once in p's `scale()`, not once a replicate
  run) moves p's intercept by 0.0042 and its slope by 0.0015. 0.0054 is `expect_equal()`'s
  own measure of the four (mean absolute difference over mean absolute value), which is
  round 3's "5.4e-03 (relative, summed)". The larger defect moves two coefficients by 2.9 and
  10.3. The tolerance stands either way: 1e-6 is some 4,000 times under the smaller, and
  both design rows turn the test red at it.
  - **Rule:** code-check.md "A guard that fails toward pass"

## The two fixes, each against its commit message

**(a) `867fa09`, round 3's.**

| the commit says | checked by | verdict |
|---|---|---|
| each kind reports the correlation and the share carried as drawn, and the script stops unless they are what the kind names; shown red on a reversed correlation and on half the share | both planted and run; the script as it is run at 400 surveys | does what it says for those two faults and gives no false stop; findings 1 and 6 for what it does not hold and for its error |
| the bundle test holds the same (`test-recovery-bundle.R:377-383`) | two doctored bundles | red on each; passes at HEAD; `drawn_pairs` is `reps * pairs` (4e5) in all eight kinds and `drawn_below` 0 at a correlation of 1 |
| the term refusals are back to one row for each test that must notice each | 8 rows by id; then with a fit's own expectation deleted | holds: 8 of 8 by the named test, and a deleted expectation leaves its row unnoticed. 584 ids, none repeated; the script found each of the eight rows' edits exactly once |
| the `scale()` test is held to 1e-6 | `ms-design-theta-all`, `ms-design-p-all` by id | holds; finding 8 for the comment's number |
| theta at the grid's top value is 0.85 | the bundle: 0.8547 | holds; no "0.86" left |
| a sentence about whose surveys the rule describes is gone; the usage line names its log as its README does | read | holds |
| no file under `R/` changes but in its comments | the diff; the bundle test's digests at HEAD | holds |

**(b) `87242be`, round 4's.**

| the commit says | checked by | verdict |
|---|---|---|
| three bare line references renumbered | each line resolved: `R/pk_fit_occupancy.R:330` is the start from the share of sites with a detection, `R/pk_diag_convergence.R:39` the limit, `:50` the code; the alignment check | holds. (`R/pk_diag_convergence.R:48` in the same sentence is a `))`, as `:44` was at the merge-base: not this branch's.) |
| `long_weak`'s site detection is 0.837 | the design's facts: 0.83724 | holds, both places; no 0.836 outside `planning/` |
| the caption and the research file say which truth theta is held to | read against the script's formula | holds; finding 7 for the sentence beside the caption |
| 8.8e-9 was the shortfall alone | `findings.md` (`cross.R`): shortfall 8.77e-9, lead 3.56e-7 over the 120 | holds; finding 3 for the last bullet of the same list |
| four sentences now have a guard over the set they name, each shown red | four plants, four renders | each stops the render at its own chunk (theta's coverage 0.99 at a correlation of 1: `shared-guards`; a goodness-of-fit scenario at psi 0.6: `untried-guards`; `nearest` of one grid kind below the floor set to `psi_bias`: `samples-guards`; `long_weak`'s psi bias 0.0199: `table-hard`). Findings 4 and 5 for what two of them leave |
| ranges and bounds printed at the precision their ends need | the bundle | 7.3 to 12.3 (7.305, 12.326), 11.8% to 19.9% (11.81, 19.89), 57.2% to 65.1% (57.15, 65.13): each end to the nearest at one decimal, inline from the bundle; "at most 1.3e-8" (1.23e-8) and "0.958 or more" (0.9585) rounded outward |
| the research header | `git diff d13a138 HEAD -- research/*.csv` | holds: 3, 1 and 2 rows changed in `kind` alone, one row gone from the starts |
| a lost antecedent | read | holds: the bullet names the samples measurement |
| what the margin left out | the bundle | finding 2 |
| NEWS on what the fit used to report | `findings.md`, "today": `hessian` and `standard_errors` failed in 120 of 120 | holds |
| `research/public.md`'s build | each of the ten bundles' `built$commit` | holds: all `867fa09`, 2026-11-25; 6, 4, 3, 4 and 3 standard designs with 17, 14, 6, 4 and 6 quantities, and 6, 4, 2, 5 and 10 hard |

## Claim by evidence

Every number and every quantified claim of the sections named, a row each. "samples" is
`inst/vignette-data/samples_multiscale.rds` (`$kinds`, `$floor`), "shared"
`shared_multiscale.rds` (`$kinds`, `$facts`), "recovery" `recovery_multiscale.rds`; a row
number is a row of `$kinds`. Three rows are not held (64, 97 and 120: findings 3, 2 and 1),
and row 199 holds only of a site's own DNA (finding 7).

### `research/recovery.md`, "The designs, and the rule" (`:813-823`)

| # | says | source | value there | held |
|---|---|---|---|---|
| 1 | at least 35 sites | `recovery_rule_multiscale` | `sites` 35 | yes |
| 2 | psi from 0.3 to 0.7 | the same | 0.3, 0.7 | yes |
| 3 | theta from 0.1 to 0.9 | the same | 0.1, 0.9 | yes |
| 4 | at least 0.96 that a site's samples and replicates detect | the same | `detected` 0.96 | yes |
| 5 | at least 0.8 that a sample's replicates show its DNA | the same | `sample_detected` 0.8 | yes |
| 6 | at least half the sites with two or more samples | the same | `resampled` 0.5 | yes |
| 7 | "One number of it is not from #11's plan" | the merge-base's bundle against HEAD's | `rule` differs in `detected` alone | yes |
| 8 | the floor was 0.8 there | the merge-base's bundle; the `20261120_04` log's rule line | 0.80 | yes |
| 9 | #68 raised it to 0.96 by a rule of its own | samples `$floor$choice` | `floor` 0.96, `qualified` FALSE | yes |
| 10 | `long_weak`, at 0.84 | its facts: `1 - (1 - 0.15 * 0.936)^12` | 0.83724 | yes |
| 11 | a hard case, "with every number it had as a standard design" | recovery `$summary`, `$states`, `$flags` at the merge-base and HEAD | every number identical; `kind` alone differs | yes |

### "Outside it", the `long_weak` bullet (`:920-925`)

| # | says | source | value there | held |
|---|---|---|---|---|
| 12 | twelve samples a site with theta 0.15 | recovery `$facts$long_weak` | 12, 0.15 | yes |
| 13 | a site detection of 0.837 | computed from the facts | 0.83724 | yes |
| 14 | under the rule's 0.96 | the rule | 0.96 | yes |
| 15 | psi +0.008 | recovery `$summary` | +0.00812 | yes |
| 16 | theta +0.000 | the same | +0.00016 | yes |
| 17 | p -0.001 | the same | -0.00105 | yes |
| 18 | coverage 0.958 or more | the same | 0.9655, 0.9585, 0.9590 | yes |
| 19 | no fit with a failed check | recovery `$flags`, `any` | 0 of 2,000 | yes |
| 20 | what sits near its line is its site state | the twelve distances | site 1.37 and 1.51 errors; next psi's bias, 6.3 | yes |
| 21 | its test asserts the estimates meet the bar | `test-recovery-multiscale.R:209` | `recovery_meets_bar(s)` all TRUE | yes |
| 22 | and that the site state runs high and under 0.03 | `:216-219` | bias and calibration over 0.005 and under 0.03 | yes |
| 23 | its 1,000 live surveys | `run_design()`: `reps = 1000` | 1000 | yes |
| 24 | +0.015, Monte Carlo error 0.002 | run here, seed 20261115 | +0.01545, 0.00228 | yes |
| 25 | not that the state meets its rule | the test | no such expectation on the site state | yes |

### "The two starts" (`:1040-1113`)

| # | says | source | value there | held |
|---|---|---|---|---|
| 26 | keeps the first unless the second is more than 0.001 higher | `multiscale_keep()`, `R/pk_fit_multiscale.R:499` | `margin = 1e-3`, strict | yes |
| 27 | as occupancy does | `R/pk_fit_occupancy.R:359-362` | `margin <- 1e-3` | yes |
| 28 | table: four standard designs, 2000 surveys, 0.000 each | recovery `$starts` | 4 rows, 2000, 0 | yes |
| 29 | 0 of 2,000 on every standard design | the same | 0 in each | yes |
| 30 | 0 of 400 `theta_high` surveys | #11's archive, `findings.md:91` (run again by #11's fourth review) | "0 of 400" | yes, against that file |
| 31 | 0 of 150 on each of five weak or unscaled designs | the same line | "0 of 150 on each of five" | yes, against that file |
| 32 | "One of the two searches can end with theta at 1 … and it can be either" | `review-round4.md`, finding 5; my scan | zero's at 1 in 50 of 50 and the data's in 71 of 71 there; 44 of 44 and 80 of 80 here | yes |
| 33 | 80 sites, 4 samples and 3 replicates | `review-round1.md:40` | 80 x 4 x 3 | yes |
| 34 | theta from 0.9 to 1 | `:41` | 0.9, 0.99, 0.997, 1 | yes |
| 35 | 24 settings of theta, psi and p | `:41` | 4 x 2 x 3 | yes |
| 36 | 25 surveys each | `:40` | 25 | yes |
| 37 | kept in 46 of 600 | `:42` | 46 of 600 | yes, against that file (44 at my seeds) |
| 38 | 11 of them with no failed check | `:43` | 11 | yes, against that file (13 at mine) |
| 39 | the start of zeros ahead in 86 | `:42-43` | 86 | yes, against that file (80 at mine) |
| 40 | one of the 46 is a test | `test-pk_fit_multiscale.R:704-717` | seed 1607 | yes |
| 41 | from zero it stops at a theta of 1 without converging | run here | theta 1.0000, code 1 | yes |
| 42 | 6.2 lower in log-likelihood | run here | 6.231 | yes |
| 43 | the search from the data ends at 0.98 | run here | 0.981 | yes |
| 44 | with no check failed | run here | every row passes | yes |
| 45 | the code at 0 in 45 of the 50 where the data's start was ahead | `review-round4.md`, finding 5 | "code 0 … in 45 of the 50" | yes, against that file (39 of 44 at mine) |
| 46 | `theta_high`, at 0.97 with 40 sites and 5 samples | recovery `$facts$theta_high` | 0.97, 40, 5 | yes |
| 47 | "is not such a design" | row 30 | 0 of 400 | yes |
| 48 | x drawn around 30 | `findings.md`, the prototype | `rnorm(150, 30, 1)` | yes |
| 49 | of 120 surveys the data's start ahead in 21 | #11's `findings.md:93`; the prototype's "today" | 21 | yes |
| 50 | and the start of zeros in 25 | the same; "more than 1e-3 apart in 46" | 25 | yes |
| 51 | by up to 0.24 and 0.35 | #11's `findings.md:93` | 0.24, 0.35 | yes, against that file |
| 52 | failed the Hessian check, with a standard error it could not compute, in all 120 | the prototype's "today" | `hessian` 120, `standard_errors` 120 | yes |
| 53 | each design of two or more columns | `design_search()` | `ncol(x) < 2L` returned as it is | yes |
| 54 | each column a mean square of 1 | the same | Q times `sqrt(n)` | yes |
| 55 | the Hessian check's limit an absolute 1e-6 | `R/pk_diag_convergence.R:39` | `1e-6` | yes |
| 56 | never more than 8.8e-9 short | `findings.md`, `cross.R` | 8.77e-9 | yes |
| 57 | above it by up to 3.6e-7, over all 120 | the same | 3.56e-7 | yes |
| 58 | the gate's rule asked for 1e-6 | `findings.md:317-319` | 1e-6 | yes |
| 59 | where `poly`'s fit fails no check, 101 of them | the prototype; refit here | 101 | yes |
| 60 | the two starts within 1e-6 in all 120 | the prototype's "qr2" | more than 1e-6 apart in 0 | yes |
| 61 | all 900 surveys of #11's six settings within 0.001 | the same | six settings x 150, 0 apart | yes |
| 62 | 19 fits fail a check, the same 19 as `poly` | the prototype; refit here | 19, the same | yes |
| 63 | none on the Hessian, a standard error or the optimiser | the prototype's "qr2" | 0, 0, 0 | yes |
| 64 | `predict()` agrees to 2.5e-8 | the prototype; refit here | estimate 2.48e-8; lower bound 3.66e-8 | **no**: finding 3 |
| 65 | seven of the eight designs have no covariate | recovery `$facts` | `theta_covariate` alone has one | yes |
| 66 | and came back identical in every number | the merge-base's bundle | identical | yes |
| 67 | `theta_covariate` moved by at most 1.3e-8 | the same | 1.23e-8 | yes |
| 68 | three kinds of formula still searched as written | `design_search()`; `?pk_fit_multiscale` | one column; rank under the columns | yes |
| 69 | `qr()`'s tolerance of 1e-7 | `qr()`'s default | 1e-07 | yes |
| 70 | x around 10,000 with a deviation of 1 is such; around 3,000 it is not | 20 draws each here | rank 3 in 0 of 20 at 10,000, 20 of 20 at 3,000 | yes |
| 71 | occupancy: 120 surveys, 150 sites, 5 visits, p 0.4 | `findings.md`, `occ.R` | 120, 150, 5, 0.4 | yes |
| 72 | lower by more than 0.001 in 119 | the same | 119 | yes |
| 73 | by up to 5.96 | the same | 5.960689 | yes |
| 74 | fails a check in 17 | the same | 17 | yes |
| 75 | in the 89 where neither fails it is short in all 89 | the same | 89 of 89 | yes |
| 76 | median 0.38 | the same | 0.379 | yes |
| 77 | fitted occupancy at x of 29, 30 or 31 differs by more than 0.02 in 62 | the same | 62 | yes |
| 78 | the search is #85 | the issue | "An uncentred polynomial stops an occupancy fit short…" | yes |

### "The floor on site detection" (`:1115-1168`)

| # | says | source | value there | held |
|---|---|---|---|---|
| 79 | the floor was 0.8 when #11's plan wrote it | row 8 | 0.80 | yes |
| 80 | no standard design sat there | each design's facts | the lowest then standard, `long_weak`, 0.837; the rest 0.974 or more | yes |
| 81 | 10,000 each, 3 replicates, psi 0.5, p 0.6 | the `20261120_04` log; samples `$facts` | reps 10000; 3, 0.5, 0.6 | yes |
| 82 | four sat at 0.808 | samples rows 1, 5, 6, 10 | 0.80781 x 3, 0.80758 | yes |
| 83 | two samples with theta 0.6 at 35, 40 and 60 sites, five with theta 0.3 at 40 | the same rows | as said | yes |
| 84 | none met | `meets` | FALSE x 4 | yes |
| 85 | bias of psi +0.0354, +0.0318, +0.0203, +0.0199 | `bias` | 0.03538, 0.03184, 0.02031, 0.01989 | yes |
| 86 | errors 0.0015, 0.0014, 0.0011, 0.0012 | `mcse` | 0.00152, 0.00141, 0.00111, 0.00120 | yes |
| 87 | the site state's +0.069, +0.060, +0.040, +0.041 | `site_bias` | 0.0686, 0.0598, 0.0402, 0.0412 | yes |
| 88 | against its rule's 0.02 | the bar | 0.02 | yes |
| 89 | three samples, theta 0.6, 40 sites: a site detection of 0.916 | row 2 | 0.91574 | yes |
| 90 | met it by 1.4 errors | row 2, `margin` | 1.386 | yes |
| 91 | the grid: 0.84, 0.87, 0.90, 0.93, 0.96 at 35, 40 and 60 sites, two samples | `recovery_floor_multiscale` | as said | yes |
| 92 | the lowest value at which every kind at it and above meets with a margin of at least 2, at every number of sites | `recovery_floor_choose()` | `all(cells$inside[cells$detection >= floor])`, `margin >= 2` | yes |
| 93 | where no value qualifies, 0.96 | `fallback` | 0.96 | yes |
| 94 | the margin is over the bias and coverage of psi, theta and p and the bias, calibration and coverage of both states | twelve distances recomputed | equal to `margin` and `nearest` in all 42 kinds | yes |
| 95 | until #68 it left coverage out | the merge-base's bundle | no coverage column but psi's; two margins differ | yes |
| 96 | no verdict then measured turned on one | the twelve kinds | the 9 that missed each have a bias or calibration outside; the 3 that met have every coverage 24 errors or more inside | yes |
| 97 | each kind that missed having a bias further outside its line | the same | false of rows 8 and 11 | **no**: finding 2 |
| 98 | the first log at `8429ed8` with the floor still 0.8 | its header | commit `8429ed8`, `detected 0.8` | yes |
| 99 | `_02_` at `867fa09`, with every number the same | a diff of the two logs | header, `in_rule`, the floor line and the times differ | yes |
| 100 | the table, 30 cells | samples `$kinds`, by script | 30 of 30 as printed | yes |
| 101 | "yes" is inside, with a margin of 2 or more | `$floor$choice$cells$inside` | `meets & margin >= 2` | yes |
| 102 | with two samples no value qualifies | `$floor$choice$qualified` | FALSE | yes |
| 103 | up to 0.93 a survey of 35 or 40 sites misses on the site state | the 8 kinds' `nearest` | `site_bias` or `site_calibration` in all 8 | yes |
| 104 | its bias or calibration is 0.020 to 0.055 | the 8 kinds | 0.0203 to 0.0549 | yes |
| 105 | at 0.96 the bias is inside with room, and what misses is coverage | rows 25, 26 | site state 8.0 and 11.6 errors inside; `nearest` `sample_coverage` | yes |
| 106 | theta at 0.855 | `theta` | 0.8547 | yes |
| 107 | 7.0% of fits of 35 sites and 5.9% of 40 fail a check | `flagged` | 0.0698, 0.0586 | yes |
| 108 | theta's coverage 0.896 and 0.904 | `theta_coverage` | 0.8961, 0.9041 | yes |
| 109 | the sample state's 0.891 and 0.902 | `sample_coverage` | 0.8912, 0.9022 | yes |
| 110 | against 0.90 | the bar | 0.9 | yes |
| 111 | a survey measured to miss (35 sites) and one that meets by 0.8 errors (40) | rows 25, 26 | -2.99; +0.788 | yes |
| 112 | with three samples the same rule reads 0.93 | `$floor$context$floor` | 0.93 | yes |
| 113 | every kind from there up inside by 3.3 errors or more | the six kinds | least 3.33 | yes |
| 114 | `long_weak` (12 samples, theta 0.15, 0.837) meets the bar and is outside the rule | rows 12 to 19 | as said | yes |
| 115 | a probe at 2,000 surveys: 12 samples at 35 sites meeting at 0.90, narrowly, and at 0.93 | `findings.md`, "#49, off the grid's line" | TRUE at 0.472; TRUE at 3.528 | yes |
| 116 | the grid is at psi 0.5 and p 0.6 | samples `$facts` | 0.5, 0.6 | yes |

### "Sites that share water" (`:1170-1210`)

| # | says | source | value there | held |
|---|---|---|---|---|
| 117 | 40 pairs, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6 | shared `$facts` | as said | yes |
| 118 | 10,000 surveys a kind | `$built$reps`, `n` | 10000 in all 8 | yes |
| 119 | the control meets the bar by 22 errors | row 1, `margin` | 22.41 | yes |
| 120 | the script stops unless each kind's surveys were drawn with the dependence it names | four plants | stops on two; two faults in the carried draw run to the end | **no**: finding 1 |
| 121 | the first table, 20 numbers | shared `$kinds`, by script | 5 of 5 rows as printed | yes |
| 122 | the estimates do not move | `psi_mean` | 0.5003 to 0.5026 | yes |
| 123 | the standard error is that of 80 independent sites | `psi_se`; 2 x 40 | 0.0563 to 0.0567 | yes |
| 124 | at 1 the estimates spread 1.41 times it | `psi_sd / psi_se` | 1.409 | yes |
| 125 | the square root of 2 | | 1.414 | yes |
| 126 | coverage under the bar from 0.5 on | `psi_coverage` | 0.8991, 0.8702, 0.8511 | yes |
| 127 | there by 0.3 Monte Carlo errors | row 3, `margin` | -0.299 | yes |
| 128 | theta, p and both states stay inside their lines | the five kinds | biases 0.0022 or less; coverage 0.933 or more; `states_meet` TRUE | yes |
| 129 | theta held against the 0.6 a site's own DNA gives | the script's `truth$theta` | `shared$theta` | yes |
| 130 | with DNA carried in more samples hold it at a site with the species | the formula | `1 - 0.4 * (1 - 0.6 * carry)` at a lower site below an upper with it | yes |
| 131 | the second table, 12 numbers | shared `$kinds`, by script | 3 of 3 rows as printed | yes |
| 132 | no fit in either set failed a check: 0 of 80,000 | `flagged`, `n` | 0 in all 8; 8 x 10,000 | yes |
| 133 | the gate's outcome: no hard case and no row of the sample check | `task_plan.md:17` | "No hard case and no sample-check row" | yes |

### "What this does not show for multi-scale occupancy" (`:1212-1237`)

| # | says | source | value there | held |
|---|---|---|---|---|
| 134 | psi is 0.5 in every design and in every survey measured | recovery `$facts`, `$gof_scenarios`; samples and shared `$facts` | 0.5 in 8 designs, 4 scenarios, both scripts | yes |
| 135 | the rule allows 0.3 to 0.7 | the rule | 0.3, 0.7 | yes |
| 136 | a probe of 2,000 surveys: two samples at the floor, 35 sites, outside the site state's rule at psi 0.7 (+0.026) | `findings.md`, "#49, off the grid's line" | `reps = 2000`; site bias 0.02577, `meets` FALSE | yes |
| 137 | #86 | the issue | "…has not been measured away from an occupancy of 0.5" | yes |
| 138 | no design is near the high end of theta | each design's facts | standard designs reach 0.75; `theta_high`, a hard case, is at 0.97, past the end | yes, of the designs inside the rule |
| 139 | or the floors on sample detection and on sites sampled twice | the same | sample detection 0.936 or more against 0.8 (`low_p`, hard, 0.386); sites sampled twice 0.92 or 1 against 0.5 (`one_sample`, hard, 0) | yes, the same |
| 140 | site detection measured with two and with three samples and no more | `recovery_floor_multiscale` | `samples` 2, `context` 3 | yes |
| 141 | three samples at 12 of 40 sites, and at 30 of 100 | samples rows 4, 7, 11, 12 | `several` 12 and 30 | yes |
| 142 | site detection 0.668 with theta 0.6, 0.385 with theta 0.3 | the same | 0.66784, 0.38496 | yes |
| 143 | the share of sites sampled twice 0.3 | `resampled` | 0.3 | yes |
| 144 | theta 0.6: +0.028 at 40 sites, which misses | row 4 | 0.02757, `meets` FALSE | yes |
| 145 | +0.008 at 100, which meets it with both states | row 7 | 0.00761, `meets` TRUE | yes |
| 146 | 305 and 5 of the 10,000 fail a check | `flagged` | 0.0305, 0.0005 | yes |
| 147 | theta 0.3: +0.118 and +0.070 | rows 11, 12 | 0.11757, 0.06986 | yes |
| 148 | 2,974 and 1,220 fail one | `flagged` | 0.2974, 0.1220 | yes |
| 149 | the first logs: 2,000 surveys for the kinds with theta 0.3 | `20261120_multiscale_samples_occupancy.txt` | `n` 2000 on those rows | yes |
| 150 | five samples with theta 0.3 inside the bar (+0.014, error 0.0027) | the same log | mean 0.514, `mcse` 0.002726 | yes |
| 151 | the file said so for an hour and a half | `git log -- research/recovery.md` | `94e3e71` 17:54:57 to `99f8a60` 19:23:27, 2026-11-19 | yes |
| 152 | at 10,000 surveys, with the states held, it comes with both | row 10 | `estimates_meet` TRUE, `states_meet` FALSE | yes |
| 153 | sites that are not independent are measured for pairs and for DNA carried downstream, and no further | shared `$facts` | 5 correlations, 3 shares | yes |

### The article, "How many samples does a site need?", from "Two rows are why one condition changed"

| # | says (as rendered) | source | value there | held |
|---|---|---|---|---|
| 154 | the conditions first asked for 80% | `first_floor`, typed; row 8 | 0.8 | yes |
| 155 | two samples where 60% carry the DNA, and five where 30% do | samples rows 1, 10 | 2 and 0.6; 5 and 0.3 | yes |
| 156 | both give one 81% of the time | `site_detection` | 0.8078, 0.8076 | yes |
| 157 | both miss the bars | `meets` | FALSE, FALSE | yes |
| 158 | with two, occupancy averages 53.2% where the truth is 50% | row 1, `mean` | 0.53184 | yes |
| 159 | with five, 52.0%, at the bar's edge | row 10 | 0.51989; bias 0.0199 against 0.02 | yes |
| 160 | the fit gives 20.3% where the true values give 16.1% | row 10 | `site_mean` 0.2026, `site_truth` 0.1614 | yes |
| 161 | two samples at 35 and at 60 sites both miss the bars too | rows 5, 6 | FALSE, FALSE | yes |
| 162 | 84%, 87%, 90%, 93% and 96%, at 35, 40 and 60 sites, with two samples and with three | samples `$floor$facts` | as said | yes |
| 163 | the rule, as worded | `recovery_floor_choose()` | row 92 | yes |
| 164 | the table, 30 cells | the two `cells` tables | every cell as printed | yes |
| 165 | its caption: 3 replicates, 50%, 60%, 10,000 times | samples `$facts`, `$built$reps` | 3, 0.5, 0.6, 10000 | yes |
| 166 | no value of the grid qualified, so the floor is the grid's highest, 96% | `$floor$choice` | FALSE; 0.96 | yes |
| 167 | at that floor 35 sites still miss, and 40 meet narrowly | rows 25, 26 | -2.99; +0.788 | yes |
| 168 | below the floor occupancy and the answer to "was it here?" run high | the 12 grid kinds below 0.96 | `bias` 0.0050 to 0.0263, `site_bias` 0.0129 to 0.0541, all over 0; `nearest` the site state in all 12 | yes |
| 169 | two samples reach 96% only where 85% of samples carry the DNA | `theta` | 0.8547 | yes |
| 170 | 7% of the fits of 35 sites and 6% of 40 fail a check | `flagged` | 0.0698, 0.0586 | yes |
| 171 | the interval for DNA in a sample holds the truth in 89.6% and 90.4% | `theta_coverage` | 0.8961, 0.9041 | yes |
| 172 | against the bar's 90% | the bar | 0.9 | yes |
| 173 | with three samples the rule would have put the floor at 93% | `$floor$context$floor` | 0.93 | yes |
| 174 | every survey from there up meets the bars with room | the six kinds | least margin 3.33 | yes |
| 175 | three samples at 12 of the 40 sites and one at the rest | row 4 | `several` 12 | yes |
| 176 | it misses two of the conditions | row 4 | `resampled` 0.3 under 0.5; site detection 0.668 under 0.96 | yes |
| 177 | fewer than half its sites are sampled twice | `resampled` | 0.3 | yes |
| 178 | a positive only 67% of the time | `site_detection` | 0.6678 | yes |
| 179 | 52.8% where the truth is 50% | row 4, `mean` | 0.52757 | yes |
| 180 | about as far off as two samples at every site (53.2%) | rows 1, 4 | 0.0043 apart | yes |
| 181 | on 64 samples against 80 | `total` | 64, 80 | yes |
| 182 | three samples at 30 of 100 sites meets the bars, missing the same two conditions | row 7 | `meets` TRUE, `in_rule` FALSE | yes |
| 183 | occupancy averages 50.8% | row 7, `mean` | 0.50761 | yes |
| 184 | where few samples carry the DNA, neither survey meets them | rows 11, 12 | FALSE, FALSE | yes |

### The article, "What do sites that share water do?"

| # | says (as rendered) | source | value there | held |
|---|---|---|---|---|
| 185 | surveys of 40 pairs | shared `$facts$pairs` | 40 | yes |
| 186 | the balanced survey, which meets every condition | `$facts` against recovery `$facts$balanced`; the script's `in_rule` | equal; inside | yes |
| 187 | each kind simulated 10,000 times | `$built$reps` | 10000 | yes |
| 188 | 0 where independent, 1 where the two always agree | `pair_correlation`, `drawn_below` | -0.0004; 1.0000 with no pair that differs | yes |
| 189 | at every correlation occupancy averages 50.0% to 50.3% | `psi_mean` | 0.50030 to 0.50262 | yes |
| 190 | where the truth is 50% | `$facts$psi` | 0.5 | yes |
| 191 | as if 80 sites were 80 separate pieces of evidence | 2 x `pairs` | 80 | yes |
| 192 | the figure's caption: 95%, and the bar of 90% | `formals(pk_fit_multiscale)$level`; the bar | 0.95, 0.9 | yes |
| 193 | at 0.5 the interval holds the truth in 89.9% | row 3 | 0.8991 | yes |
| 194 | narrowly under the bar | row 3, `margin` | -0.299 | yes |
| 195 | where the two always agree, 85.1% | row 5 | 0.8511 | yes |
| 196 | the estimates spread 41% wider than the standard error | `psi_sd / psi_se` | 1.409 | yes |
| 197 | DNA in a sample, detection in a replicate and "was it here?": at every correlation their averages stay where they were | `theta_bias`, `p_bias`, `site_bias` over the five kinds | 0.0013, 0.0011 and 0.0022 at most | yes |
| 198 | their intervals within 2 percentage points of as often as with independent sites | the coverages against the control's | 0.87, 0.11 and 1.64 points at most (the sample state, also guarded, 1.70) | yes; finding 5 for the guard's room |
| 199 | at a half, the lower site's sample carries DNA half as often as a sample from a site that holds the species | the script's formula | 0.30 against 0.60 of a site's own DNA; 0.63 over the sites that hold it | finding 7 |
| 200 | caption: 40 pairs; at 50% of sites; a site that holds it puts its DNA in 60% of its samples, before any carried in | `$facts` | 40, 0.5, 0.6 | yes |
| 201 | the table, 12 cells | rows 6 to 8 | 57.3, 75, 57.2, 12; 60.7, 54, 58.2, 17; 62.3, 43, 65.1, 20 (0.5731, 0.7478, 0.5715, 0.1181; 0.6074, 0.5435, 0.5824, 0.1693; 0.6233, 0.4272, 0.6513, 0.1989) | yes |
| 202 | occupancy runs high by 7.3 to 12.3 percentage points | `psi_mean - 0.5` | 0.07305, 0.12326 | yes |
| 203 | 11.8% to 19.9% of the sites with a positive did not hold the species | `false_presence` | 0.11811, 0.19891 | yes |
| 204 | DNA in a sample moves too, either way | `theta_mean` | 0.5715, 0.5824 under 0.6; 0.6513 over | yes |
| 205 | it averages 57.2% to 65.1% | the same | 0.57151, 0.65125 | yes |
| 206 | where a site's own DNA is in 60% of its samples | `$facts$theta` | 0.6 | yes |
| 207 | no fit in any of these surveys failed a check | `flagged` | 0 in all 8 kinds, 80,000 fits | yes |

No number in these sections is without a source. Three numbers have a source that is a
reviewer's sentence and no script or seed (rows 37 to 39 and 45: the two scans); a scan made
here at other seeds gave 44, 13, 80 and 39 of 44, so each holds in kind and none to the count.

## Checked and found true

The four new guards each stop the render on a plant of their own; the bundle test and the
script each stop on the two faults the commit names; the eight rows are each noticed by the
test they name. `data-raw/recovery_tables.R` rewrites nothing. The alignment check passes on
the file as committed. No private repo, host, client or course is named in the prose the two
commits add.

The scripts and outputs behind "What was run" are in `$TMPDIR/peekreview.0N83CV/out/`
(`plant_shared.sh`, `plant_render.sh`, `corr_se.R`, `dist.R`, `tables.R`, `predict.R`,
`scan.R`, `scale.R`, `live.R`, and each run's text), beside the clone.
