# Code-check round 3: branch 23-measure-a-penalised-fit-on-the-hard-desi (vs 603aeb5, HEAD c765c3c)

## Checklist read

- code-check-python.md: in full. Nothing in it applies, because the diff has no Python.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, without the `|` table rows or the evidence blocks. "Compression runs both ways" and the termination paragraph of "A guard's scope, escape hatches, and remedies", the last paragraph of "A proxy is not the property", and the derived-value paragraph of "Written data outlives the fix" are the ones this round's findings rest on. The 31 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" were not read.
- code-check-r.md, by heading, 6 read:
  - A `function(...)` mock hides arguments the real callee no longer accepts
  - `system2(stdout = TRUE)` warns on a non-zero exit instead of raising...
  - `tryCatch()` nests its handlers...
  - testthat counts an uncaught error under `error`, not `failed`
  - `read.delim()` quotes by default...
  - CSV whitespace...

  About 140 were not read. Rounds 1 and 2 read 13 others that touch this script.
- code-check-shell.md: 0 read, about 90 not read. The script's only shell use is `git status`/`git rev-parse` through `system2`, which round 1 checked.
- code-check-spatial.md: 0 read, about 95 not read. Nothing in the diff is spatial.

## The mechanism behind rounds 1 and 2

The six earlier findings, and the ones below, are one shape. A sentence that summarises a measurement set was written from the author's model of the effect. That model is what the penalty's form predicts, what the gate decided, or what the plan said would be built. The sentence was then checked against itself, or against the member that motivated it (`low_p`, the sd 2.5 column, the first version of a guard). It was not executed against each member of the set its quantifier or grade names: each scale, each design, each quantity, each start, each bullet, the bar.

Each earlier instance has this shape:

- "from the default start only" was the model of `update()`.
- "at all three scales" generalised the sd 2.5 and 1.5 result.
- "stays" and "a little" were grades by impression rather than by the bar.
- "reproduced" was written for 11 of 13 designs.
- The refusal's scope was what the plan listed, not what the guard reads.

In code-check.md this is "Compression runs both ways" under "A guard's scope, escape hatches, and remedies": a summary over a measurement set has to be executed against each source it compresses. It is also the last paragraph of "A proxy is not the property": a grade read from a word stands in for the bar. The remedy is the enumeration below, one verdict per claim, not another round.

## Findings

- **[severity: fragile]** research/recovery.md:243-244 ("Every penalty therefore pulls occupancy and detection toward one half") and :336 ("the estimate is pulled toward one half whatever the survey holds"). This is the penalty's form, Normal(0, sd) on each logit coefficient, restated as an effect on the fitted probabilities. The mode is joint, so it does not hold for them. On `rare` (psi 0.1, p 0.3, intercept-only), the mean of detection moves *away* from one half at every scale: -0.0060, -0.0061, -0.0072, -0.0093 (research/recovery_penalised.csv). The mean of occupancy also moves away at sd 10 and 2.5: 0.1303, 0.1265, 0.1211. A probe of 150 `rare` surveys (occu() against occuPEN at sd 1.5, the same data) found the penalised p farther from one half than the ML p in 70% of surveys, and psi farther in 9%. Pulling psi up from 0.1 pulls p down to hold the naive occupancy. `covariates`' p at 7 days also moves away (0.3456 to 0.3432), which follows from the raw-column limit. The closing paragraph's "whatever the survey holds" is the sentence the owner decides from. Say instead that the prior pulls each logit coefficient toward 0, which pulls occupancy toward one half on these designs, and that detection can move the other way to compensate, as on `rare`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** research/recovery.md:340-342, with :245-246 and research/bayesian_alignment.md:517 ("at the books' three scales"). The limits bullet says the penalty is not the books' prior on `covariates` and `falling_p_by_pass`, which implies it is the books' prior on the other designs. The plan's Phase 4 says so outright ("the books' prior only on intercept-only designs"). BDA3 p. 418, as findings.md quotes it, gives scale 10 for the constant term and 2.5 for the coefficient of an input rescaled to sd 0.5. occuPEN puts one sd on every coefficient. So on every intercept-only design, sd 2.5 puts BDA3's *coefficient* scale on the two intercepts. That is no book's prior for a constant: only sd 10 (BDA3) and sd 1.5 (Rethinking) are. sd 2.5 is the column the prose leans on for its headline readings: +0.410 to +0.041, +0.122 to -0.025, and -0.145. The bullet's list also leaves out `elev`, which is simulated N(0, 1) (R/recovery-occupancy.R:83) and so is sd 1, not 0.5. And `pass` has two treatment contrasts, not "a contrast for each pass". Say that each scale is a book's prior only for the term it names. On intercept-only designs that is sd 10 and sd 1.5; sd 2.5 there is the coefficient scale applied to intercepts.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile, low]** Four grades that are not checked against the bar or the table. The figures are right in all four; the words grade them wrongly.
  - research/recovery.md:312, "Inside the range, nothing moves." Detection at pass 1 of `falling_p_by_pass` moves 0.013 (+0.002 to -0.011), two thirds of the bar. Every standard design stays inside the bar, so "stays inside the bar" is the claim the data supports.
  - research/recovery.md:327, "`closure` stays +0.241 above". It moved from +0.273, by 0.032, which is the same size as `small`'s move that round 2 asked to be called out. Its other quantity worsens from -0.066 to -0.099 and is not mentioned. "Stays" is the word round 1 corrected for `falling_p`.
  - research/recovery.md:324, "one that does well at 0.2". At sd 1.5, `low_p_psi_0.2`'s detection is +0.042, outside the bar. No scale brings that design within the bar on both quantities. "Does well" holds for occupancy only.
  - research/bayesian_alignment.md:520, "It falls where occupancy is low and grows where it is high". This rule reads the truth as a proxy for the property, which is the side of one half that ML's error lies on. `falling_p` (psi 0.7) falls from +0.057 to +0.039, and `covariates` at elev 1 (0.731) falls from +0.007 to -0.002. The rule holds on the three low-detection designs the sentence goes on to name, so scope it to them.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile, low]** Issue #31 body, "Three things about the path, measured at #23". Four bullets follow, because round 2's fix appended the `solve()` bullet and left the count. This is the count shape in the issue that specifies the next measurement. Write "Four things".
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile, low]** planning/active/task_plan.md. Three ticked boxes describe a state the branch does not have, and the archive README will be written from them.
  - :70, "prose read from it (no typed number)". The prose numbers are typed, which is the accepted decision. The box should say so.
  - :34, guard (a) "gives every column of the unmocked run's summary and flags". findings.md shows that version did not fire. The guard now compares each survey's targets (estimate, lower, upper) and every diagnostic row.
  - :26-27, "refuses uncommitted changes to `R/`, `DESCRIPTION` or itself". The refusal now covers `research/recovery.csv` and `recovery_flags.csv` as well (9956a1d). The argument is `resamples`, not `B`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No bug-severity findings. The measurement code does what research/recovery.md says it does. Round 2's fix (`small`) holds: `small` is the only hard design inside the bar at any scale, after walking all 7 hard designs × 3 scales.

## Every quantified or graded claim, with its verdict

Sources: research/recovery_penalised.csv (unrounded), the `_02` log, the code at HEAD, unmarked 1.5.2's source, and three probes. The probes were the `rare` direction probe in the scratchpad, a 150-survey flag probe in a detached worktree (since removed), and `nonparboot_internal`'s source.

### research/recovery.md, "A penalised fit"

| claim | verdict |
|---|---|
| "on the same 2,000 surveys as the tables above" | holds for the 11 package designs. The two added designs have no table above, and the next bullet says so |
| "Everything else is the package's own: the two starts, the checks, and `predict()`" | holds. The two-start choice compares `negLogLike`, which for occuPEN is `fm$value`, the penalised objective, so the choice is made on the right objective |
| "a Normal(0, sd) prior on every logit coefficient, intercepts included" | holds (`pen.type = "Bayes"`: `sum(params^2) * lambda * 0.5`) |
| "Every penalty therefore pulls occupancy and detection toward one half" | **fails** for detection on `rare` (finding 1) |
| three scales and their sources | the pages match findings.md's quotes. "For a coefficient" is right, but the scale is applied to intercepts (finding 2) |
| interval = normal approximation from the Hessian of occuPEN's own objective | holds (round 1's probe) |
| two added designs are `low_p`'s surveys at 0.2 and 0.8 | holds (100 sites, 3 visits, p 0.1) |
| "At a penalty of zero, the stand-in gives the package's fit on every survey, intervals and checks included" | holds. The `_02` log prints the line for all 13 designs |
| the unpenalised rows of the eleven package designs are recovery.csv's, reproduced; the two added are new | holds ("on 11 designs" in the log) |
| "Inside the range, nothing moves" | **overstated**: 0.013 at pass 1 (finding 3) |
| "Every standard design meets the bar at every penalty" | holds: max \|bias\| 0.0108, min coverage 0.9425 |
| "largest bias is -0.011 … lowest coverage under a penalty 0.943" | holds (-0.01077, 0.9425) |
| "At sd 2.5 and 1.5 no fit on any design is at the boundary" | holds: every share is exactly 0 |
| "At sd 10 the share is at most 0.002" | holds (0.0015, on `falling_p` and `low_p_psi_0.8`) |
| "the fits that ran to 1 go" at 0.2 | holds (0.2975 to 0 at every scale) |
| +0.410 to +0.041 at sd 2.5; +0.122 to -0.025, -0.095; -0.014, -0.145, -0.222, coverage 0.739 | hold |
| "No penalty brings all three within the bar" | holds |
| "one that does well at 0.2 does badly at 0.8" | **over-graded**: detection +0.042 at sd 1.5 (finding 3) |
| "Detection is pulled up the same way: +0.042 at sd 1.5 on `low_p`"; coverage 0.722 to 0.962 at sd 2.5 | holds ("there" points at sd 1.5 while the number is sd 2.5's; not wrong) |
| "`closure` stays +0.241 … coverage 0.030" | figures hold; "stays" is **over-graded** (finding 3) |
| "`falling_p` falls by a third, from +0.057 to +0.039, and stays outside the bar" | holds (0.0176 / 0.0570 = 0.31) |
| "`small` … the one hard design a penalty brings within the bar"; +0.021 at sd 2.5 "just outside" | holds after walking 7 designs × 3 scales: `rare`'s best is +0.0211 and `small`'s at sd 2.5 is +0.0215 |
| "`rare` barely moves, from +0.030 to +0.024" | holds (its minimum is +0.021 at sd 2.5) |
| "0.281 of `low_p`'s fits are at the edge … With a penalty, none is" | holds (0.2815, then exactly 0 at all three scales) |
| "the estimate is pulled toward one half whatever the survey holds" | **fails** on `rare` (finding 1) |
| "a … bias whose sign depends on the truth" | holds loosely: it also depends on the scale (`low_p_psi_0.2` +0.041 at 2.5, -0.002 at 1.5) |
| "On `covariates` and `falling_p_by_pass` the penalty is not the books' prior" | holds, but the implied complement fails at sd 2.5, and the list of raw columns is incomplete (finding 2) |
| cost if adopted (every fit moves; oracle tests go; bar again) | holds as a statement of consequence |

### research/bayesian_alignment.md, the #23 paragraph

| claim | verdict |
|---|---|
| "at the books' three scales every standard design still meets the bar" | the bar half holds; "the books'" carries finding 2 |
| "at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it flags at most 0.002 of fits)" | holds |
| "the bias moves toward one half" | the estimate's mean does on the three low-detection designs; not on `rare` (finding 1) |
| "It falls where occupancy is low and grows where it is high" | holds on the three low-detection designs; `falling_p` and `covariates` elev 1 are counterexamples as a general rule (finding 3) |
| "no scale brings the three low-detection designs within the bar" | holds |

### research/README.md, data-raw/logs/recovery_run/README.md

| claim | verdict |
|---|---|
| CSV holds three weak penalties "on every design" | holds (13 designs, 120 rows) |
| writes only after its unpenalised run reproduces `research/recovery.csv` | holds (the guard covers recovery.csv's 11 designs, which is all that file holds) |
| `_01` stopped at its own guard on `closure`, survey 45, over the singular-Hessian note | holds against the `_01` log's last line and findings.md's reproduction |
| `_bootstrap` is a short run kept for its time per survey | holds (50 surveys of `low_p`, 100 resamples) |

### planning/active/task_plan.md

| claim | verdict |
|---|---|
| lambdas 0.01, 0.16, 0.444 | hold |
| refuses uncommitted changes to `R/`, `DESCRIPTION` or itself; takes `B` | stale: two CSVs were added, and the argument is `resamples` (finding 5) |
| guard (a) compares "every column of the unmocked run's summary and flags" | stale: it is per-survey targets and diagnostics now (finding 5) |
| guard (b): 2 × reps calls, and its errors equal the unmocked run's | holds: the call count holds for every penalty, and errors are compared survey by survey (`is.null` parity) at lambda 0 |
| guard (c): rounds to 5, compares every column and flag | holds |
| bootstrap: each resample refit from the start its fit was given | holds (round 1's trace) |
| "at lambda > 0 the hessian and standard-error checks cannot fail" | argued in the plan, not measured on the branch. My probe found 0 hessian, 0 standard-error and 0 optimiser flags over 150 surveys of `low_p`, `low_p_psi_0.2`, `low_p_psi_0.8` and `closure` at each of the three scales. Holds as far as measured |
| "prose read from it (no typed number)" | false: the numbers are typed, as accepted (finding 5) |
| "the books' prior only on intercept-only designs" | fails at sd 2.5 (finding 2) |

### Issue #31

| claim | verdict |
|---|---|
| run on 50 surveys of `low_p` at 100 resamples, about 0.7 s a survey for each penalty | holds (32 to 36 s / 50) |
| every design at 2,000 surveys about 15 hours | holds as an extrapolation from `low_p`. The hessian run's per-design times make all 13 designs 1.16× thirteen `low_p`s, so about 17 h if bootstrap cost scales the same way |
| seven hard designs at 1,000 about 4 h | holds (7 × 1,000 × 3 × 0.7 s = 4.1 h; the per-design time ratio is 1.0) |
| "Three things about the path" | **fails**: four bullets follow (finding 4) |
| bootstraps both starts, so it costs twice what one fit's bootstrap does | holds |
| a resample refits from its fit's start | holds |
| the bootstrap covariance's inverse goes in `m@opt$hessian` | holds |
| if `solve()` fails, that start is dropped "with no record" | holds: `occupancy_core()` keeps only the kept start's messages |
| `nonparboot_internal()` retries without limit; it tests `object@opt$convergence`, not the refit's | both hold (read from unmarked 1.5.2's `unmarkedFit` method). A corollary: a non-converged original fit makes every resample loop forever |

### Issue #23

The body's numbers (+0.122, 0.2815, -0.027, 0.28, "three of the five hard designs") predate this branch and hold against recovery.csv. The `## Plan` boxes are still unticked, which is for the merge to reconcile.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round3.md
