# Review round 4: the write-up after the code review (5d3ffa4..c661245)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the `## Mechanisms` prose (table rows skipped) of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and the opening of "A fix lands in one of two callers that share a harness"; the other eight Mechanisms H3s and the stand-alone rules were not read in full.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read in full; the diff under review is prose, two `stopifnot()` blocks in R Markdown and one test assertion, and I worked from the index lines for those files.
- Index, diff and changed files read from file.

## Findings

- **[false]** research/recovery.md:507-508 says "On `covariates` and `falling_p_by_pass` every number moved by under 1e-5, a search's noise." That holds for the summary table only. Two tables in the same file show larger moves on those two designs:
  - The starts table (`research/recovery.md:641-642`): `kept_from_data` moved from 0.0005 to 0 on `covariates` and from 0.0010 to 0 on `falling_p_by_pass`.
  - The states table (`:622`): coverage on `falling_p_by_pass` moved from 0.958 to 0.957.

  Measured on base `9f65996` against HEAD `inst/vignette-data/recovery_occupancy.rds`. The largest move in `states` is 5e-4 on `falling_p_by_pass` and 3.6e-5 on `covariates`. `progress.md` Phase 4 scopes its own claim correctly ("moved by under 1e-5 in every summary number") and lists the starts change separately. The research sentence dropped that scope. "Every other design came back identical in every number" does hold in summary, flags, states and starts.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression drops the condition)

- **[false]** research/bayesian_alignment_removal.md, "Limits of this read" bullet 2 (around :282-285), says `pk_fit_removal(matrix(c(4, 6), 50, 2, byrow = TRUE), nsim = 19)` gives a `gof` row with the two-pass reason. Since #98 that is false. The probe at c661245 returns `not run: the catch did not fall from pass to pass, so there is no fitted abundance to simulate from`. The same file says "Statements about the code hold at this file's commit", and its own `gof_reason_two_passes` row now says this survey is told the catch did not fall. The two-pass reason is now given only where the catch fell, for example `matrix(c(6, 4), 50, 2, byrow = TRUE)`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a claim about behaviour, not re-executed)

- **[false]** research/bayesian_alignment_removal.md:43 ("In brief", "What stands") says "The two hard designs each say what the estimate means where the model cannot work." There are now three hard designs: `two_pass_low_p`, `falling_p` and `p_differs`. Sources: `R/recovery-removal.R:105-111` and the bundle's summary.
  - **Rule:** none (Documents that share an ancestor, "every/each/all N")

- **[false]** research/bayesian_alignment_removal.md:265, row `recovery_false_alarm`, says the checks that run are "six of the seven a fit has, the goodness-of-fit check being off". Since #95 the `optimiser` row is not run either, so five of seven run. Sources: `research/recovery.md`'s removal table ("5 of 7" on every row), and the bundle's flags (`optimiser` `ran` 0 on every design). The row still passes the alignment check, which does not read this clause.
  - **Rule:** none

- **[false]** research/bayesian_alignment_multiscale.md:32-34 says "Thirty-seven choices ... twenty-four are choices of the pattern ... and thirteen are its own." `search_form` left this file for the pattern file. The table now has 36 rows, and `bayesian_alignment_check.R multiscale` prints "The choices: 36 rows for 36". With 24 pattern names in the check's `pattern`, twelve are its own. At 9f65996 and 5d3ffa4 the table had 37 rows.
  - **Rule:** none

- **[false]** research/bayesian_alignment.md:30 says "Fifty-five choices in that pattern were each tied to the line of code". The pattern file gained `search_form`. Its table has 56 rows, and `bayesian_alignment_check.R occupancy` prints "The choices: 56 rows for 56". The base 9f65996 had 55. The `**Verified:**` header (:3-6) also still says the verdicts are as read on 2026-11-16, with the rows added since listed as removal's two. The `search_form` row, read in #93, is not mentioned.
  - **Rule:** none

- **[false]** CLAUDE.md:633-635 (What peek#93 added) says "two state tests and the steep quadratic's were reseeded". The branch diff reseeds one state test and the quadratic:
  - "the state probability is unmarked's ...": `steep(72)` became `steep(31)`.
  - "a steep effect fitted with a quadratic": `set.seed(45)` became `set.seed(4)`.

  `progress.md` Phase 1 lists the same two. No other state test's seed changed (grep of the diff for `^-.*set.seed`, `steep(` and "until the fit searched").
  - **Rule:** none

- **[fragile]** research/bayesian_alignment.md:214-216 says "Since #85 occupancy, as multi-scale occupancy since #40, searches each design of two or more columns on columns built from it that are orthogonal and on one scale". The code's set is narrower. `design_search()` (`R/utils.R:155-157`) returns a design whose columns are linearly dependent as written, and `test-pk_fit_occupancy.R` "columns that are linearly dependent are searched as written" holds it. The `search_form` row in the same file states it correctly ("not linearly dependent ... any other design is searched as written"). The prose sentence quantifies over a larger set.
  - **Rule:** none (writing.md "State each claim by the code's definition")

## Checked and found to hold

- **Removal `p_differs` numbers** in research/recovery.md, both removal alignment rows, `removal.Rmd` and NEWS, checked against `recovery_removal.rds`:
  - p 0.552.
  - N 28.88 at p 0.3 (27.8% low, coverage 0.125) and 42.80 at p 0.7 (7.0% high, coverage 0.664).
  - Goodness of fit rejects 0.180; no flag fires; `optimiser` not run on every design; "5 of 7".
- **The rule's margins**, recomputed by `recovery_verdict_p_differs()`'s own formulas: nearest miss 22.3 Monte Carlo errors (coverage at p 0.7, se sqrt(c(1-c)/2000)), farthest 408.6 (bias at p 0.3). All four numbers miss.
- **Occupancy flags for `split`**: optimiser 0.949 to 0.9915, `boundary: psi` 0.658 to 0.766, hessian 0 to 0.008. p moved by 2.36e-5.
- **The assertion change for `split`**: the test and the article guard at 0.85 against 0.766 is 6.3 Monte Carlo errors at 1,000 surveys. The gap fitted − headline of 0.234 exceeds 0.15.
- **Renders**: `removal.Rmd` and `occupancy.Rmd` both render from an install of c661245, and every `stopifnot()` holds. Figure 1 of the removal article draws 6 rows in the capture panel and 7 in the abundance panel, as its caption says. The checks table shows `optimiser` "not run" with the fit's reason, and the other six pass.
- **The alignment check** passes for occupancy, multiscale and removal at c661245. It does not read the prose counts flagged above.
- **Issue citations**: #103, #104 and #105 exist with matching titles. #27 and #28 record their 2026-11-27 gate decisions.
- **CLAUDE.md figures**: 2,842 lines and 1,701 strings, twenty tolerances, 2 h 51 min and load 950 all match `findings.md` and `progress.md`. The ssh/tar lesson has no record in `planning/active` that I could check.
