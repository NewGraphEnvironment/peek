Plan review of #93: backlog move 8, read against the issue, its six members and the code

Blockers raised: 2
Owner forks: 0

One reviewer (the Plan agent type, read-only), spawned 2026-11-27 15:25 UTC and back at 15:43,
before the baseline commit. It read the plan against #93, #85, #74, #76, #95, #98 and #96 (none
has a comment) and the code the plan names. It ran no fit, test or simulation, so what it says a
fit does is read from the code. Each finding below was probed against the file before it was
folded: "confirmed" means the line was read here and says what the finding says. Nothing was
declined. No finding is a fork for the owner: the four the plan had were asked before the gate.

## Blocker

- **B1. A caption key on a chunk's header is read on every other citing line of the references
  test.** `keys_on_line()` keeps every fence line as written (`tests/testthat/test-references.R:67-71`)
  and a chunk's header is a fence line, so once `cited_keys()` reads header quotes the line loop
  (`:94-99`) asks every citing line for that key's row. Confirmed by reading. **Folded** (Phase 2):
  the other fences are blanked to a bare fence, and a green case sits beside the red one.
- **B2. #96's margin was not defined on what a run's summary holds, and nothing said where the
  verdict is stored.** The summary has a Monte Carlo error for bias only; coverage is pooled over
  every site of every survey (`R/recovery.R:163-176`). Confirmed. Found after the runs, the fix
  would have landed in a file every model's digest reads. **Folded** (decision 3 made exact, and
  Phase 3): coverage's error is a named bound; the margin of a yes and of a no are defined; the
  rule calls `recovery_meets_bar()`; the verdict is the function's value on the bundle's summary,
  called by a bundle test, the article and the research file; nothing is added to `R/recovery.R`
  or `data-raw/recovery_run.R`.

## Gap

- **G1. A row that is not run, and a third parameter, stop the removal article's render.**
  `vignettes/removal.Rmd:46`, `:66-69`, `:307`, `:354`, `:360`. Confirmed. **Folded** (Phase 5).
- **G2. The plan's fact about the refit was wrong.** `gof_refit.pk_occupancy()` rebuilds its data
  from `fit$data$frame` and `fit$designs` (`R/pk_fit_occupancy.R:540`); a map back kept beside
  them is lost in every refit. Confirmed. **Folded** (the exploration's sentence corrected,
  decision 8, Phase 1): the map lives inside `frame`.
- **G3. An exact oracle can be kept, and the list of assertions was short.** `occu()` on the
  form's own columns is the fit to the last bit; assertions outside the plan's line range are at
  `tests/testthat/test-pk_fit_occupancy.R:412-413`, `:426-427`, `:714-716` and
  `tests/testthat/test-fit-object.R:46-50`, `:67-70`. Confirmed. **Folded** (decision 9, Phase 1
  test (f), the list taken by grep).
- **G4. Six mutation rows sit inside `design_search()`, not five, and a row naming several test
  files proves nothing of each.** Confirmed by id (`data-raw/recovery_mutate.R:1110-1165`).
  **Folded** (Phase 1: occupancy's rows name its test file alone; test (c) uses `~ 0 + x`; Phase
  5 names `research/recovery.md:1088` and `:1111-1115`).
- **G5. The one script that reads `convergence$code` was not on the plan's list.**
  `data-raw/recovery_run-fits.R:45`. Confirmed; `R/fit-object.R` and `R/recovery.R`, which the
  plan listed, do not read it. **Folded** (Phase 3, with where the search's warnings go).
- **G6. `recovery_in_rule_removal()` needs more than its `p` part.** The scenario carries an
  unused `p = 0.5` beside `p_sites`, the `catch` part would be computed from it (35, where the
  rule's own words give 32.6), and the binding of two surveys drops their truth
  (`R/recovery-removal.R:22-27`, `:79-96`). Confirmed. **Folded** (Phase 3).
- **G7. The rule's "no" branch had no task.** **Folded** (Phase 4).
- **G8. The statement that a caption key is not seen has four more copies, and a string left
  open on a line is under-read.** `research/references.md:164`, `CLAUDE.md`, `R/utils.R:106-109`,
  `data-raw/vignette_bib.R:70-71`. Confirmed (the open string is inferred). **Folded** (Phase 2).
- **G9. #74's small misses:** `research/references_sources.csv:27` holds `seber1982`; Seber and
  Le Cren (1967) named in prose is a `not read` row by precedent; `research/references.md`
  changes in its prose too; copies are searched over the whole tree; the digest check needs
  #74's edits in a commit of their own. Confirmed. **Folded** (Phase 2).
- **G10. The line that says before the runs what may move was incomplete.** Inferred from
  `data-raw/recovery_run.R` and `R/recovery.R`. **Folded** (Phase 4), as expectations.
- **G11. The alignment files:** the two rows need a verdict the check accepts, three more rows
  and the file's head go stale, and moving `search_form` moves counts in the check
  (`data-raw/bayesian_alignment_check.R:106-108`, `:236-260`). Confirmed. **Folded** (Phase 5).
- **G12. An existing mutation row edits the line #98 rewords** (`rem-gof-two-passes`,
  `data-raw/recovery_mutate.R:2822`). Confirmed. **Folded** (Phase 3).

## Ordering

The order matches the pattern, and Phase 5 edits no recovery source (`R/recovery.R:272-298`).

- **O1.** The bundle tests are red from Phase 1 until the runs: said. **Folded** (Phase 1).
- **O2.** Rows run again by id after the review's fixes and the merge. **Folded** (Phase 4).
- **O3.** A late merge that touches a recovery source costs the runs again. **Folded** (Phase 6).
- **O4.** The alignment check once before the long runs. **Folded** (Phase 4).

## Assumption

- **A1. "Whatever units a covariate is in" is not what the code gives.** `design_search()` hands
  back the design as written at `qr()`'s tolerance, and multi-scale's "these fail the Hessian
  check" was measured on multi-scale, where occupancy's defect is that such fits pass. Inferred.
  **Folded** (Phase 1): the prototype measures the two kinds the form does not reach; a kind
  found short and silent goes under `## Open decisions` then, with its numbers; the help page
  and NEWS say what was measured.
- **A2. "`split` in its third decimal" is an expectation.** **Folded** (Phase 4).
- **A3. "55 caption sites" was the issue's count of five articles.** By grep the seven articles
  have other counts. **Folded** (Phase 2: derived at the build).
- **A4. Test (a)'s seeds are chosen among surveys whose `poly` fit fails no check.** **Folded**.
- **A5. The Linux runner compares the form-searched standard designs with this machine's
  fingerprint at 1e-4.** Not verified by anyone. **Folded** (Phase 4, as an expectation).

## Scope

- One pull request, by decision 12; its size is now recorded there. Nothing in the plan goes
  beyond the seven issues, and every "At the gate" item of #93 is answered. **Folded.**
- Two articles have no `.bib` guard, outside #76: said in Phase 2. **Folded.**

## Acceptance

- **#85:** the rule proved on a scratch copy is proved again on the fit as shipped, and a table
  by design shows what moved, since `data-raw/runs_compare.R` gives one largest change over all
  of a table's keys (`:76-96`, confirmed). **Folded** (Phase 4, Validation).
- **#76:** the green header case. **Folded.** **#74:** the machine for the pages, or the miss
  recorded. **Folded.** **#95, #98:** concrete. **#96:** settled by B2 and G7. **Folded.**
- R-CMD-check's time is checkable only once the pull request's run ends: said in Phase 6.

## Checked and found right

- Handing unmarked the form is sound for an intercept, no intercept, a factor and a
  rank-deficient design; the two starts are the same points; a one-column design is returned
  as is; three of occupancy's recovery designs have two or more columns; every goodness-of-fit
  scenario is one column a part.
- No quoted string in a chunk of the seven articles matches the key pattern today.
- Roxygen edits move no digest, and no mutation row's `edits` holds a word of #74's sentences.
- `fit_checked()`, the flags, the logged run's refusal, the tables script and the bundle tests
  take a row not run.
- The line numbers the plan cites.

## Files the plan names

planning/backlog.md
CLAUDE.md
NEWS.md
README.md
.github/workflows/R-CMD-check.yaml
R/pk_fit_occupancy.R
R/pk_fit_multiscale.R
R/utils.R
R/fit-object.R
R/pk_diag_convergence.R
R/pk_diag_boundary.R
R/recovery.R
R/recovery-occupancy.R
R/recovery-removal.R
R/pk_fit_removal.R
R/pk_sim_removal.R
R/pk_fit_richness.R
man/pk_fit_occupancy.Rd
man/pk_diag_convergence.Rd
man/pk_fit_removal.Rd
man/pk_sim_removal.Rd
man/pk_fit_richness.Rd
tests/testthat/test-pk_fit_occupancy.R
tests/testthat/test-pk_fit_multiscale.R
tests/testthat/test-fit-object.R
tests/testthat/test-utils.R
tests/testthat/test-references.R
tests/testthat/test-pk_diag_convergence.R
tests/testthat/test-pk_fit_removal.R
tests/testthat/test-recovery-removal.R
tests/testthat/test-recovery-occupancy.R
tests/testthat/test-recovery-bundle.R
data-raw/recovery_mutate.R
data-raw/recovery_run.R
data-raw/recovery_run-fits.R
data-raw/recovery_run-merge.R
data-raw/recovery_run-penalised.R
data-raw/recovery_tables.R
data-raw/runs_list.tsv
data-raw/runs_launch.sh
data-raw/runs_collect.sh
data-raw/runs_compare.R
data-raw/multiscale_samples.R
data-raw/multiscale_shared.R
data-raw/multiscale_starts.R
data-raw/overlap_smoothing.R
data-raw/overlap_interval.R
data-raw/richness_range.R
data-raw/vignette_bib.R
data-raw/references_check.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_mutate.py
data-raw/logs/recovery_run
data-raw/logs/multiscale_samples
data-raw/logs/multiscale_shared
data-raw/logs/multiscale_starts
data-raw/logs/overlap_smoothing
data-raw/logs/overlap_interval
data-raw/logs/richness_range
data-raw/logs/bayesian_alignment
research/recovery.md
research/recovery.csv
research/recovery_flags.csv
research/recovery_designs.csv
research/recovery_gof.csv
research/recovery_starts.csv
research/recovery_states.csv
research/recovery_penalised.csv
research/recovery_smoothing.csv
research/recovery_interval.csv
research/recovery_range.csv
research/recovery_range_theirs.csv
research/references.csv
research/references_sources.csv
research/references.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/bayesian_alignment_removal.md
inst/vignette-data/recovery_occupancy.rds
inst/vignette-data/recovery_multiscale.rds
inst/vignette-data/recovery_removal.rds
inst/vignette-data/recovery_overlap.rds
inst/vignette-data/recovery_richness.rds
inst/vignette-data/samples_multiscale.rds
inst/vignette-data/shared_multiscale.rds
inst/vignette-data/smoothing_overlap.rds
inst/vignette-data/interval_overlap.rds
inst/vignette-data/range_richness.rds
vignettes/occupancy.Rmd
vignettes/removal.Rmd
vignettes/overlap.Rmd
vignettes/richness.Rmd
vignettes/multiscale.Rmd
vignettes/peek.Rmd
vignettes/wildlife-insights.Rmd
