# #23: Measure a penalised fit on the hard designs (a measurement, not a change)

## Outcome

`data-raw/recovery_run-penalised.R` fits every occupancy design with `unmarked::occuPEN(pen.type = "Bayes")` standing in for `unmarked::occu()` inside `pk_fit_occupancy()`. Nothing under `R/` changed. It ran beside the unpenalised fit on the same 2,000 surveys a design, at the three prior scales fixed at the gate (Normal sd 10, 2.5, 1.5), and on two added designs: `low_p` at occupancy 0.2 and 0.8. The interval is the normal approximation at the penalised mode. unmarked's bootstrap is a parameter, and measuring it is #31.

The verdict is in `research/recovery.md`, "A penalised fit". Every standard design still meets the bar, and the boundary check stops firing. On the low-detection designs, though, every penalty lowers mean occupancy and raises mean detection whatever the truth. The bias falls at occupancy 0.2 and grows at 0.8, so no scale brings all three within the bar, and the failure is no longer flagged.

What was learned on the way:

- **A stand-in must be held to the real fit survey by survey.** The first guard compared run summaries and passed a Hessian 1% off, because a summary holds no interval endpoint.
- **unmarked's `nonparboot()` can loop for ever.** It retries a failing refit with no limit, and it tests the original fit's convergence, not the refit's (#31).
- **The first draft's headline was wrong.** "Pulls toward one half" is what the prior does to each coefficient, not what happens to the fitted probabilities. Four review rounds, ending in an enumeration of every claim, corrected it.

## Measurement

Bias and coverage on 13 designs × 4 fits × 2,000 surveys, in `research/recovery_penalised.csv`.

- **The low-detection designs.** Unpenalised, then at sd 2.5 and sd 1.5:

  | occupancy | unpenalised | sd 2.5 | sd 1.5 |
  |---|---|---|---|
  | 0.2 | +0.410 | +0.041 | -0.002 |
  | 0.5 | +0.122 | -0.025 | -0.095 |
  | 0.8 | -0.014 | -0.145 | -0.222 |

  The boundary share goes from 0.281 on `low_p` to 0 at sd 2.5 and 1.5.
- **The standard designs** stay inside the bar at every scale: largest bias -0.011, lowest coverage 0.943.
- **Reproduction.** The unpenalised run reproduced `research/recovery.csv` and `recovery_flags.csv` exactly, before and after peek#22 merged in, and the CSV came out byte-identical.
- **The bootstrap** costs about 0.7 s a survey per penalty at 100 resamples: 15 to 18 hours for every design.

The wrong turns are kept in `findings.md`:

- the summary-only guard;
- the bootstrap hang;
- the first full run, which stopped at its own guard on `closure`, survey 45 (a missing singular-Hessian note);
- the "toward one half" headline.

## Evidence

- `data-raw/logs/recovery_run/20261116_0*_recovery_run-penalised_occupancy.txt` and `..._occupancy_bootstrap.txt`
- `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check.txt`

## Owed

- The owner's decision from the numbers (leave peek as it is and record why, or open an issue to
      offer a penalty), written into `research/recovery.md`'s section and, if it changes,
      `likelihood_no_prior`'s text.

  Done 2026-11-16, after the merge: the owner decided peek stays maximum likelihood
  (`research/recovery.md`, "A penalised fit"); a penalty as a check is #33.

Closed by: the PR for #23
