# Findings — Backlog move 8: Occupancy's search on an orthogonal form, what the references read left under R/, and removal's checks (#93)

## Issue context

**If we do it:** an occupancy fit returns the best fit of its model whatever units a covariate is in, and four statements and the caption guard that the references read left are settled, with every model's logged run paid for once. **If we never do:** `~ x + I(x^2)` with `x` far from zero keeps coming back short of its maximum with every check passing, four public statements stay a little stronger than the page they cite, and a citation key in a caption is seen by neither guard.

Move 8 of `planning/backlog.md`. Run `/planning-init <this issue>` after move 7 (both write `data-raw/recovery_mutate.R`, `research/recovery.md` and the bundles).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 8, and places it nowhere in `planning/backlog.md`.

## Batch 9: occupancy's search on an orthogonal form

**Why here:** measured on 120 surveys, the shortfall is silent in 89. The remedy is the one #40 gave the multi-scale fit; if `design_search()` moves to `R/utils.R`, every model's recovery sources change, which is what makes batch 10 free to ride.

**Touches:** `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `R/utils.R`, `tests/testthat/`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `vignettes/occupancy.Rmd`, `inst/vignette-data/`, `NEWS.md`

**At the gate:** whether the Hessian check reads unmarked's Hessian on the searched scale; what the two starts are on the form; whether the helper is shared or copied. A test first, on the issue's 120 surveys, to the rule #40 was held to. The alignment check is run after, since both research files cite the lines that move.

| issue | title |
|---|---|
| #85 | An uncentred polynomial stops an occupancy fit short of its maximum, with every check passing |

## Batch 10: what the references read left under `R/`

**Why here:** `R/utils.R` is in all five models' recovery sources, and the three documentation files #74 rewords are in removal's and richness's, so each edit costs logged runs this move already pays for.

**Touches:** `R/utils.R`, `R/pk_sim_removal.R`, `R/pk_fit_removal.R`, `R/pk_fit_richness.R`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`, `tests/testthat/test-references.R`, `research/references.csv`, `data-raw/recovery_mutate.R`

**At the gate:** for each of #74's four statements, reword to the page, cite the work that says it, or say it is peek's own reading; for #76, whether `cited_keys()` reads captions or a second function does.

| issue | title |
|---|---|
| #74 | Four statements say more than the page they cite |
| #76 | A citation key in a chunk's caption is seen by neither the .bib guard nor the references test |

## Batch 12: removal's checks, and what its read found

**Why here:** each of these edits `R/pk_fit_removal.R` or `R/recovery-removal.R`, which are in removal's recovery sources, and batch 10 already rewords that file's help page: one removal logged run, the mutation table once, the removal article rebuilt once. #98 is #74's failure one step over: a statement that says more than its source, there a page and here the code.

**Touches:** `R/pk_fit_removal.R`, `R/recovery-removal.R`, `tests/testthat/test-pk_fit_removal.R`, `tests/testthat/test-recovery-removal.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment_removal.md`, `data-raw/bayesian_alignment_check.R`, `vignettes/removal.Rmd`, `inst/vignette-data/`, `NEWS.md`, and `R/pk_diag_convergence.R` where #95's gate chooses a row that is not run

**At the gate:** #95's three options for the `optimiser` row (not run, read the search's edge, or as now with the help page saying so); for #96, the hard design's facts, written before its run, then a second statistic or a sentence in the help page, by the number. #98 has no gate: test the catch before the passes, and reword its four sentences. The alignment check is run after, since the removal read cites the lines that move and two of its rows stop being `should change`.

**After** pull request #100, which adds `research/bayesian_alignment_removal.md`.

| issue | title |
|---|---|
| #95 | Removal's optimiser check passes on every fit, without reading anything |
| #98 | At two passes the goodness-of-fit row says the fit is exact, also where the catch rose and it is not |
| #96 | Removal with p that differs among sites: no recovery design measures it, and the goodness-of-fit statistic sums the sites away |

Relates to #9, #68, #67, #52
