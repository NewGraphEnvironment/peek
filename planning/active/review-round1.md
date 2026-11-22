# Code-check round 1: branch `13-activity-overlap-that-shows-it-recovers` (14855f3...1d2e76e)

## Checklist read

- `code-check-python.md`: in full (9 headings). Nothing in the diff is Python.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms` (table rows and
  `<!-- evidence -->` blocks skipped); under "Rules that stand alone", "An assertion that matches
  an interpolated value cannot see the claim around it" and "Documentation Staleness". Not read:
  12 stand-alone, 6 Security, 4 Spreadsheets and PDFs.
- `code-check-r.md` (130 headings), 24 read, evidence blocks skipped, 106 not read: "A `data-raw/`
  script must load the source tree, not the installed package"; "Regenerated binaries churn git
  even when nothing changed"; "Tests that silently do not run"; "A `skip_if_not()` skips only its
  own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package"; "`expect_false(identical(x, y))` cannot fail when the two are different types";
  "`tolerance` in testthat is RELATIVE..."; "`chk::chk_whole_number()` passes `Inf` and near-whole
  doubles"; "`system2(stdout = TRUE)` warns on a non-zero exit..."; "`c(name = x)` keeps `x`'s own
  name..."; "`$` on a list partial-matches..."; "`ifelse()` with an all-NA test..."; "`data.frame()`
  recycles a scalar against a zero-length column"; "testthat counts an uncaught error under
  `error`, not `failed`"; "`on.exit()` at a script's top level never fires"; "Rscript reads a
  script as it runs..."; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD
  check`..."; "`paste()` with a zero-length argument returns length ONE, not zero"; "A library call
  that dispatches on a global option is not a pure function"; "Base name shadowing in formal
  args"; "`expect_gt()` and friends take no `info` argument"; "`vapply(..., USE.NAMES = FALSE)`
  strips ALL dimnames..."; "Inserting a helper between a roxygen block and its function rebinds
  `@export`"; "A range total taken as the difference of two large running totals...".
- `code-check-shell.md` (73 headings): "Git plumbing calls whose default answers a different
  question" (the `git status` / `git rev-parse` calls in the two new scripts). 72 not read.
- `code-check-spatial.md` (96 headings): none read; the diff has no spatial code.

Everything below was run in a clone (`git clone` of the checkout at 1d2e76e, under `/tmp`), with
`pkgload::load_all()` or `devtools::test(filter = )`. Nothing in the checkout was touched but this
file. `test-recovery-overlap.R` was not run.

## Findings

- **[bug]** `tests/testthat/test-recovery-bundle.R:356` — `expect_identical(formals(pk_fit_overlap)$nboot, facts$check$resamples, ignore_attr = TRUE)` compares a double with an integer and can never pass. `formals(pk_fit_overlap)$nboot` is `999` (double); `recovery_interval_overlap$check$resamples` is `999L`, and `test-recovery-overlap-designs.R:213` pins it as `999L`.
  - Ran `devtools::test(filter = "^recovery-bundle$")` in the clone. Nine tests are red; eight are the digest and missing-bundle ones already known, and the ninth is "the interval bundle's choice is of its own table, and the package's interval is that choice", whose only failure is: "`actual` is a double vector (999) / `expected` is an integer vector (999)".
  - It is not a digest test, so the logged runs do not clear it. While it fails, `data-raw/recovery_mutate.R` stops at "the tests do not pass clean with no mutation" for the whole table and for every row that names `recovery-bundle` (`ovl-smooth-paper`, `ovl-rule-floor`, `ovl-smoothing-pattern`, `ovl-smoothing-sizes`), and CI is red.
  - **Rule:** none (the nearest heading, code-check-r.md "`expect_false(identical(x, y))` cannot fail when the two are different types", is its mirror: here an `expect_identical()` cannot pass)

- **[bug]** `research/bayesian_alignment.md:272-276` and `:475-478` — four rows cite lines of `R/pk_diag_gof.R` that moved by three when 039a4a6 added the overlap paragraph to that file's roxygen, after Phase 4 re-pointed the rows. The file is in this diff and still has the old numbers.
  - Ran `Rscript data-raw/bayesian_alignment_check.R` in the clone: `FAIL choice gof_refit: cites R/pk_diag_gof.R:82 but its anchor is at R/pk_diag_gof.R:85`, `gof_p_value` 89 against 92, `gof_alpha` 65 against 68, `gof_chat` 91 against 94; `FAILED: 4 problems`, exit 1. The quotes, pages and the other 49 rows pass.
  - **Rule:** code-check.md "One fact derived twice"

- **[fragile]** `R/pk_sim_overlap.R:131`, held by `tests/testthat/test-recovery-overlap.R:95` — the true overlap of a pattern with itself is exactly 1 only where the rounding of a 65,536-term sum lands above 1 and `min(1, ...)` clamps it. For six of the ten smoothing patterns it does not, on this machine.
  - Ran `attr(pk_sim_overlap(2, 2, p, p), "truth")$overlap` for each of `recovery_smoothing_overlap$patterns`: `night_1`, `night_2`, `day`, `dusk_uneven` give 1; `night_4` gives 0.99999999999998324, `late` 0.99999999999998934, `morning` 0.99999999999999478, `evening` 0.99999999999999289, `dusk_even` 0.99999999999999745, `dusk_wide` 0.99999999999999423.
  - The `identical` design uses `night_2`, whose density sums to 1.0000000000000151 here, so `expect_identical(s$truth, 1)` passes on arm64. I wrote that density's 65,536 values out and summed them exactly (Python `math.fsum`) and with an emulated 80-bit accumulator, which is what R's `sum()` uses on x86-64: both give `sum * step` = 0.9999999999999999. So on an x86-64 runner the truth of `identical` is expected to come out below 1 and line 95 to fail. That is emulated from this machine's values, not run on x86-64.
  - The function's page says the overlap "is 1 where the patterns are the same"; `test-pk_sim_overlap.R:76` holds that only to 1e-12.
  - **Rule:** none

- **[fragile]** `R/pk_fit_overlap.R:363` and `:377` — the estimate is not held inside 0 and 1, though its interval is, so a fit can report an estimate outside its own interval. Estimator 1 has `min(1, ...)` and no floor; estimator 4 sums weights that total a hair over 1.
  - `pk_fit_overlap(c(1, 1.001), c(4, 4.001), nboot = 0)$estimates$estimate` is -3.04e-13. With a third detection in `a` and `nboot = 100` the estimate is -3.49e-13 and the interval is 0 to 0.
  - `pk_fit_overlap(rep(1, 60), rep(1, 60), nboot = 100)` gives estimate 1.0000000000000013, interval 1 to 1.
  - In 200 fits of 2 to 6 uniform detections each at `nboot = 40`, 104 had a resampled estimate below 0 (about -1e-13 to -4e-13): a resample that draws one detection every time is a spike, and the lower of two spikes sums to rounding.
  - `tests/testthat/test-pk_fit_overlap.R:187` (`expect_lt(fit$estimates$estimate, 1e-10)`) passes at -4.3e-13, so no test holds the lower end. `log()` or `qlogis()` of such an estimate is `NaN`.
  - **Rule:** none

- **[fragile]** `tests/testthat/test-pk_fit_overlap.R:277-281` — the lower half of "the interval stays inside 0 and 1" cannot fail. Its comment says "the move would carry the lower end below 0", and in this fixture it does not.
  - Ran the fixture (`set.seed(24)`, the two patterns at concentration 30, `set.seed(25)`, `nboot = 100`): estimate 1.96e-15, unclipped lower end `quantile(bt, 0.025) - (mean(bt) - est)` = 3.34e-16, reported lower 3.34e-16. The clamp is never reached, so `expect_gte(low$estimates$lower, 0)` passes with the clamp deleted. The upper half asserts its premise (line 287); the lower half has none.
  - The clamp itself is held elsewhere, by `overlap_intervals(0.01, ...)` at line 263-265, so this is a vacuous assertion and not an unguarded line.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Checked, with nothing to report

- `overlap_kappa()`, `overlap_nu()`, `overlap_basis()` / `overlap_basis_grow()`, `overlap_kernels()`, `overlap_densities_at()`, `overlap_estimate()`, `overlap_intervals()`, `overlap_core()`: two detections, all identical, 0 and `2 * pi`, evenly spaced (all three moments 0), a concentration at its cap, a one-detection resample, 20,000 and 30,000 detections, hourly ties. No `NaN`, no length mismatch after the basis grows (the estimate before and after a growth differs in the 16th digit only), series against the kernel sum to 4e-13 at a concentration of 5,593.
- The sampler (Best and Fisher's two tests are exact for any envelope, so the cancellation at small `kappa` costs efficiency only), the pattern validation, the designs against the plan's table, `recovery_smoothing_choose()` and `recovery_interval_choose()` against the rules as written and against the committed tables (c = 1.5 at 400; `moved`, the only interval at 0.90 on all four).
- The shared files: no change to what an occupancy, multi-scale or removal fit returns or to what their logged runs write; no other model's `convergence` has a name `$none` could partial-match. `devtools::document()` leaves the tree unchanged; `pkgdown::check_pkgdown()` passes; `tools:::.check_packages_used_in_tests()` and the ASCII check are empty.
- The two scripts: `peek::` after `load_all()` resolves to the source tree (checked with an installed peek present); what each prints is what it writes.
- The mutation rows of the overlap section: all 68 apply exactly once and parse, but for the two already known (`ovl-interval-unmoved`, `ovl-interval-unclipped`).
- Fast test files in the clone: `pk_sim_overlap`, `pk_fit_overlap`, `recovery-overlap-designs`, `pk_diag_convergence`, `pk_diag_boundary`, `pk_diag_sample`, `pk_diag_gof`, `fit-object`, `recovery`, `names`, `peek-package`: no failure, no error, no skip.
