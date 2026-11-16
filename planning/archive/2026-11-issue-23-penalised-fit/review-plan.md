# Plan review — #23 (Plan agent, spawned 2026-11-16T20:39:28Z, read-only)

Written here by the parent session from the agent's reply.

## Answers

1. **Mock intercepts.** `R/pk_fit_occupancy.R:295,297` call `unmarked::occu()` at run time; no importFrom. testthat 3.3.2 unlocks and relocks. Traps: drop `se` (occuPEN has no `se` formal; it falls through `...` into `nll`: "unused argument (se = TRUE)"); `starts` may be missing; never call `unmarked::occu` inside the wrapper.
2. **Covariance comes from `m@opt$hessian` alone** (`vcov` for unmarkedFit is `solve(hessian(object))`); order psi then p, matching `nllFun` and `coef()`. At lambda 0, estimates, SEs and Hessian equal `occu()`'s exactly on `low_p`, `small`, `covariates`, `drops`.
3. **Guard (c) can hold exactly:** `recovery_run()` reseeds at its start (`R/recovery.R:57`); a Hessian-interval fit draws no random numbers; no code change since the logged run's commit. Compare after `round(5)`.
4. **Nothing breaks**, but `fit$loglik`/`aic` hold the penalised objective; at lambda > 0 the `hessian` and `standard_errors` checks cannot fail (lambda * I lifts the eigenvalue), so "fits with a failed check" and `*_rest` fall by construction.

## Findings

- **Blocker — bootstrap path:** `nonparboot()` draws random numbers (surveys diverge unless the seed is preserved); bootstraps both starts (twice the cost); its refits use occuPEN's default start only; `vcov()` still errors unless `m@opt$hessian <- solve(m@covMatBS)`, and the convergence check then reads a bootstrap precision.
- **Gap — wrapper spec:** drop `se`, pass `starts` only when supplied, no recursion.
- **Gap — list designs come back unnamed** (`R/recovery.R:45-47`); `plain()` is local, so the two new designs are rebuilt in full in the script.
- **Gap — guard (c) at other counts:** skip and refuse to write.
- **Gap — CSV shape:** needs `model`, plus `fit`/`lambda`/`sd` for `recovery_tables.R`.
- **Assumption — which machine made `recovery.csv`** is not in its log; near-boundary eigenvalue signs vary by platform (`R/recovery.R:114-118`). Decide the fallback before the run; print the machine.
- **Assumption — covariate designs:** the penalty is on raw design columns (`log(days)` unscaled, treatment contrasts), not BDA3's scaled inputs; intercept-only designs are where the prior is the book's.
- **Acceptance — guard (a):** produce ML rows with the wrapper at lambda 0 and hold them to `recovery.csv`, testing the wrapper on every fit.
- **Acceptance — guard (b):** calls exactly 2 x reps per design; errors equal the ML run's.
- **Acceptance — guard (c):** compare every column after rounding, and the flag shares.
- **Acceptance — boundary share:** from `boundary: psi` and `boundary: p`, not `any`; say `*_rest` and the hessian/SE checks are not comparable.
- **Ordering:** guards need the design list; build it first.
- **Scope:** no problem.
