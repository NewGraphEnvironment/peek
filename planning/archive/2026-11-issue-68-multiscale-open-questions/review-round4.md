# Code-check round 4: the prose and guards written after the long runs (`867fa09..55aad49`)

Reviewed at `55aad49`, in a clone under `$TMPDIR/peekreview.7ozOjV/peek` (nothing edited or run in
the tree under review). Spawned no subagent.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped); and
  "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the
  claim around it" in full. Not read beyond the index: 22 headings of its 38.
- `code-check-r.md`: "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt`
  copies it", "Moving prose into a code chunk hides it from tools that scan the document", "A
  duplicate knitr chunk label fails the build, and reading the diff will not find it", "Numeric
  routines that err at their edge, and `round()`", "`paste()` with a zero-length argument returns
  length ONE, not zero", "`tolerance` in testthat is RELATIVE, so it pins a published figure far
  more loosely than it looks", "Regenerated binaries churn git even when nothing changed". Not
  read beyond the index: 125 headings of its 132.
- `code-check-shell.md`: none read beyond the index (75 headings): the diff has no shell.
- `code-check-spatial.md`: none read beyond the index (98 headings): the diff has nothing spatial.

## What was run

| what | result |
|---|---|
| `R CMD INSTALL --library=<scratch> .`, then the article rendered with `R_LIBS=<scratch>` and read as `pandoc -t plain`; its four figures looked at | renders; every number below is from that page |
| the three bundles the article reads, printed whole; each number in the diff's prose and tables held to them | findings 2, 3 and 7 to 10 |
| each model's bundle at the merge-base (`d13a138`) against HEAD's, part by part | occupancy, removal, overlap, richness `identical()` in every part; multi-scale differs in `kind` (5 rows), `starts` (5 to 4 rows), `rule`, and `theta_covariate` by at most 1.23e-8 |
| the two `20261125_i68_*` samples logs diffed; the overlap, smoothing and richness reruns diffed against their `i14` runs | only headers, `in_rule` and timings differ: the READMEs hold |
| `Rscript data-raw/recovery_tables.R` | "rewrote 33 tables", and `git diff` empty |
| `Rscript data-raw/bayesian_alignment_check.R` (the books' PDFs were readable here) | PASS, 53 rows for 53; see finding 1 for what PASS does not cover |
| `devtools::test(filter = "references")` | 268 passed, 0 failed, 0 errors, 0 skipped |
| `recovery_run("multiscale", "long_weak", reps = 1000, seed = 20261115)` | site state +0.0155 (0.0023), psi +0.0074: `recovery.md:920-925` holds |
| 600 surveys of 35 sites, two samples, theta 0.8547 | 42 flagged (7.0%), all 42 on `boundary theta`, all 42 with no interval for theta: the article's paragraph on the floor holds |
| `x + I(x^2)` with x around 30, 1,000, 3,000, 10,000, 30,000 (12 surveys each, two spreads); a covariate entered twice | rank lost and `hessian` failed in 12 of 12 at 10,000 and 30,000, in 0 of 12 at 3,000 and below; the repeated covariate fails `hessian`: `recovery.md:1104-1108` and the help hold |
| the gate's 120 quadratic surveys refitted in both trees; 30 more at the merge-base; a theta-near-1 scan of 600; 2,000 carried-DNA surveys a kind | findings 4, 11, 5 and 3 |

## Findings

Twelve, referred to elsewhere in this file by their order here.

- **[severity: bug]** `research/bayesian_alignment.md:239` and `:241` — three line references in
  the short form were not renumbered, and each now names another line. `(R/pk_fit_occupancy.R:362,
  :337)`: the start from the data was line 337 at the merge-base and is line 330 now (the table's
  `start_from_data` row was moved to `:330`); line 337 is `withCallingHandlers(`.
  `(R/pk_diag_convergence.R:48, :35, :46)`: `:35` was `limit_hessian <- 1e-6` and is now a roxygen
  example line (the limit is at `:39`, where the table's `hessian_limit` row points); `:46` was
  `code <- if (is.null(conv$code)) ...` and is now a `diagnostics_row("hessian", NA_real_, ...)`
  line (the code is at `:50`). Measured by resolving all 41 `file:line` references in the file's
  prose at `d13a138` and at HEAD and comparing the line of code under each: 36 hold the same line,
  2 are the re-anchored `R/utils.R:61` and `:64`, and these 3 differ. What the three share is the
  bare form, `` `:NNN` `` after a reference that names its file: every reference that names its
  file was renumbered, these two sentences' included.
  `data-raw/bayesian_alignment_check.R` prints PASS with them in place: it holds the table's
  anchors and no reference in the prose.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/recovery.md:920` and `:1160` — `long_weak`'s site detection is
  given as 0.836. From the design's facts (12 samples, theta 0.15, p 0.6, 3 replicates) it is
  `1 - (1 - 0.15 * 0.936)^12 = 0.8372`, so 0.837. The article computes it and prints 84%;
  `recovery.md:822` says 0.84. The 0.836 is typed, and came from `planning/active/findings.md:35`
  and `review-plan.md:148`, which carry the same figure.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** `vignettes/multiscale.Rmd:1346-1348` (Table 8's caption) and
  `research/recovery.md:1195-1197` — the caption says each estimate is held against where the
  species is: "it is at 50% of sites, and its DNA is in 60% of the samples taken at a site that
  holds it". The second half is not true of these surveys. `data-raw/multiscale_shared.R` gives a
  lower site that holds the species, below an upper one that holds it, a second source: a sample
  there holds DNA with probability `1 - (1 - theta)(1 - carry * theta)`. Simulated with the
  script's own draw, 2,000 surveys a kind: of the samples taken at a site that holds the species,
  61.4%, 63.0% and 65.9% held DNA at a carried share of 25%, 50% and 100%. 60% is the parameter
  for a site's own DNA (`sh$facts$theta`), which is what the caption prints. It changes how the
  column reads: at 100% the table's 65.1% for DNA in a sample sits beside a "truth" of 60%, where
  the surveys held 65.9%. `recovery.md`'s header `theta, mean (0.6)` under "held against where the
  species is, not where its DNA is" is the same statement. No guard reads it: the number is
  pinned to its producer and the noun around it is not.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: bug]** `research/recovery.md:1087-1088` — "the fit of `x + I(x^2)` is within 8.8e-9
  of the log-likelihood a search on `poly(x, 2)`'s own columns reaches, in all 120". 8.8e-9 is the
  largest shortfall only. Refitted here, the 120 surveys of `findings.md` (seeds 1 to 120) at HEAD
  against `poly(x, 2)` at `d13a138`: largest shortfall 8.77e-9, largest lead 3.56e-7 over the 120
  and 5.98e-8 over the 101 where `poly` fails no check, so the two differ by up to 3.6e-7, forty
  times the figure given. `findings.md:543-546` has all three numbers and says the rule was read
  one-sided; the sentence dropped the side. "Short of it by at most 8.8e-9, and ahead of it by at
  most 3.6e-7" is what was measured. The gate's 1e-6 is met either way.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:1059-1060` — "From zero the search runs theta to 1
  and stops there without converging, and the search from the data ends higher." This is the one
  survey the first round checked by hand (seed 1607, convergence code 1), worded for the 46. Run
  here on the scan's 24 settings with other seeds (600 surveys, both searches recorded): the
  data's start ended more than 0.001 ahead in 50, and in all 50 the search from zero ended with
  theta above 0.9999, which holds. But `optim()` reported code 0 from zero in 45 of the 50 and
  code 1 in 5: it stops at theta 1 and says it converged. And in the 71 where the start of zeros
  was ahead (the file's 86), it is the search from the data that ends at theta 1 (0.99997 to 1)
  and the one from zero that ends inside (0.82 to 0.998): either search can run to the edge. The
  paragraph's counts (46, 11, 86) were of the reviewer's seeds and mine came out 50, 10 and 71.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/public.md:18` — the changed row's counts are now right (4
  standard designs, 14 quantities, 4 hard: checked against `b$summary`), and its artifact cell
  still says "`inst/vignette-data/recovery_multiscale.rds`, the same build", which the row above
  defines as "rebuilt at `050c61d` on 2026-11-23 (#14) with every row as before". All five bundles
  are now `built$commit` `867fa09`, 2026-11-25, and at `050c61d` the multi-scale bundle had five
  standard designs. The column is headed "state on 2026-11-23" and the file's `Verified` line does
  not name this change. So the row gives counts of one build and points at another.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** `vignettes/multiscale.Rmd` — sentences the diff adds whose guard holds
  less than they say. Each is true of the bundle today (checked); each guard would stay green with
  the sentence false.
  - `:1324-1325` "DNA in a sample and detection in a replicate are unaffected". Guard (`:1259`,
    `:1268`): bias under 0.005 and coverage above 0.94. The bundle leans against the word for
    theta: its coverage rises with every step of the correlation, 0.9511, 0.9512, 0.9533, 0.9562,
    0.9598 (Monte Carlo error 0.002 each), where p's stays at 0.949 to 0.950. A coverage of 0.99
    would pass the guard.
  - `:1073` (unchanged) "Where most samples carry the DNA, three samples a site are the fewest
    that meet the bars". True of Table 5's rows, which is all its guard reads (`by_samples`). The
    diff adds Table 6 to the same section, where surveys with two samples a site meet the bars
    with 73% to 85% of samples carrying the DNA (60 sites at 90%, 93% and 96%; 40 sites at 96%,
    narrowly). The sentence needs its 40 sites and 60%.
  - `:1375-1377` "in every survey measured the species is at 50% of sites". Guard (`:1368-1370`):
    the designs, the samples' kinds and the pairs. The four goodness-of-fit scenarios of Table 7
    are surveys measured and are not read (`b$gof_scenarios`, psi 0.5 in each).
  - `:1134-1135` "The cause is not the one below the floor, where occupancy and the answer to 'was
    it here?' run high". No guard reads what misses below the floor. It holds: in the 12 cells
    under 96% with two samples the nearest number is `site_bias` or `site_calibration` in every
    one, and occupancy's bias is positive in every one (inside its own bar from 87% up).
  - `:998` "What comes nearest a bar is the answer to 'was it here?'" (`long_weak`). Guard
    (`:935`): the site state's bias is between 0.015 and the bar. Nothing compares it with the
    other numbers. It holds: the site state is 1.4 to 1.5 errors from its line and the next,
    occupancy's bias, 6.3.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `vignettes/multiscale.Rmd:1354-1358` — two printed ranges are rounded
  to the nearest, not outward, and their guards hold looser numbers than the ones printed.
  "occupancy runs high, by 7 to 12 percentage points": the gaps are 7.3 and 12.3, so the top is
  past the 12 printed; the guard is `> 0.06` (`:1273`). "12% to 20% of the sites with a positive":
  the low end is 11.8%; the guard is `> 0.1` and `< 0.21`. The same in `research/`, where a bound
  is rounded the wrong way for its word: "`theta_covariate` moved by at most 1.2e-8"
  (`research/recovery.md:1098`, `data-raw/logs/recovery_run/README.md:127`) where the largest
  move is 1.23e-8, and "coverage 0.959 or more" (`research/recovery.md:922`) where theta's is
  0.9585.
  - **Rule:** code-check-r.md "Numeric routines that err at their edge, and `round()`" ; code-check.md "One fact derived twice"

- **[severity: fragile]** `research/recovery.md:9` — the header says the 2026-11-25 run left
  "multi-scale's changed in one cell, the kind of `long_weak`". In the CSVs that is six cells in
  three files (`recovery.csv` 3 rows, `recovery_states.csv` 2, `recovery_designs.csv` 1), and one
  row gone from a fourth (`recovery_starts.csv`). `data-raw/logs/recovery_run/README.md:128-130`
  says it rightly.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:1132-1133` — "Until #68 it left coverage out,
  which was far from its line in every kind then measured." Not of every kind. With every
  coverage now in the bundle, the twelve kinds of the table: three samples with theta 0.3 has a
  sample-state coverage of 0.896 (1.4 of its errors under 0.90) and a theta coverage of 0.889
  (3.5 under), and for two kinds (two samples, and three at 12 sites, with theta 0.3) occupancy's
  coverage is the number farthest outside, the `nearest` the bundle now names. What held is
  narrower: in every kind that met, each coverage was 24 errors or more inside. #11's eighth
  review round read the clause with occupancy's coverage alone, the only one then bundled.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `NEWS.md:19` — "where it used to stop short of the best fit and report
  no standard errors". At `d13a138`, 30 surveys of `psi ~ x + I(x^2)` with x around 30: each fit
  reported a standard error for 3 of its 5 coefficients and for all three rows of
  `fit$estimates`; the two missing were the covariate's and its square's, and the `hessian` and
  `standard_errors` checks failed in all 30. `research/recovery.md:1072-1073` has it as "a
  standard error it could not compute".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:1216` — "The same run has three samples at 12 of
  40 sites". The run it pointed back to was named in the bullet the diff rewrote (the samples
  script and its `20261120_04_` log); the two bullets now above it name no run. Its numbers hold
  against the samples bundle (+0.028 and +0.008; 305, 5, 2,974 and 1,220 fits).
  - **Rule:** none

## The third round's mechanism, in prose: each place it reaches

A sentence made from the case in hand and worded for every case.

| place | ran it? | verdict |
|---|---|---|
| `recovery.md:1059` the search from zero "stops there without converging" | yes, 600 surveys | finding 5 |
| `recovery.md:1087` "within 8.8e-9 ... in all 120" | yes, both trees | finding 4 |
| `recovery.md:1132` coverage "far from its line in every kind" | computed from the bundle | finding 10 |
| article `:1346` the truth of DNA in a sample under carried DNA | yes, 2,000 surveys a kind | finding 3 |
| article `:1324` "unaffected", `:1073` "the fewest" | read from the bundle | finding 7 |
| `NEWS.md:19` "no standard errors" | yes, 30 surveys at the merge-base | finding 11 |
| `recovery.md:1100` "a fit with no covariate is the fit it was, to the last bit" | bundles compared | holds: seven designs `identical()` |
| `recovery.md:1104` the three formulas searched as written, and "the last two fail the Hessian check" | yes | holds on what was run |
| article `:1135-1143` the cause of the miss at the floor | yes, 600 surveys | holds |
| `recovery.md:920` `long_weak`'s live numbers | yes, 1,000 surveys | holds |
| `NEWS.md:21`, article "No check sees either", "the estimates do not move" | not run beyond the bundle | 0 of 80,000 fits flagged; one design (the balanced survey at 80 sites, psi 0.5), and the sentences are worded for sites that share water in general |

## Checked and found true

The article names no private repo, client, project, host or course (searched the rendered text,
with "newgraph" as the control: 2 hits, both the package's own URL). `recovery.md`'s
cross-references ("below" at `:821` and `:923`, "above" at `:1215` and `:1232`) point the right
way. The grid table of `recovery.md:1139-1145` matches the bundle in all 30 cells. Issues #40,
#44, #49, #50, #85 and #86 exist and are about what the header says. The four new NEWS entries
otherwise hold against the code (`check_terms()` in `R/utils.R`, called by both fits that take a
formula; the Hessian kept is the search's; `?pk_fit_multiscale` names the three formulas;
`?pk_fit_occupancy` says to centre). The six log READMEs hold against their logs and each
bundle's `built`.
