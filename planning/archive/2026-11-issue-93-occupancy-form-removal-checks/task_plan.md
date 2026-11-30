# Task: Backlog move 8: Occupancy's search on an orthogonal form, what the references read left under R/, and removal's checks (#93)

**If we do it:** an occupancy fit returns the best fit of its model whatever units a covariate is in, and four statements and the caption guard that the references read left are settled, with every model's logged run paid for once. **If we never do:** `~ x + I(x^2)` with `x` far from zero keeps coming back short of its maximum with every check passing, four public statements stay a little stronger than the page they cite, and a citation key in a caption is seen by neither guard.

## Context

Move 8 of `planning/backlog.md` carries three batches and six issues in one pull request,
because each edits a file in some model's recovery sources and the logged runs and the
mutation table are then paid for once:

- **Batch 9, #85.** `pk_fit_occupancy()` hands unmarked its design columns as written, so
  `~ x + I(x^2)` with `x` far from zero ends short of its maximum with every check passing
  (short in all 89 of the 89 surveys of 120 where no check fails). The remedy is the one #40
  gave the multi-scale fit: search on `design_search()`'s orthogonal form and carry the
  coefficients and covariance back.
- **Batch 10, #74 and #76.** Four public statements say more than the page they cite; a
  citation key in a chunk's caption is seen by neither the article's `.bib` guard nor
  `tests/testthat/test-references.R`.
- **Batch 12, #95, #98 and #96.** Removal's `optimiser` row cannot fail; a two-pass fit whose
  catch rose is told its fit is exact; no recovery design has a capture probability that
  differs among sites.

No issue of the seven has a comment (read 2026-11-27). All six members read `FREE` that day.

## What the exploration found (origin/main at `9f65996`)

- `design_search()` is `R/pk_fit_multiscale.R:482`, used once (`:514`), with its tests at
  `tests/testthat/test-pk_fit_multiscale.R:556` and six mutation rows whose edits are inside
  it (`ms-search-as-written`, `-one-column`, `-deficient`, `-norm-one`, `-rows-all`, `-sign`,
  `data-raw/recovery_mutate.R:1110-1165`, each with `file = "R/pk_fit_multiscale.R"`); the
  other six `ms-search-*` rows edit `multiscale_core()` and stay. (The plan first said five;
  the Plan review counted them by id.)
- Occupancy builds both designs in `occupancy_data()` (`R/pk_fit_occupancy.R:174`) and hands
  unmarked their columns as covariates `s1..`, `v1..` (`:296-311`); `occupancy_core()` (`:315`)
  reads coefficients, `unmarked::vcov(m)` and `m@opt$hessian` back with no map. The
  goodness-of-fit refit does not reuse `d`: it rebuilds
  `list(frame = fit$data$frame, psi = fit$designs$psi, p = fit$designs$p)` (`:540`) and calls
  `occupancy_core()` on that. (The plan first said "the same `d`"; corrected by the Plan
  review.) `predict()`, `occupancy_states()` and the boundary check read the designs as
  written (`R/fit-object.R:215`, `R/pk_fit_occupancy.R:426-445`, `R/pk_diag_boundary.R:105`).
- Three of occupancy's recovery designs have a design of two or more columns: `covariates`,
  `split` (hard, no optimum) and `falling_p_by_pass` (`R/recovery-occupancy.R`). The rest are
  one column a part.
- Assertions in `tests/testthat/test-pk_fit_occupancy.R` hold a fit with covariates to
  `unmarked::occu()` called directly at 1e-10 to 1e-6 (`occu_direct`, lines 71-403, and
  `:412-413`, `:426-427`, `:714-716`), and so do `tests/testthat/test-fit-object.R:46-50`
  and `:67-70`. They are found by grep, not by a line range.
- `recovery_code_digest()` (`R/recovery.R:310`) digests each file parsed and deparsed, so a
  roxygen comment moves no digest: #74's three edits under `R/` cost no logged run by
  themselves (the backlog's "each edit costs logged runs" is true of #76 and #95, not of #74).
- `cited_keys()` (`R/utils.R:110`) has four kinds of caller: each article's `.bib`
  `stopifnot()`, `data-raw/vignette_bib.R:72`, `tests/testthat/test-references.R` (whole
  article at `:81`, and line by line through `keys_on_line()` at `:66`, which blanks every
  other line) and `tests/testthat/test-utils.R:9`. Captions are mostly built in a chunk and
  passed by name (`fig.cap = fig_cap`, `vignettes/occupancy.Rmd:188,216`).
- `removal_core()` writes `convergence$code = 0L` (`R/pk_fit_removal.R:234`);
  `gof_skip.pk_removal()` tests the passes first (`:289`); `recovery_in_rule_removal()` reads
  `facts$p` as by pass (`R/recovery-removal.R:22`), so a design with p by site needs a fact of
  its own; the goodness-of-fit scenario `p_differs` already holds the facts the new design uses
  (`:84`), beside a `p = 0.5` it does not use (`:79`). The only readers of `convergence$code`
  outside tests are `R/pk_diag_convergence.R:50` and `data-raw/recovery_run-fits.R:45`.
- A run's summary (`R/recovery.R:163-176`) has a Monte Carlo error for bias only; coverage is
  pooled over every site of every survey and has none.
- `data-raw/recovery_run-penalised.R` stands `occuPEN()` in for `occu()` inside
  `pk_fit_occupancy()`, so after #85 its penalty acts on the form's coefficients on the three
  designs above; `research/recovery.md` ("A penalised fit") says its unpenalised rows are the
  logged run's.
- The bundles name the Apple M4 Max. `data-raw/runs_launch.sh`, `runs_collect.sh` and
  `runs_compare.R` drive the eleven rows of `data-raw/runs_list.tsv`.
- R-CMD-check took 52 and 59 minutes on the last branch, of a 90-minute limit.
- `planning/active/progress.md` holds one line left by #92 after its archive (the article's
  review-copy link).

## Decided at the gate

The owner's answers, 2026-11-27, each asked as a question before the plan was presented:

1. **#95: the `optimiser` row is not run for removal, with the reason** ("`stats::optimize()`
   returns no convergence code"); `hessian` and `standard_errors` stay as they are.
2. **#74's four statements**, as recommended:
   1. `vignettes/overlap.Rmd`: reworded to the page. Pooling places where a pattern differs
      makes two species look more alike than they are on average across the places pooled.
   2. `R/pk_sim_removal.R`: reworded to the page. "The commonest way" goes; Peterson et al.
      (2004) measured capture falling with each pass.
   3. `R/pk_fit_removal.R`: reworded to the page. Hedger et al. (2013, Table 1) give the
      three-pass closed form and credit Seber and Le Cren (1967); Seber (1982), which was not
      read, is dropped.
   4. `vignettes/richness.Rmd` and `R/pk_fit_richness.R`: "lower bound" stays cited to Chao
      (1987); the condition for it being close to the truth is said to be peek's own reading,
      pointing at the article's measurement.
3. **#96: the design's facts, the rule, and where a statistic is built.** Facts, fixed before
   any run: 30 sites, 3 passes, 40 fish a site, half the sites at p 0.7 and half at 0.3 (the
   facts of the goodness-of-fit scenario `p_differs`), abundance held to its truth for each
   half apart. Rule, fixed before any run: a second statistic that keeps sites apart is worth
   having if either half's abundance misses the bar a count is held to on a standard design
   (the average more than 5% of the truth from it, or the interval holding it in under 90% of
   surveys); otherwise the help page says the check seldom sees it. The verdict is stored
   with its margin in Monte Carlo standard errors. Expected, said as an expectation: the half
   at 0.3 comes out about a quarter low, so the rule says yes. **If it says yes the statistic
   is its own issue**, filed naming move 8 and placed nowhere in `planning/backlog.md`; this
   move builds none.
   Made exact by the Plan review, with nothing of the rule changed: the coverage is of sites,
   over every survey, as a run's summary and the removal article have it; the rule calls
   `recovery_meets_bar()` and types neither limit again; coverage's Monte Carlo error is the
   bound `sqrt(c * (1 - c) / surveys)`, with `surveys` the fits that ran, named as a bound
   because the sites of one survey share a fit; the margin of a yes is the largest among the
   numbers that miss, and of a no the smallest among all four.
4. **The penalised-fit table is handed to move 5.** `research/recovery_penalised.csv` stays
   as measured on 2026-11-16 (the plan first said 2026-11-18; the file and its log say 16); `research/recovery.md` says its rows for the three designs with
   covariates predate the form; the rerun, and which coefficients the penalty should act on,
   are written into #70's body and stay in this plan until done there.

Mechanism, decided here (promoted class), each with its reason:

5. **The helper is shared, not copied.** `design_search()` moves to `R/utils.R` unchanged,
   its unit test to `tests/testthat/test-utils.R` and its mutation rows' `file` with it. One
   fact written once. It changes every model's digest, which #76 (`R/utils.R`) and #95
   (`R/pk_diag_convergence.R`) change anyway.
6. **The Hessian check reads unmarked's Hessian on the searched scale**, as the multi-scale
   fit's does: the form was scaled so that the check's one limit keeps its meaning.
   `?pk_diag_convergence` and the comment in `R/fit-object.R` say it of both fits.
7. **The two starts are the same two points.** On the form an intercept is the column of ones
   it was, so unmarked's default start (zeros) and the start from the data (a value on each
   intercept) are unchanged; the 0.001 keep-rule is unchanged.
8. **The form is built once, in `occupancy_data()`**, over the rows with data (every kept site
   for `psi`, the visits made for `p`), with the map back kept inside `frame`, which is what
   a goodness-of-fit refit and the penalised script's stand-in are handed, so both search on
   the form too. The designs themselves stay as written.
9. **A fit with two or more columns in a design is no longer `occu()`'s own to the last
   digit.** Each assertion holding such a fit to unmarked called directly is held at a
   tolerance set by measurement (two searches agree no tighter than a search's noise), listed
   in `progress.md` with its old and new value. A fit of one column a part is asserted
   `identical()` to what it was. The exact oracle is kept where it still holds (Plan review):
   `occu()` called on the form's own columns is the fit, `identical()` in log-likelihood and
   Hessian, on any machine.
10. **`cited_keys()` itself reads captions, line by line**: inside a chunk, and on its header
    line, the text between quotes is read with the same key pattern. One reader for the
    article's guard, the `.bib` script and the test, and line-local because the test reads one
    line at a time. Reading only a literal `fig.cap = "..."` would miss a caption built in the
    chunk and passed by name. It over-reads (any quoted `@key` in a chunk), which fails toward
    asking for an entry.
11. **#98 has no gate**, as its issue says: test the catch before the passes.
12. **One pull request.** The two pieces that are more than this pull request's work leave by
    decisions 3 and 4. Its size: no new exported function, six phases, four articles touched
    (occupancy, removal, overlap, richness), commits by issue.
13. The line #92 left in `planning/active/progress.md` is kept at the head of the new file,
    marked as #92's.

Asked at Phase 1, when the prototype missed #85's rule as written (owner, 2026-11-27):

14. **unmarked's search is handed `control = list(reltol = 1e-12, maxit = 1000)` where a design
    is searched on a form**, and nowhere else, so a fit of one column a part stays `occu()`'s own
    to the last digit. On unmarked's default stopping rule the form's fit was short of the top by
    up to 8.8e-4 (31 of 103 by more than 1e-6), nearer than unmarked on `poly`'s columns (1.3e-3);
    with the tolerance, within 2.0e-10 on all 103 (`findings.md`, "Phase 1: the prototype for
    #85"). Not taken: the default tolerance with the rule restated as 0.001; the tolerance for
    every fit, which moves every occupancy number. Test (a) holds the fit to unmarked on `poly`'s
    columns searched with the same tolerance, an independent search that also reaches the top.

Declined: nothing asked for in a comment (there are none).

## Phase 1: Batch 9, occupancy searched on the orthogonal form (#85)

What the Plan review changed here: where the map back is kept (G2), an exact oracle and the list of assertions taken by grep (G3), occupancy's mutation rows naming its test file alone (G4), two more cases in the prototype and what the help page may claim (A1, A4), and a note on the bundle tests (O1).

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 93 "$(git branch --show-current)" --batch 9` (T from `<conventions repo>_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Prototype before the tests: on the issue's 120 surveys (150 sites, 5 visits, p 0.4, x from a normal of mean 30 and sd 1, occupancy `plogis(1.5 * (x - 30))`, seeds 1 to 120), fit `psi = ~ x + I(x^2)` on the form in a scratch copy of `occupancy_data()` and `occupancy_core()`, against `unmarked::occu()` on `poly(x, 2)`'s own columns. Record in `findings.md`, code and output: the largest shortfall, the count failing a check beside `poly`'s, which surveys' `poly` fit fails no check, the two starts' agreement, and the agreement of `predict()`. If the rule (within 1e-6 wherever `poly`'s fit fails no check) is missed, stop and write it under `## Open decisions`.
- [x] The prototype also fits the two kinds the form does not reach: `~ 0 + x`, one column with no intercept; and a covariate whose spread is about 1e-4 of its mean beside its square, which `qr()` reads as one column, so it is searched as written. Record whether such a fit comes back short of `poly`'s with every check passing. Multi-scale's "these fail the Hessian check" was measured on multi-scale; occupancy's defect is that such fits pass. If one is short and silent, write it under `## Open decisions` with its numbers (a diagnostics row that says a design was searched as written, or the help page alone) and go on with the rest.
- [x] Tests first, red: in `tests/testthat/test-pk_fit_occupancy.R`, (a) the fit of `x + I(x^2)` within 1e-6 in log-likelihood of unmarked on `poly`'s columns, on seeds taken from the prototype where the shortfall was largest among the surveys whose `poly` fit fails no check, with every convergence check passing and `predict()`, `estimates` and `states$site` agreeing with the `poly` fit; (b) a design near zero: coefficients, covariance and the Hessian's map (`t(R) %*% H %*% R`) against unmarked on the design as written, with a visit covariate and visits not made so `p`'s rows with data differ from every row; (c) a fit of one column a part `identical()` to unmarked direct in coefficients, log-likelihood and Hessian, one of them `~ 0 + x`, since an intercept-only design cannot see a form; (d) linearly dependent columns searched as written, failing the checks they failed; (e) the goodness-of-fit refit searches on the form (a refit's fitted values equal a fresh fit's of that survey); (f) the exact oracle: `unmarked::occu()` called on `design_search()`'s columns gives the fit's log-likelihood and Hessian `identical()`, and its coefficients are the fit's by the same map back.
- [x] Move `design_search()` and its comment to `R/utils.R` unchanged; `R/pk_fit_multiscale.R` calls it there. Move its unit test (`test-pk_fit_multiscale.R:556`) to `tests/testthat/test-utils.R`. Multi-scale's tests pass untouched otherwise. Every place that names the function's file follows: `research/recovery.md:1088`, `CLAUDE.md`, and in Phase 5 the alignment check's `search_form` entry.
- [x] `occupancy_data()`: build each design's form over its rows with data, hand unmarked the form's columns, and keep the map back inside `frame` (as `multiscale_core()` builds `back`), since `gof_refit.pk_occupancy()` rebuilds its data from `fit$data$frame` and `fit$designs` and a map kept anywhere else is lost in every refit. `d$psi$x` and `d$p$x` stay as written. `occupancy_core()`: coefficients `back %*% b`, covariance `back %*% V %*% t(back)`, log-likelihood and Hessian the search's. The "design matrices do not match" guard stays.
- [x] Every assertion that holds a fit with two or more columns in a design to unmarked called directly, found by grep for `occu_direct`, `unmarked::occu` and `state_direct` in `tests/testthat/test-pk_fit_occupancy.R` and `tests/testthat/test-fit-object.R`, not by which fail on this machine (one that passes at 1e-8 here can fail on the Linux runner): measure the difference over the seeds the test uses, set the tolerance inside what a search's noise allows, and list it in `progress.md` (line, old, new, measured). Run the new and the re-toleranced assertions under `options(matprod = "internal")` as well.
- [x] `?pk_fit_occupancy` "Covariates": the caution to centre a covariate goes; in its place what `?pk_fit_multiscale` says, by the one condition the code defines (a design of two or more columns that are not linearly dependent), with the kinds still searched as written and what the prototype measured of each on occupancy, never "whatever units a covariate is in". `?pk_diag_convergence` `hessian` and the `convergence` comment in `R/fit-object.R` name both fits. `devtools::document()`.
- [x] Mutation rows. The six rows whose edits are inside `design_search()` move to `file = "R/utils.R"`, with `tests = "utils|pk_fit_multiscale"`. Occupancy's own rows each name `tests = "pk_fit_occupancy"` alone, since a row naming several files is noticed when any one goes red: `occ-search-one-column` and `occ-search-deficient` (the same two edits, planted once more for occupancy's tests (c) and (d)), the form not handed to unmarked, the map back left off the coefficients, left off the covariance, the form built over every row and not the visits made, and the refit searching as written (worded against `frame`). Run the new and re-pointed rows by id; a row no test notices gets its test now.
- [x] `NEWS.md`: what an occupancy fit now does with a polynomial of a covariate far from zero, in the words of what was measured (#85).
- [x] Say in `progress.md` that from this phase until the logged runs the digest and fingerprint tests of `tests/testthat/test-recovery-bundle.R` are red for every bundle, by design, so a `devtools::test()` before the runs is read with that.

## Phase 2: Batch 10, what the references read left (#76, #74)

What the Plan review changed here: `keys_on_line()` must blank the other fences' text, with a green case beside the red one (B1); the copies of the statement that a caption key is not seen, and a string left open on a line (G8); the count of caption sites derived (A3); the Seber rows and the commit that isolates #74's edits (G9).

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 93 "$(git branch --show-current)" --batch 10`. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] #76, test first, red: `tests/testthat/test-utils.R` gains a key in a literal `fig.cap = "..."` on a chunk's header, one in a `paste0()` inside a chunk, one in `kable(caption = )`, one in a string left open on its line (read from the unbalanced quote to the line's end), and the cases that stay out (`x@slot`, an address, a key in a chunk outside quotes); the existing `"@zeta"` case becomes a key read, by design.
- [x] `cited_keys()` reads the quoted text of each chunk line and header line (decision 10); its comment (`R/utils.R:106-109`) says so. Run it over the seven articles: it returns the keys it returned before and no other. The number of caption sites and of quoted strings read is derived then, not taken from the issue (its 55 was a count of five articles; the Plan review counted 1,759 quoted strings on chunk and fence lines, none matching). A new key is read on its line before anything is changed.
- [ ] `tests/testthat/test-references.R`: `keys_on_line()` replaces every kept fence line other than line `i` with a bare fence. Without that, a caption key on a chunk's header, which is a fence line and is kept verbatim, would be read on every other citing line of the article, and the line loop (`:94-99`) would ask each for a row. The line loop sees a caption line. Green case: a header key and a chunk-body key, each with a row anchored on its own line, pass. Red, in a copy: a key planted in a caption with no row fails "cited, with no row" and the line check. The header's list of what the test cannot see loses the caption item and says what is still unseen: a key built in code or read from a bundle, which is no literal.
- [x] The other copies of "a caption key is not seen" follow: `research/references.md:164`, the article bullet of `CLAUDE.md` (its "a key in a chunk's caption"), and the comment at `data-raw/vignette_bib.R:70-71`.
- [x] The article's guard shown red by hand, in a clone named `peek`: a caption key absent from the `.bib` stops the render. Recorded in `progress.md` with its output. `vignettes/peek.Rmd` and `vignettes/wildlife-insights.Rmd` have no such guard; that is outside #76 and is said in the report.
- [x] Mutation row beside `keys-first`: captions not read; tests `utils|references`, planted once for each if either alone would hide the other. Run by id.
- [x] #74: the four statements reworded as decided (decision 2), in `vignettes/overlap.Rmd`, `R/pk_sim_removal.R`, `R/pk_fit_removal.R`, `vignettes/richness.Rmd` and `R/pk_fit_richness.R`, in a commit that holds nothing else under `R/`. Each row of `research/references.csv` for these moves with its wording: anchor, claim, page, quote, verdict (`supports` where the sentence now says what the page says; the richness rows say which half is cited and which is peek's own). The `seber1982` row leaves `research/references.csv` and `research/references_sources.csv:27` with its sentence; Seber and Le Cren (1967), now named in prose, gets a `not read` row and a source row, by the precedent of the row it replaces. `research/references.md` follows in its prose (`:38-45`, `:98`) and its counts.
- [x] Each reworded sentence run over what it names before it is written: the overlap sentence against the preprint's p. 12 and Table 3; the Hedger sentence against its Table 1 (three passes; the one-site fit at two passes is held by the FSA test, not by the paper). Search every copy of each old sentence by its words, with line breaks folded, over the whole tree but `planning/archive/` and `data-raw/logs/`; `tests/testthat/test-pk_fit_removal.R:188` and `vignettes/removal.Rmd:240` hold "Seber" and are read.
- [x] `tests/testthat/test-references.R` passes; `Rscript data-raw/references_check.R` on the machine that holds the group library's files holds each new page and quote, or the row says it was not held and why.
- [x] `recovery_code_digest()` for each model at the commit before #74's and at it: no digest moved (expected; the digest reads each file parsed and deparsed).

## Phase 3: Batch 12, removal's checks (#98, #95, #96)

What the Plan review changed here: the rule's margin, its producer and where its verdict lives, all settled before any run (B2); what `recovery_in_rule_removal()` and the design's facts need (G6); the script that reads the code, and the row's note (G5); the mutation row that edits the line #98 rewords (G12).

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 93 "$(git branch --show-current)" --batch 12`. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] #98, test first, red: a two-pass survey whose catch rose (50 sites of 4 then 6), one whose two passes tied, and one whose catch fell, each with `nsim` above 0 and with `nsim = 0`; the reason is "did not fall" for the first two and the two-pass reason for the third. Then `gof_skip.pk_removal()` tests the catch first, and the two-pass reason says where it holds.
- [x] #98's four sentences, each run on the code across passes, `nsim` and a catch that rose, tied, fell or was none: `?pk_fit_removal`, `vignettes/removal.Rmd:373`, `research/recovery.md` ("Removal", "Goodness of fit") and the comment above the function. Mutation rows: a new one for the order of the two tests; the existing `rem-gof-two-passes` (`data-raw/recovery_mutate.R:2822`) edits the line being reworded, so its `edits` follow; run both and `rem-gof-never-skipped` by id.
- [x] #95, test first, red: `tests/testthat/test-pk_diag_convergence.R` and `test-pk_fit_removal.R` hold removal's `optimiser` row to `NA` with a note that starts "not run: " and the reason, followed by any warning the search raised, on a fit whose catch fell and on 50 sites of 20, 25 and 30; `hessian` and `standard_errors` as they were; overlap's three rows unchanged; a fit with neither a code nor a reason still fails the row, as now.
- [x] `pk_diag_convergence()` takes a reason for one row: `convergence$not_run`, a named character vector by check (`convergence$none` stays the reason for a fit with no optimiser at all). `removal_core()` writes no code and `not_run = c(optimiser = "stats::optimize() returns no convergence code")`. `data-raw/recovery_run-fits.R:45` prints the code with `sprintf("%d", ...)` and would write an empty field without a word: it says not run. Confirm by the tests what the Plan review read: `fit_checked()`, the flags, the logged run's refusal, the tables script and the bundle tests each take a row not run. `?pk_diag_convergence` and `R/fit-object.R`'s comment say it. Mutation rows: the code written as 0 again; the reason dropped. Run by id.
- [x] #96, the design `p_differs` in `recovery_designs_removal()`, kind by the rule and not by label. Its facts are `sites`, `passes`, `N` and `p_sites` only, read from the one place the goodness-of-fit scenario's are written and without that scenario's unused `p`. `recovery_in_rule_removal()` reads both `catch` and `p` by site and pass, a design with no `p_sites` being one group. Its expected place, written in the test before any fit: it breaks `p` only (the expected catch a site, averaged over the sites, is 32.6, above the floor of 30). Simulated by `recovery_gof_sim_removal()`, which binds two surveys and drops their truth, so N's truth is `facts$N`. Targets: `p` against the mean of `p_sites`, which the article says is not a value any site has, and one row of N for each value of `p_sites`, the labels built from the facts. In `tests/testthat/test-recovery-removal.R`, or a `-designs` file of its own if the rule's tests are to stay fast.
- [x] #96's rule (decision 3) as a function in `R/recovery-removal.R`, written and tested before the logged run, on made-up summaries that fall each side of each limit. It reads the design's N rows of a run's summary, calls `recovery_meets_bar()` for the limits, and returns the verdict, the numbers it read and its margin as decision 3 defines it. The verdict lives nowhere else: a bundle test, the article and `research/recovery.md` each call the function on the bundle's summary. Nothing is added to `R/recovery.R` or `data-raw/recovery_run.R`, which every model's digest reads. The design's hard-case assertions in the live file are set after the first live run, well inside what it measured. Mutation rows for the design's facts, the rule's reading of each limit, its margin and the by-site reading of `catch` and `p`; run by id.
- [x] Time `tests/testthat/test-recovery-removal.R` and the whole suite before and after, and read the workflow's limit against it.
- [x] `NEWS.md`: the removal checks' three changes.

## Phase 4: The code review, then the long runs

What the Plan review changed here: the alignment check once before the runs (O4), rows run again after fixes (O2), a fuller list of what may move (G10, A2, A5), a table by design where the comparison script gives one number (Acceptance), the prototype run again on the fit as shipped (Acceptance), and the rule's "no" branch (G7).

- [x] `lintr::lint_package()` against an install of the branch in a scratch library, per file, linter and line against `origin/main` in a worktree; `devtools::test()`; `devtools::document()`; `pkgdown::check_pkgdown()`.
- [x] `Rscript data-raw/bayesian_alignment_check.R` once, read only for whether any failure asks for a change under `R/` or to `data-raw/recovery_run.R`; its rows are put right in Phase 5.
- [x] `/code-check branch`, at least three rounds, each reviewer in a clone; fixes land before any long run.
- [x] `git fetch` and `git merge origin/main`; rows `main` added to the mutation table, and rows whose files the review's fixes or the merge touched, run by id.
- [x] Say in `progress.md`, before the runs, which numbers may move. Occupancy: the rows of `covariates`, `split` and `falling_p_by_pass` in the summary, the flags, `research/recovery_states.csv` and (the first and third) `research/recovery_starts.csv`, the first and third by a search's noise and `split` in its third decimal, having no optimum, which is an expectation; the bundle's `fingerprint`; `research/recovery_gof.csv` identical, every scenario being one column a part. Removal: `optimiser` not run on every design (the flags' `ran` column, `fingerprint$diagnostics` and `fingerprint$flags`), and the new design's rows, one of them in `research/recovery_designs.csv`; every estimate of the five designs it had identical. Every bundle: `digest` and `built`. Every other number of every bundle identical. On the Linux runner the bundle test compares the form-searched standard designs with this machine's fingerprint at 1e-4 (`tests/testthat/test-recovery-bundle.R:121`): expected to hold, as multi-scale's does, and read in the PR's run.
- [x] On the machine the bundles name (Apple M4 Max), with its load read first (`uptime`) and iNEXT 3.0.0 or later installed: `data-raw/runs_launch.sh <commit> <dir>` for every row of `data-raw/runs_list.tsv`; `data-raw/runs_collect.sh`; `Rscript data-raw/runs_compare.R origin/main`. That script gives one "every number identical" and one largest change a column over all of a table's keys, so beside its output `findings.md` holds a table by design from the two bundles' summaries, code and output, and both are read against the line above. A standard design that misses the bar goes to the owner with its numbers; no threshold is loosened.
- [x] The prototype's script run again on the fit as shipped, at the runs' commit, code and output in `findings.md`: these are the numbers `research/recovery.md` quotes for #85.
- [x] `split`: its hard-case assertions (`tests/testthat/test-recovery-occupancy.R`, from `:250`) and the occupancy article's guards on it are read against the new run. A hard case asserts what it is measured to do, well inside it; an assertion that changes is listed in `progress.md` with its old and new value and the two measurements.
- [x] `Rscript data-raw/recovery_tables.R`; the bundle tests pass; commit the bundles, CSVs and logs.
- [x] The whole mutation table, `--workers=4`, after the bundles are committed; read the list of tests no row turned red, and give each new entry a row or a reason in `research/recovery.md`.
- [x] #96's verdict, the rule's value on the bundle's summary, with its margin. If it says a statistic is worth having: file the issue (draft shown in the report), naming move 8, and record its number in move 8's state cell of `planning/backlog.md` and nowhere else there. If it says no: `?pk_fit_removal` and the article say the check seldom sees a capture probability that differs among sites, with the numbers; that is roxygen and prose, and costs no run.

## Phase 5: The record

What the Plan review changed here: the lines of the removal article that stop its render on a row not run or a third parameter (G1), the alignment rows and counts that go stale beside the two named (G11), and two more places in `research/recovery.md` (G4).

- [x] `research/recovery.md`: "Occupancy" gains what the form did, from the prototype as rerun and the logged run (the paragraph that says `pk_fit_occupancy()` "is not changed, and has the defect quietly" is replaced, here and in its copies; `:1088` names the function's new file; `:1111-1115`, the kinds still searched as written, says of occupancy what its prototype measured and leaves "the last two fail the Hessian check" to multi-scale, where it was measured); "A penalised fit" says which rows predate the form (decision 4); "Removal" gains the design, its numbers by half, the rule's verdict with its margin, and the two changed checks. Every number from a bundle, a CSV or the prototype's log.
- [x] `vignettes/occupancy.Rmd` where it speaks of covariates or of the checks. `vignettes/removal.Rmd`: figure 1 gains the survey, "Where does it break?" its paragraph (each half's average beside its truth, as a percent of the truth), the goodness-of-fit sentence; and the lines that would stop the render: `:46` (`identical(unique(s$parameter), c("p", "N"))`), `:66-69` (`names(f)` against `labels`, and `quantity`, which has no entry for the new rows), `:307` (`!anyNA(d$pass), all(d$pass)`), `:354` (the table's yes or no gains "not run" with its reason, as `vignettes/overlap.Rmd:407-415` has it) and `:360` ("All seven pass here"). Each number computed from the bundle with a `stopifnot()` well inside what was measured; facts read from the design's `facts`. Rendered from an install of the branch in a scratch library.
- [x] `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/bayesian_alignment_removal.md`: `search_form` moves from the multi-scale file to the pattern file, its code being shared now, and covers occupancy, which moves `n_pages`, "The pages read" and `pattern` in both entries of the check (`data-raw/bayesian_alignment_check.R:236-260`). Removal's `optimiser_code_fixed` and `gof_reason_two_passes` are read again against the code and get a verdict the check accepts, with a page where the verdict needs one (`aligned`, `differs` and `differs by design` do, `:106-108`). `shared_p` and `gof_statistic` name what #96 measured. Rows and prose of `research/bayesian_alignment_removal.md` that go stale beside them are read again: `gof_not_run` (its `:249`), `heterogeneity_case` (its `:263`, "the only place such sites are simulated"), and the file's head and status (its `:4-5`, `:14`, `:123`). Rows that only moved are renumbered from the check's output; then every `file:line` in the prose is read against the code.
- [x] `Rscript data-raw/bayesian_alignment_check.R` for each model, then all, then the planted-defects runner; logs written after the last commit that changes a file they name, each log's md5 held to its file.
- [x] #70's body gains the rerun and the question of which coefficients the penalty acts on, under a heading naming #93; the item stays under "Owed at the end" here.
- [x] `CLAUDE.md`, above the marker: the paragraph on what is built (occupancy searches on the form; the removal design; the `optimiser` row; where `design_search()` lives), and "What peek#93 added".
- [x] The second review, of the write-up: `/code-check branch` again over the prose, ending on a list of every sentence the branch wrote or changed, taken from the diff, each with its source and the value there.

## Phase 6: Archive and the pull request

What the Plan review changed here: what a late merge costs (O3), and when the workflow's time can be read (Acceptance).

- [ ] `/planning-archive`, its README with `Measurement` and `Evidence` (log prefixes under `data-raw/logs/`), the wrong turns kept.
- [ ] `git fetch`, `git log HEAD..origin/main`, merge if it moved. A merge that touches a file of `recovery_sources` costs the logged runs and the table again before the pull request: run them. The alignment check again if a cited file moved.
- [ ] `/gh-pr-push`: commits carry `Fixes #85`, `Fixes #74`, `Fixes #76`, `Fixes #95`, `Fixes #98`, `Fixes #96`; `Bump:` none (development version). The changed articles offered as a phone review copy before the merge. R-CMD-check's time is read against its limit once the pull request's run ends, and reported.

## Owed at the end (reported, done after merge)

- [ ] The penalised-fit table measured again on the form, and which coefficients its penalty acts on: move 5's (#70), whose body carries it.
- [ ] The second goodness-of-fit statistic for removal, if #96's rule says it is worth having: the issue filed in Phase 4, placed by the next `/backlog-sweep`.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`, twice: the code before the long runs, the write-up after)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **#85**: the new tests red before the change and green after, the exact oracle among them;
  the mutation rows by id; the prototype's 120 surveys to the rule (within 1e-6 wherever
  `poly`'s fit fails no check), on the scratch copy first and again on the fit as shipped; a
  table by design showing every occupancy design of one column a part identical in every
  number, and what the three others moved by.
- **The move of `design_search()`**: multi-scale's bundle, the samples, shared and starts
  runs identical in every number.
- **#76**: the unit test; in the references test a caption key with its row green and one
  without red (in a copy); an article's render stopped by one (by hand); its mutation row.
- **#74**: `test-references.R` green with the moved rows; `references_check.R` on the pages;
  no digest moved.
- **#95, #98**: their tests red first; their mutation rows; removal's five designs identical
  in every estimate, with `optimiser` not run.
- **#96**: the design's place against the rule from its facts; the logged run's rows by half;
  the rule's verdict with its margin, the function's value on the bundle's summary, held by a
  bundle test; then the issue filed, or the sentence written, whichever the verdict names.
- **The whole**: the full suite, lint and `check_pkgdown()`; the whole mutation table with no
  row unnoticed; the alignment check and its planted defects; R-CMD-check inside its limit.
