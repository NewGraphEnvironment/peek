# Code-check round 1: branch `11-multi-scale-occupancy-for-edna-that-show`

Reviewed `git diff 9d854e8...e87e84e` (HEAD as given; the branch has had commits since, which
this round did not read). Written 2026-11-18T16:56Z. Probes were run in two detached
worktrees of `e87e84e` under the session scratchpad, never in the checkout; both are removed.

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python.
- `code-check-r.md`: by heading, 25 of 122 read in full, evidence blocks included; 97 not read.
  Read: "Read-back shape must match write-back shape"; "A `data-raw/` script must load the source
  tree, not the installed package"; "Tests that silently do not run"; "testthat counts an uncaught
  error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block";
  "`expect_gt()` and friends take no `info` argument"; "Base name shadowing in formal args";
  "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "Inserting a
  helper between a roxygen block and its function rebinds `@export`"; "`paste()` with a
  zero-length argument returns length ONE, not zero"; "Under `R CMD check`, tests run from a temp
  dir against the INSTALLED package"; "CSV whitespace: `trim_ws` and `strip.white` do not do what
  the name suggests"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included";
  "`tryCatch(warning = )` DISCARDS the value the expression produced"; "`match()` treats NA as a
  matchable VALUE, so two unknowns join to each other"; "`expect_false(identical(x, y))` cannot
  fail when the two are different types"; "`unlist()` prefixes a `split()` group's name, so
  reassembling by name silently yields all-NA"; "`tolerance` in testthat is RELATIVE, so it pins a
  published figure far more loosely than it looks"; "`[[` on a named ATOMIC vector with an absent
  key is an error, not `NULL`"; "`data.frame()` recycles a scalar against a zero-length column";
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight";
  "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is
  undeclared"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a
  `tryCatch(error =)` around it never fires"; "`c(name = x)` keeps `x`'s own name, so a value from
  a named vector becomes `name.X`"; "`ifelse()` with an all-NA test returns a logical vector,
  whatever `yes` and `no` are".
- `code-check-shell.md`: by heading, 0 of 72 read in full. The diff adds no shell: the `git` and
  `Rscript` calls through `system2()` in the two `data-raw/` scripts are lines it does not change.
- `code-check-spatial.md`: by heading, 0 of 94 read in full. The diff holds no spatial code.
- `code-check.md`: by heading, 18 of 38 read; 20 not read. The prose of all 14 H3 under
  `## Mechanisms` (table rows skipped), and in full "Do not edit files a long test run is
  reading", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing,
  and nothing enforces it" and "An assertion that matches an interpolated value cannot see the
  claim around it". Every index line of all five files was checked against the diff.

## Findings

- **[severity: bug]** `data-raw/recovery_run.R:177-184` (`keep_others()`) with
  `data-raw/recovery_tables.R:17` and `:95` — once the multi-scale run has written
  `research/recovery_gof.csv`, the occupancy goodness-of-fit table gains an empty `theta`:
  `model holds: 100 sites, 8 visits, psi 0.5, theta , p 0.3`. `keep_others()` gives the other
  model's rows `NA` in a column they lack and writes it with `na = ""`. `theta` also holds text
  (`"0.9, 0.2"`), so it is a character column, and `read.csv()` reads a blank field of a
  character column back as `""`, not `NA`. `filled` at `recovery_tables.R:95` tests
  `!all(is.na(v))`, so `theta` counts as a column occupancy fills. The logical and numeric
  columns (`stop`, `samples`, `replicates`, `visits`, `turnover`) do come back `NA`, which is
  why only `theta` shows. The same round trip makes the file unstable: occupancy's rows are
  written `,,,,` by one model's run and `,,"",` by the next, with nothing changed.
  Reproduced: the script's gof block, `keep_others()` and the `gof` table copied out and run
  on a copy of `research/recovery_gof.csv`, occupancy then multiscale then each again; the
  multi-scale rows print correctly (`40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.4`).
  `na.strings = c("NA", "")` on both `read.csv()` calls is one way out.
  - **Rule:** code-check.md "Serialization loses meaning silently" ; code-check-r.md "Read-back shape must match write-back shape"

- **[severity: fragile]** `data-raw/recovery_mutate.R:1503` (row `ms-state-inputs-own`),
  `R/pk_fit_multiscale.R:624`, `tests/testthat/test-pk_fit_multiscale.R:885-932` — the row goes
  UNNOTICED, so the mutation run ends with exit status 1, and the behaviour it restores has no
  test: an empty sample beside a positive one losing its interval because its own `theta` or `p`
  is stuck. Reproduced: the row's edit applied in a detached worktree, then
  `devtools::test(filter = "pk_fit_multiscale")` with `NOT_CRAN=true`: 0 failed, 0 errors of 48,
  1 skipped, the same as with no mutation. Its two neighbours are noticed (`ms-state-inputs-site`
  2 tests red, `ms-state-inputs-via-site` 1). It is the fixtures, not a mutation that changes
  nothing: at `:885` the stuck `theta` (crew b, DNA in every sample, `p` 0.9, 4 replicates)
  leaves no empty sample beside a positive at a crew-b site, so every row that test reads gets
  the same fitted values through its site's rows (`via_site`); and the test at `:967` takes its
  expectation from the `inputs` attribute `multiscale_states()` itself built, so it moves with
  the defect. A survey that reaches the arm: ten replicates a sample, the tenth by a method that
  never shows the DNA, `p = ~method` (seed 5, 80 sites, 4 samples, `p` 0.15 and 0). `boundary`
  passes for all three parameters, `boundary_fitted` fails for `p`, 74 empty samples beside a
  positive have no interval, none of them stuck by its own logit, and with the `own` rows
  emptied all 74 keep one (74 of 320 rows differ).
  Of the 96 added or changed rows, 21 were run this way against `test-pk_fit_multiscale.R`
  (listed below) and this is the only one not noticed; all 96 are found once in their source and
  parse after the edit.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `data-raw/recovery_mutate.R:2481-2484` and `:2544-2547` — the skips
  the new gate reads are counted from the frame `devtools::test()` returns (`sum(r$skipped)`, and
  the `TEST` lines), which has a row per `test_that()` block. A `skip()` at the top level of a
  test file skips the whole file and adds no row, so it is in neither `base$skipped` nor
  `base$skips`, both read 0 for it, and "Any other skip stops the script" (`:2460`) does not hold
  for that shape. Reproduced on testthat 3.3.2 with two files, one opening with `skip()`: the
  frame has the second file's 2 rows and `RESULT 0 0 2 1`. No test file has a top-level skip
  today (every `skip` in `tests/testthat/` is inside a block), and the frame count predates this
  diff; the diff rebuilt the gate on it. An expected skip cannot stop the run, and a skip inside
  a block cannot pass: a name off the list is `unexpected`, and the count is held to the names.
  - **Rule:** code-check-r.md "testthat counts an uncaught error under `error`, not `failed`" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `R/pk_history_build.R:149-158` — with `replicate = TRUE` the array's
  second and third dimensions are every distinct `visit` label and every distinct `replicate`
  label in the table, so its size is sites x all samples x all replicates when a lab's export
  names each sample and each PCR with its own id. Measured: 30 sites, 4 samples a site, 3 PCRs
  a sample (360 replicates run), sample ids `W01-1` and PCR ids `pcr0001`: a 30 x 120 x 360
  array, 1,296,000 cells. With labels shared across sites (`"1"`, `"2"`, ...) it is 30 x 4 x 3.
  `pk_fit_multiscale()` then builds the `p` design with a row for every cell, and the sample
  check, the likelihood and the gradient each allocate at that length. At 300 sites x 5 x 3 the
  array would be 300 x 1,500 x 4,500, about 2e9 cells, at R's limit for an integer product
  (`n_cell * dims[3]` in `multiscale_data()`). The test at
  `tests/testthat/test-pk_history_build.R` ("samples named apart at each site") fixes the
  sample half of this as intended, so this is the owner's to weigh, not a wrong result: every
  cell that was run is read correctly.
  - **Rule:** none

## Probed, nothing found

So the next round need not repeat them. Each was run, not read.

- The likelihood: `multiscale_terms()` against a full enumeration of every site state and
  sample pattern, on a survey with a site, a sample and a replicate covariate, unequal samples,
  replicates not run and a site with no sample (log-likelihood equal to 8 figures).
  `multiscale_gradient()` against `numDeriv::grad()`: largest difference 2e-9.
- `multiscale_states()`: both tables' estimates and standard errors against a numerical
  Jacobian of the states through `fit$vcov`, the `both` rows included (differences 1e-12).
  Zero rows known, every row known, and exactly one `both` row all return.
- `multiscale_data()` and the fit on: one site, one sample, one replicate, a 1 x 1 x 3 array,
  no positive, every cell positive, a logical, a character, an all-`NA` and a zero-extent `y`
  (each of the last four refused with its message), `y` as doubles with dimnames and a dropped
  site, factor, text and logical covariates at each level with `predict()`, an unused level, an
  unused column holding `NA`. Fitted `theta` and `p` matched a by-hand design in `as.vector()`
  order. With dimnames on `y`, as `pk_history_build()` gives it, `fit$states$site` carries the
  site names as row names and `fit$data$rows` is named; values are the same, and occupancy does
  the same.
- `multiscale_chisq()` and the three goodness-of-fit methods with one replicate, one sample,
  unequal replicates and `nsim > 0`.
- `data-raw/recovery_run.R`: for occupancy the new goodness-of-fit block returns a frame
  `identical()` to the old block's (same columns, order and types; `p` is text in both), and
  `keep_others()` adds and keeps columns in both directions without error. The one defect is
  the first finding.
- Mutation rows run and noticed (20): `ms-state-inputs-site`, `ms-state-inputs-via-site`,
  `state-row-parameters`, `ms-design-levels`, `ms-se-scale`, `ms-start-clamp`,
  `ms-state-grad-w-theta`, `ms-state-grad-both`, `ms-state-grad-w-p`, `ms-state-grad-v-p`,
  `ms-state-grad-w-psi`, `ms-one-start`, `ms-start-always-data`, `ms-state-reads-psi`,
  `ms-gof-group`, `ms-gof-not-run`, `ms-lik-theta-order`, `ms-state-sample-logit` (run with
  `test-recovery-multiscale.R` too, as its row names both files), `ms-check-detected`,
  `ms-fitted-not-taken`. The other 75 were read, not run.
- `tests/testthat/test-pk_fit_multiscale.R` (48 tests, 1 expected skip),
  `test-pk_sim_multiscale.R` and `test-pk_history_build.R` (24 tests) pass at `e87e84e`;
  `test-recovery-multiscale.R` was not run. `tools:::.check_packages_used_in_tests()` is empty.
