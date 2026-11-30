# Task: Read removal against Statistical Rethinking and BDA3 (#52)

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for removal that #12 was built to. #12 put the review of the model itself in its own issue, as #39 does for multi-scale occupancy. The check's `models` vector is still `"occupancy"`, so it asks nothing of the new functions.

Four things #12 measured that the review should read (`research/recovery.md`, "Removal"):

- **The likelihood conditions on each site's total catch.** Abundance at each site as a parameter beside p, the plan the gate first approved, measured p 0.447 where the truth is 0.4 at any number of sites: one parameter per site. The conditional likelihood is the part of the multinomial removal model that carries p, and abundance is the catch over the chance of being caught. The review should say how that sits against the books' treatment of a parameter per unit.
- **Abundance's interval is on log(N − T), with Chao's (1987) spread, widened to whole fish.** Its coverage runs above 95% (0.966, 1.000, 0.973 on the standard designs), and at four passes and p 0.7 it holds the truth at nearly every site, since it cannot be narrower than a fish. `interval_wald_logit`'s row is for a probability; this one has none yet.
- **The goodness-of-fit check has one degree of freedom at three passes and none at two.** It is not run at two passes, and at three it rejects 0.115 of surveys where p falls by pass and 0.180 where p differs among sites. The review's row for occupancy's statistic says one statistic is chosen where the book picks a measure for each aspect of the data that matters.
- **Every fit counts.** At two passes and p 0.2, 0.130 of fits have a catch that did not fall, put abundance without bound and are flagged; their mean dominates the design's bias (`bar_among_the_rest`).

Branch `52-read-removal-against-statistical-rethink`, from `origin/main` at `2858c0e`. One pull
request. Runs on the M1 Max, which has both PDFs under `~/Zotero/storage` and cred 0.8.0.

#18 read peek's pattern against the two books on occupancy, and #69 gave each model a research
file of its own, held by `data-raw/bayesian_alignment_check.R`. Multi-scale occupancy has its
file; removal does not, so the check asks nothing of `pk_fit_removal()` and `pk_sim_removal()`,
and removal's own choices (a likelihood conditioned on each site's catch, an interval on
log(N − T), a goodness-of-fit check with one degree of freedom, one p shared by every site) are
unread. This plan writes `research/bayesian_alignment_removal.md` in the shape
`research/bayesian_alignment_multiscale.md` set, adds `removal` to the check's `models`, and
runs the check and its planted defects. The issue has no comments.

## What exploration found (2026-11-26, at `2858c0e`)

- The check passes on both current models, one at a time, in 12 seconds for the two.
- With `removal` in `models` the check will ask for **20 settings**: 10 made in removal's own
  files (`pk_fit_removal(level)`, `pk_fit_removal(nsim)`, the six elements of
  `recovery_rule_removal`, the checks `sites_with_catch` and `catch_declines`) and 10 made in
  files every model shares, which the pattern's rows own (`pk_diag_gof(nsim)`,
  `pk_diag_gof(alpha)`, `pk_diag_boundary(distance)`, the two of `recovery_bar`, the checks
  `optimiser`, `hessian`, `standard_errors`, `boundary`, `gof`). `pk_sim_removal()` has no
  default. An expectation: the check's own `settings:` line is the count.
- Tripwires over removal's files: 4 lines match `aic` (two in `R/fit-object.R`, two in
  `R/pk_fit_removal.R`), none `penal|prior|occuPEN`, and `c.?hat` only on the shared line the
  pattern's row was written against.
- `recovery_bar_count <- 0.05` (`R/recovery.R`), the bar removal's abundance is held to, is
  anchored by no row of any file: the pattern's `bar_mean_error` names a count's bias over its
  truth and not the 5%.
- `removal_core()` returns `code = 0L` as a literal, so the shared `optimiser` check cannot
  fail on a removal fit. A row must read that.
- `data-raw/bayesian_alignment_mutate.py` holds the string
  `models <- c("occupancy", "multiscale")` in two cases, each of which must be there once, so
  both break when `models` gains a third name.
- No file under `tests/`, `R/`, `.github/` or `_pkgdown.yml` names the alignment files.

## Decided at the gate

Plan approved by the owner at the plan gate, 2026-11-26, to run every phase to the pull request.

Settled in the issue (owner): its own pull request, after #69's (2026-11-25); one research file
per model, `research/bayesian_alignment_removal.md` (2026-11-25); the review of the model is
not part of #12's pull request (2026-11-21).

Mechanism, decided in this plan (Claude, 2026-11-26), each with the alternative not taken:

1. **Rows take the pattern's names where removal makes the pattern's choice in its own code**,
   listed in the entry's `pattern`, as multi-scale's are. Its own choices get names of their own.
2. **The count bar gets a row in the pattern file** (`bar_count`, anchored at
   `recovery_bar_count <- 0.05`), since #69's rule reads a choice made in a shared file once,
   there. The pattern file goes from 53 rows to 54. Not taken: anchoring that line from
   removal's file.
3. **No file under `R/` or `tests/` changes.** A defect the read finds becomes an issue, and a
   `should change` row names it. So no logged run and no mutation table are owed; Phase 6
   confirms the branch's diff touches neither directory.
4. **Passages are found in the PDFs' own text by page** with `cred::crd_pdf_ext_txt()` and
   `cred::crd_pdf_srch_clm()`, each then read on its printed page for the sentence that cites
   it. knowledge's `statistics` store gives no page and is searched, if at all, to find a
   chapter. A sentence that says a book does not treat something rests on a word family
   searched over the whole text of both books, every hit read.
5. **A number to three or more decimals that is in no recovery CSV** (the prototype's p of
   0.447 is one) is either left out or named in the entry's `numbers_other` with its producer.
6. **The planted-defects runner runs its "own file" case and its two pin cases for every model
   beside the pattern**, not for multi-scale alone: 116 cases become 119. The structural cases
   (owners, `pattern`, tripwires) stay on multi-scale, since the code they exercise is the
   same for each model. Not taken: a full copy of the nine cases for removal.
7. **Issues the read files** (one per `should change` row, and one per question of the kind
   #81 is) are filed in this repo during the run, their drafts kept in `findings.md`, and
   reported with the pull request.
8. **Review:** the Plan review runs in the background beside Phase 1; `/code-check branch` runs
   once over the branch after Phase 5, three rounds at least, and ends on a list of every
   sentence the branch wrote with what each rests on. #69 took ten agents over six rounds for
   two files; this is one file, and the count is reported.

## Phase 1: The denominator, shown red

- [x] Add `"removal"` to `models` and an entry `reviews$removal` to
  `data-raw/bayesian_alignment_check.R`, between `# entry: removal` and `# end entry: removal`:
  `file`, `n_quotes` and `n_pages` at 0, empty `choices`, `owners`, `pattern`, `mentions` and
  `every`, and a `tiny_fit` (`pk_fit_removal(pk_sim_removal(30, 3, 40, 0.5), nsim = 0)`, seed 1)
- [x] Write a stub `research/bayesian_alignment_removal.md` with the four headings the check
  reads (`## The choices` with its header row, `## What should change`, `## The pages read`)
  and run `Rscript data-raw/bayesian_alignment_check.R removal`: record every FAIL line in
  `findings.md`. This is the failing test: the settings no row owns, against the 20 expected
- [x] Spawn the Plan review in the background (findings to `planning/active/review-plan.md`)

## Phase 2: The passages, each on its page

For each question, the candidate passages in both books, the printed page of each, and what the
page says in one line, into `findings.md` before any row is written. The chapters named are
where the search starts, not verdicts.

- [x] **A parameter per site, and conditioning it away.** The likelihood of each site's catches
  given its total; N at each site beside p measured p 0.447 where the truth is 0.4. Start from
  BDA3 ch. 4 (where the asymptotics fail as parameters grow with the data) and ch. 5, and
  Rethinking ch. 13; word family: incidental, nuisance, conditional, sufficient, "sample size"
- [x] **One p for every site, and N for each.** p is pooled completely and abundance not at
  all; Dorazio et al. (2005) pool N. BDA3 ch. 5, Rethinking ch. 13, and the pattern's
  `no_pooling` row; whether either book treats a population size as a parameter (word family:
  "population size", capture, recapture, removal, "unknown N")
- [x] **Abundance's interval.** log(N − T) taken as normal with Chao's spread, widened to whole
  fish, coverage 0.966, 1.000 and 0.973; the delta-method standard error; a site with no catch
  at 0 with no interval. The pattern's pages for `interval_wald_logit` and `se_delta`, BDA3
  ch. 4 on the scale a normal approximation is taken on and on coverage, and what either book
  says of an interval for a whole number
- [x] **The search and what it reports.** One parameter, `stats::optimize()` over logit(p) in
  [−20, 20] at a tolerance of `1e-10`, no second start (the likelihood has one maximum), the
  Hessian from `optimHess()` with the score written out, logs taken from the logit, and
  `code = 0L` written as a literal. BDA3 ch. 13 and ch. 10, Rethinking ch. 2
- [x] **A catch that did not fall.** `catch_declines` reads the mean pass of capture, the
  statistic the fit matches; there p is at its edge and every abundance where the search
  stopped; at two passes and p 0.2 that is 0.130 of fits, and their mean dominates the
  design's bias (`bar_among_the_rest`). BDA3 ch. 4 and ch. 16, Rethinking ch. 6
- [x] **Goodness of fit.** A chi-square of the catch by pass, summed over sites: one degree of
  freedom at three passes, none at two, not run where the catch did not fall, rejecting 0.115
  where p falls by pass and 0.180 where it differs among sites; simulated from fitted
  abundance rounded to whole fish. BDA3 ch. 6, with the page multi-scale's `gof_statistic`
  quotes
- [x] **What the model assumes, and what the data may hold.** Closure between passes, fixed
  passes (no design stops on what earlier passes caught), a missing catch refused, whole
  numbers, no covariates. BDA3 ch. 8 and ch. 18, Rethinking ch. 15
- [x] **AIC of a conditional likelihood.** One parameter counted, with an abundance for every
  site computed from it. BDA3 ch. 7, Rethinking ch. 7
- [x] **The rule and the designs.** A catch floor from the literature, 30 sites that are
  ours, three standard designs and two hard ones, the count bar. Rethinking ch. 3, BDA3 ch. 10

## Phase 3: The file, the entry and the pattern's row

- [x] Write the table under `## The choices` in `research/bayesian_alignment_removal.md`: one
  row per choice with its `file:line`, what it does against the books, and one verdict. Rows
  under the pattern's names where removal makes the choice again (`interval_level`,
  `likelihood_no_prior`, `sample_checks`, `gof_statistic`, `gof_simulate_plugin`, `aic`,
  `sim_truth`, `standard_rule`, `recovery_gof_off`, `recovery_live`, `estimand_parameter`,
  `heterogeneity_case`, `falling_p_case`, `missing_visit`, `visits_independent`, and any other
  the read finds), and its own for the conditional likelihood, abundance computed from p, the
  interval for abundance and its standard error, a site with no catch, the search and its
  limits, the Hessian, the fixed optimiser code, the check not run, the shared p, the fixed
  passes, the absence of covariates, and the two-pass design. About 30 rows is expected, and
  is not a target
- [x] Fill the entry: `choices` with each anchor a whole line of its file, `owners` for the 20
  settings (10 `pattern:<row>`), `pattern`, `mentions` (`aic` at 4,
  `likelihood_no_prior` at 0, each in the pattern's words), `every` for `recovery_gof_off`,
  `numbers_other`
- [x] Write the prose from the rows and the pages: the header line (**Verified**, **Issues**,
  **Produced by**, **Status**), "In brief" (what was read, what stands, where it differs, what
  should change, what this is not), "The questions, one at a time" with each principle and
  where removal stands, "What should change", "Limits of this read", and "The pages read". No
  `file:line` outside the table. Every quote in the checked form; set `n_quotes` and `n_pages`
  from the file
- [x] Add the row `bar_count` to the pattern file's table and to the pattern's `choices`, read
  against the pages `bar` cites and any the count needs; change "Removal: not yet read (#52)"
  under "The models" to name the file; set the pattern's `n_pages` if a citation was added
- [x] `Rscript data-raw/bayesian_alignment_check.R removal` and `... occupancy` each PASS, with
  `settings: 20` on removal's run; a difference from 20 is read and recorded, not pinned over

## Phase 4: The planted defects

- [x] In `data-raw/bayesian_alignment_mutate.py`, give the two cases that edit `models` the
  vector as it now stands, and run "the model's own file" and the two pin cases for each model
  beside the pattern; update the docstring where it says which model those cases name
- [x] Write the expected counts in `findings.md` before the run: 118 defects from 123 runs, all
  as expected (the plan said 119 cases; the Plan review counted the runner's own line, 116
  defects from 120 runs now); 68 failures the check can report, 66 seen red and 2 excused,
  since the check's code is unchanged
- [x] Commit, then run `python3 data-raw/bayesian_alignment_mutate.py` from the tree as
  committed and hold its last lines to those counts

## Phase 5: What the read files, and the places that name it

- [x] File one issue for each `should change` row and one for each open question, drafts in
  `findings.md` first; name each in its row and in the file's header line (#95, #96, #97,
  filed before Phase 3's rows, which need the number)
- [x] `research/README.md`: a row for the new file, and the pattern file's count of choices
- [x] `CLAUDE.md`, above the marker: the check "covers occupancy and multi-scale occupancy"
  gains removal
- [x] `research_check.sh` on the new file and the pattern file; the counts into `findings.md`
- [x] `lintr` on `data-raw/bayesian_alignment_check.R`, compared with `origin/main`'s per file,
  linter and line

## Phase 6: Review, logs, archive

- [x] Fold in the Plan review's findings, each probed first (done during Phase 3: `findings.md`)
- [x] `git fetch` and merge `origin/main` if it moved; if a cited line moved, run the check one
  model at a time and renumber from its "cites X but its anchor is at Y" lines
- [x] `/code-check branch`, reviewers in a clone named `peek`; fix what each round finds (four rounds, six readers)
- [x] The list that ends the loop: every sentence the branch wrote or changed in the two
  research files, taken from the diff, each with what it rests on (a line of code, a page, a
  CSV cell, a run)
- [x] `git diff --stat origin/main...HEAD -- R tests data-raw/recovery_run.R` prints nothing
  (the script is among removal's recovery sources: the Plan review)
- [x] After the last commit that changes a file the check reads: the full check
  (`Rscript data-raw/bayesian_alignment_check.R`, three models, PASS) and the planted defects,
  each from a tree as committed, their logs under `data-raw/logs/bayesian_alignment/` named
  `<date>_i52_*`; hold each log's md5 lines to the files as committed
- [x] `/planning-archive`, with Measurement and Evidence in the archive README, then
  `/gh-pr-push` (`Fixes #52`)

## Owed at the end (reported, done after merge)

- [ ] `CLAUDE.md`, "What peek#52 added", written after the merge if the read taught something
  the next two reads (#56, #80) should start from
- [ ] The backlog's line for the three reads says #56 follows; the next `/backlog-sweep`
  places what this read files
- [ ] Whether a fifth reader of the last round's four small changes is wanted is the owner's; the pull request asks
- [ ] `research/bayesian_alignment_removal.md` ended at 3,123 prose words, 123 over the line `research_check.sh` flags; the next `/backlog-sweep` proposes its issue

## Validation

- [x] Tests: the suite was not run, since the diff touches no file it reads (nothing under `R/`,
  `tests/`, `vignettes/` or `inst/`, and not `DESCRIPTION`); the check on three models and its
  118 planted defects are this branch's tests, and both are logged
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`): four
  rounds, ended by the enumeration (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The entry and the file:** the check on removal fails first on the stub (Phase 1, recorded)
  and passes at the end with 20 settings owned; it passes on all three models in one run.
- **Each quote:** found on its printed page by the check. **Each page cited without a quote:**
  read on its page for the sentence that cites it, listed page by sentence in `findings.md`.
- **Each "the books do not":** the word family searched, the hits and what each page says, in
  `findings.md`.
- **Each number:** a cell of removal's or occupancy's rows of the recovery CSVs, by the check,
  or an exception the entry names with its producer.
- **The check's guards:** the planted-defects runner, its counts written before the run.
- **Nothing under `R/` or `tests/` moved:** the diff against `origin/main`, so no bundle, logged
  run or mutation table is owed.
