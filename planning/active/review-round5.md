# Code-check round 5, closing round 4's enumeration: branch `13-activity-overlap-that-shows-it-recovers`

The 21 rows round 4 left not held (13 FAILS, 8 TRUE-UNGUARDED on data), after the fix
`15258a4`, and that commit as code.

**The checkout moved while this ran.** The clone was taken at `15258a4` at 20:35 UTC; at 20:38
the checkout gained `910b471` (the logged runs on the M4 Max, the bundles, `research/recovery.md`'s
overlap section). `git diff 15258a4 910b471` touches nothing under `R/`, `tests/`, `vignettes/`,
`man/` or `data-raw/recovery_mutate.R`, so every sentence below reads the same at both. The
article and the plants were run twice: at `15258a4` with the stand-in bundles the brief
describes, and at `910b471` with the bundles as committed and no patch. The bundles carry the
same numbers at both, and every result below is the same at both. `910b471` itself was not
reviewed, but for the two places it bears on a row (354d and 319).

## Checklist read

- The index (`checklist_index.txt`, 1,073 lines): the Python section (lines 1-32), the R
  section (33-427) and `code-check.md`'s (945-1073) from the file, heading and first sentence
  each. The shell (428-651) and spatial (652-944) sections were not opened in the file: the
  same headings and first sentences are in the project `CLAUDE.md` this session loads. Nothing
  in the fix is shell, Python or spatial.
- `codecheck/code-check.md`, the prose with evidence blocks skipped, about the first 2,200 to
  3,500 characters of each: "A fixture that cannot reach the failure mode", "A proxy is not the
  property", "Verification that reads its own output", "A guard's scope, escape hatches, and
  remedies", "Restore the bug and prove the guard fires", "One fact derived twice" and "An
  assertion that matches an interpolated value cannot see the claim around it" (the last all
  but its closing 400 characters). The other 31 headings by the index only.
- `codecheck/code-check-r.md`: "`tolerance` in testthat is RELATIVE, so it pins a published
  figure far more loosely than it looks", its first 2,500 characters. The other 129 by the index.
- `planning/active/review-round4.md`: its method, its count table, its `## Findings`, its two
  closing sections, and the 21 rows of `## Every claim`. The other 504 rows were not re-read.

## The 21 rows, again

`A:<n>` is a line of a `stopifnot()` in `vignettes/overlap.Rmd`; `T:<file>:<n>` a line of
`tests/testthat/test-<file>.R`; `R:<n>` a line of `R/pk_fit_overlap.R`. "Planted" is a change
made in a copy and the build or the test run again; "run here" is this round's own.

| round 4's id | file:line at HEAD | the claim as it now stands | what holds it | verdict |
|---|---|---|---|---|
| 128 | `vignettes/overlap.Rmd:606-610` | the rule, "read on the 25 pairs of the table alone: the smallest number of detections at which some smoothing puts every one of them within the bar, by twice the uncertainty of the simulation, there and at every larger number run" | A:544 (25 pairs in range), A:545-546 (`chosen$inside`, floor 400, nothing inside below 400). T:recovery-bundle:297-307 holds `worst` to the rows in range and the choice to the rule on it: 19 tests, none red at `910b471` | HELD |
| 129 | `vignettes/overlap.Rmd:610-614` | "It gave 400 detections, where three of the four smoothings put all 25 within the bar, and of those 1.5, whose worst pair is 1.3 points off" | A:545, A:548 (`nrow(inside_c) == 3`). Run here pair by pair, each with its own Monte Carlo error: 21, 25, 25 and 25 of the 25 at 400 detections | HELD |
| 130 | `vignettes/overlap.Rmd:614-617` | "That choice was made narrowly: the next, 1.25, has a worst pair 1.5 points off, just past what the rule counts as a tie" (the adverb is typed) | A:550, `tie_clear > 0, tie_clear < 2`; it is 0.59. Planted 1.25's worst pair at 0.0172 (2.5): stops at `tie_clear < 2`; at 0.0140: stops at `tie_clear > 0` | HELD |
| 131 | `vignettes/overlap.Rmd:617-620` | "one is not: two species with two peaks each and a true overlap of 79.4%, whose estimates average 76.7%" | A:547 and A:552 (new). Planted `night_1` x `dusk_wide` (one peak against two, truth 0.793) outside the bar in place of `dusk_even` x `dusk_wide`: A:547 passes and the build stops at A:552 | HELD |
| 126 | `vignettes/overlap.Rmd:604-605` | "Narrower humps bring that down, and push the estimate low where the true overlap is high" (unchanged) | first clause: A:554-559 (new), the pair in range the paper's smoothing puts highest falls at each step of c, at each of the three sizes; planted that pair at 400 and c = 2 above its mean at 1.5: stops. Second clause: nothing holds the direction (A:547 and A:562 hold two pairs as low). Run here on the bundle: the mean falls at every step of c in 135 of 135 pair-by-size cells, on the same surveys | first clause HELD; second TRUE-UNGUARDED (data), acceptable: every cell, paired, no line near |
| 136 | `vignettes/overlap.Rmd:650-652` | "three were tried on the four kinds of survey that meet the conditions, in a run of 2,000 surveys of each, separate from the one behind their table" | A:636 (the designs are the standard ones), A:640 (the count). The seeds are 20261124 and 20261115. No table is named by position | HELD |
| 141 | `vignettes/overlap.Rmd:667-670` | "Only the last reaches 90% on all four, narrowly ... The second misses it on two of the four, narrowly too, so the choice between those two could go the other way" | A:637 and A:647, `iv_margin < 2, nrow(basic_miss) == 2, all(basic_short < 2)`: 1.24, and 1.63 and 1.90. Planted the moved interval's lowest coverage at 0.9155 (2.5): stops at `iv_margin < 2`. Planted `unequal`'s reflected coverage at 0.8855 (2.04): stops at `all(basic_short < 2)` | HELD |
| 142 | `vignettes/overlap.Rmd:670-671` | "The first falls to 82.1% on the survey near the top of the range, where the estimate leans low" ("and the draws both" is gone) | A:639 (which survey), A:490 `top$bias < 0`: -0.0146, 23.6 Monte Carlo errors below 0 | HELD |
| 154 | `vignettes/overlap.Rmd:726-728` | "Peaks narrower than the conditions allow did no harm here ... averages 22.9% where the truth is 22.1%" | A:677: no fit flagged, the average within the bar, and now coverage at or above 90% (92.1%, 3.5 Monte Carlo errors above). Planted coverage 0.89: stops at `sharp$coverage >= b$bar[["coverage"]]` | HELD |
| 155 | `vignettes/overlap.Rmd:729-731` | "so the estimate of an overlap that is truly 100% falls below it, and averages 93.3%" ("in every survey" is gone) | A:138 (`same$truth == 1, same$bias < -0.05`); and fixed code: neither estimator can pass 1 (`overlap_inside()`, R:384-386; T:pk_fit_overlap:276, "the estimate and every resample of it stay inside 0 and 1") | HELD |
| 68 | `vignettes/overlap.Rmd:351-353` | "A draw that repeats detections makes the two patterns look less alike than the data do, so the draws mostly sit a little below the estimate" (unchanged) | A:337 (new), `mean(fit$fitted$resamples) < est1$estimate`, on the worked fit, which is seeded: 0.5550 against 0.5626, and 60% of its 999 draws below. Planted the draws reflected above the estimate: stops at A:337. Run here, 40 fits on each of the nine designs: the draws' mean is below the estimate in 40 of 40 on every design, 56% to 91% of draws below | HELD for the worked survey; the general sentence is true as measured and about fixed behaviour |
| 168 | `R/pk_fit_overlap.R:5-6`, `man/pk_fit_overlap.Rd:28-29` | "smoothed into a pattern of activity round the clock, and the overlap is read from the two patterns" | true of both estimators; T:pk_fit_overlap:141 and :152 hold each against the estimator written out by hand | HELD |
| 170c | `R/pk_fit_overlap.R:23-24`, `man/pk_fit_overlap.Rd:47-48` | "at 1.5 every pair simulated with a true overlap from 0.4 to 0.8 averaged within 0.02 of it at 400 detections" | the bundle has 0.0131, 7.8 Monte Carlo errors inside 0.02. T:recovery-bundle:307-310: the choice is the rule's on the table of pairs in range, it is not NULL, and the package's c and floor are its; A:545 `chosen$inside` | HELD |
| 172b | `R/pk_fit_overlap.R:40-42`, `man/pk_fit_overlap.Rd:63-65` | "so the draws' estimates mostly sit below the estimate itself" (unchanged, left on purpose) | no guard in the package; A:337 holds the worked survey. Run here: as row 68, 40 of 40 fits on each of nine designs | TRUE-UNGUARDED, acceptable: fixed behaviour |
| 189 | `R/pk_fit_overlap.R:198-200` | comment: "past 1e5 R returns a scaled Bessel function of 0" | run here: `besselI(x, 0, expon.scaled = TRUE)` is 0.00126 at 1e5 and 0 at 100,000.5, for orders 1 and 3 too. No test holds it: planted `overlap_nu_max <- 1.5e5`, and no test of `pk_fit_overlap` is red, since a kernel reaches 1e5 only with between 200,000 and 300,000 detections at one instant (`overlap_nu()` at a concentration of 500) | TRUE-UNGUARDED, acceptable: a fact about R. (`planning/active/findings.md:103` keeps "about 1.5e5": a log entry) |
| 441 | `data-raw/recovery_mutate.R:2503` | `ovl-series-nu`: "species b's concentration reported as species a's" | the edit is that: `nu = nu[[1]]` in the list returned, and `$nu` is read once, at R:417, for `fit$fitted$concentration`. Run by id: noticed, four tests red, each one a comparison of the reported concentration | HELD |
| 462 | `data-raw/recovery_mutate.R:2692` and `:2701` | `ovl-check-floor-a`: "species a's detections check passing whatever the count"; `ovl-check-floor`: "species b's detections check passing whatever the count" | each edit is its text, and each source is found once in the file. Run by id: both noticed, one test red each. With species a's planted, the one assertion red is line 362, which the fix added | HELD |
| 291 | `tests/testthat/test-pk_sim_overlap.R:32-36` | comment: "four standard errors either side of the first two trigonometric moments about the peak: the variance of cos(k t) is (1 + A_2k) / 2 - A_k^2, and of sin(t), (1 - A_2) / 2" | line 36 now takes that variance. Run here on 150 other seeds: the three statistics over their standard errors have a standard deviation of 0.91 to 1.07 at each of the three concentrations, the largest is 3.87, and no seed has one at 4. Planted a concentration 4% high in the sampler: lines 34 and 36 are red, line 36 at 0.0029, which the old bound of 0.02 let through | HELD |
| 318 | `tests/testthat/test-pk_fit_overlap.R:159` | name: "the overlap is the same whichever species is called a, and wherever the day is taken to start" | lines 164-165 for 50 or more of each (1e-10). Below 50: a turn of whole grid steps to 1e-10 (line 172) and one other turn to 1e-4 of the estimate, on one survey (line 173). No assertion changed | FAILS: "wherever the day is taken to start" names the set "at whatever hour the day starts" named |
| 319 | `tests/testthat/test-pk_fit_overlap.R:166-168` | comment: "any other turn moves the grid against the detections, here in the sixth decimal, and by up to a few parts in 10,000 where detections are few and sharp" | "here in the sixth decimal": 2.4e-06 on this survey, true. "by up to a few parts in 10,000": no assertion, and run here it is not a ceiling (first finding) | FAILS |
| 354d | `tests/testthat/test-recovery-overlap.R:7` | "research/recovery.md has the 2,000-replicate run, which uses another seed" (unchanged, left on purpose) | at `15258a4` the file had no word of overlap. `910b471` wrote the section (`## Activity overlap`, line 1265): its table of the logged run has 2,000 surveys a design and seed 20261115, and the test's seed is 20261123 (line 13) | FAILS at `15258a4`; TRUE at `910b471`, a dated record |

Of the 21: 16 held, 3 true with no guard and acceptable (126's second clause, 172b, 189), and
2 that still fail (318, 319). 354d was closed by `910b471`, as the brief said it would be.

## The fix as code

Everything was run in a clone under `/tmp` (removed), with an install into a scratch library
for the article and a detached worktree of the clone for each defect planted in `R/`. Nothing
in the checkout was touched but this file. `tests/testthat/test-recovery-overlap.R` was not run.

- **The article builds**, at `15258a4` with the stand-ins and at `910b471` as committed.
- **The guards added, each planted.** Nine plants, each an edit to a bundle's values after
  the article reads it, and each stops the build at the line it was aimed at, at both commits:
  `fit-guards` A:337; `smoothing-guards` `tie_clear < 2`, `tie_clear > 0`, A:552 (the two
  peaks), A:554 (the humps, at 400 and again at 100); `interval-guards` `iv_margin < 2` and
  `all(basic_short < 2)`; `hard-guards` `sharp$coverage`. The two guards round 4 called
  decoration (`iv_margin > 0`, `all(basic_short > 0)`) are gone, and A:637 still holds that
  the interval kept reaches the bar.
- **Is each a claim the prose makes, and could it stop a build the prose does not depend on?**
  - `tie_clear < 2`, `iv_margin < 2`, `all(basic_short < 2)`: each is the typed "narrowly" and
    nothing more. The nearest to its line is the reflected interval's miss on `unequal`, 1.90:
    a run that puts it at 2 stops the build, and the sentence would then be wrong.
  - A:552: the typed "two peaks each".
  - A:554-559 holds more than its sentence. "Narrower humps bring that down" is said of the
    worst pair at 200 and 400 detections; the guard also takes the highest pair at 100
    (`night_2` x `dusk_even`), which the prose never mentions, and would stop the build on it.
    It cannot in practice: the mean falls at every step of c in all 135 cells of the bundle,
    on the same surveys. Not listed as a finding.
  - A:337 holds one seeded fit, where the sentence is about draws in general. It moves only
    with the code or a seed; round 4 measured 59 of 60 fits of this kind of survey the same way.
  - `sharp$coverage >= bar`: "did no harm here" beside a table that prints the coverage.
- **A count read two ways.** `nrow(inside_c) == 3` reads the rule's own statistic (the pair
  furthest from its truth, plus twice that pair's Monte Carlo error). "put all 25 within the
  bar" read pair by pair, each with its own error, gives the same answer in all 12 cells of
  this bundle. The two can part only where two pairs are within about 0.0004 of each other at
  the line (the errors at 400 run from 0.00078 to 0.00097). Not listed as a finding.
- **The three adverbs.** Each "narrowly" is typed, each has a two-sided or upper guard, and
  each is true: 0.59, 1.24, and 1.63 and 1.90, all under 2. The fourth adverb (line 505,
  "Coverage clears its bar") is still computed and reads true either way, as round 4 said.
- **The mutation rows.** `Rscript data-raw/recovery_mutate.R ovl-check-floor-a ovl-check-floor
  ovl-series-nu ovl-check-species`: the 23 tests pass with no mutation, and 4 of 4 are noticed.
  There are now 71 `ovl-*` rows.
- **The tests.** `pk_fit_overlap` and `pk_sim_overlap`: 31 tests, 238 expectations, none
  failed, errored or skipped. The new assertions at lines 359-364 pass, and line 362 is the
  one that turns red under `ovl-check-floor-a`. The sampler's bound: row 291 above.
- **The help page.** `devtools::document()` leaves no diff: `man/` is the roxygen.
- **The bundles and the fix.** The fix changed comments and roxygen in `R/pk_fit_overlap.R`,
  a source of every overlap bundle, after the runs at `413bfde`. The digest is of the parsed
  code, so it did not move: `test-recovery-bundle.R` at `910b471` is 19 tests, none red.
- **Round 3's mechanism in the fix.** One new instance: the comment at
  `tests/testthat/test-pk_fit_overlap.R:167-168` states a ceiling for a class ("where
  detections are few and sharp") from the one case round 4 measured (first finding). Two
  guards hold a set other than their sentence's and are not findings: A:554 a wider one, A:337
  a narrower one that the brief names as meant.

## Findings

- **[severity: fragile]** `tests/testthat/test-pk_fit_overlap.R:159` and `:166-168` (rows 318, 319) — the fix reworded both and neither is yet true of what the test holds.
  - The comment's new clause, "by up to a few parts in 10,000 where detections are few and
    sharp", is round 4's one measurement (2.5e-04) written as a ceiling. Run here, 40 seeded
    surveys of each kind, the largest move over five turns (2.3, 0.004, 0.006, 1.1 and 3.7
    radians), `nboot = 0`:

    | detections, and the two patterns | largest move | as a share of the estimate |
    |---|---|---|
    | 30 and 45, the test's two patterns | 3.2e-05 | 7.5e-05 |
    | 10 and 12, concentration 30, an hour apart | 6.4e-04 | 3.1e-03 |
    | 10 and 12, concentration 100, half an hour apart | 2.0e-03 | 7.5e-03 |
    | 10 and 12, concentration 300, a quarter hour apart | 4.6e-03 | 1.2e-02 |
    | 20 and 49, concentration 300, a quarter hour apart | 3.9e-03 | 7.3e-03 |

    So it is parts in 1,000, and past 1% of the estimate, where the kernel is about as narrow
    as two steps of the 512-point grid (a concentration near 1,500).
  - The name still says the overlap is the same wherever the day is taken to start. That is
    exact for the estimator read at the detections and for a turn of whole grid steps; for
    any other turn of the small-sample estimator line 173 allows 1e-4 of the estimate on one
    survey, and the last four rows of the table above are of surveys that would fail it.
  - What would close it: a name that says which estimator is exact and which is held to a
    tolerance, and a comment that gives the size on the survey it was measured on, with no
    ceiling for a class nothing asserts.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/recovery.md:1313-1315` (added by `910b471`, after the fix) — "Δ̂1 for a turn of whole steps of its grid, moving in the sixth decimal for any other." This is row 319's sentence as round 4 found it, before `15258a4` reworded the test's comment: the sixth decimal is one survey at one turn, and round 4 measured 1e-05 or more in 25 of 60 surveys of that kind. The fix reached the test file and the research section written four minutes later carries the old words. Outside the fix commit; listed because it is the same sentence as one of the 21 rows.
  - **Rule:** code-check.md "Documentation Staleness"
