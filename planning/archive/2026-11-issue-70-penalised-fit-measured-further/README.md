## Outcome

Backlog move 5 measured the penalised occupancy fit further, all in
`data-raw/recovery_run-penalised.R`, with nothing under `R/` changed. Planning found that since #93
the script's stand-in for `occu()` had dropped the `control` the fit sets for designs on a form, so
its lambda-0 guard would have stopped on three designs. That was shown red, then fixed. The
penalised table was measured again on the form, where the penalty acts on the form's coefficients
(owner, 2026-11-28). A new test holds that the penalty is free of a covariate's units, with a
control on the raw columns and a mutation row (`test-penalty-units.R`). #31's bootstrap interval
was run in full; #33's sensitivity check was measured against a rule fixed at the gate. The script
gained socket workers and splits each design into parts. Each check fires when the parts it reads
are in, and a stop kills the workers.

The code review ran six rounds. Rounds 2, 3 and 4 each found a defect inside the previous round's
fix, all of one mechanism: a check assumed to fire when the main process prints, or when a
design's last part arrives, rather than when its own inputs are in. It ended on an enumeration of
the script's 24 `stop()` and `quit()` calls, which round 5 verified. The write-up's review ran two
more rounds. It ended on a claim-by-evidence list of the 59 sentences the branch added
(`write-up-claims.md`), which found seven of them wrong before any reviewer; round 7 found three
more. Findings are folded into `research/recovery.md`, "A penalised fit" (its two new
subsections), and `research/bayesian_alignment.md`.

## Measurement

- **On the form** (M4 Max, 2,000 surveys a design): 34 of the three form designs' 40 rows of
  `research/recovery_penalised.csv` moved, ML rows among them; none of the other 84. The largest
  bias under a penalty on a standard design is now +0.007, where it was -0.011. Every standard
  design still meets the bar at every penalty.
- **#31, the bootstrap** (100 resamples, every design): on standard designs it covers 0.934 to
  0.974, against the Hessian's 0.942 to 0.966. At low detection it covers far less: on `low_p`,
  occupancy 0.726 to 0.838 against 0.891 to 0.916. It is no better interval, and the Hessian's
  stays the measurement of record. Costs on a shared M4 were 1.2 to 8.3 s a survey per penalty;
  the M1 Max's 20-survey timings before the launch (`covariates` 2.75 s) changed how the run was split.
- **#33, the sensitivity check** (refit at sd 2.5, move on the probability scale, cut 0.02): by its
  rule it adds signal. Standard designs flag at most 0.008, with margins of 3.8 to 6.4. `small`
  flags 0.225 of the surveys the boundary check passes, off 2.21 times as much, with margins of
  35.6 and 3.0. `rare` is short at 0.027. On the low-detection designs a move does not reliably
  mark a worse fit (ratios 0.74, 0.38, 8.48). Building it is #107.
- **unmarked 1.5.2's `nonparboot()`** never returns on a fit whose search did not converge, and
  a time limit cannot stop it. Captured as the conventions repo's issue 1360; the script skips such fits.
- Wrong turns kept in `findings.md` and the round files: the per-design reproduction check first
  moved to "a design's last part", which round 4 showed still waited hours in a bootstrap run.

## Evidence

- `data-raw/logs/recovery_run/20261128_i70_*` (the hessian run and the bootstrap run)
- `data-raw/logs/bayesian_alignment/20261129_i70_*`
- `research/recovery_penalised.csv`, `research/recovery_penalised_bootstrap.csv` and
  `research/recovery_sensitivity.csv`

Closed by: the pull request for #70 (closes #31, #33 and #70)
