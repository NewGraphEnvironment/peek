# Code-check round 1: branch 23-measure-a-penalised-fit-on-the-hard-desi (vs 603aeb5)

## Checklist read

- code-check-python.md: in full (none of it applies: no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). I did not read the 31 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs".
- code-check-r.md, by heading, 7 read: A `data-raw/` script must load the source tree, not the installed package; A `function(...)` mock hides arguments the real callee no longer accepts; `system2(stdout = TRUE)` warns on a non-zero exit instead of raising...; `tryCatch(warning = )` DISCARDS the value the expression produced; Rscript reads a script as it runs...; `identical()` on two reader results tests the reader, not the file; testthat counts an uncaught error under `error`, not `failed`. About 140 not read.
- code-check-shell.md, by heading, 1 read: Git plumbing calls whose default answers a different question. About 90 not read.
- code-check-spatial.md: 0 read (nothing spatial in the diff), about 95 not read.

## What I verified and found sound (no finding)

- `m@nllFun` from `occuPEN()` includes the penalty. Probe: `optimHess(par, nllFun at lambda 0.5) - optimHess(par, nllFun at lambda 0)` = 0.5 * I, and the nll difference equals 0.25 * sum(par^2). So the interval really is the Hessian of the penalised objective, as research/recovery.md says.
- `unmarked::vcov()` for an `unmarkedFit` is `solve(object@opt$hessian)`, so writing `m@opt$hessian` reaches `occupancy_core()`'s `vcov()` and `pk_diag_convergence()`. `unmarked:::invertHessian()` emits exactly occu()'s warning text.
- No code in unmarked 1.5.2's `occuPEN(pen.type = "Bayes")` calls `occu()`, so mocking `occu` does not recurse. occuPEN's `nonparboot_update` method drops `se`, so the bootstrap refit does not pass `se` on to `optim()`.
- Every package design uses `nsim = 0`, so `2L * reps` stand-in calls is the right count (no goodness-of-fit refit goes through occu).
- `calls <<-` reaches the global `calls` from the stand-in and from the `lapply` closure.
- The script has not changed since b7a1372, the commit the `_02` log records, so the committed CSV came from the committed script.
- In a detached worktree: `Rscript data-raw/recovery_tables.R` rewrites 7 tables with no diff. A short run, `10 hessian 100 low_p_psi_0.8,closure`, passes the lambda-0 guard and writes nothing.
- Prose numbers in "A penalised fit" match the tables as printed: -0.011, 0.943 (0.9425), 0.002 (0.0015), +0.410 to +0.041, +0.122/-0.025/-0.095, -0.014/-0.145/-0.222/0.739, +0.042, 0.722 to 0.962, +0.241/0.030, +0.039, +0.039 to +0.009, +0.030 to +0.024, and 0.281. The CSV has no nonzero boundary share for any penalised row at sd 2.5 or 1.5.
- Issue numbers #8, #18, #23 and #31 resolve to titles about this work.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:46, and issue #31's body (second bullet under "Three things about the path") — The claim that the bootstrap path "refits from occuPEN's default start only" is wrong for half of the bootstraps, the ones made of the fit from the data's start. The stand-in passes `starts` as a value (`a$starts <- starts`, data-raw/recovery_run-penalised.R:113). occuPEN's `match.call()` therefore stores it, and unmarked's `rebuild_call()` and `update()` keep it, so every resample of that fit restarts from the original survey's data start. Probe: `do.call(occuPEN, list(..., starts = c(1.5, -2)))`, then `nonparboot(B = 3)` with `optim` traced, shows all three refits starting at `(1.5, -2)`. #31 is the spec for the bootstrap measurement and reads this bullet as a reason a resample "can stop at psi = 1". Correct both: the bootstrap of the default-start fit refits from the default start, and the bootstrap of the data-start fit refits from that survey's data start. Neither applies the two-start rule.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/bayesian_alignment.md:517-518 — "at the books' three scales the boundary check stops firing" overstates what was measured. At sd 10 it still fires on 0.0015 of fits on `falling_p` and on `low_p_psi_0.8` (research/recovery_penalised.csv). research/recovery.md:315-316 states this correctly ("At sd 2.5 and 1.5 no fit ... At sd 10 the share is at most 0.002"), but the compression into the alignment paragraph dropped the sd 10 condition. Write "at sd 2.5 and 1.5 the boundary check stops firing (at sd 10, at most 0.002 of fits)", or similar.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/recovery.md:327-330 — "Where the model is wrong, it does not help ... `falling_p` stays at +0.039" contradicts its own table. `falling_p` moves from +0.057 (ML) to +0.039 at sd 1.5, a drop of 0.018. On the next line, `rare`'s drop of 0.006 (+0.030 to +0.024) is called "helps a little". The figures match the table, but the reading the owner is asked to decide from ranks the two the wrong way round. "Stays" is also wrong for `falling_p`, whose bias falls by a third. Either describe `falling_p` as reduced but not removed, or keep "does not help" for `closure` alone.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** research/recovery.md:252-253 — "The unpenalised rows below are `research/recovery.csv`'s, reproduced." covers 11 of the 13 designs in the table. The ML rows of `low_p_psi_0.2` and `low_p_psi_0.8` are new, and guard (c) compares only `recorded_designs` (data-raw/recovery_run-penalised.R:259-276). The bullet just above names the two added designs, so a careful reader can work it out, but the sentence's scope is wider than what the guard checked. Write "The unpenalised rows of the eleven package designs are ...".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile, low]** data-raw/recovery_run-penalised.R:57 — The dirty-tree refusal covers `R/`, `DESCRIPTION` and the script, but not `research/recovery.csv` or `research/recovery_flags.csv`. Those are the oracle guard (c) reproduces before anything is written. If one of them has uncommitted edits, the run compares against the edited copy, while the log records a commit and prints "reproduces research/recovery.csv" as if that file were the committed one. Add both to `depends`, which costs nothing because neither is written by this script.
  - **Rule:** code-check.md "A guard that fails toward pass"

No bug-severity findings: the measurement code does what research/recovery.md says it does.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round1.md
