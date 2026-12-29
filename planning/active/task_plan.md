# Task: Backlog move 20: what the help, an article and the notes say that no longer holds (#170)

**If we do it:** a user of `pk_fit_occupancy()` can line `fitted$psi` up with the sites they passed and
does not widen standard errors by a c-hat that measures nothing, and the removal article and the
research notes say what holds now. **If we never do:** a user who matches those values to sites by row
number puts them on the wrong sites wherever a site had no visit, c-hat values in the billions print
with help that calls them overdispersion, and four statements stay false.

Batches 24 (#145, #166) and 25 (#99, #137) of `planning/backlog.md`, one pull request. No code under
`R/` changes, only its help text, so no logged recovery run.

## Open decisions

1. **When a site had no visit, how does a user find out which site each fitted value belongs to?** Today the fit leaves such sites out with a warning. The site numbers are already in the result, in another table, but the help does not say the two are in the same order.
   - (a) Recommended: the help says so, with an example that puts the values back beside the user's own sites. What a fit returns stays as it is, so no one's script changes, and either of the others can still be done later.
   - (b) the fit also gives a second copy of the site numbers beside the values. Users will come to rely on it, so it cannot be taken back later without breaking their scripts. It becomes an issue of its own and needs the long checks run again; the help text still goes in here.
   - (c) the fit gives a value for every site, blank for the ones left out. Scripts that rely on today's shorter list would break, and changing back would break the new ones. It becomes an issue of its own and needs the long checks run again; the help text still goes in here.
   If not answered: the help text alone, as (a).
2. **When a survey has many visits, the goodness-of-fit note can print a c-hat in the billions. Where is a user told not to use it?** No rule tried so far tells a c-hat that can be used from one that cannot.
   - (a) Recommended: in the help pages only. The number still prints as it does now, and the help says when it means nothing and to read the p-value. Either of the others can still be done later.
   - (b) also beside the number itself: a second number in the note, saying how much of the c-hat comes from a single pattern of detections. Users see it without opening the help. The note can be changed back in a later release. It becomes an issue of its own and needs the long checks of all five models run again.
   - (c) replace the measure with one that groups similar patterns. Occupancy fits would then give different p-values from today's, and results already reported could not be reproduced with the new release. It becomes an issue of its own and needs the long checks run again.
   If not answered: the help pages only, as (a).
3. **With many passes and high capture, the interval for the number of fish can be one number, the catch itself. Report it so?** At 20 passes essentially no fish is missed, so the catch is the answer.
   - (a) Recommended: report it as it is. Nothing a fit returns changes; only the two sentences that say it cannot happen are corrected. Widening can still be done later.
   - (b) widen it to at least one fish. A user never sees an interval with no width, but it then says a fish may be missed where the survey says none was. Those intervals change from the next release, and a later release can change them back. It becomes an issue of its own and needs the long checks run again.
   If not answered: it is reported as it is, as (a).

## Decided at the gate

Mechanism, decided at the park, written for (a) of each question above. Under any other answer the
phases below still run as written, and the code goes to an issue of its own that names move 20.

- **Where the order is said (#145):** once a model, in `@return` of `?pk_fit_occupancy` and
  `?pk_fit_multiscale`, beside the sentence on the site left out. It names every fitted array and its
  first dimension: `psi` and `p` for occupancy; `psi`, `theta` and `p` for multi-scale.
- **The new test is occupancy's alone.** Multi-scale's rows of `theta` and `p` are already held where a
  site is left out: planted in turn, a reversal there turned 2 of 55 tests red (`findings.md`).
- **The mutation row reverses `fitted$p` only where a site was left out.** Reversed always, 4 tests
  already notice it, so that row would pass without the new expectation; reversed only there, none does.
- **c-hat's help gives no cut-off (#166):** both rules measured for one failed, so the text says what
  happens and what to read, and names no number of visits as the line. It covers both directions: on
  sound surveys of 27 visits c-hat came out near 0 as well as in the hundreds (`findings.md`; plan review).
- **The abundance sentences (#99) name the cause that holds everywhere:** the ends are rounded out to
  whole fish. A guard is not needed, since that is the code's own definition (`floor()` and
  `ceiling()`). "At least a fish wide at these designs" was the other wording; at `four_pass` the
  narrowest interval seen was 3 fish, so the width of one fish is not what explains the coverage.
- **`CLAUDE.md`'s sentence on #2 is cut (#137),** not pointed at another issue, which would go stale too.
- **crate keeps its verdict `use`,** which is the survey's and is written from `research/dependencies.csv`;
  the prose says it is not imported yet and waits on #29.
- **An outdated knowledge package on the building machine** (its tests need 0.22.0) is updated, or a
  private library used where other sessions hold the shared one, and the report says which.

## Phase 1: Batch 24, what the help says of a fit's values

- [ ] Before building: the backlog's members re-check for batch 24, as /planning-init step 4 gives it
- [ ] #81: read it again. If the owner has answered with its second option, its one sentence goes into
  `?pk_diag_gof` and `?pk_fit_multiscale` here; if not, nothing
- [ ] Test first (#145), in `tests/testthat/test-pk_fit_occupancy.R`, "a site with no visit is left out,
  with a warning, and its covariates with it": the rows of `fit$fitted$p` equal unmarked's detection by
  site and visit where the visit was made, `NA` elsewhere
- [ ] Its row in `data-raw/recovery_mutate.R`, beside `state-site-shifted`, with `tests = "pk_fit_occupancy"`:
  after `p_fitted[is.na(y)] <- NA_real_` (in the file once), the mutant adds
  `if (!identical(unname(d$rows), seq_len(nrow(y)))) p_fitted <- p_fitted[rev(seq_len(nrow(y))), , drop = FALSE]`.
  `y` there is already the kept rows, so a condition on its length would never be true (plan review)
- [ ] Commit the test and the row: the script refuses to run while `R/`, `tests/` or itself is uncommitted
  (plan review)
- [ ] Run the row by id: noticed, by the new expectation. Its log goes under `data-raw/logs/recovery_run/`
  with its line in that folder's README, in this phase's next commit
- [ ] `?pk_fit_occupancy` and `?pk_fit_multiscale`: the order in `@return`, and an example with a site left
  out that writes `psi <- rep(NA_real_, nrow(y)); psi[fit$states$site$site] <- fit$fitted$psi`
- [ ] `?pk_diag_gof` (#166), in place of "a value well above 1 is overdispersion": "A value well above 1 can
  be overdispersion. With many visits most of the distinct histories are seen at one site, and one the model
  gives a tiny chance can carry the whole statistic: c-hat can then be near 0 or in the
  hundreds where the model holds, and in the billions where it does not, and is no measure to widen a standard
  error by. Read the p-value." The line of that
  file that names MacKenzie and Bailey's chi-square stays one line, since a references row is anchored on it
- [ ] `?pk_fit_occupancy`, in "Diagnostics" and below the paragraph that cites MacKenzie and Royle (2005): one
  sentence that with many visits the c-hat in the note may measure nothing, see `?pk_diag_gof` (plan review)
- [ ] `devtools::document()`; `devtools::run_examples()` on the changed pages; the digest of all five models unchanged, shown by the bundle tests
- [ ] The alignment rows whose lines moved, in `research/bayesian_alignment.md` and
  `research/bayesian_alignment_multiscale.md`, renumbered from the check's own output, one model at a time;
  any bare `file:line` in their prose read against the code, since the check does not hold those
- [ ] `research/references.csv`: the "lines N to M" in the rows for the three help pages' reference entries
  (rows 66, 70, 72, 74, 75, 77), stale before this branch; a row added by hand if the new c-hat text cites
- [ ] `NEWS.md`, under a development heading: one bullet each for #145 and #166
- [ ] Commit

## Phase 2: Batch 25, statements that no longer hold

- [ ] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [ ] #99, `vignettes/removal.Rmd`: "it is wider than it needs to be, since its ends are rounded out to
  whole fish"
- [ ] #99, `research/recovery.md`, "Removal": the sentence becomes "Abundance's coverage runs above 95%
  (0.966, 1.000, 0.973), since its interval is widened to whole fish: at `four_pass`, where about one fish in
  125 is missed, it holds the truth at nearly every site." The same section gives 0.33 there without the
  widening
- [ ] #137, `research/boundary.md`: what reads electrofishing passes is `pk_records_fdis()` (#26), over the
  files knowledge publishes, and #2 built the steps after the read; the intro to the table of scripts says
  which groups are built and which wait, each row checked against `NAMESPACE`; the header says when
- [ ] #137, `research/dependencies.md`, "What was decided" and "Our own": peek imports chk and R's own
  packages; crate is to be imported when #29 registers the schema, and that import would by itself keep
  peek off CRAN while crate is not there. Not "from then": knowledge, in Suggests, is not on CRAN either. "The three marked use" checked against that wording; the header says when
- [ ] #137, `CLAUDE.md`: the sentence that calls #2 the next issue is cut
- [ ] Each of these, on one line today, is in no tracked file outside `planning/` (`git grep -F`):
  `narrower than a fish`, `#2 plans an FDIS`, `functions that move into peek`, `is the next issue this applies to`,
  `takes two dependencies now`, `while peek imports it`. Then the same claims in other words are looked for
- [ ] The removal article rendered, and the sentence read on the page
- [ ] Commit

## Phase 3: Checks and the pull request

In this order, since a review fix or a merge moves the lines the alignment log is about (plan review):

- [ ] `origin/main` merged in: three open pull requests also edit files here (`CLAUDE.md`, `NEWS.md`,
  `data-raw/recovery_mutate.R`, the run log's README and `research/lessons.md`)
- [ ] `/code-check branch`, and its fixes committed
- [ ] `research/lessons.md`: what the branch learned, if anything, under its topic
- [ ] Side by side: the whole test suite, `lintr` against `origin/main`'s count, `pkgdown::check_pkgdown()`
- [ ] The mutation row run again only if its test, its row or `R/pk_fit_occupancy.R` changed after its log
- [ ] The alignment check for every model, which writes its log, after the last edit to a file it reads
- [ ] `data-raw/public_scan.py --only tree` clean
- [ ] Commit, with the log; then the archive and the pull request

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the new expectation goes red on its mutation row and nothing else does; both
examples run here and in the pull request's `R CMD check`; the five digests are unchanged, so no bundle is rebuilt; the alignment check
passes for every model; `tests/testthat/test-references.R` passes from the source tree; and the
search in Phase 2 finds none of its six strings.
