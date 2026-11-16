# Code-check round 4: the fixes since round 3 (`git diff 86e1713 8de4384`), HEAD 8de4384

Reviewer: a general-purpose subagent, 2026-11-16 02:17Z to 02:59Z. Nothing in the checkout was
changed but this file. Every run below was in a detached worktree of 8de4384 (removed at the
end), or in a clone and plain copies of it under the session scratchpad, `r4/`.

The checkout moved to b2ba6e7 while this ran ("Rebuild the recovery bundle and tables at
8de4384": the bundle, its log, `research/recovery.md` and `research/recovery_designs.csv`; no
code). Read at the end: its bundle agrees with the one rebuilt here (`summary`, `flags`,
`starts`, `facts`, `rule` identical, the fingerprint equal), and its goodness-of-fit table is
the full-size one (0.04, 0.545, 1, 0.13). Every finding below is about code, tests or prose
that b2ba6e7 did not touch.

## Checklist read

- The index (`cc/checklist_index.md`, 1,031 lines) in full.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms`, tables skipped.
  Under "Rules that stand alone", the first 2,200 characters of "Do not edit files a long test
  run is reading", "Documentation Staleness" and "An assertion that matches an interpolated
  value cannot see the claim around it". The other 11 standalone rules, 6 Security and 4
  Spreadsheets and PDFs by index line only.
- `code-check-r.md` (121 headings), the first 2,600 characters of 13: "Moving prose into a code
  chunk hides it from tools that scan the document", "A `data-raw/` script must load the source
  tree, not the installed package", "Regenerated binaries churn git even when nothing changed",
  "Tests that silently do not run", "testthat counts an uncaught error under `error`, not
  `failed`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package",
  "`sort()` and `order()` collate by `LC_COLLATE`…", "`expect_false(identical(x, y))` cannot
  fail…", "`tolerance` in testthat is RELATIVE…", "Rscript reads a script as it runs…", "A
  `pkg::` call in a test passes `devtools::test()`…", "`c(name = x)` keeps `x`'s own name…",
  "`ifelse()` with an all-NA test…". The other 108 by index line only.
- `code-check-python.md`, `code-check-shell.md`, `code-check-spatial.md`: index lines only; the
  fixes have no Python, shell or spatial code.

## What was run

| probe | result |
|---|---|
| `data-raw/recovery_run.R` at HEAD in a clone, 2,000 replicates, the goodness-of-fit loop cut to 60 surveys x 39 in a renamed copy of the script | ran to the end in 11.4 minutes. `research/recovery.csv`, `recovery_flags.csv` and `recovery_starts.csv` byte-identical to the committed ones; the bundle's `summary`, `flags`, `starts`, `facts` and `rule` `identical()` to the committed bundle's; `recovery_designs.csv` written, 11 rows; the fingerprint in the new shape (6 designs) |
| on that rebuilt bundle: `data-raw/recovery_tables.R` | "rewrote 5 tables"; the `occupancy list` table has 11 rows; a second run leaves the file byte-identical |
| on that rebuilt bundle: `test-recovery-bundle.R` | 0 failed, 0 errors, 23 expectations in 2 blocks |
| on that rebuilt bundle: `rmarkdown::render("occupancy.Rmd")` against an install of the clone | stops at `g_holds >= 0.02` (line 430): my cut-down loop rejected 1 of 60. With the committed bundle's full-size table (200 x 99, 0.04) swapped in, it renders with every `stopifnot()` passing. The cut is mine, not the code's |
| `data-raw/recovery_mutate.R`, as written, on 25 rows: the 18 new ones, the 4 that fix 2 rewrote, and the 3 older bundle rows (those 5 bundle rows against the rebuilt bundle, committed in the clone) | 25 of 25 NOTICED, each by a failure or an error, none by a crash |
| all 60 rows through a driver of my own that records which `test_that()` blocks redden, with `test-recovery-bundle.R` added to every run (4 workers, a fresh copy before each row) | every edit found once; 92 blocks and 0 red with no mutation; every row reddens at least one block in a file it names; the bundle test sees 29 of 60 (question 1); 16 blocks are reddened by no row (question 5) |

Not verified: x86-64 (no container was started); the logged run at its full goodness-of-fit
size; `pkgdown::build_site()` (only `build_article()`); the tests step of `R CMD check` (run
with `--no-tests`).

## The fixes, one by one

| fix | defect gone everywhere? | broke anything? | its guard goes red? |
|---|---|---|---|
| 1 fingerprint on standard designs | yes on this machine: no fit left in it is near a threshold (question 1) | 8 rows the bundle test saw are now unseen (F3) | the 5 bundle rows: 5 of 5 |
| 2 NA where the visit was not made | yes: `factor()`, `as.factor()`, `interaction()`, text, an interaction with a site factor, a site code at a dropped site all give no dead level | **yes: `p = ~ poly(x, 2)` now errors when a visit is missing (F1)** | failed expectations in `test-pk_fit_occupancy.R`: levels-visit 8, levels-site 4, visit-text 1, visit-flatten 13 |
| 3 bootstrap with visits missing | the new test exists | no | by its first assertion only; its level assertion cannot fail (F2) |
| 4 `rule` and scenarios held to the package | `rule`: yes. Scenarios: for `p`, `turnover` and the names only (F4) | no | bundle-rule-moved 1 failed, bundle-scenario-moved 1 failed |
| 5 18 rows, the claim reworded | the 18 rows are sound | no | 18 of 18; the reworded claim still overstates (F6) |
| 6 typed copies | scenarios: one copy left in `R/`; the list is generated; the header names `facts`; the citation check works under every build tried, for one citation form (F5) | the article's tangled script no longer runs outside knitr (F5) | `[@nosuchkey2026]` stops the build |

## 1. The fingerprint

**Is what is left free of the platform sensitivity?** On this machine, yes. For the 120 fits
(6 standard designs x 20, seed 1) I recorded each fit's distance from every discrete outcome
the fingerprint compares:

| axis | least favourable of 120 | the threshold |
|---|---|---|
| smallest Hessian eigenvalue | 2.19 (`falling_p_by_pass`, replicate 18) | 1e-6 |
| estimate nearest 0 or 1 | 0.108 (`long_weak`) | 0.01 |
| largest psi | 0.847 | 1 |
| largest standard error | 0.64 | finite |
| fits with a failed check | 0 | |
| fits kept from the data's start | 0; the largest gap between the two starts' likelihoods is 7.3e-5 | 1e-3 |
| interval end nearest its truth | 4.3e-4 (`camera_weeks`, replicate 7); next 1.6e-3 | a platform moved a mean by 5e-9 in round 3 |

The single fit's bootstrap: statistic 228.57, the nearest of 19 simulated statistics 0.84 away,
p 0.75, all 19 refits kept from the default start. Moving both starting points by 1e-12,
1e-10, 1e-8 and 1e-6 (the probe that reproduced round 3's failure) leaves every part inside
the test's tolerances: largest change in `summary` 3.6e-8, in `flags` 0, in the statistic
3.7e-6 (1.6e-8 of it), in the p-value 0. At 1e-4 the statistic moves by 1.6e-6 of itself, just
past its 1e-6 tolerance. Not run on x86-64.

**What can now leave the bundle stale with the test green?** Anything only a hard design or a
flagged fit exercises. Measured with every mutation row run against the rebuilt bundle: the
bundle test sees 29 of 60 rows. Eight rows are unseen that a fingerprint over every design
sees (recomputed here for each, at HEAD's code: `summary` or `flags` differs over the 11
designs and neither differs over the 6): `sim-closure`, `one-start`, `pass-optimiser`,
`pass-hessian`, `pass-se`, `pass-boundary`, `harness-drop-flagged`, `harness-na-covers`. One
row is newly seen, `rule-loosened`, by fix 4. The cause is in the table above: the six standard designs flag
nothing and keep no fit from the data's start, so `flags` is 60 zeros, and the fingerprint
cannot see a check that stops flagging, a start rule that stops choosing, a simulator's
`turnover` or how the harness counts a flagged fit. Each moves numbers the article prints from
the bundle (300 replicates, seed 7):

| change | the number | unchanged | changed | bundle test |
|---|---|---|---|---|
| `sim-closure` | `closure` psi bias; coverage | +0.279; 0.03 | -0.000; 0.96 | green |
| `pass-boundary` | share of `low_p` fits flagged | 0.25 | 0.06 | green |
| `one-start` | share of `long_weak` fits kept from the data's start | 0.013 | 0 | green |
| `falling_p` fitted with a p for each pass (not a row) | `falling_p` psi bias | +0.057 in the bundle | 0.000 | green, 0 failed of 23 |

The last row is the limit of "a changed design shows in its `facts`": `facts` holds a design's
numbers, not its `simulate`, `fit` or `targets`. The recovery tests catch three of the four
(their named files redden); what is lost is the bundle test saying the bundle must be rebuilt.
This is F3.

## 2. NA where the visit was not made

Twelve formula shapes fitted at 86e1713 and at HEAD on one survey (120 sites x 5, 15% of visits
missing, covariate matrices complete):

- Same log-likelihood, coefficients and `x_mean` to the digits printed: `~days`, `~log(days)`,
  `~days + I(days^2)`, `~poly(days, 2, raw = TRUE)`, `~obsv` (text), `psi ~ elev, p ~ elev +
  days`, `~splines::ns(days, 2)`, `~region * obsv`, `~cut(days, 3)`. `predict()` and the
  bootstrap on `~days` (seed 3: p 0.25, chi-square 174.2, c-hat 1.10) are the same.
- `~scale(days)`: same log-likelihood, coefficients differ in the third decimal, because
  `scale()` now centres on the visits made. A reparametrisation, not a different fit.
- `~factor(code)` with a placeholder 99: at 86e1713 a fifth coefficient, no standard errors
  and 2 failed checks; at HEAD identical to the fit with the real codes.
- **`~poly(days, 2)`: fits at 86e1713 (log-likelihood equal to `unmarked::occu()`'s own),
  errors at HEAD.** F1.

The rest of the question: unmarked takes NA in `obsCovs` where `y` is NA with no warning
(`convergence$warnings` empty; the 2,000-replicate `covariates` design reproduces the committed
summary exactly). `made` and `as.vector(t(m))` are both site by site, and both are taken after
the sites with no visit are dropped. The refit reuses the stored `obs` with the simulated
survey's identical NA pattern. `predict()` keeps `xlev` 1, 2 for `factor(obs)` and predicts.

Is a dead level reachable another way? Not by any route tried at HEAD (81 sites, one with no
visit carrying its own site code, two visits not made carrying a placeholder): `psi ~
factor(region)`, `p ~ factor(region)`, `p ~ factor(obs)`, `p ~ hab * factor(obs)`,
`p ~ as.factor(obs)`, `p ~ interaction(hab, obs)`, a logical covariate. Every one: no extra
term, largest standard error 0.63, no failed check. A site level always has data, since a
kept site has a visit; a visit value at a made visit always has data.

## 3. The new goodness-of-fit test

It goes red with `sim[is.na(y)] <- NA_integer_` deleted, by one expectation: the mask identity
at `:109` (`gof-missing`: 1 failed expectation in the file). The level assertion at `:114-118` does not:
it counts `p < 0.05` at `nsim = 19`, where the smallest p-value possible is 1/20, exactly 0.05.

| | rejected of 20 | p-values |
|---|---|---|
| HEAD, as written (nsim 19, seed 57) | 0 | 0.10 to 0.95 |
| line deleted, as written | 0 | all 20 exactly 0.05 |
| line deleted, nsim 39 | 20 | all 0.025 |
| HEAD, nsim 39, seeds 57, 1, 2, 3, 4, 5 | 0, 2, 1, 0, 0, 1 | |

So the threshold is not near failing by chance: it cannot fail at all. At `nsim = 39` it
separates 20 from at most 2 in six seeds. F2.

## 4. `rule` and the scenarios

`rule`: held (`bundle-rule-moved` red; `rule-loosened` now red in the bundle test too). The
scenarios: the test compares names, `p` and `turnover`. With the rebuilt bundle untouched and
one scenario changed in `R/recovery-occupancy.R`, the bundle test is 0 failed of 23 for each
of: `differs_strongly` psi 0.9 to 0.8; `holds` sites 100 to 150; `closure` visits 8 to 4;
`differs`'s `what` reworded. F4.

## 5. The 18 new rows

None is an equivalent mutation and none names a file that cannot see it: run through the
script, all 18 are NOTICED by failures or errors (1 to 5 failed expectations each;
`predict-levels` and `site-rows-unchecked` by 1 error each; `not-a-fit` by 1 failure and 4
errors), and in the per-block run each reddens 1 to 4 blocks in a file it names.

The reworded claim, "each test of the package's code is shown red", measured over all 60 rows:
76 of 92 blocks are reddened by a row and 16 by none. Seven of the 16 are outside what the
script's header claims (three seed tests, one print test, two name-scheme tests, the
DESCRIPTION test). The other nine are tests of `R/` with no row. F6.

## 6. Typed copies

**The citation check, under each build** (an instrumented copy of the article logged
`knitr::current_input()`, the working directory and whether the `.bib` was there):

| build | `current_input()` | working directory | `.bib` found |
|---|---|---|---|
| `rmarkdown::render("vignettes/occupancy.Rmd")` from the root | `"occupancy.Rmd"` | `vignettes/` | yes |
| `rmarkdown::render("occupancy.Rmd")` from `vignettes/` | `"occupancy.Rmd"` | `vignettes/` | yes |
| `R CMD build` | `"occupancy.Rmd"` | R's copy, `…/Rbuild…/peek/vignettes` | yes |
| `R CMD check` on the tarball, plain and `--as-cran` (R 4.5.2) | `"occupancy.Rmd"` | `peek.Rcheck/vign_test/peek/vignettes` | yes |
| `pkgdown::build_article("occupancy")` | `"occupancy.Rmd"` | `vignettes/` | yes |

All five build. Restored defect: `[@nosuchkey2026]` appended stops the render with
`all(cited %in% in_bib) is not TRUE`. Two builds it does not survive, neither in the pipeline:
`rmarkdown::render(..., knit_root_dir = <project root>)` (RStudio's "Knit Directory: Project")
stops in the setup chunk with "cannot open the connection"; and the tangled
`inst/doc/occupancy.R` (below, F5).

**`recovery_tables.R` and a second model.** With two rows for a model `nmixture` appended to
each of the five CSVs and two markers added, the script wrote 7 tables: the second model's
`list` and `designs` tables filled, occupancy's five unchanged, a second run byte-identical.
`keep_others()` in the run script treats `recovery_designs.csv` as it does the other four. One
thing no design does today: a description containing `|` would split its table cell.

The other copies: no scenario number is typed outside `R/recovery-occupancy.R` (the one
literal left, `test-pk_diag_gof.R:126`, is a deliberate pin). The header in `R/recovery.R`
names `facts`; the contract test at `test-recovery.R:103-110` still checks the other five
members, so a design with no `facts` passes every test (`NULL` is identical to `NULL` at
`test-recovery-bundle.R:37`).

## Findings

- **[bug]** `R/pk_fit_occupancy.R:200` — `p = ~ poly(x, 2)` on a visit covariate now stops
  with "missing values are not allowed in 'poly'" whenever a visit was not made, though the
  covariate matrix has no missing value. The fix sets every visit covariate to NA at those
  cells before `model.frame()`, and `stats::poly()` refuses NA. At 86e1713 the same call fits
  (log-likelihood -238.98501549, equal to `unmarked::occu()`'s; `predict()` works); with no
  visit missing it still fits at HEAD. A quadratic in date or effort on detection, on a survey
  with some visits not made, is an ordinary model, and the message names a missing value the
  user did not supply. Of the formula functions tried, only orthogonal `poly()` fails (not
  `raw = TRUE`): `ns()`, `bs()`, `cut()`, `scale()`, `I()`, `log()`, `sqrt()`, `pmin()`,
  `ifelse()`, `relevel(factor())` and `findInterval()` take the NA. The new test and the rewritten rows use
  `factor()` and text only, so nothing in the suite reaches it.
  INSIDE fix 2.
  - **Rule:** none

- **[fragile]** `tests/testthat/test-pk_diag_gof.R:114-118` — the half of the new test named
  "the check holds its level there" cannot fail. It counts p-values below 0.05 from
  `nsim = 19`, and the smallest p-value 19 simulated surveys can give is 1/20, which is not
  below 0.05. With `sim[is.na(y)] <- NA_integer_` deleted, all 20 p-values are exactly 0.05 and
  `rejected` is 0, the same as at HEAD; the comment at `:111-113` ("every survey is rejected")
  is not what the code measures. The defect is caught only by the mask identity at `:109`,
  which pins how `gof_simulate()` is written and not what the check then does with it. At
  `nsim = 39` the count is 20 of 20 with the line deleted and 0, 2, 1, 0, 0, 1 at HEAD over six
  seeds.
  INSIDE fix 3.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `R/recovery.R:113`, with `tests/testthat/test-recovery-bundle.R:21-37` — with
  the hard designs out, the bundle test no longer says the bundle is stale after a change that
  only a hard design or a flagged fit exercises. Eight mutation rows that a fingerprint over
  every design sees leave it green: `sim-closure`, `one-start`, `pass-optimiser`, `pass-hessian`, `pass-se`,
  `pass-boundary`, `harness-drop-flagged`, `harness-na-covers`; so does a hard design's `fit`
  changed with its `facts` untouched. The bundle numbers they move are ones the article prints
  (`closure` bias +0.279 to 0.000, `low_p` flagged share 0.25 to 0.06, the share kept from the
  data's start, `falling_p` bias +0.057 to 0.000). The remaining fingerprint cannot reach them:
  its 120 fits flag nothing and keep none from the data's start. Four sentences still say
  otherwise: `CLAUDE.md:96-97` ("fails when a design, a fit or a check has changed"),
  `R/recovery.R:103-104`, `tests/testthat/test-recovery-bundle.R:3-4` and
  `data-raw/recovery_run.R:128-129` ("a short run of every design and every check"). Round 3
  named a second option that keeps part of the reach (the simulator and the start rule, not
  the checks): the hard designs' means agreed across platforms to 5e-9, and only their flags,
  standard errors and coverage did not.
  INSIDE fix 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `tests/testthat/test-recovery-bundle.R:16-20` — the new check holds the bundle's
  goodness-of-fit scenarios to the package's by name, `p` and `turnover`, and not by `sites`,
  `visits`, `psi` or `what`. Four such changes, one at a time, with the bundle untouched: 0
  failed of 23 each. The bundle's rejection rate for that scenario, which the article prints
  beside the scenario's `p`, is then a rate for a survey the package no longer describes. The
  row `bundle-scenario-moved` changes `p`, the field that is held.
  INSIDE fix 4.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `vignettes/occupancy.Rmd:21-26`, `data-raw/vignette_bib.R:10-12` — the build-time
  check sees a citation only when it is one key alone in brackets, `[@key]`. A key the `.bib`
  lacks, cited as `[@a; @nosuchkey2026]`, as `@nosuchkey2026 found…` or as
  `[see @nosuchkey2026, p. 3]`, builds with exit 0 and prints `(nosuchkey2026?)` (pandoc warns;
  nothing stops). `keys_cited()` in `data-raw/vignette_bib.R:31-38` finds the key in all four
  forms, so the script that writes the `.bib` and the guard that says the script was run read
  the article with two patterns. All ten citations today are the one form the guard sees. The
  script's header says the article checks "every key it cites".
  Second, lesser: the two `readLines()` calls depend on knitr, so the tangled script the package
  ships (`inst/doc/occupancy.R`, in the built tarball) now stops in its setup chunk outside
  knitr ("'con' is not a connection"); the script tangled from 86e1713 runs to its end. R 4.5.2's
  check does not run it, plain or `--as-cran`.
  INSIDE fix 6.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A proxy is not the property"

- **[fragile]** `CLAUDE.md:91-92` — "Each test of the package's code is shown red … add a row
  with every test" is still wider than the rows. Beyond the exceptions the script's header
  states (print, seed), nine blocks of tests of `R/` are reddened by none of the 60 rows:
  `predict() refuses what it cannot predict from`; `a fit that converged passes all three
  checks`; `the chi-square matches a hand calculation, two visits and nothing missing`; `an
  ordinary survey can inform both estimates`; `the kept fit is never worse than occu() from its
  default start`; `a simulated survey is a sites x visits matrix of 0, 1 and NA, with the truth
  attached`; `an unbiased estimate with a true 95% interval is reported as that`; `an interval
  that is too narrow shows as low coverage`; `a model's designs are found by its name, and an
  unknown name is refused`. Two are positive controls of the convergence and sample checks,
  which only a check made to always flag would redden; the script has such rows for the
  boundary and goodness-of-fit checks only.
  `research/recovery.md`'s wording ("a defect … that a test exists to catch") is accurate; the
  universal in `CLAUDE.md` is the one the next four models are told to follow.
  INSIDE fix 5.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
