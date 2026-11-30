# Code-check round 5: the article in percent, and how many samples a site needs (#11)

Reviewed `git diff 8def7c9..5d87193` (HEAD `5d87193`) on 2026-11-20 UTC: `vignettes/multiscale.Rmd`,
`data-raw/multiscale_samples.R`, `data-raw/logs/multiscale_samples/README.md`. Nothing in the checkout
was edited, staged or run. The measurement run finished at 2026-11-20T00:54:22Z, while this review
was being written, and its log and a change to `research/recovery.md` were committed as `94e3e71`;
the log was read after that commit, for the second finding only. `94e3e71` itself is not reviewed.

How the numbers below were got: the `samples-sim` chunk was run as a script against the installed
copy in the scratch library, keeping every fit (500 surveys a cell, 2.19 min), and 22 of its 23
guards were evaluated one by one on the result (all but `!anyNA(by_samples)`, which the table shows). The values match the render supplied (Table 5 prints the
same eight rows). The bundle was read directly for every number the article prints from it.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: the index, and in full "Moving prose into a code chunk hides it from tools that
  scan the document", "A `data-raw/` script must load the source tree, not the installed package",
  "A duplicate knitr chunk label fails the build", "Base name shadowing in formal args", "`$` on a
  list partial-matches", "A library call that dispatches on a global option is not a pure function",
  "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames", "Rscript reads a script as it runs",
  "`system2(stdout = TRUE)` warns on a non-zero exit", "Reproducibility", "`paste()` with a
  zero-length argument", "`strsplit()` drops a trailing empty field", "`sort()` and `order()`
  collate by `LC_COLLATE`", "A scalar helper called from `glue()` or `mutate()` recycles",
  "`tolerance` in testthat is RELATIVE", "`[[` on a named ATOMIC vector", "Regenerated binaries churn
  git". The other headings (about 105) were read as index lines only.
- `code-check.md`: the index; the prose of all fourteen H3 sections under `## Mechanisms` (table
  rows and the fenced evidence blocks left out); and in full "An assertion that matches an
  interpolated value cannot see the claim around it", "Documentation Staleness", "A pluralisation
  marker takes the quantity of whatever was substituted last". The other standalone, security and
  spreadsheet headings were read as index lines only.
- `code-check-shell.md`, `code-check-spatial.md`: index lines only (no heading names a tool this
  diff uses beyond the `Rscript ... | tee` usage line, which "A wrapper's exit is not the work"
  covers from `code-check.md`).
- The repo's `CLAUDE.md` above the conventions repo's marker ("The pattern every model follows", "One article per
  model").

## Findings

- **[severity: bug]** `vignettes/multiscale.Rmd:142-145` — the Answer now defines the range, and the
  definition is wider than the rule. "The range is a survey of at least 35 sites, at least half of
  them sampled twice or more, for a species at 30% to 70% of sites" leaves out three of the rule's
  six conditions (`theta` 10% to 90%, a sample showing its DNA at least 80% of the time, a site
  giving a positive at least 80% of the time). The article's own new Table 5 holds surveys that meet
  the sentence and are not in the range: rows 5 and 6 (40 sites, every site sampled 2 or 3 times,
  occupancy 50%) have a site detection of 0.483 and 0.628 and average 59.6% and 55.9% against a true
  50%, with 25.0% and 9.2% of fits failing a check. A reader who stops at the Answer is told the
  estimates "come out right on average" inside a range those two surveys satisfy. The only guard
  beside the sentence is `rule[["resampled"]] == 0.5` (line 133): it holds the numbers the sentence
  interpolates, not the claim that those three conditions are the range. The old sentence did not
  say "The range is". Related: "Outside that range it breaks in three ways" has no bullet for the
  break the new section measures (too few samples where DNA is in few of them); the first bullet
  mentions only the in-range case ("Two samples a site, at the edge of the range").
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: bug]** `vignettes/multiscale.Rmd:797, 876-892` against
  `data-raw/logs/multiscale_samples/20261120_multiscale_samples_occupancy.txt` — the article and the
  log now state different numbers for the same surveys, and the article's are the noisier ones. The
  chunk's 500 surveys a row are the first 500 of the log's (seeds 1 to 500; a scalar and a vector
  sample count draw the same survey, checked on 20 seeds), so the two differ only in how many
  surveys they average. At 500 the Monte Carlo SE of a row's average is 0.4 to 1.4 points, which is
  as large as the whole percent the table prints:

  | row | article, 500 surveys | log | log's SE |
  |---|---|---|---|
  | 1: 2 samples, DNA in 60% | 0.5207, prints 52% | 0.533 (10,000) | 0.0014 |
  | 4: 3 at 12 sites, 1 at 28, DNA in 60% | 0.5321, prints 53% | 0.522 (2,000) | 0.0036 |
  | 7: 5 samples, DNA in 30% | 0.5155, prints 52% | 0.514 (2,000) | 0.0027 |
  | 8: 3 at 12 sites, 1 at 28, DNA in 30% | 0.6223, prints 62% | 0.612 (2,000) | 0.0067 |

  "Its average estimate is 52% against a true 50%" (line 890) is the sentence the section ends on,
  and the measurement of record for that survey is 53.3%, 23 SE from the truth and 9 SE past the
  bar; `research/recovery.md` (at `94e3e71`) gives it as a bias of +0.033. The table also orders
  rows 1 and 4 the other way round from the log (52% then 53% on the page; 53.3% then 52.2%
  measured), so the page shows the survey with one sample at most sites as the more biased of the
  two, which the larger run does not support. Every guard passes on either set of numbers, so
  nothing in the build can see this. The log is committed and is what the research file cites;
  reading the table from it (or from a bundle built by the script) would leave one derivation.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `vignettes/multiscale.Rmd:876-892`, guards at `829-842` — the section's
  verdicts are held to three different thresholds, none of them the bar, and two of them give
  opposite verdicts to the same printed number at the same edge of the range.
  - Row 1 (2 samples, DNA in 60%): average 0.5207, a gap of 2.07 points (Monte Carlo SE 0.64).
    Prose: "still run high", "a wider gap than any survey in the table". Guard: gap > 0.81 points.
  - Row 7 (5 samples, DNA in 30%): average 0.5155, a gap of 1.55 points (SE 0.54). Prose: "five are
    what it takes". Guard: gap < 3 points. Its site detection is 0.8076, so it is also inside the
    range at the same floor as row 1 (0.8078), and its gap is also wider than any row of Table 2
    (widest 0.81). Both rows print "52%".
  - Row 4 (3 samples at 12 sites, 1 at 28, DNA in 60%): average 0.5321, a gap of 3.21 points (SE
    0.74, so 4.3 SE from zero), 3.8% flagged, nine in ten between 29% and 84%. Prose: "Not every
    site needs the extra samples ... that survey can be read". Guard: gap < 5 points, flagged < 10%.
  
  The bar the article states is 2 points. So a gap of 2.1 "runs high", a gap of 3.2 "can be read",
  and the guards would still pass with row 7 at 52.9% or row 4 at 54.9%. Restoring a defect: each
  of "what it takes" and "can be read" can become false by the article's own bar with every guard
  green. The sentence "The first row is a survey inside the range tested, at its edge" is true, and
  reads as though it were the only such row. (On the log's numbers the three gaps are 3.3, 1.4
  and 2.2 points, so the verdicts read better there than on the page; the guards are as loose
  either way.)
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `vignettes/multiscale.Rmd:806, 822, 826, 851-852, 872` — the new survey's
  true values are typed in more than one place and nothing holds the copies together. Occupancy 0.5,
  detection 0.6, 3 replicates and DNA in 60% are literals in the simulation call (line 806, and
  `c(0.6, 0.3)` at 816), typed again in `site2` (line 822, `0.6 * (1 - 0.4^3)`, `^2`), again in the
  prose ("3 replicates", "50% of sites", "60% of the time", lines 851-852), in the caption ("The
  truth is 50% in every row") and as `0.5` in four guards. Change `p = 0.6` on line 806 and
  `site2` still prints 81%, the "inside the range tested, at its edge" guard still passes, and the
  prose still says 60%. The guard for "inside the range tested" (line 826) also reads two of the
  rule's six conditions (`sites`, `detected`); `psi`, `theta`, `sample_detected` and `resampled`
  are not compared with `rule` (they hold today: 0.5, 0.6, 0.936, 1). The repo's convention is that
  a survey's sites, visits and true values are written once and read, and the article's first
  example does hold its typed values (`example-guards`: `all(truth$psi == 0.5)`, `identical(dim(y),
  ...)`); this chunk has no such guard.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** `vignettes/multiscale.Rmd:223` against `355-357` and `422` — "This article
  writes each of the three as a percent" is not true of the page. Table 1 still asks "Is occupancy
  stuck at 0 or 1?", "Is DNA in a sample stuck at 0 or 1?", "Is detection in a replicate stuck at 0
  or 1?", and line 422 asks "is any fitted value stuck at 0 or 1?", while the same change rewrote
  the sentence between them (line 385) to "stuck at 0% or 100%". In an article that has just said
  shares are percents, "1" reads as 1%. (Line 479, "has a probability of 1", is the same form for a
  state probability.) The comment on `pct1()` (lines 88-89) is also not what the code does: it says
  one decimal "where a truth and an average estimate differ by less than one, whole otherwise", and
  Table 3 prints 97% beside 97% (0.970, 0.968) and line 748 prints "a true 30% comes out at 30%"
  (0.3000, 0.2997) whole.
  - **Rule:** none

- **[severity: bug]** `vignettes/multiscale.Rmd:870` — Table 5's caption says the surveys "differ
  only in the samples taken at a site". The eight rows also differ in the share of samples that
  carry the DNA (60% in four, 30% in four), which is the table's first column and the axis the prose
  below it turns on.
  - **Rule:** none

- **[severity: fragile]** `vignettes/multiscale.Rmd:820` — `cell()` returns whatever rows match and
  does not require one, unlike `row()`, `state()` and `gof_rate()` in the same file. A key that
  matches nothing gives a zero-length comparison, which `stopifnot()` passes: measured,
  `stopifnot(cell("Two", 0.6)$width < 0)` passes, and `pct(cell("Two", 0.3)$flagged)` prints
  nothing into the sentence. All 23 calls in the guards and the two inline ones are keyed correctly
  today (each guard evaluated TRUE at length 1), so nothing is wrong on the page; a renamed kind or
  a changed `theta` would turn its guards off silently.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `data-raw/multiscale_samples.R:23-26` — the log's `commit` line is not held
  to the code that ran. The script prints `git rev-parse HEAD` and loads the working tree, with no
  check that `R/` is clean and no check of the command's status, where `data-raw/recovery_run.R:40-45`
  refuses on both. The README (line 16) calls each log the record of "the commit it ran at". The
  log now being written is right (started 2026-11-20T00:31:13Z at `1f96adb`, with only the article
  uncommitted), so this is the next run's risk, not this one's.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked and found to hold

- **The percent conversion.** `s$average` equals the bundle's `mean` to 1e-16. The Answer's "50.0%
  estimated at 50.8%" is `long_weak` psi (bias 0.00812), and is the widest gap in Table 2. States
  paragraph: 15.7% is `mean` 0.1575, 14.0% is `truth` 0.1400, and `mean - calibration` is 0.1404,
  the mean share occupied, since `calibration = mean(estimate - occupied)` (`R/recovery.R:167, 170`); the
  row is the widest on both bias and calibration. Hard cases: 62% is coverage 0.617, 90% is
  `coverage_rest` 0.902, 58% is 0.6 + `bias_rest` (-0.0242), 39% is 1 - 0.85^3, 21% is 0.2075.
  "Below 1% or above 99%" matches `pk_diag_boundary()` (fails when the distance is below 0.01). The
  figure's axis, band and caption are the old quantities times 100. The worked chances: 0.064, 0.936,
  0.5616, 0.9838 print 6%, 94%, 56%, 98%, and 60% x 94% is 56.4%.
- **"The same value for both"** (one sample a site) is guarded on two averages; checked per fit on
  60 surveys of the design, the largest difference between psi and theta was 4e-15.
- **The simulation is what the prose says.** `pk_sim_multiscale(40, c(rep(3, 12), rep(1, 28)), 3, ...)`
  gives 12 sites with 3 samples and 28 with 1, constant psi 0.5, theta, p 0.6. `site2` is 0.8078.
  80 against 64 samples is right.
- **`set.seed()` in the chunk** changes no later result: no chunk after it draws a random number
  (the three other `set.seed()` calls are all before it). `cell`, `kind_words` and `two` break
  nothing: the earlier `cell` matrix (fig-survey) is used only in its own chunk, and `two()` is
  still the function when `table-gof` calls it.
- **No guard is within a hair, and none depends on a last digit.** Margins on the measured values:
  width ratios 0.70 (< 0.8), 0.89 (> 0.8), 0.93 (< 1), 0.54 (< 0.8); averages 0.596 (> 0.55), 0.5155
  and 0.5071 (within 0.03 and 0.02 of 0.5), 0.5321 (within 0.05); flagged 0.250 (> 0.15), 0 (< 0.02),
  0 (< 0.01), 0.038 (< 0.1), 0.322 (> 0.2); no interval 0.250 against 0.9 x 0.250; row 1's gap
  0.0207 against 0.0081. The flagged fits are bimodal: nearly all sit at psi above 0.99 (at most 7
  estimates in a cell lie between 0.95 and 0.99), and the two cells guarded at zero have largest
  estimates of 0.79 and 0.94, so a different platform's optimiser has room. Every fit with no
  interval had a failed check (0 exceptions in 4,000), so "nearly every time" is every time here.
  One printed cell is at a rounding edge and nothing reads it: row 5's lower end is 0.2249999, so
  "22%" could print "23%" elsewhere.
- **`data-raw/multiscale_samples.R`**: each column is what the header says. `site_detection` is the
  mean over sites of each site's own chance, which is how the rule's test measures `detected`
  (`tests/testthat/test-recovery-multiscale.R:63, 69`). `kind(35, 2, 0.6, ...)` is at both floors
  (35 sites, 0.808).
- **Public text**: no client, project, private repo, course or instructor in the three files.
- **No duplicate chunk label.**

## For the caller, not findings

- The README's last bullet ("every number `research/recovery.md` states from it") and the
  research file's "Not measured with peek's code" were both out of date at `5d87193`; `94e3e71`
  appears to settle both, and is outside this review.
- Build time: the chunk took 2.19 min here. The branch's last R CMD check (run 44414357297) spent
  22 min 19 s in the check step, 41 s of it re-building vignettes, and builds them twice; the shared
  workflow's timeout is 45 min. Not measured on CI with this chunk.
- A second untracked log, `data-raw/logs/recovery_run/20261120_recovery_run_occupancy.txt`, appeared
  in the checkout during the review. It was not read or touched.
