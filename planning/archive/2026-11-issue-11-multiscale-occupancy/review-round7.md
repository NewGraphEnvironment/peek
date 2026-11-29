# Code-check round 7: round 6's fixes, the mechanism, and the enumeration (#11)

Reviewed at HEAD `99f8a60` on 2026-11-20 UTC: `git diff e2933d7..99f8a60` less logs, bundles and
planning (round 6's fixes), and, for the enumeration, everything in `vignettes/multiscale.Rmd` that
differs from `8def7c9`, the three bullets and one paragraph of `research/recovery.md`, the two new
tests, and `data-raw/multiscale_samples.R` as it stands. Nothing in the checkout was edited, staged
or run; this file is the only thing written there. Everything that ran, ran in a detached worktree
of `99f8a60` under `/tmp` (removed, with `git worktree remove --force`) or from the scratchpad.

How the numbers below were got (02:26Z to 02:42Z):

- Both bundles and the three samples logs were read directly. The `_03_` log's table is the
  bundle printed as the script prints it (52 lines, `identical()`), with the bundle's commit,
  digest and start time.
- The article was rendered against the scratch library; its text equals the render supplied.
  Its code was also run as a script (`knitr::purl()`), and every number the changed prose prints
  was read from the objects it prints.
- **Runs of the harness in one process, with no workers**, on the copy's source:
  1. Four of the script's kinds, built by the script's own `run_kind()` at its seed, 10,000
     surveys each (110 to 151 s): three samples with theta 0.6, two samples at 60 sites, three
     at 30 of 100 sites, five samples with theta 0.3. **Each row is `identical()` to the
     bundle's row.** The harness's whole output was kept beside the row, which gives what the
     bundle does not carry: theta, p, and the states' Monte Carlo errors.
  2. Positive control for "the same design in substance": the script's design for 40 sites, 5
     samples, theta 0.6 at the logged run's 2,000 surveys and seed gives the recovery bundle's
     `balanced` summary, states and flags, `identical()`; and at 200 surveys, seed 3, the
     package's own `recovery_run("multiscale", "balanced")`.
  3. `long_weak`, the package's design, 10,000 surveys at seed 7 (237 s).
- A copy of the script with `reps` cut to 24, run with `Rscript` from the copy (4 s, 12
  workers): its 12 rows are `identical()` to the same 12 kinds run in one process, and its
  digest (`181c5f06…`) is not the tree's (`06286e54…`).
- `tests/testthat/test-recovery-bundle.R` in the copy: 113 pass, 0 failed, 0 skipped. Then nine
  planted bundles in the copy, each run through the two samples tests (table (c)); the copy's
  bundle was restored to the committed bytes after (`b1412440…`, the checkout's).

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: the index, and the sections "A `data-raw/` script must load the source tree,
  not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests
  that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block",
  "`expect_gt()` and friends take no `info` argument", "Reproducibility", "A duplicate knitr chunk
  label fails the build", "`$` on a list partial-matches", "`identical()` on two reader results
  tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package", "Moving prose into a code chunk hides it from tools that scan the document"
  (11, each to about its first 2,600 characters, which is the whole of most and not of the
  longest three). Eleven more to the first 330 characters of each of their lines, so the rule
  whole and its evidence cut short: "`sort()` and `order()` collate by `LC_COLLATE`",
  "`identical(-0, 0)` is TRUE in R", "A scalar helper called from `glue()` or `mutate()`
  recycles", "`deparse()` re-encodes non-ASCII", "`tolerance` in testthat is RELATIVE",
  "testthat's failure snapshots land in `tests/`", "Rscript reads a script as it runs",
  "`system2(stdout = TRUE)` warns on a non-zero exit", "Forked `parallel::mclapply()` workers
  segfault", "`clusterApply()` returns `NULL` for no tasks", "`c(name = x)` keeps `x`'s own
  name". The rest, about 100 headings, as index lines only.
- `code-check.md`: the index; the prose of all fourteen H3 sections under `## Mechanisms` (table
  rows, fenced blocks and evidence blocks left out); in full "An assertion that matches an
  interpolated value cannot see the claim around it" and "Documentation Staleness". The other
  standalone, security and spreadsheet headings as index lines only.
- `code-check-shell.md`, `code-check-spatial.md`: index lines only.
- The repo's `CLAUDE.md` above the conventions repo's marker.

## Round 6's findings

1. **A1** (a "yes" read off 2,000 surveys and occupancy alone): **closed** for that row. The
   script runs the harness at 10,000 surveys and holds psi, theta, p and both states; the row
   prints 52.0%, "no". **Defect inside the fix**: the first finding below (the verdict nearest
   its line is now the three-sample "yes", on a column whose Monte Carlo error the bundle does
   not keep).
2. **B1** (the research sentence with the wrong mechanism): **closed**. The bullet says the
   miss comes at the floor with two samples and with five, and a third bullet keeps the
   retraction. One clause of that bullet is the fourth finding.
3. **C1** (a sentence the merge made false): **closed**. The sentence is gone and "Neither
   table has run on the two together" says what is so (327 rows counted at HEAD; no mutation
   log later than `20261118_`).
4. **B2** (a floor misnamed for 20 of 40 sites): **closed**. The 20-of-40 kinds are gone from
   the script, and the bullet names both floors the remaining shape breaks (0.668 and 0.385,
   0.3).
5. **A2** (the script digested the tree's file): **closed**. It digests the script that is
   running (`commandArgs()`), seen: the cut-down copy wrote digest `181c5f06…` and the first
   new test failed on its bundle.
6. **A3** (tests that held less than they said): `in_rule` is recomputed and a flipped one
   fails (seen); the comment now says what `R CMD check` does not compare. **What is left is
   the third finding.**
7. **A4** (a raw md5 that moves with line endings): **closed**. The test compares
   `recovery_code_digest()`, which parses.
8. **A5** ("three ways" against a fourth in the table): **closed**. The first way is now "too
   few samples at a site", and every "no" row of Table 5 that is outside the range is one of
   it.
9. **B3** (shares rounded up at an exact half): **closed**. The bullet gives counts (305, 5,
   2,974, 1,220), each the bundle's share times 10,000.

## Mechanism

**Each sentence was written to a claim, and each guard to the number the sentence prints.** So
the guard reads a narrower set than the sentence names: the interpolated value and not the
quantifier around it (round 5's range, "each of the three", "differ only"; round 6's "three
ways", "fewer than half"), one column and not the bar (occupancy alone), the tree's file and not
the one running, a test's expectations and not its name. Every fix so far made the printed
number right and left the sentence one step wider than what holds it.

**On the Monte Carlo axis the same thing is a yes or no read off one run's mean against a fixed
line, with nothing beside it saying how far the mean is from the line in its own error.** Round
5 and round 6 each found one (500 surveys, then 2,000). The bundle keeps that error for
occupancy only, so the fix that widened `meets` to the states moved the nearest verdict onto a
column with no error to read. "One fact with two producers" explains three of the seventeen
findings and is not the mechanism; one instance of it is left on the page and is harmless (last
section).

What it implies: for every claim, the set the sentence names against the set its guard reads,
and for every verdict, its distance from the line in Monte Carlo errors. That is the table
below.

## Enumeration

Verdicts: **E** held exactly (the sentence prints its producer, and a guard or test holds the
claim); **L** held loosely (how it could become false with the guard passing is said); **N** not
held by any guard; **F** false now. "SE" is the Monte Carlo standard error: the bundle's `mcse`
for occupancy, and for a state the error my re-run of that kind gave (the bundle has none).
Lines are the Rmd's at `99f8a60`.

### (a) The article: 73 rows

| # | line | claim | producer | guard | verdict |
|---|---|---|---|---|---|
| 1 | 198-199 | "the five kinds of survey tested inside its range ... come out right on average" | `length(unique(std$design))` | 46, 118 | **L**: the count is of the recovery bundle's standard designs. Ten kinds were tested inside the range (these five and five more of the samples bundle; its sixth, 40 sites and 5 samples, is `balanced` again), and four miss. The third paragraph says so. Second finding |
| 2 | 199-202 | widest gap: occupancy of 50.0% estimated at 50.8% | `widest` (largest absolute bias of the standard rows) | 118-119 | E. 6.3 SE inside the bar; 2.0 SE clear of the next row, so another run could name another row and would print it |
| 3 | 202-203 | intervals hold the truth in 94% to 97% | `floor()` and `ceiling()` of 0.943 and 0.9655 | 118 | E |
| 4 | 205-210 | the range, all six conditions | `rule` | 86-87, 136 | E |
| 5 | 212-215 | at the floor, surveys "ran a little high and missed the bar the five kinds met" | `at_floor`, 4 kinds | 188-189 | **L**: "missed" is held for all four; "ran high" for two (183, 185). True now: +0.020 to +0.035, each at least 16 SE above zero; each misses on the site state by twice its rule or more (12 SE or more on the two I ran again) |
| 6 | 217 | "it breaks in three ways" | typed | none | **N** (a typed count of three typed bullets; right) |
| 7 | 217-221 | the checks catch every survey with one sample a site | `flag("one_sample", "sites_resampled")` | 130 (`== 1`) | E |
| 8 | 221-223 | two samples, DNA in few: 50% estimated at 62%, 27% flagged | `few$two` | 176 | E. 35 SE beyond the bar |
| 9 | 224-226 | DNA in nearly every sample: stuck in 32%; a check flags each; no interval | `flag("theta_high", "boundary: theta")` | 131 | **L**: the share is held; "reports no interval" is `fit_checked()`'s rule and no guard here reads it (the bundle's site state has `blank` 0.316, the same share) |
| 10 | 227-229 | few replicates: 50% estimated at 54%, 22% flagged | `low_psi`, `flag("low_p")` | 132, 134 | E. 5.6 SE beyond the bar |
| 11 | 231 | "The figure below shows the three estimates for each kind of survey tried" | the figure: the 8 recovery designs | 246-250 | **F**: the section this change added tries 11 more kinds, none in the figure. Second finding |
| 12 | 251-258 | Figure 1's caption: 2,000 surveys, +2 is 52% against 50%, band within 2, blue inside the range tested | `reps`, `b$bar`, `est$kind` | 247 | E (blue is the five standard designs) |
| 13 | 267-271 | Figure 1's axis, in percent, limits of 8 either side | `100 * est$bias` | 247 | E |
| 14 | 293-294 | "This article writes each of the three as a percent" | none | none | **N**; true of the render (the two decimals left in prose are `psi = 0.5`, `p = 0.6` in code font, and "0.49 or 49%") |
| 15 | 319-322 | the example: 80 sites, 3 samples, 3 replicates, 50%, 50%, 60% | typed, and the call | 346 | E |
| 16 | 350 | a 50% chance put the species at 41 of the 80 | `n_occupied` | 345 | E |
| 17 | 414-416 | "0.49 or 49%, is well above the 39% ... still below the true 50%" | `est$estimate[1]`, `mean(seen)` | 405 (`< 0.495`) | E (0.487; the one guard this change moved that reads a fit made at build time) |
| 18 | 425-427, 455, 492 | "stuck at 0% or 100%", four times | none | 761 | **L**: the check fires within 1% of either end; line 824 gives that exactly |
| 19 | 449 | it simulates 199 surveys | `formals(pk_fit_multiscale)$nsim` | read from the function | E |
| 20 | 495-496 | two assays, 80% and 40% | typed, and the call | 509 | E |
| 21 | 584-591 | "each kind of survey below was simulated 2,000 times"; "The tables show two things for each" | `reps` | 30 | **L**: true of Tables 2 and 3. Table 5 (10,000 times, no coverage) and Table 6 (200) are below too; each says its own count |
| 22 | 613-619 | the rule, as three bullets | `rule` | 86-87, 607 | E |
| 23 | 621-625 | the worked chances: 6%, 94%, 56%, 98% | `miss3`, `shows`, `one_positive`, `site5` | 604 | E |
| 24 | 627-630 | the bar: within 2, 48% to 52%, at least 90% | `b$bar` | 606, 723 | E |
| 25 | 672-676 | Table 2's headers and caption ("the average of the 2,000 estimates") | standard rows; `truth + bias` | 30, 662 | E |
| 26 | 694 | "Every row meets the bar, and none of the fits ... a failed check" | `std$meets_bar`, `std_flagged` | 682, 122 | E. Nearest row: 6.3 SE (bias), 8.3 SE (coverage 0.943) |
| 27 | 694-696 | "The surveys sit inside the range and not at its floor on site detection: [the section] has two that do" | none: neither bundle carries a design's site detection | 179 holds "two ... miss" | **N** for the first half. True now: the lowest is `long_weak` at 0.837 (computed as the rule's test does), against the guard's "at the floor", below 0.82. "Two" is the table's rows; the section's prose has four |
| 28 | 696-698 | those fits run ten of the checks, the covariate one more | `n_run`, `n_extra` | 61-66 | E |
| 29 | 727-730 | both answers "were held to the same bar on these surveys"; the fit's probability is "close" | standard rows of `b$states` | 720-722 | E as a verdict at the logged seed. **1.5 SE (bias) and 1.4 SE (calibration) inside the rule** for `long_weak`'s site state at 2,000 surveys. `research/recovery.md:883-888` says so; the article does not. Last section |
| 30 | 730-732 | the widest gap: 15.7%, 14.0%, and 14.0% held the species | `sts_widest`; `mean - calibration` | 715-717 | E |
| 31 | 733-734 | intervals hold it at 94% of a survey's sites or samples or more | `floor(100 * sts_cover)` | 722 | E |
| 32 | 804-812 | Table 3's headers and caption | hard rows, `b$flags` | 760-776, 796 | E |
| 33 | 816-819 | one sample: a true 30% comes out at 30% | `one_both` | 773 | E |
| 34 | 819 | "the fit returns the same value for both" | two averages | 773 | **L**: held on the averages, not on each fit (round 5 checked 60 fits) |
| 35 | 819-821 | `sites_resampled` fails on every such survey; "nearly every fit" fails the other | `flag()` | 130, 766 | E for "every"; **L** for "nearly every" (0.994 against the guard's 0.9) |
| 36 | 821 | detection in a replicate is still estimated well | `one_p$meets_bar` | 766 | E (13.9 SE) |
| 37 | 823-825 | flagged in 32%: below 1% or above 99% | `flag()`, `boundary_distance` | 761, 768 | E |
| 38 | 825-828 | "most of why" the interval holds the truth in only 62%; 90% among fits with no failed check | `high_theta` | 767-768 | **L** for "most of why" (0.316 of the 0.383 not covered; the guard allows the two 0.1 apart) |
| 39 | 828-829 | occupancy and detection in a replicate still meet the bar | `meets_bar` | 768 | E (10.6 and 25 SE) |
| 40 | 830-832 | shows it only 39% of the time; 50% estimated at 54% | `shows_low`, `low_psi` | 769-770 | E |
| 41 | 832-835 | flagged in 21%; a true 60% estimated at 58% | `flag()`, `low_theta$bias_rest` | 769, 775 | E |
| 42 | 845-854 | 100 sites, 30 positive; Table 4 and its caption | `stories` | 842 | **L**: the guard holds sites times share = 30; "100 sites" is typed in the prose and the caption beside the table's last row |
| 43 | 857-858 | the species at 30 sites and at all 100 fit equally well | `stories` | 842 | E |
| 44 | 862-866 | every row: 40 sites, 3 replicates, 50%, 60%, simulated 10,000 times | `samples_sites`, `shared`, `sb$built$reps` | 153, 168 | E |
| 45 | 866-869 | what the last two columns say | `in_rule`, `meets` | the script, 133-142 | E (checked against the package's own design, above) |
| 46 | 885-886 | Table 5's headers and its three columns of numbers | `mean`, `q05`, `q95`, `flagged` | 174-177, 183-185, 192, as inequalities | **L**: the guards read some cells as inequalities (four averages, the first three rows' spreads, one flagged share) and none as its value; of the 16 cells of "Nine surveys in ten" and "Fits with a failed check" they read four. No test reads these columns: a bundle with `q05`, `q95` and `flagged` overwritten passes both (planted) |
| 47 | 889-890 | Table 5's caption; "The truth is 50% in every row" | `shared$psi` | 44 | E |
| 48 | Table 5 | "Inside the range", 8 cells | `in_rule` | 171; the test recomputes it | E |
| 49 | Table 5 | 60%, 3 samples: meets, **yes** | `most$three$meets` | 172 | E as printed. **1.4 SE inside the rule** (site calibration +0.01875, error 0.00090) and 2.3 SE (site bias +0.01842, error 0.00069); occupancy 12.7 SE. First finding |
| 50 | Table 5 | 60%, 5 samples: yes | `most$five$meets` | 172 | E. Occupancy 23 SE; the site state +0.004, 23 SE or more by `balanced`'s errors |
| 51 | Table 5 | rows 1, 4, 5, 6, 8: no | `meets` | 172 | E. Each 4.8 SE or more beyond the bar on occupancy |
| 52 | Table 5 | 30%, 5 samples: no | `few$five$meets` | 172, 185 | E. The site state is 15 SE beyond its rule; occupancy is 0.09 SE inside the bar (row 60) |
| 53 | 895 | "three samples a site are the fewest that meet the bar" | `by_samples$meets` | 172 | E as printed; the margin is row 49's. About one run in six at another seed would read "no", and the guard would then stop the build. First finding |
| 54 | 895-896 | a third sample "narrows the estimates markedly", a fifth "adds little" | `q95 - q05` | 174 | **L**: the ratios are 0.64 and 0.91 against one cut of 0.8 for both, so 0.79 and 0.81 would pass. The sentence is about the 60% rows by its place only; at 30% the ratios are 0.92 and 0.54, the reverse |
| 55 | 896-897 | where few carry it, none of these surveys meets the bar | rows 5 to 8 | 172 | E |
| 56 | 897-899 | 27% of fits fail a check, "nearly every one of those" with no interval | `few$two$flagged`, `no_interval` | 176-177 | **L**: two shares of all fits (0.2682, 0.2676), not the share of flagged fits with no interval; they are the same thing only because `fit_checked()` blanks an interval a check flagged |
| 57 | 901-902 | two rows inside the range miss: two samples at 60%, five at 30% | `in_rule & !meets` | 179-180 | E |
| 58 | 903-905 | both at the floor: 81% against the rule's 80% | `site_detection` | 181-182 | E |
| 59 | 905-906 | with two samples, 53.2% against 50% | `most$two$mean` | 183 | E. 8.4 SE beyond the bar |
| 60 | 906-907 | with five, 52.0%, "at the bar's edge" | `few$five$mean`, `estimates_meet` | 185 | E, and said as what it is: +0.01989 with an error of 0.00120, **0.09 SE inside**. At another seed `estimates_meet` is a coin toss, and the guard at 185 asserts it |
| 61 | 907-909 | "what misses is the answer to 'was it here?'": 20.3% where 16.1% is right | `site_mean`, `site_truth`, `states_meet` | 185-186 | E. 15 SE beyond its rule. That the sample state does not miss is not in the bundle (re-run: +0.0013, coverage 0.952) |
| 62 | 909-910 | two samples at 35 and at 60 sites both miss the bar | `at_floor` | 188-189 | E. At 60 sites occupancy is 0.28 SE beyond the bar, a coin toss; the site state decides it, 13 to 14 SE beyond |
| 63 | 910-911 | "every survey measured there missed the bar" | `at_floor`: inside the rule, site detection below 0.82 | 188 | E over the samples bundle. "There" is a 0.02 written in the guard and not on the page; the next survey measured is `long_weak` at 0.837 (row 29) |
| 64 | 913-915 | three samples at 12 of the 40 sites | `several`, `samples_sites` | 153 | E |
| 65 | 915-917 | "runs about as high as two samples at every site, 52.8%, on 64 samples against 80" | `most$some`, `most$two` | 192 | **L**: 52.8 against 53.2, 2.0 SE apart; the guard passes anything within a point either way |
| 66 | 917-919 | the same shape at 30 of 100 sites meets the bar, at 50.8% | `larger$most` | 193 | E. 13.5 SE on occupancy, 4.3 SE on the site state's calibration (re-run) |
| 67 | 919-920 | where few carry the DNA, neither does | `few$some`, `larger$few` | 194 | E (22 SE or more) |
| 68 | 928 | when the model is right the check fails about 1 survey in 20 | `g_holds` | 771 | **L**: 9 of 200, with a guard of 0.01 to 0.1 |
| 69 | 929-935 | what the check sees, does not see, and fails | `g_p`, `g_theta`, `g_stops` | 771 | **L**: 1.00, 0.02 and 1.00 against cuts of 0.9, 0.12 and 0.9 |
| 70 | 937 | "in each of the four" | typed | none | **N** (four typed rows; right) |
| 71 | 951-957 | Table 6's caption: 200 surveys, 40 sites, 5 samples, 6 replicates, 90% and 20% in halves | `g`, `two()` | 762-765 | **L**: the numbers are held; "half the samples" and "half the sites" are the simulator's and no guard reads them (right: 100 of 200 samples, 20 of 40 sites) |
| 72 | 964-966 | "Four things" | typed | none | **N** (four typed items; right) |
| 73 | 970-972 | built on 2026-11-20, and the section's on 2026-11-20 | both bundles' `built$date` | the tests' pattern | E |

**Counts: 73 rows. Held exactly 51, held loosely 16, not held 5, false now 1.** Of the 51, four
sit near a line: rows 29 (1.5 SE), 49 and 53 (1.4 SE), 60 (0.09 SE, and the page says "at the
bar's edge"). Row 62 has a coin toss inside it that another column decides.

Whether a re-run would move any of this: with the script's seed, no. The four kinds I ran again
are the bundle's rows bit for bit, in one process. At another seed, rows 49 and 53 would read
"no" about one time in six, and rows 52, 60 and 62 would trade which column misses with no
change to "no".

### (b) `research/recovery.md`: 25 rows

| # | line | value or claim | source | rounded | true |
|---|---|---|---|---|---|
| 1 | 967-969 | floors approached: 39 and 40 sites, theta 0.15, site detection 0.84, in one design of 60 sites | the designs' facts; 0.8372 computed as the test computes it | yes | yes |
| 2 | 969-970 | designs with 39 and 40 sites: site detection 0.97 or more | 0.9744, 0.9838, 0.9856 | yes | yes |
| 3 | 972-974 | measured 2026-11-20, 10,000 surveys each, log `_03_`, the bundle | bundle `built` | n/a | yes |
| 4 | 974-977 | four surveys at 0.808 against 0.8; 3 replicates, psi 0.5, p 0.6; 35, 40, 60 sites; five samples at 40 | 0.807805, 0.807581 | yes | yes |
| 5 | 977-978 | none meets what a standard design is held to | `meets` | n/a | yes, each on the site state by twice its rule or more |
| 6 | 978-979 | psi +0.035, +0.032, +0.020, +0.020; errors 0.0015, 0.0014, 0.0011, 0.0012 | 0.03538, 0.03184, 0.02031, 0.01989; 0.00152, 0.00141, 0.00111, 0.00120 | yes | yes; **at three decimals the two +0.020 look the same, and one is outside the bar and one inside** |
| 7 | 979-980 | site state +0.069, +0.060, +0.040, +0.041 against 0.02 | 0.06864, 0.05977, 0.04021, 0.04123 | yes | yes |
| 8 | 980-982 | three samples, 0.916, "meet it: psi +0.008, the site state +0.018" | 0.915742, 0.00835, 0.01842 | yes | yes at this seed; **the nearer number, the calibration +0.019, is not given, nor that it is 1.4 SE inside**. First finding |
| 9 | 982-983 | the floor is below where the bar holds at these sizes, with two samples and with five | rows 5 to 7 | n/a | yes |
| 10 | 984 | no recovery design is such a survey, so no logged run refused | row 2; `long_weak` at 0.837 | n/a | yes |
| 11 | 985-986 | the article claims the kinds of survey tested, not the range | Rmd 198, 212-215 | n/a | yes |
| 12 | 986-987 | psi 0.5 in every design; none near the high end of theta or the floors on sample detection and sites sampled twice | theta at most 0.75 on a standard design; sample detection 0.90 or more; 0.92 or more sampled twice | n/a | yes |
| 13 | 988-989 | three samples at 12 of 40 sites and at 30 of 100 | the script's `kinds` | n/a | yes |
| 14 | 989-990 | outside the rule on site detection (0.668, 0.385) and on sites sampled twice (0.3) | 0.667843, 0.384958, 0.3 | yes | yes |
| 15 | 991-992 | theta 0.6: +0.028 at 40, which misses; +0.008 at 100, which meets it with both states | 0.02757, 0.00761 | yes | yes; 4.8 SE beyond, and 4.3 SE inside on the site state |
| 16 | 992 | 305 and 5 of the 10,000 fits fail a check | 0.0305, 0.0005 | exact | yes |
| 17 | 992-993 | theta 0.3: +0.118 and +0.070; 2,974 and 1,220 | 0.11757, 0.06986; 0.2974, 0.1220 | yes | yes |
| 18 | 994-996 | the first two logs: occupancy alone, 2,000 surveys for the kinds with theta 0.3 | logs 1 and 2 | n/a | yes (the three mixed kinds with theta 0.6 had 2,000 too) |
| 19 | 996-997 | five samples inside the bar there: +0.014, error 0.0027 | 0.514, 0.002726 | yes | yes |
| 20 | 997-998 | "this file said for a few hours" | `94e3e71` at 00:54:57Z to `99f8a60` at 02:23:27Z | n/a | **no: 1 hour 28 minutes.** Fourth finding |
| 21 | 998-999 | at 10,000 surveys, with the states held, it comes with both; round 6 found it | rows 6 and 7 | n/a | yes |
| 22 | 495-496 | #35 merged into #11's branch "on 2026-11-19" (`8def7c9`) | committed 2026-11-19T17:13:42-07:00 | n/a | the local date; **2026-11-20T00:13Z** in the zone of the file's other dates for that evening ("Measured ... on 2026-11-20" is 02:06Z, two hours later, and reads as the next day). Fourth finding |
| 23 | 496 | the script then holds 327 rows | 327 `id =` at HEAD | exact | yes |
| 24 | 496-497 | `R/recovery.R` and the tests have #35's changes; the samples tests are new | round 6, C | n/a | yes |
| 25 | 495, 497-498 | neither table has run on the two together | logs: nothing after `20261118_recovery_mutate_*` | n/a | yes |

**Counts: 25 rows. True and rightly rounded 23 (three with a note: 6, 8, 18); false 1 (row 20);
a date in another zone 1 (row 22).**

### (c) The two new tests: 16 expectations

"Passes" names one wrong bundle or script each would still pass. Six were planted in the copy
and run; the controls behaved (the committed bundle: 2 and 14 pass; a meeting kind given a psi
bias of 0.03: 1 fails; `in_rule` flipped: 1 fails; the digest replaced: 1 fails; the cut-down
copy's bundle: 1 fails in each test).

| # | line | holds | still passes |
|---|---|---|---|
| 1 | 155 | a file is there | any file |
| 2 | 161 | the bundle's digest is of the model's sources and the script as they are, in a source tree under the R that built it | a bundle whose numbers are not that run's: the digest is a string in it. Planted: five samples with theta 0.3 given the first log's +0.014 and a "yes", passes both tests. Skips under `R CMD check` and under another R |
| 3 | 168 | `commit` is 40 hex digits | any commit |
| 4 | 169 | `date` starts like a date | any date |
| 5 | 170 | the machine has the five names | five `NA`, or a host's name in a field (the recovery bundles' test also holds `platform` and `os`; this one does not) |
| 6 | 173 | the bundle's rule is the package's | exact |
| 7 | 174 | the bundle's bar is the package's | exact |
| 8 | 177 | at least one kind | one kind (the article would then stop at `kind()`) |
| 9 | 178 | no `NA` in the table | n/a |
| 10 | 179 | each `n` is 10,000 or more | `n` is what the bundle says |
| 11 | 180 | no errors | as 10 |
| 12 | 186 | `in_rule` follows from the rule and the kind's stored `site_detection` and `resampled` | **planted: two samples with theta 0.6 given a site detection of 0.79 and "outside the rule" passes.** A script with a wrong formula for site detection passes. Both columns follow from `sites`, `samples`, `several`, `theta` and `facts`, which are in the bundle |
| 13 | 190 | a kind that meets has five numbers inside: psi's bias and coverage, the site state's bias and calibration, the sample state's bias | **planted: every kind that meets marked as not meeting passes.** A script that holds occupancy alone in `estimates_meet` (round 6's A1, restored) writes today's bundle unchanged, since theta and p miss on no kind where psi meets. theta, p and the states' coverage are not in the bundle |
| 14 | 191 | `meets` is the bundle's `estimates_meet` and `states_meet` | the bundle's own three columns |
| 15 | 192 | `mean` less psi is `bias` | both changed together (planted, in 2) |
| 16 | 195 | some kind is inside the rule and does not meet | every `meets` false |

**Counts: 16 expectations. Two hold the bundle to the package (6, 7); one to the code, where it
runs (2); thirteen to itself.** No expectation reads `flagged`, `no_interval`, `q05`, `q95`,
`total`, `site_mean`, `site_truth` or `mcse` (planted: the first four overwritten, both pass).

## Findings

- **[severity: fragile]** `vignettes/multiscale.Rmd:895` ("three samples a site are the fewest
  that meet the bar"), `:172`, Table 5's row "60%, 3: 50.8%, yes", and
  `research/recovery.md:980-982` ("meet it: psi +0.008, the site state +0.018") — the "yes" the
  section's first sentence stands on is 1.4 Monte Carlo errors inside its line, and nothing on
  the page or in the bundle can say so. What decides it is the site state's calibration:
  +0.01875 against 0.02. Its error is 0.00090, which the bundle does not carry
  (`data-raw/multiscale_samples.R:134-136` keeps `mcse` for occupancy and four state numbers
  with none); I have it from running that kind again, where the row came back `identical()` to
  the bundle's. The site state's bias is +0.01842 (0.00069), 2.3 errors inside. If the truth is
  what was measured, a run at another seed reads over the line about one time in six, and the
  guard at line 172 then stops the build. This is round 6's A1 one column over: there a "yes"
  2.1 errors inside at 2,000 surveys was on the line at 10,000. Three things make it worth
  saying and not only knowing:
  - The research file gives the bias (+0.018) and not the calibration (+0.019), which is the
    nearer of the two.
  - The same file handles the same condition for `long_weak` by stating it ("inside the rule at
    the logged seed by about one and a half standard errors ... A run at another seed may read
    it over", lines 883-888). The three-sample survey has no such sentence.
  - In the same bullet, "+0.020 and +0.020" (line 979) are 0.0203 and 0.0199: one outside the
    bar and one inside. The verdict there does not depend on it (the site state misses by twice
    its rule), and the article says "at the bar's edge" of the second; the research line
    prints two numbers that differ in what they mean as one.

  The bundle would need the states' `mcse` and `calibration_mcse`, which the harness already
  returns, before either page could say how near.
  - **Inside a previous fix?** yes (round 6's A1: `meets` was widened to the states, whose
    error the bundle does not keep)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** `vignettes/multiscale.Rmd:231` — "The figure below shows the three
  estimates for each kind of survey tried." It did before this change. The section the change
  added tries 12 kinds, and the 11 that are not among the figure's eight are not in it. The
  figure's blue points are captioned "surveys inside the range tested" and every one sits in
  the shaded band, while Table 5 on the same page has two surveys inside the range that do not
  (53.2% would be a point at +3.2). `:198` is the same slip in a smaller way: "the five kinds of
  survey tested inside its range" counts the recovery bundle's standard designs
  (`length(unique(std$design))`), and ten kinds were tested inside the range, four of which
  miss. The third paragraph of the Answer does say the floor misses, so nothing is hidden; the
  first sentence and the figure's lead-in are wider than what they read.
  - **Inside a previous fix?** no (sentences the new section made too wide)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `tests/testthat/test-recovery-bundle.R:164, 183-191` — the second
  test is named "holds each kind of survey to the rule and the bar", and what it holds is in
  table (c): `in_rule` against two stored columns that are themselves derived, and `meets` in
  one direction over five of the numbers it rests on. Seen in the copy: a bundle with every
  meeting kind marked "no" passes; one with the two-sample surveys given a site detection of
  0.79 and put outside the rule passes; one with `flagged`, `no_interval`, `q05` and `q95`
  overwritten passes. The article's own guards stop the first two (lines 171-172). Nothing
  stops the third: Table 5's "Nine surveys in ten estimate" and "Fits with a failed check" are
  16 printed cells, of which the article's guards read four, as inequalities, and no test reads
  any. Restoring half of round 6's A1 (occupancy alone in
  `estimates_meet`) changes no number in today's bundle, so no test of the bundle could notice
  it; the other halves are held (2,000 surveys fails line 179; the states dropped fails lines
  190 and 191). The cheap parts: recompute `site_detection` and `resampled` from the kind's
  shape and `facts`, which are in the bundle, and compare the committed log with the bundle
  (they agree today, line for line; no test says so).
  - **Inside a previous fix?** yes (round 6's A3: the two things it named are fixed, and the
    test's name and the rest of its reach are as they were)
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: bug]** `research/recovery.md:997` and `:495` — two small statements of time.
  "this file said for a few hours" that the miss came with two samples only: the sentence was
  committed at 00:54:57Z (`94e3e71`) and removed at 02:23:27Z (`99f8a60`), 1 hour 28 minutes.
  And "#35 was merged into #11's branch on 2026-11-19" is the local date of `8def7c9`
  (17:13 -07:00); it is 2026-11-20T00:13Z, and the file's other dates for that evening are UTC
  ("Measured with peek's code on 2026-11-20" is a run that started 02:06Z), so the merge reads
  as a day before a measurement made two hours after it.
  - **Inside a previous fix?** yes (both sentences were written by round 6's fixes for B1 and
    C1)
  - **Rule:** none

## Checked and found to hold

**`data-raw/multiscale_samples.R` as it stands.**

- **The design is the package's, in substance.** Its simulate, fit, targets and states are
  `plain()`'s in `R/recovery-multiscale.R` with `states_multiscale`, and the control above shows
  it: the same survey as `balanced` gives the recovery bundle's `balanced` rows exactly.
- **`meets` is what the logged run holds a standard design to**: every row of the summary
  through `recovery_meets_bar()`, no fit in error (`recovery_refused()`), and every row of
  `states` through `recovery_states_meet()` (`data-raw/recovery_run.R:116-135`). The live test
  holds a standard design to two things more (a failed check on at most 5% of fits, an interval
  missing at at most 1% of units; `tests/testthat/test-recovery-multiscale.R:166, 188`). The
  three kinds that meet are at 0, 0 and 0.0005 on both, so no verdict turns on it.
- **Workers change no number.** Each kind is one `recovery_run()` call that sets its own seed:
  12 kinds at 24 surveys on 12 workers are `identical()` to the same in one process, and four
  kinds at 10,000 in one process are the bundle's rows.
- **`peek::` on a worker is the source tree.** This machine has a `peek` installed in the
  default library; after the worker's `load_all()`, `peek::pk_fit_multiscale` is the function of
  the namespace at the copy's path (checked on a worker). It rests on the `clusterCall()` that
  loads; nothing in `run_kind()` asserts the path.
- **The digest is what the first new test recomputes**: `recovery_code_digest("multiscale", root,
  script = <the tree's script>)`, the model's sources with the script in the logged-run
  script's slot. The committed bundle passes; the cut-down copy's fails.
- The bundle's commit is `346f04d`, three commits of prose, tests and logs behind HEAD
  (`git diff 346f04d..99f8a60 --stat`: nothing under `R/` and not the script), and the digest
  test passes at HEAD.

**Platform.** No guard that reads either bundle can move: each compares stored numbers. I found
none that can among the lines this change touched but one, `est$estimate[1] < 0.495` (line 405),
which reads a fit made at build time and sits at 0.487. Nothing the two new tests do depends on
the platform beyond what the two older digest tests already do (they deparse under the R that
built the bundle, and skip otherwise). No duplicate chunk label (29 chunks). Public text: the
article and the shipped bundle name no client, project, private repo, course or instructor, and
the bundle's machine has no host name.

## For the caller, not findings

- **`long_weak` at 10,000 surveys (seed 7, the package's design, 237 s):** site state bias
  +0.0188 (error 0.0008), calibration +0.0189 (0.0010): 1.5 and 1.1 errors inside the rule.
  The logged 2,000 gave +0.0175 (0.0017) and +0.0171 (0.0021). Pooled as independent, +0.0186
  (0.0007) and +0.0186 (0.0009). So it is inside, and near: at 2,000 surveys and another seed
  the logged run would refuse to write about one time in four. The research file already says
  it may; this is the larger number for it. It also fits the section's story: the site state's
  gap is +0.004 at a site detection of 0.98, +0.018 at 0.92, +0.019 at 0.84 and +0.040 or more
  at 0.81.
- **One survey is on the page twice.** Table 2's "A balanced survey: 40 sites, 5 samples, 3
  replicates" (50.3%, 2,000 surveys, seed 20261115) and Table 5's "60%, 5 samples" (50.1%,
  10,000 surveys, seed 20261120) are the same survey from two runs. They agree within one
  error (0.0019 apart, error of the difference 0.0020). It is the "two producers" shape and an
  independent check at once; the page does not say they are one.
- All 12 kinds share one seed. Kinds of one shape (40 sites and 2 samples with theta 0.6 and
  0.3, and so on) then draw the same occupied sites, so the 60% and 30% blocks of Table 5 are
  not independent runs. The four surveys at the floor include no such pair.
- Line 183's `most$two$mean - shared$psi > abs(widest$bias)` held "a wider gap than any survey
  in the table", a sentence that is gone.
- `data-raw/logs/multiscale_samples/README.md`: "one kind of survey inside the bar that 10,000
  surveys and the site state put outside it". At 10,000 surveys occupancy is still inside
  (+0.0199); the site state alone puts the survey outside.
- `CLAUDE.md` ("Re-run the script after any change to those files") names the logged run
  only. A change to a multi-scale source now also wants `data-raw/multiscale_samples.R` again,
  15 minutes; the first new test's comment says so, and that is the only place.
- The probes used this machine's CPU from 02:26Z to 02:38Z (five one-core runs of two to four
  minutes, some at once, and one 12-worker run of 4 seconds). A time measured in that window
  is not a clean one.
- Not done: the script at its full size, `data-raw/recovery_run.R`, the other recovery test
  files, `R CMD build` or `check`, `lintr`.
