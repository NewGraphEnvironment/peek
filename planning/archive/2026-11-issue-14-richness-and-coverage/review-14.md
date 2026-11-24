# Plan review of #14 (richness and coverage), 2026-11-23

A `Plan` agent read `task_plan.md` at `5e9af01` against the issue and the code, spawned
06:17 UTC beside Phase 1 and back at about 06:30. It cannot write, so its findings are set
down here with what was done about each. "Reproduced" means checked here before acting on it.

## Blocker

1. **The standard designs miss decision 7's bar.** Its own simulation (plain R and iNEXT,
   1,000 surveys, one seed, not the package's simulator): richness's interval holds the truth
   in 0.854 (`sixty`), 0.910 (`one_fifty`) and 0.524 (`many_rare`); coverage's interval holds
   each survey's own coverage in 0.79, 0.75 and 0.74. **Reproduced**: Phase 1's prototype,
   run before the review came back, gives 0.848 to 0.858, 0.896 and 0.489 to 0.520, and 0.776,
   0.737 and 0.756 (`findings.md`). Two measurements with separate code and seeds agree.
   **Taken:** the prototype is a stop for Phase 3 on. The question goes to the owner.
2. **"Reported as measured" leaves no standard design, and the harness needs one.**
   `recovery_fingerprint()` and `data-raw/recovery_run.R` take the first standard design, and
   the bundle test expects one. **Reproduced** (`R/recovery.R:231-235`,
   `data-raw/recovery_run.R:190-191`). **Taken:** an option put to the owner keeps a standard
   design, or names the harness change.
3. **Sample coverage's truth decides its verdict.** iNEXT's interval is for a fixed quantity:
   against the coverage a survey of the design is expected to have, it holds in 0.93, 0.91 and
   0.77 by the review's run (400 surveys). **Reproduced in part**: 0.885 and 0.930 on `sixty`
   and `one_fifty` at 1,000 surveys (`findings.md`). **Taken:** the truth is the owner's
   question too, asked with both sets of numbers.

## Gap

- `data-raw/recovery_run-merge.R:15` lists four models: a richness clone is skipped with no
  word. **Reproduced. Taken** into Phase 5.
- The logged-run script prints and bundles `bar` and `bar_count` only, and
  `bayesian_alignment_check.R` maps each element of `recovery_bar` to a row: a bound's "2"
  needs its own constant. **Taken** into Phase 3, once the bar is settled.
- `recovery_tables.R` gives only a count its own columns. **Taken** into Phase 3.
- iNEXT's version is recorded nowhere in a bundle. **Taken** into Phase 3
  (`recovery_run.R`, `recovery_run-fits.R`, `recovery_tables.R`).
- Four mutation rows quote lines of `R/recovery.R` this issue edits
  (`recovery_mutate.R:241, 2785` and two more). **Reproduced** for two. **Taken** into
  Phase 4: those ids run with the new rows.
- A hard design fitted with `nboot = 0` logs coverage's interval as never covering.
  **Taken:** a design with no resamples has no `coverage` target row, and `resamples` is a
  fact of the design.
- Decision 6's second truth has no producer. **Taken:** the expected count at the sampled
  sites is computed from a design's facts, in closed form, as `findings.md` already does; the
  article reads it from the facts and no harness row carries it.
- `ChaoRichness(c(4, rep(3, 30)), "incidence_freq")` returns `NaN` for the standard error and
  both ends. **Reproduced. Fixed** in `pk_fit_richness()` with its test: the estimate keeps
  its value and has no interval.
- The bundle test skips for unmarked by name; richness needs iNEXT's. **Taken** into Phase 3.

## Ordering

- `recovery_run-fits.R` stops with no bundle, so Phase 3's last item cannot run as written.
  **Taken:** `recovery_run.R` at 20 surveys in a throwaway clone instead.
- Rows naming `recovery-bundle` cannot run by id before the bundles are rebuilt. **Taken.**
- No second code check after the article. **Taken** into Phase 6, as #13 did.

## Assumption

- The logged-run script finds a new model's functions by name with no new branch, given a
  standard design. Verified by the review.
- `mcse` is the right quantity for decision 12, for a fixed or a varying truth. But the
  estimator is not below the truth in the mean: `even` averages 1.7 above it, 9 errors.
  **Reproduced** (`findings.md`). Part of the owner's question.
- Decision 16 counted two standard designs; there are three, and a fit takes 0.08 to 0.19 s
  with resamples: about 6 minutes for the live file here.

## Scope

Right for one pull request as written. Not if the answer to Blocker 1 is a choice made on
results by a rule and a run, which the plan has no phase for.

## Acceptance

- `one_fifty`'s coverage is within a Monte Carlo error of 0.90 in both runs: a verdict there
  carries its margin.
- Standard fits fail the fit's own check: no species is seen twice in 14 to 17% of `sixty`'s
  surveys and half of `many_rare`'s.
- "The other models' rows identical" names no comparison step. **Taken** into Phase 5: the
  CSVs are compared column by column against `origin/main`'s, by a command the progress log
  quotes.
