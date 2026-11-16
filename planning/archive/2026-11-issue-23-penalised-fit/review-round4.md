# Code-check round 4 (#23): the terminating enumeration

Reviewed at HEAD 739bcc1, the branch against 603aeb5. Every claim below was checked against the
unrounded `research/recovery_penalised.csv`, the code, the logs, and two probes run in a
detached worktree (removed afterwards; the checkout was not touched):

- **Probe A:** the script, with `print(r$flags)` added to `report()`, at
  `200 hessian 100 low_p,closure,small,low_p_psi_0.2,low_p_psi_0.8` (75 s).
- **Probe B:** `unmarked::occu()` against `occuPEN(pen.type = "Bayes")` survey by survey, on
  150 simulated surveys each at psi 0.2, 0.5 and 0.8 (100 sites, 3 visits, p 0.1), at
  lambda 0.01, 0.16 and 0.444.

`Rscript data-raw/recovery_tables.R` run in the worktree left `research/recovery.md`
byte-identical, so the tables are current with the CSV.

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read "A `data-raw/` script must load the source tree, not the
  installed package", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…",
  "A `function(...)` mock hides arguments the real callee no longer accepts", and "Rscript reads
  a script as it runs…". Also applied from the index: "`tolerance` in testthat is RELATIVE…" (the
  printed-value rule) and "`tryCatch(warning = )` DISCARDS…" (not used here). The other 110 were
  not read.
- code-check-shell.md: by heading. None read: the diff has no shell (121 not read).
- code-check-spatial.md: by heading. None read: no spatial code (about 140 not read).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with table rows skipped. No
  standalone rule read in full (the 13 under "Rules that stand alone", 6 under Security and 4
  under Spreadsheets and PDFs were not read).

## Findings

- **[severity: fragile]** research/recovery.md:333-335. "With a penalty, none is, and occupancy
  is lowered **whatever the survey holds**." This is a claim about each survey, and every number
  behind it is a mean over a design. Survey by survey it is false. In probe B the penalty
  *raised* occupancy on 56 of 148 surveys at psi 0.2, 11 of 150 at 0.5 and 3 of 150 at 0.8, at
  every lambda. These are the surveys whose ML occupancy was already low (for example 0.113
  went to 0.113, 0.120 and 0.131 at the three lambdas). The mean falls because the fits at psi = 1
  go. The CSV supports "lowered on average, whatever the truth", which is what line 312 and the
  bayesian_alignment.md paragraph say.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a compression of a
    measurement set, executed against its sources and not against itself) ; code-check.md "A
    fixture that cannot reach the failure mode" (samples that all share one value of a variable,
    here all being design means, cannot speak for single surveys)

- **[severity: fragile]** research/recovery.md:327-329, and :324-325 beside it. "`rare` barely
  moves, from +0.030 to +0.024" quotes sd 1.5, which is not rare's largest move. At sd 2.5 rare
  falls to +0.02106, which is 0.0011 outside the bar. That is closer to the bar than `small` at
  sd 2.5 (+0.02148), which the sentence just before calls "just outside". Rare's fall at sd 2.5
  is 31% (0.0303 to 0.0211). That is the same size as `falling_p`'s fall, which line 324 calls
  "by a third" (0.0570 to 0.0394, 31%). So two equal moves get opposite grades, and the reader is
  not told that a second hard design also ends just outside the bar. The verdict "one hard design
  comes inside the bar" still holds: rare is out at every scale (0.0265, 0.0211, 0.0237).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (Terminating:
    "rank or superlative" is a restatement, and it has to be executed over every member) ; none
    (a graded word judged on one member of a set it shares with siblings is a candidate rule)

- **[severity: fragile]** research/recovery.md:331-332. "a penalty trades a flagged failure for
  an unflagged bias **whose sign depends on the truth**". At sd 1.5 the three low-detection
  occupancy biases are -0.00237, -0.09522 and -0.22162, all negative, so the sign there does not
  depend on the truth. The sign changes with the truth only at sd 10 (+0.270, +0.095, -0.039) and
  sd 2.5 (+0.041, -0.025, -0.145). "A penalty" is quantified over the three scales.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (universal quantifier
    over the scale set)

- **[severity: fragile]** data-raw/recovery_run-penalised.R:126-128. In the bootstrap branch,
  `.Random.seed` is saved before `nonparboot()` and put back after it, but not on an error path.
  `occupancy_core()` catches an error from either start and keeps the other start
  (R/pk_fit_occupancy.R:292-309). So if `nonparboot()` ever raises, the generator stays advanced,
  and every later survey in that `recovery_run()` differs from the unpenalised run's, with no
  record. This breaks the property the comment promises ("every fit sees the surveys the
  unpenalised run saw"). It cannot happen in the logged Hessian run. #31's scale run would be the
  first to exercise it: about 156,000 bootstrap calls at every design × 2,000. `on.exit(assign(...))`
  inside the wrapper closes it. A refit that errors inside `nonparboot()` hangs rather than raises
  (#31), so the window is any other error in `nonparboot()`.
  - **Rule:** code-check.md "A guard that fails toward pass" ("The write path": the restore is the
    last step, after what could abort) ; code-check.md "Zero-length, empty, and unset are three
    different things" does not apply. So: none for an R state-restore with no `on.exit`, which is
    a candidate rule

No bugs. Apart from the bootstrap path above, the code diff (the script and `recovery_tables.R`)
was reviewed and is clean. The wrapper's formals match `occu()`'s names, with `linkPsi`,
`engine` and `threads` falling to `...`, which the package's call never passes. `system2()`
status is read from the attribute. `load_all()` is unconditional. The table regex widened to
`[a-z_]+`. `penalised_fits()` refuses mismatched keys.

## Every quantified or graded claim, at HEAD

Values are unrounded from the CSV unless marked. "As printed" means the claim holds at the
table's 3 decimals, which is the repo's accepted reading.

### research/recovery.md, header and "A penalised fit"

| # | claim | verdict |
|---|---|---|
| 1 | Header: "occupancy measured and inside the bar on every standard design" | holds. All 6 standard designs × every quantity × 4 fits: max abs(bias) 0.01077, min coverage 0.9420 (ML), 0.9425 (penalised) |
| 2 | "on the same 2,000 surveys as the tables above" | holds. Same seed; guard (a) passes on 13 designs (log 02); the guard reproduces recovery.csv on 11 designs (log 02:279) |
| 3 | "Everything else is the package's own: the two starts, the checks, and predict()" | holds. The stand-in is called 2 × reps times a design, a check that passed at every scale |
| 4 | Penalty "on every logit coefficient, intercepts included" | holds. unmarked 1.5.2 `occuPEN`, Bayes: `penalty = sum(params^2) * lambda * 0.5` |
| 5 | "on `rare`, detection moves away from one half at every scale" | holds over all 3 scales: -0.00602 (ML) to -0.00607, -0.00718, -0.00932. At sd 10 the move is only 0.00005 |
| 6 | "sd 10 and 1.5 are a book's prior for an intercept, and sd 2.5 … a point between them" | holds (by construction, script :46-53) |
| 7 | "Their surveys are `low_p`'s … because `low_p`'s truth is one half" | holds. Both are 100 sites, 3 visits, p 0.1 (R/recovery-occupancy.R:112, script :75); low_p psi 0.5 |
| 8 | "At a penalty of zero, the stand-in gives the package's fit on every survey, intervals and checks included" | holds on 13 of 13 designs (log 02); `identical()` on targets and diagnostics |
| 9 | "The unpenalised rows of the eleven package designs … reproduced" | holds: 11 (log 02:279; recovery.csv holds 11) |
| 10 | "Every standard design meets the bar at every penalty" | holds over 6 designs × 13 quantities × 3 scales: max abs(bias) 0.01077, min coverage 0.9425 |
| 11 | "The largest bias is -0.011 (pass 1 of `falling_p_by_pass`, sd 1.5)" | holds: -0.01077, the maximum of abs(bias) over every standard row and fit |
| 12 | "the lowest coverage under a penalty 0.943" | holds as printed: 0.9425 (`covariates`, p at 2 days, sd 10), printed 0.943 |
| 13 | "At sd 2.5 and 1.5 no fit on any design is at the boundary" | holds: 13 designs × psi, p × 2 scales are all 0. Probe A also has every other check at 0 under a penalty |
| 14 | "At sd 10 the share is at most 0.002" | holds: max 0.0015 (`falling_p`, `low_p_psi_0.8`) |
| 15 | "every penalty lowers occupancy and raises detection, whatever the truth" (three low-p designs) | holds on means, 3 designs × 3 scales × 2 quantities, every one moved the stated way. It is not per survey (finding 1) |
| 16 | "removes the fits at occupancy 1 (all of them at sd 2.5 and 1.5)" | holds: boundary share 0 at both scales on all three. At sd 10 0.0015 remains on 0.8, which the parenthesis implies |
| 17 | 0.2: "+0.410 to +0.041 at sd 2.5" | holds: 0.41021, 0.04143 |
| 18 | 0.5: "+0.122 to -0.025 at sd 2.5 and overshoots to -0.095 at sd 1.5" | holds: 0.12201, -0.02450, -0.09522 |
| 19 | 0.8: "ML was within -0.014 … -0.145 at sd 2.5 and -0.222 at sd 1.5, with coverage 0.739" | holds: -0.01409, -0.14545, -0.22162, 0.7390. Note that ML's coverage there is 0.894, below the bar, and "within" does not claim the bar |
| 20 | "No penalty brings all three within the bar" | holds: sd 10 and 2.5 fail on 0.2's psi (0.270, 0.041); sd 1.5 fails on 0.8's psi (-0.222) and on p everywhere |
| 21 | "the scale that brings occupancy nearest at 0.2 is the one furthest off at 0.8" | holds: sd 1.5 both times, with ML included or not |
| 22 | "Detection rises on all three, to +0.042 or more at sd 1.5, outside the bar" | holds as printed: 0.04184, 0.04233, 0.04653. Unrounded, low_p's is below 0.042. Every one exceeds 0.02 |
| 23 | "On `low_p` its coverage rises from 0.722 to 0.962 at sd 2.5" | holds as printed: 0.7215, 0.9615 |
| 24 | closure: "+0.273 to +0.241 at sd 1.5, with coverage 0.030" | holds as printed: 0.27337, 0.24101, 0.0305 |
| 25 | closure, sites ever used: "worsens from -0.066 to -0.099" | holds: -0.06616, -0.09851. It worsens at every scale |
| 26 | "`falling_p` falls by a third, from +0.057 to +0.039, and stays outside the bar" | approximately: 31%. Outside at every scale (min 0.03938). See finding 2 for its grade beside rare's |
| 27 | "`small` … +0.039 to +0.009 at sd 1.5, the one hard design a penalty brings within the bar" | holds. Over 7 hard designs × 3 scales, only small at sd 1.5 has every quantity inside (psi 0.00878 / 0.981, p 0.00981 / 0.966) |
| 28 | "(at sd 2.5 it is just outside, +0.021)" | holds: 0.02148. Rare is nearer the bar at sd 2.5 (0.02106), unmentioned (finding 2) |
| 29 | "`rare` barely moves, from +0.030 to +0.024" | numbers hold (0.03032, 0.02374); the grade does not (finding 2) |
| 30 | "whose sign depends on the truth and whose size depends on the scale" | size holds; sign does not hold at sd 1.5 (finding 3) |
| 31 | "With maximum likelihood, 0.281 of `low_p`'s fits are at the edge and say so" | holds as printed: 0.2815 |
| 32 | "With a penalty, none is" | holds: 0 at all three scales, psi and p |
| 33 | "occupancy is lowered whatever the survey holds" | does not hold per survey (finding 1) |
| 34 | Limits: "`elev` at sd 1, `log(days)` unscaled, and two treatment contrasts for the passes" | holds: `rnorm(sites)` (recovery-occupancy.R:83), `p = ~ log(days)` (:94), `pass` a 3-level character (:46, :147) |
| 35 | "read against it with #8" | holds: #8's body names the penalty's form (#23) for knowledge#216's literature read |
| 36 | Cost if adopted: "the tests that hold the fit to `occu()` would go" | holds in substance (the oracle tests named at #23's gate). Not re-enumerated |

### research/bayesian_alignment.md, the #23 paragraph

| claim | verdict |
|---|---|
| "occupancy is one half in three of the five hard designs" (pre-existing) | holds: low_p, small and closure are 0.5; rare is 0.1 and falling_p 0.7 |
| "every standard design still meets the bar" | holds (row 10 above) |
| "at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it flags at most 0.002 of fits)" | holds (rows 13 and 14) |
| "every penalty lowers occupancy and raises detection whatever the truth" | holds on means (row 15) |
| "the bias falls where occupancy is 0.2 and grows where it is 0.8" | holds at every scale: abs 0.410 to 0.270, 0.041, 0.002; abs 0.014 to 0.039, 0.145, 0.222 |
| "no scale brings all three within the bar" | holds (row 20) |

### research/README.md row and data-raw/logs/recovery_run/README.md

| claim | verdict |
|---|---|
| README: "three weak penalties on every design" | holds: 3 scales × 13 designs |
| logs README: "every design fitted unpenalised and with three penalties … on the same surveys" | holds (log 02) |
| "writes … only after its unpenalised run reproduces `research/recovery.csv`" | holds. It also needs `recovery_flags.csv` and a full run (script :232, :273) |
| "`_bootstrap` … on a short run, kept for its time per survey" | holds: 50 surveys of low_p, 32-36 s per penalty |
| "the first run … stopped at its own guard on `closure`, survey 45" | holds (log 01, last lines) |
| "lacked `occu()`'s singular-Hessian warning … `_02_` is the run after the fix" | holds: log 02 commit b7a1372 "Give the stand-in occu()'s singular-Hessian warning" |

### planning/active/task_plan.md, ticked boxes

| box | verdict |
|---|---|
| Phase 1, the script's arguments and dirty refusal, including the two CSVs | holds (script :58-63) |
| Wrapper: occuPEN Bayes, same starts, covariance via optimHess / nonparboot into `m@opt$hessian` | holds (the code stores the Hessian and lets `vcov()` invert it, which is the same thing) |
| Guard (a), per survey, `identical()` on targets and diagnostics | holds (:186-195) |
| Guard (b) "called exactly 2 x reps … and its run's errors equal the unmocked run's" | the call count holds at λ = 0 and every scale. Equal errors are enforced only at λ = 0 (per-survey null-ness); the penalised runs are not checked. The errors measured 0 everywhere, so the result is unaffected |
| Guard (c), and its `R/recovery.R:114-118` cite | holds; the cited lines are the eigenvalue/platform sentence |
| Wrapper traps (drop `se`, starts only when supplied, seed kept around nonparboot) | holds, except on the error path (finding 4) |
| Phase 2, designs read from the package and two added with `facts` | holds |
| "The three lambdas in one named vector" | a data.frame, not a named vector; immaterial |
| Phase 3, log content; CSV columns; "at lambda > 0 the hessian and standard-error checks cannot fail" | content holds. "Cannot" is unproven as a universal. Probe A measured every check at 0 under all three penalties on 5 hard designs × 200 surveys, so the decision not to add `*_rest` columns stands |
| Bootstrap on low_p logged with time per survey; logs README names the pattern | holds |
| Phase 4, tables script, section, header, "reading the method waits on knowledge#216 with #8" | holds in substance: recovery.md names #8, and #8 names knowledge#216 |
| README row; alignment paragraph; alignment check re-run and logged | holds (739bcc1) |
| Bootstrap issue filed and attached to `track:detection` | holds: #31 carries `track:detection` |

### Issue bodies

| claim | verdict |
|---|---|
| #31: "50 surveys of `low_p` at 100 resamples … about 0.7 s a survey for each penalty" | holds: 36, 34 and 32 s / 50 = 0.72, 0.68 and 0.64 |
| #31: "Every design at 2,000 surveys would take about 15 hours, and the seven hard designs at 1,000 about 4" | the arithmetic holds (13 × 2000 × 3 × 0.7 s = 15.2 h; 7 × 1000 × 3 × 0.7 = 4.1 h), and there are seven hard designs. It extrapolates from low_p alone, one of the smallest designs. In the Hessian run the 13 designs' penalised time totals 15.6 × low_p's, not 13 ×, so about 18 h is likelier. Not a defect; say "at low_p's rate" if it is used for scheduling |
| #31: both starts bootstrapped, so double cost | holds (calls = 2 × reps) |
| #31: `nonparboot_internal()` retries with no limit, and tests `object@opt$convergence` | holds (unmarked 1.5.2: `while (!finish)`, `conv <- object@opt$convergence == 0`) |
| #31: a failed `solve()` of a bootstrap covariance drops that start silently | holds: `occupancy_core()` catches an error per start (R/pk_fit_occupancy.R:292-309). Finding 4 is the sibling path |
| #23: "0.28 of fits on the low-detection design", "+0.122 over all fits, 0.2815 … the bias is -0.027" | holds (CSV 0.2815, 0.12201; recovery.md:63 shows -0.027) |
| #23: occuPEN "lambda defaults to 0", "penalises every coefficient, intercepts included" | holds (formals; Bayes branch) |
| #23: "three of the five hard designs (`low_p`, `small`, `closure`; `rare` 0.1, `falling_p` 0.7)" | holds |
| #23: "## Plan", two boxes unticked | both are done on the branch. This is body drift for `/gh-pr-merge` step 3b, not a claim error |

/Users/airvine/Projects/repo/peek-23/planning/active/review-round4.md
