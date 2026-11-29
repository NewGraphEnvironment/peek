## Checklist read

Round 5 of `/code-check branch` on `14-richness-and-coverage-that-show-they-rec`, and narrow:
`git diff eca0dd1..HEAD` at `9afbc31`, read whole (61,456 bytes) with the brief in full,
`review-enumeration.md`, round 4's findings, and the parts of `task_plan.md`, `findings.md`
and `progress.md` the new section cites. Read by a reviewer with no prior context. Everything
run was run in a detached worktree of `9afbc31` under `/tmp` (R 4.5.2, iNEXT 3.0.2, Python
3.9.6, Apple M1 Max), with planted defects in copies of the article and in a second detached
worktree; both worktrees are removed and `git worktree list` shows neither. Nothing in this
checkout was edited or run but this file.

- `code-check-python.md`: in full (9 headings). The diff changes one string in a dictionary
  of `data-raw/dependencies_tables.py`; nothing applies.
- `code-check-r.md` (130 headings): 6 read, 124 not read. Read: "Read-back shape must match
  write-back shape"; "Moving prose into a code chunk hides it from tools that scan the
  document"; "A `data-raw/` script must load the source tree, not the installed package";
  "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it
  looks"; "A duplicate knitr chunk label fails the build, and reading the diff will not find
  it"; "Rscript reads a script as it runs, so never edit a script while a run of it is in
  flight".
- `code-check-shell.md` (73 headings): none read. The diff holds no shell.
- `code-check-spatial.md` (96 headings): none read. The diff uses no spatial tool.
- `code-check.md` (38 headings): 16 read, 22 not read. The prose of all 14 under
  `## Mechanisms` (table rows skipped), and in full "Documentation Staleness" and "An
  assertion that matches an interpolated value cannot see the claim around it". None of
  `## Security` or `## Spreadsheets and PDFs`.

## Findings

Eight, none a wrong number from a fit, a script or a table. One is a guard round 4's fix
added that stops the article's build on about one seed in four. The other seven are typed
sentences: two say more than the code or the bundle holds, two are siblings of sentences
round 4's fixes corrected elsewhere, one is a count, and two are a bound and a quantifier.
The two scripts reproduce their files byte for byte, the article's guard turns red on five
planted defects, and all 11 rows of `review-enumeration.md` reproduce.

- **[severity: fragile]** `vignettes/richness.Rmd:687-691` — inside round 4's fix. To keep
  the 15-unit design out of the sentence, the fix added a guard that says why it is left out:
  `gap_few$mcse > abs(gap_few$bias)`, "at 15 units the gap is smaller than its error". At the
  logged seed it holds by half an error (gap 0.076 points, error 0.152). It is a draw, not a
  property of the design: a mean gap with no bias is under its own Monte Carlo error in about
  two seeds of three. The same design from 24 seeds, 2,000 surveys each, with the simulator
  and the fit of `9afbc31` (`richness_survey(camera, n_site = 15)`, the estimate less
  `attr(y, "truth")$coverage`; seeds 1 to 8 give round 4's table to the digit):

  ```
  seed  gap, points  error, points  |gap| / error  guard holds
     3    -0.1684       0.1556         1.08          no
    12    -0.1647       0.1543         1.07          no
    17    +0.2741       0.1523         1.80          no
    19    -0.4732       0.1527         3.10          no
    20    -0.1639       0.1541         1.06          no
    23    -0.2697       0.1555         1.73          no
  the other 18 hold; at seeds 4 and 9 the gap is 0.99 of its error
  seeds at which the guard stops the build: 6 of 24
  ```

  Each design is drawn from the run's seed on its own (`recovery_run()` sets it), so the
  draw moves when the simulator's draws, the spread or the seed change. The bundle is then
  rebuilt, the logged run passes, and the article stops at `theirs-guards` about one time in
  four, for a reason that is not the change.
  It is round 4's first finding again one line down: that one was a guard 0.8 of an error from
  what it measured, this one is 0.5. What does hold at every one of the 24 seeds is the error
  itself: twice it is 0.30 to 0.32 points, so the gap with two errors (0.32 to 0.78) is above
  both the 0.2 the page prints and the guard's own 0.3.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/recovery.md:1589-1591` — "Sample coverage is
  `iNEXT::estimateD()` at the units surveyed with no resamples:
  `1 - (Q1 / U) * (T - 1) Q1 / ((T - 1) Q1 + 2 Q2)`". That is the note to table 2 of Chao et
  al. (2014), word for word (read here in the group library's full text), and it is what a
  fit reports where a species is detected in exactly two units, or none in exactly one. Where
  none is detected in exactly two and one or more in exactly one, iNEXT (`iNEXT:::Chat.Sam`)
  puts equation 22's count of unseen species into the formula, and the fit reports another
  number: `1 - (Q1 / U) * (T - 1)(Q1 - 1) / ((T - 1)(Q1 - 1) + 2)`, and 1 where `Q1` is 1.
  The test file writes both forms (`coverage_by_hand()`, `:38-47`); the sentence writes one.
  Measured on 2,000 surveys a design, the fit's coverage less the formula as written:

  ```
  spread     units  share of fits where they differ  largest difference
  camera       600        0.0250                        0.0007
  camera     1,000        0.0685                        0.0004
  camera     2,000        0.1635                        0.0002
  camera        60        0.1610                        0.0080
  camera        15        0.1835                        0.0333
  many_rare     60        0.4675                        0.0093
  even          60        0                             0
  in every other fit the two agree to 1e-16
  ```

  The paragraph above it gives richness all three of its forms with the condition on each;
  this one gives coverage one form for every survey. No sibling carries the formula (the help
  page and the article name the estimator and give none; `findings.md:138-139` has the same
  single line).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:1634-1635` — "**iNEXT's interval for richness
  holds the truth too seldom, and least at the sizes in the middle.**" The sibling of the
  sentence round 4's fix took out of the article ("That is commonest at the sizes in the
  middle", `review-enumeration.md` row 4, `richness.Rmd:660` before the fix). The numbers in
  the same bullet and the table under it: 0.861 at 60 units, 0.895, 0.898, 0.913, 0.880,
  0.825 at 600, 0.611 at 1,000 and 0.747 at 2,000. Least at the second largest of eight
  sizes and next at the largest; its best is in the middle, at 250. On the other three
  spreads it is least at 60 units (`camera_62`), at 2,000 (`many_rare`) and at 150 (`even`).
  The sentence breaks across two lines in the file ("in the / middle"), so a `grep` for
  "sizes in the middle" finds it in no file: this round's first search passed it that way,
  and it was found by folding line breaks before searching. The author's list of sibling
  searches (`review-enumeration.md:28-30`) has no phrase for this sentence.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/recovery.md:1891-1894` — "Richness added 70 rows: 67 on
  its simulator, the fit's wrapping and its interval, the sample check, the range rule, the
  spreads, the rule and the designs, and 3 on what it added to every model's code (the bar
  for an estimate with no interval, a scale the bar does not know, and the version a wrapped
  package is asked for)". 70 is right (536 rows now, 466 at the merge-base, none removed).
  The split is not. The three things in the brackets are four rows: `point-held-to-coverage`
  and `point-any-bias` (the bar for an estimate with no interval), `scale-unknown`, and
  `backend-version-unasked`. So 66 and 4 by the sentence's own list, which is also the split
  by id (66 begin `rich-`); by file it is 65 and 5, since `rich-no-gof` edits `R/recovery.R`.
  The 67 is the first by-id run's count, which was 66 new rows and the one earlier row
  repaired (`progress.md:52-53`, the commit `93a36af` is titled "66 defects"), and three of
  those 66 are among the four.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `R/pk_fit_richness.R:183-185` and
  `tests/testthat/test-pk_fit_richness.R:150` — round 4's fix took "The lower end is iNEXT's
  only where its estimate adds no species to those observed" out of the help page because it
  is false (`review-enumeration.md` row 7: 30 species each in 2 of 50 units gives an estimate
  of 30 and an interval from 31.34; run here, the same). The same file keeps it 145 lines
  down, in the comment that gives the reason for the lower end: "where it adds none, its
  lower end is the species observed, as here", and the test file keeps "where iNEXT adds no
  species its own lower end is the species observed, as the fit's is" over an expectation
  that holds for the one survey it is run on. Round 3's table had both as "holds in every
  survey measured, not in general ... No public sentence says it this way"; the public
  sentence was then judged false and removed, and these two were not carried. No behaviour
  rests on either: the fit's lower end is `ChaoRichness()`'s `Observed` in every branch
  (3,000 of 3,000 surveys here).
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `research/recovery.md:1645` — "by up to 11 Monte Carlo errors". In
  the committed range run it is 11.5, at 1,000 units (`off / off_mcse` over 150 to 1,000
  units: 3.2, 3.7, 8.1, 10.8, 11.5). 11 is the exploratory run's figure
  (`findings.md:266`), left as it was when the logged run came back. `CLAUDE.md:326`, added
  by this diff, says "A bound printed in prose is rounded up at the precision printed".
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/recovery.md:1859` — "88% of fits fail the coverage check,
  the one design where it fails often". It fails in 0.44 of fits at 15 units (`few_units`),
  which the same section says twice (`:1837`, and `:1884-1885`: "which is at 15 units and
  under equal detection"). The article has the sentence that holds: "The check fails this
  often in no other kind of survey here" (`richness.Rmd:804`), with a guard on it (`:743`).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/dependencies.md:32-33` — "its estimate of sample coverage
  sits within 0.001 of the surveys' own", with no survey named in the clause. It holds on the
  camera spread at one visit a site (the largest mean gap is 0.0008, at 15 units, and 0.0004
  from 60), which is where 0.001 was sized (`richness.Rmd:584`, `max(cam$gap) < 0.001`). On
  the other surveys of the same logged run and range run the mean gap is 0.0012 (`many_rare`,
  60 units), 0.0013 (equal detection at 100 units, a cell that is inside), 0.0016 and 0.013
  (repeat visits) and 0.006 (equal detection at 60 units); `recovery.md:1855` calls the 0.013
  "its largest miss".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## 1. Every sentence of the new section that states a number, a quantifier or what a test or script does

Line numbers are of `research/recovery.md` at `9afbc31`. "The CSVs" are `research/recovery.csv`,
`recovery_flags.csv`, `recovery_designs.csv`, `recovery_range.csv` and
`recovery_range_theirs.csv`; "the bundles" are `inst/vignette-data/recovery_richness.rds` and
`range_richness.rds`, read with `readRDS()` for the unrounded numbers. Rows 1 to 5 and 90 are
the header lines and the two bullets outside the section. 90 rows: 79 hold (five of them with a
qualifier in the cell: 16, 18, 40, 85, 88), 5 do not hold as worded (19, 32, 38, 80, 83), 4
hold loosely or in part (25, 27, 46, 87), and 2 have nothing to be checked against (43, a
decision recorded in no other file, and 89, a promise).

| # | line | what it says | holds | evidence |
|---|---|---|---|---|
| 1 | 9 | all five made on 2026-11-23 at `050c61d` on the same machine; the four earlier models' rows identical in every column they had; richness's added | holds | all nine bundles' `built`: `050c61d`, Apple M4 Max, 2026-11-23. `git diff eca0dd1..HEAD` on the three CSVs of rows: 130 lines added, every one `"richness"`, none removed or changed. `050c61d` is an ancestor of HEAD; the code digest holds at HEAD (bundle tests: 24 tests, 432 expectations, none failed or skipped) |
| 2 | 13 | #59 is the step from records to the matrix | holds | `gh issue view 59`: "The species by units matrix from records, for richness", open |
| 3 | 24 | `data-raw/richness_range.R` writes `recovery_range.csv` and `recovery_range_theirs.csv` | holds | the script, and its last log's "wrote" lines |
| 4 | 26-29 | the logs named; the five models inside the bar on every standard design | holds | `*_richness.txt` and `richness_range/` exist; `recovery.csv`: 50 standard rows (17, 17, 6, 4, 6), `meets_bar` TRUE and `errors` 0 in each |
| 5 | 65-69 | a count is held to bias over truth, 5%, with the same coverage; a `"point"` to its bias alone, with "no interval" in a table | holds | `recovery_meets_bar()`, `recovery_bar_count` 0.05; the designs table prints "no interval" |
| 6 | 1546-1549 | what the fit estimates; sample coverage as a share of expected detections | holds | `pk_sim_richness()`'s truth: `sum(expected[detected]) / sum(expected)` |
| 7 | 1551 | both computed by iNEXT (3.0.2); the second fit peek wraps, after occupancy | holds | `richness_core()`: `ChaoRichness()`, `estimateD()`; `built$inext` 3.0.2; `check_backend()` is called by two fits |
| 8 | 1552-1555 | `loglik` and `aic` `NA`; convergence rows and goodness of fit not run; no boundary row; `predict()` says nothing to predict | holds | a fit run here: `NA`, `NA`; six rows, `optimiser`, `hessian`, `standard_errors` and `gof` "not run" with a reason each, no boundary row; `predict()`: "has no parameter with a design, so there is nothing to predict" |
| 9 | 1558-1561 | decided at the gate: the truth, the second count, #59, the books' review its own issue | holds | issue body, decisions 6, 8 and 17 (17 is listed there as decided in the plan, as mechanism) |
| 10 | 1561-1564 | decided by question after a prototype: the interval from the species observed, a count's bar, coverage with no interval | holds | decisions 19 and 20 |
| 11 | 1564-1565 | the range decided by a rule approved before its run | holds | issue body, "approved before its run"; the first log starts 14:39Z at `28c52ed` |
| 12 | 1565-1568 | the gate's first bar for a lower bound; no lower bound from about 150 units; withdrawn | holds | decisions 7 and 19; `findings.md:266` |
| 13 | 1572-1576 | the estimate's three forms and their conditions | holds | iNEXT 3.0.2's source; the fit's tests work each by hand |
| 14 | 1576-1578 | Chao (1987) equation 8; Colwell et al. (2012) equations 21 and 22 | holds | read here in the group library's full text: (8) `N = S + f1^2 / (2 f2)`; (21) for `Q2 > 0`, (22) for `Q2 = 0` |
| 15 | 1578-1581 | derived as a lower bound, for many occasions and small probabilities; the quotation | holds | the paper: "a lower bound ... of the population size"; "t is 'large' and the p are 'small'"; "If (f3, f4, ...) carry nonnegligible information, our estimator can be regarded only as a lower bound of the population size" |
| 16 | 1581-1583 | the standard error is Chao's variance with the units' factor through its terms; iNEXT rounds to 3 decimals | holds, of the first form | source: `f2 * (k r^2 / 2 + k^2 r^3 + k^2 r^4 / 4)`; the paper's: `f2 [r^4 / 4 + r^3 + r^2 / 2]`; `round(out[-1], 3)` |
| 17 | 1583-1586 | where the estimate adds no species iNEXT uses another variance and a normal interval, which no paper read gives, as none gives the second form's variance | holds | the source's third branch; no such interval and no variance of the second form in the full text of Chao (1987), Colwell et al. (2012) or Chao et al. (2014), searched here; the other two papers were not opened this round |
| 18 | 1586-1587 | "that variance can come out below zero, and a fit then reports the estimate with no standard error or interval" | holds, of the third branch's variance | 4 species each in both of 2 units: `ChaoRichness()` gives `NaN`, the fit gives 4 with `NA`, `NA`, `NA`. As the sentence now stands "that variance" follows "the variance of its second form" (the clause round 4's fix put in): the second form's was below zero in none of 2,655 cells (T 2 to 3,000, Q1 2 to 60, 0 to 60 other species) |
| 19 | 1589-1591 | coverage is `estimateD()`'s at the units surveyed: the one formula; Chao et al. (2014), the note to table 2 | **does not hold** where none is in exactly two units and one or more in exactly one | finding 2. The note is quoted exactly |
| 20 | 1591-1592 | `DataInfo()` gives the same number at 4 decimals, and `Q1` and `Q2` | holds | 500 surveys of four spreads and five sizes: `round(estimate, 4)` equal to `DataInfo()$SC` in each, `once` and `twice` equal |
| 21 | 1596-1598 | by hand: the estimate in three forms and the coverage from the papers' formulas; the first form's standard error and upper end from Chao's variance | holds | test file `:19-47`, `:113-124`, `:193-201`. With none in exactly two units the coverage by hand is the note's formula with equation 22's count in it, as the test's comment says |
| 22 | 1598-1600 | the second form's variance and the third's standard error and upper end from iNEXT's source | holds | test file `:27-30`, `:49-58` |
| 23 | 1600-1602 | each to a relative 1e-4 (1e-3 for two standard errors), 1e-12 for coverage | holds | test file `:121-123`, `:137-139`, `:156-157`, `:190`, `:197-199`; edition 3 |
| 24 | 1603-1604 | iNEXT's numbers number for number; coverage `DataInfo()`'s at 4 decimals | holds | test file `:165-192`, `expect_identical()` on seeds 3 to 6; 13 tests, 170 expectations pass here |
| 25 | 1606-1607 | five papers read, the parts on sampling units of four | holds, loosely | `findings.md:108-113`: Chao and Jost (2012) was read for the coverage estimator on abundance data, Hsieh et al. (2016) for what each function returns |
| 26 | 1607-1611 | Chao et al. (2009) not read; appendices G and H not read | holds | `findings.md:111`, `:114`; the paper puts the bootstrap in appendix G and incidence data in H |
| 27 | 1611-1613 | no paper gives a floor; the two limits are ours, written at the gate | holds, loosely | `richness_floor`; Chao (1987) recommends "at least 5" samples, a floor on occasions only. The second limit in this form is decision 27's, after the range run, as the next sentence says |
| 28 | 1613-1617 | two rows at first; both failing in every survey of 600 units and more with equal detection, each estimated exactly; the check now fails only on the second form | holds | the first log: `even` at 600, 1,000 and 2,000 units has `flag_seen_once` 1.0000, `flag_seen_twice` 1.0000, mean 30.0000, error 0.0000; `diag_sample.pk_richness`: `twice >= 1 \|\| once < 2` |
| 29 | 1619-1623 | what the simulator draws; one visit a site gives independent units, each species in `psi * p` of them; several visits do not | holds | `pk_sim_richness()` |
| 30 | 1623-1625 | the truth's three parts | holds | `attr(y, "truth")`: `richness`, `richness_sites`, `coverage` |
| 31 | 1629-1632 | a prototype before any test, 1,000 surveys a design; three things, each measured again by the kept script | holds | `findings.md:190-193` (six designs; the sentence names three); `cover_inext` and `bias` in the range CSV, `holds_own` in the second |
| 32 | 1634-1635 | iNEXT's interval holds the truth least at the sizes in the middle | **does not hold** | finding 3 |
| 33 | 1635-1638 | three branches; in two the lower end is above the count observed; a survey that found every species gets an interval wholly above the truth | holds | source; of 3,000 surveys (four spreads, eight sizes) 2,407 had an estimate that adds species, and iNEXT's lower end was above the species observed in all 2,407. To iNEXT's 3 decimals it can print the species observed (one species once and 25 twice of 600 units: 30.02 from 30, run here), round 3's row |
| 34 | 1638-1641 | the third branch: the species observed, a short normal interval cut off below at the species observed | holds | source, `max(D, ...)`; 593 of 593 at the species observed; 30 species each in 2 of 50 units: 30, from 31.34 |
| 35 | 1641-1642 | 0.861 at 60 units, 0.913 at 250, 0.825 at 600, 0.611 at 1,000, 0.747 at 2,000 | holds | `cover_inext`: 0.8605, 0.913, 0.825, 0.6105, 0.7465, as the table prints them |
| 36 | 1642-1643 | at 2,000 three fits in four are in the third branch | holds | 2,000 surveys drawn here: 0.739 (0.132 at 1,000 units, 0.032 at 600) |
| 37 | 1644-1646 | no lower bound from about 150 units: 2 to 4% above the truth from 150 to 1,000 | holds | camera cells: +2.7, +2.4, +4.2, +3.8, +2.2% |
| 38 | 1645 | "by up to 11 Monte Carlo errors" | **does not hold** at the precision printed | finding 6: 11.5 |
| 39 | 1647-1649 | iNEXT's interval for coverage is the estimate plus and minus a normal quantile times the bootstrap spread | holds | `findings.md:155-158` on `iNEXT.Sam()`; the source was not read again this round |
| 40 | 1649-1651 | the estimate less the survey's own coverage spreads half as far again (0.020 against 0.014, in the prototype) | holds, as the prototype's | `findings.md:239-242`; 0.020 / 0.014 is 1.43. The kept script measures how often the interval holds, not the two spreads |
| 41 | 1653-1656 | the owner's two decisions; a `"point"` | holds | decisions 19, 20, 22; `recovery_meets_bar()` |
| 42 | 1656-1657 | not taken: the lower bound's bar, iNEXT's interval as measured | holds | decision 19 |
| 43 | 1657-1658 | not taken: another published estimator, of unknown gain | not checkable | in no committed file but this sentence |
| 44 | 1668-1670 | the second measurement: 500 surveys at three sizes, drawn after, a seed of their own, 50 resamples by default | holds | `recovery_range_richness$theirs`; the script sets the second seed after the first run; `formals(iNEXT::iNEXT)$nboot` is 50 |
| 45 | 1670-1672 | 0.70 to 0.78 of the survey's own; 0.884 to 0.962 of the expected | holds | the second CSV |
| 46 | 1676-1677 | the first designs, at 60 and 150 units, could not be held to a count's bar: 17% low at 60 | holds at 60, not at 150 | 16.9% low at 60 in the range run. At 150 the cell is inside with room and `one_fifty` meets the bar, as `:1727` and `:1838-1840` say |
| 47 | 1677-1680 | four spreads at eight sizes, one visit a site, 2,000 surveys a spread and size | holds | `recovery_range_richness`; 32 rows; `reps` 2000 |
| 48 | 1680-1683 | inside: 5%, 0.90 and 0.02, each with two Monte Carlo errors to spare | holds | `recovery_range_inside()` |
| 49 | 1683-1684 | the floor; the camera spread chooses, three are reported | holds | `recovery_range_choose()`; `chooses` is "camera" |
| 50 | 1723-1724 | it chose 600 to 2,000 units, on the M1 Max and again on the M4 Max | holds | all four logs: "the rule's units run from 600 to 2000 (the choice)"; three on the M1 Max, the fourth on the M4 Max |
| 51 | 1724-1725 | the floor's cell is 3.5 errors inside on the mean and 10 on the interval | holds | `choice$margin`: 3.54, 9.96 |
| 52 | 1725-1727 | at 400 the mean is 4.2% above: half an error short (0.0420 + 2 x 0.0052 = 0.0524); 150 and 250 inside on their own | holds | 0.04202 + 2 x 0.00519 = 0.0524, 0.46 of an error over 0.05; `inside` TRUE at 150 and 250 |
| 53 | 1727-1729 | the exploratory runs pointed to about 150, and the owner was told | holds | decision 25; `findings.md:255-270` |
| 54 | 1729-1731 | a floor of 150 only if 400 is let in; with no errors to spare the floor is 100 | holds | recomputed from the camera cells: 150 with 400 let in; 100 with no margin (60 is 16.9% off). The article's `plain_floor` prints 100 |
| 55 | 1733-1735 | the second camera spread (62 species, 20 at 0.001) inside from 400, so both choosing gives 600 | holds | the vector: 62 values, 20 of 0.001; `inside` TRUE at 400 to 2,000 |
| 56 | 1735-1736 | `many_rare` inside only at 2,000: half at 60, 17% too many at 400; equal detection inside from 100 | holds | 15.06 of 30; `off` 0.167; `inside` |
| 57 | 1738-1740 | three runs on the M1 Max at one seed, the same cells number for number | holds | three logs (`28c52ed`, `603e3a3`, `3e93261`; seed 20261127; Apple M1 Max): the twelve columns all of them print are equal in each of 32 rows, and equal the fourth log's |
| 58 | 1744-1745 | the rule: the camera spread, one visit a site, 600 to 2,000 units | holds | `recovery_rule_richness` |
| 59 | 1745-1747 | 30 species of a survey of 565 units, to 3 decimals, 0.504 to 0.002, six at the last | holds | the vector; 565 is in the code's comment and `findings.md` only |
| 60 | 1747-1748 | a share split evenly between presence and detection | holds | `richness_survey()`: `psi` and `p` are each its square root |
| 61 | 1748-1751 | designs fixed after the range run and before any recovery run, but `repeat_few`; `repeat_visits` met the bar, nearly every species at one or more of 60 sites | holds | issue body; 29.5 of 30 at the sites; `meets_bar` TRUE |
| 62 | 1754-1756 | the rule first written; `many_rare` met every part, expected coverage 0.98, ten common species | holds | `task_plan.md:142-145`; `expected_coverage` 0.98266 at 60 units; `c(camera[1:10], rep(min(camera), 20))` |
| 63 | 1756-1758 | found from the designs' facts before any fit; replaced with the owner's two decisions | holds | `findings.md:183-186` |
| 64 | 1830 | the three standard designs meet the bar | holds | `meets_bar` TRUE on all six rows |
| 65 | 1830-1832 | above the truth in each: 3.5% at 600 (4.6 errors inside), 1.9%, 0.2% | holds | bias over truth 0.0346, 0.0191, 0.0021; (0.05 - 0.03464) / 0.003348 is 4.59 |
| 66 | 1832 | the interval holds the truth in 0.9485 to 0.967 | holds | 0.9485, 0.964, 0.967 |
| 67 | 1832-1833 | the coverage estimate within 0.0001 of the surveys' own | holds | -0.000008, +0.000072, +0.000036 |
| 68 | 1833 | 2.8 to 5.7% of fits fail `seen_twice` | holds | 0.028, 0.057, 0.0315 |
| 69 | 1835-1836 | 60 units: 24.5 of 30, 16.1 expected observed, 0.8515, 14% flagged | holds | 24.47; 16.12; 0.1445 |
| 70 | 1837-1838 | 15 units: 15.7, 0.5895, half flagged, 0.44 for coverage; the rest 17.9 low, 0.29 | holds | 15.69; 0.507; 0.44; -17.93; 0.290 |
| 71 | 1838-1840 | 150 and 400 meet the bar with no errors to spare (0.5% and 4.1%, 0.915, 0.959); outside by the range run's margin alone | holds | `meets_bar` TRUE; 0.0048, 0.0407. 150 is outside because 400 is |
| 72 | 1842-1844 | `many_rare` at 60: 15.1, 0.503, coverage averaging 0.98 and under its floor in no fit, 36% for `seen_twice` | holds | 15.12; 0.9839; 0 of 2,000; 0.36 |
| 73 | 1845-1846 | at 400: 34.8, 16% above, 0.963 | holds | 34.75; 0.158 |
| 74 | 1846-1847 | ten common species, the other twenty | holds | the spread |
| 75 | 1849-1850 | the second spread at 250: 56.0 of 62, 0.882, 0.5% flagged | holds | 56.03; 0.0055 (11 fits of 2,000), printed as the table prints it |
| 76 | 1852-1853 | 60 sites 10 times meet the bar (1.1% off, 0.922); 29.5 of 30 at the sites | holds | 0.0107; the list table |
| 77 | 1853-1855 | 15 sites 10 times: 23.3 at the sites, mean 24.2, 0.7715, 8% flagged | holds | 24.20; 0.076 |
| 78 | 1855-1856 | coverage 0.013 high there, its largest miss; 0.0016 high with 60 sites | holds | 0.01299, the largest of the 13 coverage rows (next 0.0061); 0.001646 |
| 79 | 1858-1859 | 30 species each in 3% of 60 units: 4.7% above, 0.9875, 88% fail the coverage check | holds | 0.0465; 0.8845 |
| 80 | 1859 | "the one design where it fails often" | **does not hold** | finding 7: 0.44 at 15 units |
| 81 | 1884-1886 | the coverage check fails at 15 units and under equal detection, and passes every fit of `many_rare`, `sixty` and `second_survey` | holds | 0.44 and 0.8845; a share of 0 of 2,000 in each of the three, and in the other eight designs |
| 82 | 1886-1887 | `seen_twice` fails most where the estimate is worst for its size (36% of `many_rare`); 3 to 6% inside the range | holds | 0.36 is its largest share; 0.028 to 0.057 |
| 83 | 1891-1894 | 70 rows: 67 and 3 | 70 holds; the split **does not** | finding 4: 66 and 4 |
| 84 | 1894-1895 | one row of an earlier model brought to a changed line | holds | `no-gof-unnamed` is the one earlier row whose text differs from the merge-base's |
| 85 | 1897-1898 | 66 of the first 67 noticed at `93a36af`, in 8 minutes on the M1 Max | holds by `progress.md:52-53` | 66 new rows at `93a36af` and the repaired one. No log of a by-id run is committed, so the count and the minutes rest on the progress log |
| 86 | 1898-1901 | the miss; the made-up table's errors differ now | holds | `test-recovery-richness-designs.R:101`, `:104`: 0.005 and 0.004; its 10 tests, 136 expectations pass here. The row was not planted this round |
| 87 | 1901-1904 | two tests no row turned red each got one | holds, loosely | `f24e4b7` adds one row (`rich-sim-truth-p`) and changes one (`rich-design-scale-point`): the second test got a row that existed |
| 88 | 1904-1905 | the rows added and changed after that noticed 7 of 7 at `8b2998a` | holds by `progress.md:75` | one row was changed after `8b2998a` (`rich-fit-inext-floor`, its `tests`, in `220dc5d`). Planted by hand here at `9afbc31` it turns `test-utils.R` red: one test, 2 failed expectations |
| 89 | 1907-1908 | the whole table is run on the M4 Max; its result is added when it ends | a promise | nothing to check; `task_plan.md`'s box for it is open |
| 90 | 1920-1924 | what this does not show: one spread of 30 species, a second of 62 inside from 400; no five or five hundred species, unequal effort or misidentification | holds | the four spreads hold 30, 62, 30 and 30 species; the simulator has one `p` a species and no misidentification |

## 2. The 11 rows of `review-enumeration.md`, each run again, and the guard shown red

| # | holds | evidence run here |
|---|---|---|
| 1 | yes | from the bundles: 0.088 points over the range's eight cells (60 units: 0 and twice 0.00044), 0.129 over the six designs (`sixty`: 0.000411 and twice 0.000439). The article renders from an install of `9afbc31` in a scratch library and prints "from 60 units up lands within 0.2 percentage points" |
| 2 | yes at this seed | 0.000756 against 0.001524. Finding 1: at 6 of 24 seeds it does not |
| 3 | yes | of 3,000 surveys drawn here, 593 had an estimate that adds none, and iNEXT's lower end was the species observed in all 593; `ChaoRichness(c(50, rep(2, 30)))`: 30, from 31.34 |
| 4 | yes | the sentence is gone from the article; finding 3 is its sibling |
| 5 | yes | `sixty` 24.5 of 30, `few_units` 15.7, `second_survey` 56.0 of 62, `repeat_few` 24.2; `camera_62` at 600, 1,000 and 2,000 units: 100.2, 101.4, 101.7% of the truth |
| 6 | yes | 2,407 of 2,407 surveys with an estimate that adds species had iNEXT's lower end above the species observed |
| 7 | yes | gone from the help page, and `devtools::document()` changes nothing; finding 5 is its sibling |
| 8 | yes | the header comment's words are identical with line breaks folded; the rest of the file is byte for byte |
| 9 | yes | rows 17 and 18 above |
| 10 | yes | rows 21 to 23 above |
| 11 | yes | row 34 above |

"Also checked after the fixes": the fit's tests are 13 with 170 expectations and the bundle
tests 24 with 432, as it says, none failed, errored or skipped; the diff to `R/` is roxygen
only (0 lines outside `#'`); no line the diff adds to the article is over 120 characters, and
no chunk label is used twice.

**The guard, red.** `theirs-guards` in copies of the article, each rendered from the same
install; each replacement was asserted to occur exactly once before it was made.

| planted | expected | what the render did |
|---|---|---|
| the bound as it was before round 4's fix (`ceiling(1000 * max(cam$gap, abs(same_community$bias))) / 10`) | stops | `100 * max(gap_designs) <= gap_bound is not TRUE`, `[theirs-guards]` |
| `&& f[[d]]$sites >= 60` dropped, so 15 units is back in the sentence | stops | `nrow(same_community) == 6 is not TRUE` |
| `sixty`'s mean gap set to 0.004 | stops | `gap_bound <= 0.3 is not TRUE` |
| a range cell's gap (250 units) set to 0.004 | stops | `gap_bound <= 0.3 is not TRUE` |
| `few_units`' gap set above its error | stops | `gap_few$mcse > abs(gap_few$bias) is not TRUE` |
| `sixty`'s mean gap set to 0.0015 | renders, with another number | "lands within 0.3 percentage points": the sentence prints the bound it computes |
| nothing | renders | "within 0.2 percentage points" |

## 3. `data-raw/dependencies_tables.py`

Run in the copy with Python 3.9.6: "rewrote 6 tables in research/dependencies.md from 51
rows", exit 0, and `research/dependencies.md` has the md5 it had (`83939d4c...`): byte for
byte as committed. The script reads `research/dependencies.csv` and does not write it; the
CSV is unchanged by the run and by the branch (`git diff` against the merge-base is empty),
so iNEXT's verdict lives in the script's `VERDICT` and the document, and the plan's "and its
CSV" has nothing behind it. The script calls `data-raw/dependencies_rule_check.R`, which
passed.

## 4. `data-raw/recovery_tables.R`

Run in the copy: "rewrote 33 tables in research/recovery.md", and the file has the md5 it had
(`336b968a...`), with `git status` clean: byte for byte as committed.

## 5. The mechanisms of the earlier rounds, in this diff

- **(a) a sentence that says more than the code or bundle holds:** findings 2 and 8, and row
  46.
- **(b) a corrected sentence not carried to its siblings:** findings 3 and 5. Both siblings
  sit where a phrase search misses them: one broken across a line, one in a comment of a file
  whose roxygen was the thing corrected. The searches here folded line breaks first (every
  `.R`, `.Rmd`, `.md`, `.Rd` and `.py` outside `planning/` and `data-raw/logs/`), for: "sizes
  in the middle", "lower end is the species observed", "the one design where", "Monte Carlo
  errors", "within 0.001", "three surveys/times in four", "61 to 91", "86 to 97", "as few as
  61", "70 to 78", "starts at the species observed", "adds no species", "longer tail", and
  the coverage formula. Every other hit is either right as it stands or carries its
  condition ("wherever its estimate adds species"; "of one community"; "at 250 units").
- **(c) a rule or bound sized on some cases that reaches others:** finding 1 (a guard sized
  on one seed's draw), finding 8 (0.001, sized on the camera spread), and finding 6 beside the
  rule this diff adds to `CLAUDE.md`.
- **Not findings.** `NEWS.md:16`'s new clause holds on the logged run; the range bundle also
  has the same community 3.9% low at 100 units, which the clause neither says nor denies.
  `CLAUDE.md:329-330` says iNEXT 3.0.0 or later is needed before any model's logged run: the
  script stops at its first lines without iNEXT at any version, and only the richness fit
  asks for 3.0.0. The equation numbers, the quotation and the note to table 2, which round 4
  said nobody had checked, were read here in the library's full text of Chao (1987), Colwell
  et al. (2012) and Chao et al. (2014), and hold (rows 14, 15, 17, 19).

## What was run, so a later round need not repeat it

- A detached worktree of `9afbc31` under `/tmp`, removed. `git fetch origin` was run inside
  it to find the merge-base (`eac8ed0`), which updates the repository's remote-tracking refs
  and nothing else.
- `python3 data-raw/dependencies_tables.py` and `Rscript data-raw/recovery_tables.R`: both
  files md5-equal before and after. `devtools::document()`: no change.
- `test-pk_fit_richness.R` (13 tests, 170 expectations), `test-recovery-bundle.R` (24, 432),
  `test-recovery-richness-designs.R` (10, 136), with `NOT_CRAN=true`: none failed, errored or
  skipped.
- `R CMD INSTALL` into a scratch library and `rmarkdown::render("richness.Rmd")` with
  `R_LIBS` set to it: builds, every guard holding. Six planted copies, above.
- Simulations with the package's own simulator and fit: 3,000 surveys for the branches; 500
  for the coverage formula against `estimateD()` and `DataInfo()`; 2,000 a design on seven
  designs for finding 2; 2,000 at each of 24 seeds for finding 1; 2,000, 1,000 and 1,000 for
  the third branch's share at 2,000, 1,000 and 600 units.
- A second detached worktree with `richness_inext <- "2.0.0"` planted, removed: row 88.
- The indexed full text of three papers, read from the group library through the conventions repo's
  `zotero_web.sh` (reads only).
- Not run: `data-raw/richness_range.R`, `data-raw/recovery_run.R` and
  `data-raw/recovery_mutate.R`, as the brief asks; no mutation row was run through the
  script, so rows 85 and 88's counts rest on `progress.md`.
