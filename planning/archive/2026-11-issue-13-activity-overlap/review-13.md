# Plan review for #13 (activity overlap)

Spawned 2026-11-22T16:56:45Z as a `Plan` agent, read-only; returned the same hour. It read the
plan, the issue, `CLAUDE.md` and the code the plan names, and ran no R. Each finding below has
the verdict reached here after a probe, and where it went.

## Blocker

1. **`pk_diag_boundary()` stops on a fit with no design** (`R/pk_diag_boundary.R`, the
   `diagnostics_row()` call with zero-length `value` beside length-1 `check`). **Confirmed:**
   `diagnostics_row("boundary", numeric(), 0.01, logical(), parameter = character())` raises
   "arguments imply differing number of rows: 1, 0". The plan said nothing changes there. A
   third change to a shared file; folded into Phase 4, which now comes before the fit wrapper.
2. **`night_dusk_100` has a true overlap of 0.398, outside the rule's 0.4 to 0.8.**
   **Confirmed** by the prototype before the review returned (0.3981). b's peaks moved from
   06:00 and 18:00 to 05:00 and 19:00 (0.5155) before any fit, as the plan's remedy said;
   `findings.md`. The designs are now before the owner for another reason (the bias).

## Gap

1. **The gof row would read "not run (nsim = 0)", not the model's reason:** `pk_diag_gof()`
   returns on `nsim == 0` before it asks `gof_skip()`. **Confirmed** (`R/pk_diag_gof.R:71-77`).
   The overlap fit hands `fit_checked()` a positive `nsim`, so the reason is the row's note;
   no shared line moves.
2. **`predict()` on a fit with no design errors with "`parameter` must be a string".**
   **Confirmed** by reading (`R/fit-object.R`, `parameters[1]` is `NULL`). Phase 4 adds a
   message that says there is nothing to predict, with a test.
3. **No time budget.** **Right.** Measured since: a fit with 200 resamples takes about 0.1 s
   with the density written as a trigonometric series (`findings.md`), so 1,000 surveys of a
   design take under two minutes. Phase 6 states the budget: the recovery test file under ten
   minutes on the M1 Max, or the question returns to the owner.
4. **Decision 10 left room** (2 standard errors of what; which design at 999; the seed).
   **Right, and overtaken:** the percentile interval's lowest coverage (0.931) is above the
   next candidate's (0.891) by more than any reading of the tie rule, the design at 999 was
   `night_dusk_100`, and the prototype's seeds are in `findings.md`. Finding 7 gives the
   numbers a producer.
5. **`data-raw/recovery_run-merge.R` merges three models only** (`runs`, line 14).
   **Confirmed.** Phase 4 adds overlap's clone.
6. **What decides "this model has no goodness of fit" must not let another model's lost table
   pass.** **Right.** The models with none are written once, in `R/recovery.R`; the script and
   the bundle test read that, and a model not named there is held to a table as before. The
   script's branch is shown red by hand in Phase 4.
7. **The numbers that choose the interval have no producer.** **Right.** A `data-raw/` script
   with a log and a bundle makes them (Phase 6), and the research section and the article quote
   that, not the scratchpad.
8. **Documentation that becomes false** (`pk_diag_boundary()`'s "every row but abundance",
   `pk_fit`'s "Intervals are Wald intervals", `pk_diag_convergence()`'s page). **Right;**
   listed in Phase 4.

## Ordering

1. **Phase 3's fit cannot return until Phases 4 and 5 land.** **Right.** Order is now: the
   shared pieces (Phase 4), then the fit with its sample check and skip reason together.
2. **Rows naming `recovery-bundle` cannot run by id before overlap's bundle exists.**
   **Right;** Phase 6 says so, as #12's plan did.
3. **The script's no-gof branch runs after an hour of fits.** **Right.** Phase 6 runs the
   script at 20 surveys in a throwaway clone before the M4 Max.
4. **No box for the second code check.** **Right;** added to Phase 10.

## Assumption

1. Two convergence rows read as failed, not three (`standard_errors` passes with no
   coefficient). **Right;** the fix is the same.
2. `recovery_tables.R` needs no gof change (`one_run(NULL)`). **Taken as read;** checked when
   Phase 7 runs it.
3. "As before (`helper-fits.R`)" has nothing to compare with. **Right.** The proof is Phase 7's
   CSV rows; Phase 4's tests assert the rows each check gives an occupancy and a removal fit.
4. "50 ... the counts the issue names": the issue does not name 50. **Right.** The floor is
   before the owner with the small and large rule.
5. The logged run's seed is the live tests' seed. **Right.** Overlap's live test uses another
   seed, and says so.
6. The rule's numbers were written before any estimate was read. **True:** the gate's timing
   prototype read no estimate.
7. overlap in `Suggests` makes CI install sf (suntools imports it). **Confirmed** (`suntools`
   Imports: methods, sf, stats). Kept, as the issue's decisions put an oracle in `Suggests`; the
   pull request's check run is read for it.

## Scope

1. A branch in the logged-run script departs from "a new model adds functions, not branches".
   **Right;** the precedent is the starts block, and Phase 10's `CLAUDE.md` edit records it.
2. "The version line names the packages a model's fit used" reaches the bundle and a table.
   **Right;** dropped. The log line and `built$unmarked` stay as they are.
3. `a` and `b` mean times in the fit and patterns in the simulator. **Right, kept:** each is
   "species a" and "species b", and the simulator's documentation says which.
4. The split issue's draft has no `## Plan` or `## Decisions`. **Right;** added before it is
   shown.

## Acceptance

1. The harness reads the bar for the one target. Plan right.
2. No standard design tests the rule's upper end at its lowest sample size. **Right,** and the
   prototype measured it (`findings.md`); the designs are before the owner.
3. No design at the check's floor. **Right;** before the owner with the floor.
4. The evidence is at 200 resamples and the default is 999. **Measured:** `night_dusk_100` at
   999 covers 0.953 against 0.949 at 200. The producer script logs it.
5. Nothing compares the rebuilt samples bundle with the one it replaces. **Right;** Phase 7
   compares its tables.
6. `sharp_peaks` breaks the rule twice. **Right;** its description says so.
