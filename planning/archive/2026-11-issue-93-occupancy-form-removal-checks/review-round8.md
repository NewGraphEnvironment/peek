# Review round 8 (871fd18): the dependent-columns test held to the Hessian check

## Checklist read

- code-check-python.md: read in full (nothing in this diff is Python).
- code-check-r.md: by heading; full sections read: "`expect_false(identical(x, y))` cannot fail
  when the two are different types", "Tests that silently do not run", "testthat counts an
  uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own
  `test_that()` block".
- code-check-shell.md, code-check-spatial.md: by heading; no heading names a tool or shape this
  diff uses.
- code-check.md: the prose of each H3 under `## Mechanisms` (rows skipped); most relevant: "A
  fixture that cannot reach the failure mode", "A proxy is not the property", "Restore the bug
  and prove the guard fires".
- index, diff and changed files read from file.

## What was checked

- **CI failure is the one the commit describes.** Run 46111718605 (d41bc43), job 140876496033:
  `test-pk_fit_occupancy.R:1108`, actual `FALSE TRUE` for `hessian, standard_errors` (diagnostics
  order: optimiser, hessian, standard_errors, ...). So on Linux the Hessian check fails and
  `standard_errors` passes; the new assertion holds there, and the two identity assertions above
  it passed there (one failure only).
- **The comment is true on macOS.** In the clone at 871fd18 under `load_all()`, seed 853:
  hessian FALSE, standard_errors FALSE, the Hessian's smallest eigenvalue -8.5e-9, the `x` and
  `twice` standard errors NA. The Hessian check's limit is an absolute 1e-6
  (`R/pk_diag_convergence.R:42`, pass is `eig > limit`), so a near-singular Hessian fails it
  whichever sign its last eigenvalue takes.
- **The docs claim only the Hessian check.** `?pk_fit_occupancy` "Covariates"
  (`R/pk_fit_occupancy.R:97-98`): "the fit fails its `hessian` check". `research/recovery.md:517-518`:
  "columns that repeat one another, which fail the Hessian check"; `:1171-1176` (multi-scale) says
  the same. NEWS.md line 25 (#85) names no check for such a formula; `research/bayesian_alignment.md:375`
  says only that such a design is searched as written; no `bayesian_alignment*.md` row speaks of
  standard errors for dependent columns. `R/utils.R:151-152` ("fails the checks it failed before")
  names no check and is true. The multi-scale sibling test (`test-pk_fit_multiscale.R:643`)
  already asserts the Hessian check alone.
- **The test still notices `occ-search-deficient`.** Planted in a separate clone (the rank line
  deleted from `R/utils.R`, confirmed absent): log-likelihood -207.766 against occu()'s -208.484,
  the Hessian not identical, and the Hessian check now passes. Three assertions in the test each go
  red; none depends on the platform's standard errors.
- No `file:line` citation into the edited test file in `research/`, `data-raw/`, `R/` or
  `vignettes/`, and the file is not in a recovery digest.

## Clean

No issues found.
