# Code-check round 1: branch `3-models-that-show-they-recover-the-truth`

Reviewed `git diff ffdc876...2971455` (58 files). Probes ran in a detached worktree in a temp
dir (at `fa7d076`, whose `R/`, `tests/`, `data-raw/`, `vignettes/` are identical to `2971455`),
removed when done; nothing in the checkout was touched but this file. Review window
2026-11-16 00:51Z to 01:09Z, unmarked 1.5.2, testthat 3.3.2, pkgdown 2.2.0, R 4.5.2.

## Checklist read

- `code-check-python.md`: in full (8 of 8).
- `code-check.md` (38 headings): the prose of all 14 Mechanisms, tables skipped. Standalone
  rules read: "Documentation Staleness", "An assertion that matches an interpolated value cannot
  see the claim around it", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1"
  in full; "A link to a repo-hosted artifact must be *tracked*, not merely present" and "A
  pluralisation marker takes the quantity of whatever was substituted last" first 30 to 40 lines.
  Not read: 9 standalone rules, 6 Security, 4 Spreadsheets and PDFs (19).
- `code-check-r.md` (121 headings): 39 read in full, 82 not. Read: data-raw must load the source
  tree; Tests that silently do not run; `skip_if_not()` skips only its own block; Under `R CMD
  check` tests run from a temp dir; `stats::aggregate()`; `tolerance` is RELATIVE; `$` partial
  match; Base name shadowing; Cross-function consistency; Read-back shape; Regenerated binaries;
  `system2(stdout = TRUE)`; testthat counts an uncaught error under `error`; `data.frame()`
  recycles a scalar; `paste()` zero-length; A library call that dispatches on a global option; A
  `pkg::` call in a test; `tryCatch(warning = )`; A scalar helper recycles; duplicate knitr chunk
  label; Moving prose into a code chunk; `R CMD build` ships every top-level directory; the
  `.git` FILE; `ifelse()` all-NA; `[[` on a named atomic vector; `expect_false(identical())`;
  roxygen block rebinding; `sort()`/`order()` collation; `match()` and NA; `nzchar(NA)`;
  `on.exit()` at top level; `expect_gt()` takes no `info`; Rscript reads a script as it runs;
  `Rscript -e` and `--args`; `unlist()` and `split()` names; `tempfile()` in the session tempdir;
  A URL handed to a reader; `c(name = x)`; `deparse(body(f))`.
- `code-check-shell.md` (71 headings): "Git plumbing calls whose default answers a different
  question" and "`a && b || c` runs `c` when any step before the `||` fails" in full; "BSD vs GNU
  sed/grep portability" first 25 lines. 68 not read.
- `code-check-spatial.md` (94 headings): none read; the diff has no spatial code.

## Findings

- **[severity: bug]** `R/pk_fit_occupancy.R:164-165` and `:169-170` — the helper column named
  `row` shadows a site covariate named `row`. `cbind(rows, site)` and `cbind(long, site[...])`
  put the helper first, so `model.frame()` builds peek's design from `1..n` while unmarked fits
  the real column. The coefficients are right and everything peek derives from its own design is
  wrong, with no error: measured on 100 sites with `psi = ~row`, `fit$designs$psi$x_mean` was
  50.5 where the covariate's mean is -0.075, `fit$estimates` gave psi 0.997 where the fit at the
  mean covariate is 0.641, `fit$fitted$psi` differed from `unmarked::predict()` by a mean
  relative 0.33 (so the boundary check and the goodness-of-fit bootstrap read wrong values too).
  `p = ~row` with a site column `row` is wrong the same way (0.309 against 0.328). `predict()`
  with `newdata` is unaffected. A visit covariate named `row` is safe, because `long[[k]] <-`
  overwrites the helper.
  - **Rule:** none

- **[severity: fragile]** `R/pk_fit_occupancy.R:191` (with `:179-184` and `:210-228`) — a
  character column anywhere in `site`, used by a formula or not (a site id is the usual one),
  makes `unmarked::unmarkedFrameOccu()` warn "siteCovs contains characters. Converting them to
  factors." The frame is built outside `withCallingHandlers()`, and `gof_refit()` rebuilds it for
  every simulated survey, so the user gets 1 + `nsim` copies: measured 20 at `nsim = 19`, which is
  200 at the default. None lands in `fit$convergence$warnings`. Visit covariates are converted to
  factors before unmarked sees them (`:183`); site covariates are not. Estimates are unaffected.
  - **Rule:** none

- **[severity: fragile]** `tests/testthat/test-recovery-bundle.R:14-21` (fingerprint written at
  `data-raw/recovery_run.R:126-128`) — the fingerprint is each quantity's `mean` and `coverage`
  over 20 fits, so it cannot see a change to a diagnostic or to the goodness-of-fit statistic,
  and the article prints both from the bundle (`flag()`, `bias_rest`, `b$gof`, `b$starts`).
  Restored in a worktree copy, with `NOT_CRAN=true devtools::test(filter = "recovery-bundle")`:
  `pk_diag_boundary(distance = 0.2)` as the default, 0 failed; the unobserved-history term
  dropped from `occupancy_chisq()`, 0 failed; the two-start rule disabled, 2 failed; a 90%
  interval returned as 95%, 1 failed. So the comment at the top of the test and `CLAUDE.md`'s
  "fails when a design or a fit has changed since the bundle was built" hold for the estimates
  and intervals only; after a change to a `pk_diag_*()` check or to the chi-square the article
  builds from a stale bundle with every test green.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `.github/workflows/pkgdown.yaml:33` — the guard greps for a line
  `    noindex: true` and does not read where it sits, though its own message says "under
  template: params:". On scratch copies of `_pkgdown.yml`: as committed PASS; `noindex: false`,
  the line commented, `llm-docs` removed or `true` all REFUSE; the `noindex: true` line moved
  under another two-level parent (`footer: structure:`) PASS, where
  `yaml::read_yaml()$template$params$noindex` is `NULL` and pkgdown writes no robots tag. The
  job is the only thing between a restructured config and an indexable public site from a
  private repo; parsing the YAML and testing the two values closes it. (Read in pkgdown 2.2.0:
  the BS5 `head.html` emits the tag from `template: params: noindex`, and `build_llm_docs()`
  returns early on `llm-docs: false`, so the committed config does what the guard assumes. The
  shared workflow deploys only when the event is not a pull request.)
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/recovery.md:182-184` — "All 32 were noticed" cites the
  mutation log, which ran at `87a0502`. `ba8b9e1` then changed `R/recovery-occupancy.R`
  (`falling_p_by_pass` became standard), `R/fit-object.R` and
  `tests/testthat/test-recovery-occupancy.R`, and the mutation script was not re-run. The log's
  recovery-occupancy rows say "of 12" tests; the file has 13 blocks now. One row re-measured at
  HEAD in a worktree copy: `design-falling` is still noticed (2 failed, 0 errors of 13). The
  other 31 rows are evidence about a tree two commits back.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `research/recovery.md:6-7` — the header's **Log** is
  `data-raw/logs/recovery_run/20261115_*`, which matches only the mutation log. The run that
  wrote every table and CSV in the file is `20261116_recovery_run_occupancy.txt` (started
  2026-11-16T00:20:26Z; the logs README names files by UTC start date), so the cited prefix does
  not reach the evidence, and "Verified: 2026-11-15" is the local date of a run the log dates
  the 16th. Same file, `:135`: "held to three hand calculations" where
  `tests/testthat/test-pk_diag_gof.R:3-51` has four. The other prose numbers were checked against
  the tables and `research/recovery*.csv` and match.
  - **Rule:** none

- **[severity: fragile]** `vignettes/occupancy.Rmd:337-343`, `:405-412`, `:322-324` — the
  survey descriptions in both tables (`design_words`, `hard_tab$survey`) and the detection
  values in `p_star` are typed, and the guards beside them compare design *names* only
  (`:32`, `:350`), although the bundle carries `b$descriptions`. A design whose sites, visits or
  p change fails the bundle test, the script is re-run, and the article then builds with the old
  numbers in its tables and its range check, every `stopifnot()` passing. They agree with
  `R/recovery-occupancy.R` today. Same shape at `:447-448`: "about the 5% it is built to" is
  held by `g_holds < 0.1` (`:395`), which also passes a rate that prints as 0% or 1% (the value
  is 0.04 now; with 200 surveys its standard error is about 0.015).
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `data-raw/recovery_run.R:29-32` (and `data-raw/recovery_mutate.R:240-241`)
  — the dirty-tree refusal reads `git status --porcelain -- R DESCRIPTION`. The script itself is
  outside that pathspec, and it holds the goodness-of-fit scenarios, the starts table and the
  fingerprint, so an uncommitted edit to it writes a bundle whose `built$commit` is not the code
  that ran (the header says it is). And with `status.showUntrackedFiles=no` in a user's git
  config an untracked `R/*.R`, which `load_all()` sources, is not listed; a gitignored one never
  is. Not what happened here: the script at `ba8b9e1`, the commit the bundle records, is
  byte-identical to HEAD's, and `R/` and `DESCRIPTION` have not changed since.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-shell.md "Git plumbing calls whose default answers a different question"

- **[severity: fragile]** `data-raw/vignette_bib.R:65` — `m$issue` on the parsed Crossref record
  partial-matches `issued` when a work has no `issue` (an online-first article, a book).
  Measured on a record of that shape: `bib_field("number", m$issue)` returns
  `number = {list(list(2019, 1, 30))},` and the script writes it. The six articles cited today
  all carry an issue, so the committed `.bib` is right. `m[["issue"]]` (and `[[` for `volume`,
  `page`) is the fix.
  - **Rule:** code-check-r.md "`$` on a list partial-matches, so a longer sibling key answers for a missing one"

- **[severity: fragile]** `README.md:37-61` — the pasted output was printed under
  `options(digits = 3)`, which the block does not set. Run as written, `fit$estimates` prints
  `0.5366386 0.06541619 0.4088299 0.6598083` and the diagnostics `12.9504646`, `0.4633614`,
  `0.2300000`. Every value agrees with the README to the digits it shows (0.45; psi 0.537,
  0.0654, 0.409, 0.660; p 0.306, 0.0370, 0.238, 0.383; gof 0.230), so only the formatting
  differs from what a reader will see.
  - **Rule:** none

## Checked and found sound

Recorded so the next round does not repeat them; none is a finding.

- **Alignment.** 80 sites, 3 with no visit, 15% of other visits missing, `psi = ~ elev + hab`,
  `p = ~ days + elev`: coefficients, fitted psi, fitted p and `predict(parameter = "p")` equal
  `unmarked::occu()` on the hand-subset data (tolerance 1e-6), with the one warning and
  `n = 77 sites`. `~ scale(elev)` and `~ scale(days)`, with and without `NA` covariates at
  unmade visits, predict the same as `unmarked::predict()`. A character visit covariate with
  `NA` at unmade visits fits and predicts by level. The dropped-site path has no test of its own.
- **Statistics.** `occupancy_chisq()` is the MacKenzie-Bailey sum by missing-visit cohort with
  the unobserved histories entering as `N - sum(E)`; the bootstrap p-value is
  `(1 + #{sim >= obs}) / (B + 1)` over refits that succeeded; the Wald interval and delta-method
  standard error, `se_linear()`, the AIC and `recovery_run()`'s denominators read as documented.
- **Degenerate input.** 1 x 1, 1 x 5, all-zero and all-one histories, a visit column nobody
  made, unused covariates holding `NA`, `psi = ~0`, a logical `y`: each returns flagged
  diagnostics or a named error. An all-zero survey passes `gof` (p = 1, note "c-hat NaN") while
  five other checks fail.
- **Published surfaces.** README, NEWS, DESCRIPTION, `_pkgdown.yml`, the article, its `.bib`,
  `man/*.Rd` and every roxygen line name no private repository but peek, no client or project,
  and no course. Issue numbers cited (peek#2 to #5, #8, #11 to #14, knowledge#216) resolve to
  issues about this work.
