# Findings — Backlog move 5: The penalised fit, measured further (#70)

## Issue context

**If we do it:** a penalised occupancy fit's interval is measured with the bootstrap as well as the Hessian, and we know whether a weak penalty's pull on a survey's estimate flags shaky surveys the boundary check misses. **If we never do:** #23's coverage rests on one interval method, and the boundary check stays the only signal of a shaky fit.

Move 5 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 5, and places it nowhere in `planning/backlog.md`.

## Batch 5: the penalised fit, measured further

**Why here:** both run `data-raw/recovery_run-penalised.R` on #23's designs and land in the same section of `research/recovery.md`. Measurements first; nothing is built unless #33's rule says it adds signal.

**Touches:** `data-raw/recovery_run-penalised.R`, `data-raw/logs/recovery_run/`, `research/recovery.md`

**At the gate:** #31's survey count against its 4 to 18 hour cost; #33's scale, statistic and cut-off rule before any result.

| issue | title |
|---|---|
| #31 | Measure occuPEN's bootstrap interval for a penalised occupancy fit |
| #33 | Measure a sensitivity check: how far a weak penalty moves each survey's estimate |


## Owed from #93: the penalised-fit table, measured again on the form

Since #93 (move 8), `pk_fit_occupancy()` searches each design of two or more independent columns on an orthogonal form of its columns (`design_search()`, in `R/utils.R`), with the coefficients carried back to the formula as written. `data-raw/recovery_run-penalised.R` stands `occuPEN()` in for `occu()` inside `pk_fit_occupancy()`, so on the three occupancy designs with such a design (`covariates`, `split`, `falling_p_by_pass`) its penalty now acts on the form's coefficients, not the formula's. `research/recovery_penalised.csv` stays as measured on 2026-11-16 (`data-raw/logs/recovery_run/20261116_04_recovery_run-penalised_occupancy.txt`), and `research/recovery.md` ("A penalised fit") says its rows for those three designs predate the form (owner's decision 4 at #93's gate, 2026-11-27).

Owed here, beside #31 and #33:

- [ ] Run the penalised-fit table again on the form.
- [x] Decide which coefficients the penalty should act on: decided below (owner, 2026-11-28).
- [ ] A test that rescaling a covariate (°C to tenths) leaves the penalised fit unchanged, so the penalty's freedom from units is a guarantee, not an argument.
- [ ] Say in `research/recovery.md` ("A penalised fit") that the penalty acts on the form's columns, whose covariate columns are centred with sd 1, and read BDA3 pp. 418-419 for the scale its sd 2.5 assumes (Gelman's recipe rescales inputs to sd 0.5, which would make sd 2.5 here about half as strong): a sentence with its page, not a re-scaling.

## Decisions

- **The penalty acts on the form's coefficients** (owner, 2026-11-28, asked ahead of this move's gate). Reasons: the form's columns are free of a covariate's units, as #85 made the fit, and close to the books' standardised-input set-up; penalising the formula's raw coefficients would make the pull depend on the units each covariate was recorded in, and needs the penalty carried through the map. Measuring both was considered and not taken: the package does not use the penalty, and the formula-as-written numbers would describe only the test designs' units. Where a penalty could enter the package is #33's sensitivity check, which must be units-free too.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Phase 1 (2026-11-28, the M1 Max)

- **The stand-in dropped `control` since #93.** At HEAD (`c2d014b`),
  `Rscript data-raw/recovery_run-penalised.R 20 hessian 100 covariates` stopped:
  `covariates, survey 1: the stand-in at lambda 0 does not give the package's fit; nothing was written`.
  `occuPEN()` passes `...` to `optim()`; the stand-in took `control` into `...` and passed it on to
  nothing. With `...` forwarded, the same short run passes on `covariates`, `split`,
  `falling_p_by_pass` and `camera_weeks` (20 surveys each).
- **Units, measured before the test** (8 seeds, 60 sites, 4 visits, psi ~ temp, p ~ days, occuPEN
  at lambda 0.16 standing in for occu inside `pk_fit_occupancy()`): °C against tenths and against °F
  moved the fitted psi and p by at most 2.0e-8 and the log-likelihood by at most 2.8e-14.
  `occuPEN()` on the columns as written moved fitted psi by 1.2e-3 to 6.2e-3 (tenths) and 2.6e-3
  to 0.17 (°F). The test holds 1e-6 (a search's own noise, CLAUDE.md #68) and its control 1e-4.
  It passes under `options(matprod = "internal")` too.
- testthat's floor in Suggests raised to 3.2.0: the new test is the first to mock another package's
  binding (`with_mocked_bindings(.package = "unmarked")`); DESCRIPTION is in no recovery digest.
- A mutation row's `tests` is a regex over test-file stems (`devtools::test(filter = )`), so the
  rows naming `pk_fit_occupancy` also run the new file; the new row names only it.
- The new row `occ-search-penalty-units`, run by id: NOTICED, 6 expectations failed of the one
  test (`recovery_mutate` at `6d27cdc`, 2026-11-28T22:32Z).

## Phase 2 (2026-11-28, the M1 Max)

- **Workers give the run one after another.** `30 hessian 100 camera_weeks,small,covariates` serial
  (14 s) and `--workers=3` (9 s) gave logs identical but for seconds; so did
  `8 bootstrap 10 camera_weeks,low_p` serial and `--workers=2`.
- **The rule, shown red by hand** on planted summaries (its two objects parsed out of the script):
  all parts holding gives yes; a standard design at 3% gives no; `small`'s ratio 1.5, its free share
  4%, or its ratio NA give no while `rare`'s share is short; `small` failing with `rare` holding gives
  yes; a standard design at exactly 2% holds (the rule says "at most").
- **The write path, exercised** in a scratch clone with `logged_reps` set to 8 and the reproduction
  guard bypassed (only there): a full hessian run on 8 workers wrote `recovery_penalised.csv` and
  `recovery_sensitivity.csv`, a full bootstrap run `recovery_penalised_bootstrap.csv` with
  `resamples` and `not_inverted` columns. `runs_collect-check.sh`: 9 of 9 refusals shown, with the
  two new rows in the list.
- Not decided by anything seen here: the short runs print sensitivity lines for `small` on 30
  surveys; the rule was written before them and is not changed by them.

## BDA3 on the scale sd 2.5 assumes (read 2026-11-28, `JP3BM8T9/BDA3.pdf`, offset 10)

- p. 415: "Other inputs are shifted to have a mean of 0 and scaled to have a standard deviation of
  0.5. This scaling puts continuous variables on the same scale as symmetric binary inputs".
  Binary inputs are centred and differ by 1.
- p. 416: Cauchy, centre 0, scale 2.5 on each coefficient but the constant term; "Cauchy with
  center 0 and scale 10" for the constant, which with centred inputs is the probability "for units
  that are average in all the inputs".
- p. 418: the bioassay fit assigns that prior "after rescaling x to have mean 0 and standard
  deviation 0.5".
- So on the form (covariate columns centred, mean square 1, so sd 1), a Normal sd 2.5 on a
  covariate's coefficient is BDA3's scale on an input of sd 1, the same as sd 5 on BDA3's input of
  sd 0.5: half as strong. The form's intercept is the logit at the covariates' means, BDA3's
  constant term on centred inputs; occuPEN puts sd 2.5 there too, where BDA3 puts 10.

## Bootstrap cost, measured before the launch (2026-11-28T22:52Z, the M1 Max, load near 7)

`Rscript data-raw/recovery_run-penalised.R 20 bootstrap 100 <design>`, seconds for 20 surveys at
each penalty (sd 10, 2.5, 1.5): `covariates` 55, 55, 54; `split` 21, 17, 16; `low_p` 15, 13, 14.
So `covariates` takes about 2.75 s a survey per penalty, and at 2,000 surveys about 4.6 h for its
three penalties one after another: a run with one worker per design lasts as long as that design.
Each penalty's `recovery_run()` seeds itself, so a design's unpenalised part and each penalty are
tasks of their own (round 2's fixes), with the three designs on a form handed out first.
No fit in these 180 surveys had a search that did not converge, and no bootstrap covariance failed
to invert.

## Code-check rounds 1 and 2 (2026-11-28)

- Round 1: three fragile findings (errors and lines held to the end; the new test's stem inside
  43 rows' unanchored filter; a share of 0 giving an infinite margin), all fixed in `7ab2bd3`.
  The changed row, run by id at `371b998`: NOTICED, 8 of 13 expectations red.
- Round 2: one, inside round 1's fail-fast fix: workers busy on other designs ran on, orphaned,
  after the main process stopped. Fixed with the design x penalty split: the workers' process ids
  are taken at the start and killed when a run stops. Planted (a stop in `small`'s sd 2.5 part,
  a 120 s sleep in each `covariates` part, 8 workers): the run ended in 2 s and all four sleeping
  workers were gone. Serial and worker logs identical again, and identical to the logs before the
  split, both intervals (only the commit line differs).
- Round 3 named the mechanism (the work and its checks assumed to happen where and when the main
  process prints) and found one bug inside round 2's split: the two checks that read two parts
  ran when a design was printed, after every earlier design, so `split`'s or
  `falling_p_by_pass`'s refusal would land near the end of a run on workers. They now run when a
  design's last part arrives. Planted (a stop in `split`'s check, a 60 s sleep in every other
  part, 8 workers): the run ended 3 s in with `split`'s lines printed. Logs unchanged, serial
  against workers and against the logs before.

## The enumeration that ends the review loop (2026-11-28, taken again after round 4)

The mechanism round 3 named, and round 4's form of it: a check assumed to fire when the main process
prints, or when a design's last part arrives, rather than when the parts it reads are in. Its
candidate set, taken by construction: every `stop()` and `quit()` call in
`data-raw/recovery_run-penalised.R` by R's parser (`getParseData()`), 24 calls at the commit after
`0a4f6a3`, each with the function the parse tree puts it in, where it runs and when it fires against
what it reads:

| line | function | reads | fires | holds |
|---|---|---|---|---|
| 50-53, 93, 96, 136 (7) | top level | arguments, `git status`, `git rev-parse`, the rule's design names | before any work | yes |
| 128, 130 (2) | `make_designs` | `only` (a name absent; a name given twice, added after round 5) | before any work (and identically on each worker) | yes |
| 189 (1) | the stand-in (anonymous) | one start's bootstrap covariance | re-raised into the package's fit, which drops that start; counted `not_inverted` | yes (not a run stop) |
| 242-243, 389, 399, 419 (5) | `survey_moves`, `design_part` | one part's own fits | in the part; the main process stops at that receive | yes |
| 441, 444 (2) | `stop_on` | a received part | at that receive | yes |
| 454 (1) | `check_ml` | the "ml" part | when "ml" arrives (round 4's fix; before it, when the design's last part did) | yes |
| 462, 470 (2) | `check_pair` | "ml" and one penalty part | when both are in (round 4's fix) | yes |
| 504 (1) | `part_arrived` | a check's error | at once | yes |
| 584, 629, 632, 650 (4) | top level | every design | after every design, when what they read is complete | yes |

Errors with no literal `stop()` (checked by round 4): `pkgload::load_all()`, `makeCluster()` and
the reads of `research/recovery.csv` and `recovery_flags.csv` fail before any work; a worker or socket
that dies makes `recvOneResult()` error inside the `tryCatch`, whose `finally` kills the workers.
Round 5 re-derived the set by parser (24 calls at `8c0b0c1`, every row's verdict true) and named two
error sources with no literal `stop()` the paragraph left out: an error inside `assemble_design()`
(outside `part_arrived()`'s `tryCatch`, so it stops without printing that design) and the code after
the loop; both fire once everything they read is in. The one case found where `assemble_design()`
errors, a design named twice in the `designs` argument, is now refused at the start (line 130).
Outside every row: a part that never returns, which unmarked 1.5.2's `nonparboot()` does on a refit
that errors every time; the case known to cause it, a fit that did not converge, is skipped.

Shown, at the commit after `0a4f6a3`, in scratch clones: with `logged_reps` 8 and every penalty part
asleep 60 s, a bootstrap run stopped 2 s in, at the first design's "ml" ("differs from
research/recovery.csv"); with a stop planted in `small`'s sd 10 pair check and its other penalty
parts asleep 60 s, a hessian run stopped 3 s in. Logs identical to before, serial and on workers,
both intervals. Earlier: with `full` forced on, `camera_weeks` at 2,000 surveys passed the
reproduction check; with both guards bypassed, full runs wrote all three CSVs.

## unmarked's nonparboot() on a fit that did not converge (2026-11-28, the M1 Max, unmarked 1.5.2)

Upstream `biodiverse/unmarked` `main`, `R/nonparboot.R` lines 22-29 (last changed in
`98abe5e5b3`, 2025-08-25): the retry loop ends only when `ran & conv`, and `conv` is
`object@opt$convergence == 0`, the original fit's, so on a fit whose code is not 0 it never ends.
Reprex: 50 sites, 3 visits, `occu(~1 ~ 1, umf, control = list(maxit = 1))` (convergence code 1),
then `nonparboot(m, B = 2)` under `setTimeLimit(elapsed = 20)`: still running at 120 s, stopped by
hand. The time limit cannot end it either: the loop's own `tryCatch(..., error = )` catches the
time-limit error as a failed refit and retries. The script skips such fits (`not_converged`), so it
does not block this move; the stub is for unmarked's other users.

## The whole suite, and the launch (2026-11-28)

- `devtools::test()` at `0a4f6a3` on the M1 Max (`NOT_CRAN=true`), 23:16Z to 23:46Z: 545 tests, 4,730
  expectations, 0 failed, 0 errors, 1 skipped. No file under `tests/` or `R/` changed after it.
- The two logged runs launched on the M4 Max at `8c12f98`, 2026-11-28T23:27Z, by
  `data-raw/runs_launch.sh` from a clone of the pushed branch (`pen` at 4 workers, `penboot` at 14).
  At 19 minutes the machine's load was 34 with the 18 workers at about 60% of a core each and nothing
  else busy: a little oversubscribed (16 cores), left running.
- At 1 h 20 min (00:47Z) `pen` had printed 10 of 14 designs and `penboot` none (its slow designs'
  parts go first and print in design order). Another session's Docker virtual machine on the M4
  then took most of the machine (1-minute load 1,001, its VM process at 236% CPU) and this move's
  18 workers fell to about 22% of a core each. Left running: the per-design seconds in these logs
  measure a shared machine, not the fits' cost.

## The logged runs (M4 Max, `8c12f98`)

- `pen`: started 2026-11-28T23:27Z, finished 2026-11-29T01:02:49Z, rc 0. The unpenalised fits
  reproduced `recovery.csv` and `recovery_flags.csv` on 12 designs. Against `origin/main`'s
  `recovery_penalised.csv`, 34 of 124 rows moved, all of them `covariates` (19), `falling_p_by_pass`
  (13) and `split` (2), of those three designs' 40 rows, ML rows included; the other 11 designs'
  84 rows are identical. #33's rule:
  adds signal (via `small`; `rare` short); filed as #107.
- `penboot`: started 2026-11-28T23:27Z, finished 2026-11-29T04:46:41Z, rc 0, 5 h 19 min. Reproduced
  `recovery.csv` on 12 designs. A penalty part took 2,328 to 9,146 s on twelve designs, about
  14,600 s on `falling_p_by_pass` and 16,600 s on `covariates`, on the shared machine.
- Collected on the M4 in the launch clone by `runs_collect.sh 8c12f98` (this checkout was ahead of
  the commit), copied back by tar, checksums equal at both ends (`md5 -r` lists compared with `cmp`).
