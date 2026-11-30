# The write-up's claims, each with its source (#70, at the commit after bfab832)

The population, by construction: every sentence the branch added to `research/recovery.md`,
`research/bayesian_alignment.md`, `research/README.md` and `data-raw/logs/recovery_run/README.md`
(`git diff origin/main...HEAD`, table rows and markers left out: the tables are written by
`data-raw/recovery_tables.R` from the CSVs), 59 rows before the corrections below. Values printed
in prose are read as the tables print them (`sprintf("%.3f")`).

| # | claim | source | value there | verdict |
|---|---|---|---|---|
| 2 | the run before gave the same rows on every design but the three on a form | `recovery_penalised.csv` against `origin/main`'s, row by row | 34 rows moved, all of `covariates`, `falling_p_by_pass`, `split` | holds |
| 5 | the fit searches each design of two or more independent columns on its form | `R/utils.R` `design_search()` | `ncol(x) < 2` or `rank < ncol` searched as written | holds |
| 6 | form's covariate columns centred, mean square 1, sd 1; intercept at the covariates' means; a factor's at the mean of its dummies | `design_search()`: `Q * sqrt(n)`, first column ones, the rest orthogonal to it | by construction | holds |
| 7 | BDA3 scales inputs to sd 0.5 (p. 415); sd 2.5 on an sd-1 column is sd 5 on BDA3's inputs | BDA3 p. 415 (pdf p. 425), quoted in findings | "scaled to have a standard deviation of 0.5"; b(sd 0.5) = 2 b(sd 1) | holds |
| 8 | a rescaling or a shift leaves the penalised fit where it was; on raw columns it would not | `tests/testthat/test-penalty-units.R` | 13 expectations pass; control moves 1.4e-3 to 0.19 | holds (shift: with an intercept, said in the test) |
| 9 | 34 of these three designs' 40 rows moved; none of the other designs' 84 | row comparison | 19 of 20, 13 of 16, 2 of 4; 0 of 84 | **was "34 rows moved, the other 90 did not": corrected** |
| 10 | largest bias under a penalty +0.007 (`long_weak` sd 10), -0.007 (`falling_p_by_pass` sd 1.5); lowest coverage 0.942 | `recovery_penalised.csv`, standard, penalised | 0.0071, -0.0067; 0.9420 | holds |
| 11 | at sd 10 at most 0.002, `split` 0.029 | boundary shares | 0.0015; 0.0285 printed 0.029 | holds |
| 12 | the scale is not the books' even on the form; BDA3 puts 10 on the intercept | BDA3 p. 416 | "Cauchy with center 0 and scale 10" | holds |
| 14 | 100 resamples, every design at 2,000, written after reproducing `recovery.csv` | the bootstrap log | "reproduces ... on 12 designs", "wrote" | holds |
| 15 | its estimates are the Hessian run's wherever no covariance failed to invert | both CSVs | means equal on every row but `low_p_psi_0.2`'s (6 not inverted) | holds |
| 17-19 | both starts bootstrapped; refit from the start given; the inverse covariance read as the Hessian | the script's stand-in; #31's body | by the code | holds |
| 20 | 6 at each penalty on `low_p_psi_0.2`, from 3 surveys with both starts failed (1,997), none elsewhere | bootstrap CSV `not_inverted`, `errors`, `n` | 6, 3, 1997; 0 elsewhere | holds (3 x 2 = 6 accounts for every one) |
| 21 | the run had no fit not bootstrapped for convergence | `not_converged` | 0 on every row | holds |
| 23 | standard: bootstrap 0.934 to 0.974, Hessian 0.942 to 0.966, all at or above 0.90 | both CSVs | 0.934-0.9735; 0.942-0.966 | holds |
| 24 | `low_p` psi 0.726-0.838 against 0.891-0.916; p 0.703-0.737 against 0.760-0.962; psi 0.2 p 0.432-0.473 against 0.929-0.964 | both CSVs | as printed | **was 0.917 and 0.761 (rounding): corrected** |
| 26 | where the Hessian covers below 0.90, the bootstrap covers less, but on `closure` | both CSVs, the 11 such rows | 5 lower (`low_p`, `low_p_psi_0.8`), 6 `closure` higher | holds |
| 27 | `closure` 0.174 against 0.035 at sd 10 | both CSVs | 0.1745, 0.0355 | **was 0.175, 0.036: corrected** |
| 28 | about as good on standard designs, short of it at low detection | rows 23, 24 | | **was "where that one falls short it falls further", untrue of `closure`: corrected** |
| 30 | 2,328 to 9,146 s on twelve designs, ~14,600 `falling_p_by_pass`, ~16,600 `covariates`, 1.2 to 8.3 s a survey | the bootstrap log's seconds | 2328-9146; 14563-14652; 16531-16623 | **was 2,900 to 7,550 and 1.5 to 8: corrected** |
| 34-39 | what the sensitivity run records, the move, the rule and its margins | the script (`sensitivity`, `survey_moves()`, `sensitivity_verdict()`) | by the code; the gate in #70's body | holds |
| 41 | standard at most 0.008 (`falling_p_by_pass`), none on three of six, margins 3.8 to 6.4 | `recovery_sensitivity.csv` | 0.0080; 0 on three; 3.833-6.389 | holds (first draft said four: corrected before commit) |
| 42 | `small` 0.225, 0.210 against 0.095, ratio 2.21, margins 35.6 and 3.0 | same | 0.22494, 0.20962, 0.09483, 2.21046, 35.58, 2.97 | holds |
| 43 | `rare` 0.027, margin -4.7, 8.15 times | same | 0.02689, -4.708, 8.14696 | holds |
| 44 | on low-detection designs a move does not reliably mark a worse fit; the rule did not read them | same | ratios 0.74, 0.38, 8.48 | **was "marks the penalty's pull, not a worse fit", untrue at psi 0.2: corrected** |
| 45-46 | ratios 0.74 and 0.38; at 0.2, 8.48 | same | 0.73822, 0.38458, 8.48439 | holds |
| 47 | every survey `closure` flags (0.117) the boundary check flags too | same | 235 flagged, 235 also at the boundary; share 0.1175 printed 0.117 | holds |
| 50 | `split` 0.029 | boundary shares | 0.0285 | holds |
| 52-54 | adds signal on `small`; bootstrap about as good on standard, less at low detection | rows 41-43, 23-24 | | holds after the same correction as 28 |
| 57 | the stand-in passes on the `control` the fit sets for designs on a form | the script, the commit `6d27cdc` | | **was "so ... penalised on the form's coefficients", a wrong cause: corrected** |
| 58-59 | the bootstrap run's facts; partly beside another session's job | the log; findings (load 1,001 at 00:47Z, `pen` ended 01:02Z) | | holds |

Rows 3, 4, 13, 16, 22, 31-33, 40, 48, 49, 51, 55, 56 carry no number or quantity: headings,
fragments of unchanged sentences, pointers and definitions.

Round 7 (a fresh reviewer, `review-round7.md`) re-derived every numbered row and found three more,
all corrected after `be4f741`:

| claim | source | value there | verdict |
|---|---|---|---|
| the run's header reads `Darwin 25.6.0` (`recovery.md`, the sentence naming the new log) | `20261128_i70_..._occupancy.txt` lines 13-16 | `os macOS Tahoe 26.6.2`, `cpu Apple M4 Max`; `Darwin 25.6.0` is the old log's | **kept from the old log when the sentence moved: corrected** |
| the run records each survey's estimates in `recovery_sensitivity.csv` (row 34) | the CSV; `write_rows()` | 14 rows, one summary a design; per-survey rows stay in memory | **corrected** |
| a `_bootstrap` log is a short run (logs README, an unchanged line) | the new bootstrap log | a full run, 2,000 surveys on every design | **left out of the list (an unchanged line made untrue): corrected** |
