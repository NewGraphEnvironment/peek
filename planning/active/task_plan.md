# Task: Read activity overlap against Statistical Rethinking and BDA3 (#56)

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for activity overlap that #13 was built to. #13 put the review of the estimator itself in its own issue, as #39 does for multi-scale occupancy and #52 for removal. The check's `models` holds occupancy, multi-scale occupancy and removal, so it asks nothing of `pk_fit_overlap()` and `pk_sim_overlap()`.

Five things #13 measured that the review should read (`research/recovery.md`, "Activity overlap"):

- **There is no model.** No likelihood, no design, no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and say why. The review should say which rows of the pattern have nothing to hold here, and whether any should.
- **The smoothing was tuned to the bar.** The published estimator (c = 1) runs up to 2.9 points from the truth; c = 1.5 was chosen by a rule written before its run, narrowly over 1.25.
- **The interval was chosen among three by coverage,** also narrowly: the kept one's lowest coverage is 0.908.
- **A truth at the edge.** Two species with one pattern give an estimate of 0.933 at 400 detections of each, and 7 of 2,000 intervals hold 1. No check can see it.
- **The standard range starts at 400 detections of each species.** At 100 and 200 detections near the top of the range the estimate runs 4.3 and 2.4 points low with no check failing.

Branch `56-read-activity-overlap-against-statistica`, from `origin/main` at `1f97127`. One pull
request. The check reads the two books' PDFs, so the work runs on a machine that has them, with
`pdftotext` and cred. The issue has one comment, the claim, which asks for nothing.

This plan writes `research/bayesian_alignment_overlap.md` in the shape
`research/bayesian_alignment_removal.md` has, adds `overlap` to the check's `models` with its
entry, and runs the check and its planted defects. It starts from what #52's review found four
rounds running (`planning/archive/2026-11-issue-52-removal-against-the-two-books/README.md`): a
sentence about the code is run on the code, across the settings it does not state, before a
reader is asked to.

## What exploration found (2026-12-31, at `1f97127`)

- The check passes on the three current models, one at a time, in 17 seconds for the three.
- With `overlap` in `models` the check will ask for **18 settings**, counted by the check's own
  rule on the loaded package and reproduced by the Plan review: `pk_fit_overlap(level)` 0.95 and
  `pk_fit_overlap(nboot)` 999; the five elements of `recovery_rule_overlap` (400, 0.4, 0.8, 2,
  5); the checks `detections_a`, `detections_b`, `optimiser`, `hessian`, `standard_errors` and
  `gof`; and five made in files every model shares (`pk_diag_gof(nsim)`, `pk_diag_gof(alpha)`,
  `pk_diag_boundary(distance)`, the two of `recovery_bar`). `pk_sim_overlap()` has no default.
  No `boundary` row exists, in a fit or in `research/recovery_flags.csv`. An expectation: the
  check's own `settings:` line is the count.
- The body also needs, of any model: at least one page of each book cited, and at least one
  number written to three decimals.
- Tripwires over overlap's files: 3 lines match `aic` (two in `R/fit-object.R`, one in
  `R/pk_fit_overlap.R`, which sets it to `NA`), none `penal|prior|occuPEN`, and `c.?hat` only on
  the shared line the pattern's row was written against. The line in overlap's own file means
  the entry must carry `aic` under the pattern's name, or the pattern's tripwire fails on it.
- The number check reads five CSVs by their `model` column. Overlap has rows in two
  (`recovery.csv`, `recovery_flags.csv`). Its smoothing and its interval are in
  `research/recovery_smoothing.csv` and `research/recovery_interval.csv`, which have no `model`
  column and are not read. The pool for overlap (its rows and the pattern's) covers 0.157 of the
  values from 0.000 to 1.000 at three decimals; with both files added whole it would cover
  0.515, and with the interval file alone 0.175 (the file's own values cover 0.024).
- The first review's paragraph for overlap is in #13's body: BDA3 p. 96 on an estimator judged
  by its frequency properties, and p. 90 on a true value at a boundary.
- Two other moves are parked on branches of their own and edit files this one edits. Move 25
  (#177) re-reads two pattern rows against the pages #83 lists for a rule fixed before its
  results (BDA3 p. 150, Rethinking pp. 97, 319 and 555), adds p. 555 to `standard_rule` in the
  pattern's file and multi-scale's, and puts the verdict of `bar_refuses` to the owner; its
  batch says the reads of #56 and #80 meet the same question, so whichever is second reads the
  first's verdict. Move 26 (#65) moves "Activity overlap" out of `research/recovery.md` into a
  file of its own and edits the three alignment files, the research README and `CLAUDE.md`.
- `pk_fit_overlap()`'s help states no assumption about how the detections were sampled. The
  article states three (`vignettes/overlap.Rmd`, "The estimate takes three things as given"),
  and `?pk_history_times` states the first, that a burst is one event.
- What #13 put into code every model shares (its commit `f113d7db`): the branch of
  `R/pk_diag_convergence.R` that gives three rows not run for a fit with no optimiser, anchored
  by no pattern row; the line of `R/pk_diag_boundary.R` that gives no row to a fit with no
  design, and the line of `R/fit-object.R` where `predict()` refuses such a fit, neither
  anchored, though the pattern's `interval_follows_parameter` already says the fact; and
  `recovery_no_gof` in `R/recovery.R`, read by `data-raw/recovery_run.R`. The reason the
  goodness-of-fit row gives is overlap's own (`R/pk_fit_overlap.R`), through a hook that
  predates it.
- `research/README.md` says 55, 37 and 35 choices for the three files; their tables and the
  last log have 56, 36 and 36.
- The planted-defects runner reads `models` from the check, so a fourth model, named last, adds
  a run of its own file and its two pin cases with no edit. Its last logged run (2026-11-28) had
  118 defects, and 68 failures the check can report with 66 seen red and 2 excused. The check's
  settings changed twice and the runner once since, with no run logged.
- No file under `tests/`, `.github/` or `_pkgdown.yml` names the alignment files.
- The installed peek is 0.9.0 where 0.11.1 is released; the check loads the source tree
  (`pkgload::load_all()`), so no install is part of this plan.

## Decided at the gate

No plan gate in this pane: the phases below are drafted for the coordinator's plan gate.

Settled in the issue (owner): the review of this estimator is its own issue, not part of #13's
pull request (2026-11-22); its own pull request, in the shape #39 set (2026-11-25); one research
file per model, `research/bayesian_alignment_overlap.md` (2026-11-25); the first of the two reads
left, before #80 (2026-11-26). The backlog's batch 33: nothing under `R/` changes here, a row
whose verdict is that something should change is filed as an issue, and no gate.

Mechanism, decided in this plan (Claude, 2026-12-31), each with the alternative not taken. The
Plan review (`review-plan.md`) changed 2, 3 and 6 and added 9:

1. **Rows take the pattern's names where overlap makes the pattern's choice in its own code**,
   listed in the entry's `pattern`, as multi-scale's and removal's are. `aic` is one of them by
   need (the tripwire, above). A row that takes a name says where overlap makes the choice
   differently. Its own choices get names of their own.
2. **A choice overlap put into code every model shares is read in the pattern file, once.**
   Where an existing row's text already says the thing, the row gains a second anchor, which
   moves no count: `boundary_reads_headline` or `interval_follows_parameter` for the two lines
   on a fit with no design. A new row only where none says it: the convergence rows not run
   (one row, reading the branch for `convergence$none` and, where its sentence covers it, the
   one beside it for `convergence$not_run`, which removal's read predates; otherwise that
   branch is an issue), and `recovery_no_gof`. A new row's name is no name another model's
   entry already has (`optimiser_not_run` and `gof_not_run` are removal's). Not taken: anchoring
   a shared file's line from overlap's file.
3. **The interval run's CSV joins the number pool for overlap alone; the smoothing run's does
   not.** The entry gains an optional setting, `csvs_own`, of files under `research/` read whole
   into that model's pool, and holds `recovery_interval.csv`: a number from that run is then
   held to its file. A file named there that has a `model` column is refused, since reading it
   whole would bring every model's rows in. A number of three or more decimals from
   `recovery_smoothing.csv` is named in `numbers_other` with its producer, or written in points
   to one decimal as `research/recovery.md` writes it, since the whole file would take the pool
   from 0.157 to 0.515 of the three-decimal values and halve what the tripwire catches. Not
   taken: both files in the pool; every number in `numbers_other`, which holds a number typed
   twice to nothing; a `model` column in the two CSVs, which changes a stored file and its
   producer. #80 needs the same setting for richness's two files.
4. **No file under `R/` or `tests/` changes.** A defect the read finds becomes an issue, and a
   `should change` row names it. So no logged run and no mutation table are owed; Phase 6
   confirms the branch's diff touches none of the files a bundle or the suite reads.
5. **Passages are found in the PDFs' own text by page** with `cred::crd_pdf_ext_txt()`, saved
   once as one table of pages outside the repository, passed through `clean()` of
   `data-raw/pages_read.R` (BDA3's text has ligature glyphs and line-end hyphens), then a
   regular expression over each page with its lines joined, line-end hyphens both joined and
   kept, each hit read on its printed page for the sentence that cites it. A search is shown
   to find a known hit before a zero from it is believed. A sentence that says a book does not
   treat something rests on a word family searched over the whole text of both books, every
   hit read; one found short of a page twice is cut, and its passages go in an issue.
6. **The verdict on a rule written before its results is this read's to reach, with the pages
   #83 lists open**, for its own rows (the smoothing, the detections floor, the interval). The
   same question on the pattern's `bar_refuses` is the owner's, asked once, in move 25's plan.
   If that answer is in #177's body, or its pull request has merged, when Phase 3 starts, this
   file's rows follow it or say why they differ; if not, move 25 reads this one, as the backlog
   has it. Not taken: holding Phase 3 for that answer, which the backlog's "no gate" rules out.
7. **Issues the read files** (one per `should change` row, one per open question, one per
   passage found that a "neither book" sentence of the pattern lacks) are filed in this repo
   during the run, after the claims each makes are run on the code and its draft is read
   against the public rules, and before the row that needs the number; their drafts are kept in
   `findings.md` and reported with the pull request.
8. **Review:** the Plan review ran before the baseline (`review-plan.md`). `/code-check branch`
   runs once over the branch after Phase 5, three rounds at least, its readers in a clone named
   `peek`, and ends on a list of every sentence the branch wrote with what each rests on.
9. **The four checks not run are owned by this file's rows**, as removal's `optimiser` is by
   its own: `optimiser`, `hessian` and `standard_errors` by the row anchored where the fit says
   it has no optimiser, and `gof` by the row anchored at its reason. The setting that stops each
   is made in overlap's file; the shared branch that reads it is the pattern's new row
   (decision 2). The entry's comment says so, since the body cannot check which owner is right.

## Phase 1: The denominator, shown red

The review changed this part: the stub's failures are predicted, and the runner is run once at
the baseline.

- [x] Run `python3 data-raw/bayesian_alignment_mutate.py` once at the baseline, from the tree as
  committed, and record its last lines in `findings.md`: the counts Phase 4 starts from (by
  reading, 118 defects still; the runner counts 64 calls that report a failure)
- [x] Add `"overlap"`, last, to `models` and an entry `reviews$overlap` to
  `data-raw/bayesian_alignment_check.R`, between `# entry: overlap` and `# end entry: overlap`:
  `file` on one line, `n_quotes` and `n_pages` at `0L`, empty `choices`, `owners`, `pattern`,
  `mentions` and `every`, `numbers_other`, and a `tiny_fit` (seed 1; `pk_sim_overlap(60, 60,
  ...)` with one peak each, fitted with `nboot = 0`)
- [x] Write a stub `research/bayesian_alignment_overlap.md` with the headings the check reads
  (`## The choices` with its header row, `## What should change`, `## The pages read`) and run
  `Rscript data-raw/bayesian_alignment_check.R overlap`: record every FAIL line in
  `findings.md`. This is the failing test. By reading, 24 lines: 18 settings no row owns, no
  page of either book cited (2), no line of pages read for either (2), no number to three
  decimals (1), and the pattern's `aic` tripwire on the line in `R/pk_fit_overlap.R` (1). A
  difference is read and recorded
- [x] Record in `findings.md` the md5 and commit of the three current models' PASS, one model
  at a time, as the state the branch starts from

## Phase 2: The passages, each on its page

For each question, the candidate passages in both books, the printed page of each, and what the
page says in one line, into `findings.md` before any row is written. The chapters named are
where the search starts, not verdicts. The pattern file's pages for a row of the same name are
read again here, not assumed. The review changed this part: the first box, the last two
questions, and the sources named under the second and third.

- [x] **Which of the pattern's rows hold here.** Each of the pattern's 56 rows gets one of
  three states: made again in overlap's own code; made in shared code and read in the pattern;
  nothing to hold here, and whether it should. The list goes in `findings.md` and its summary
  in the file: this is the issue's first ask
- [x] **An estimate with no model.** No likelihood, so no log-likelihood, AIC, starts, Hessian
  or goodness-of-fit simulation; peek's own code, held to two packages by tests; what stands in
  is behaviour over simulated surveys. BDA3 ch. 4 (p. 96 and the pages round it, on other
  statistical methods read as Bayesian), ch. 6 on what a check needs, ch. 21 to 23 on models
  without a parametric form; Rethinking ch. 1 and 2. Word family: nonparametric, kernel,
  bandwidth, smooth, density estimat, bootstrap, resampl, "frequency properties", unbiased,
  estimator
- [x] **A constant tuned to the bar.** c = 1.5 where the paper has 1, chosen among four values
  on simulated bias alone, the spread unread, by a rule written before the run and narrowly
  over 1.25; 1.25 for the small-sample estimator is the paper's, and only `few` measures it;
  the floor, 400, is the largest size run. What came before the rule (`research/recovery.md`:
  the prototype that prompted the tuning, the range cut that was not taken) and
  `research/lessons_results.md`, "Prototypes, rules and verdicts chosen on results". Rethinking
  ch. 7, pp. 97, 319 and 555; BDA3 p. 92, p. 150 and ch. 7. Word family: tuning, "after
  seeing", pre-plan, preregist, forking, overfit, calibrat
- [x] **An interval chosen among three by coverage.** Percentile, basic and moved; the moved
  one kept, its lowest coverage 0.908, with the rule's first use, in the prototype, keeping the
  percentile interval; `se` the resamples' standard deviation; a resample of each species
  apart, unsmoothed, from R's generator; 999 resamples by default, 200 in the designs, a floor
  on `nboot` from the level. The pattern's pages for `interval_level`, `bar_coverage` and
  `bar_mc_error`; Rethinking ch. 3 on a percentile interval; what either book says of a
  bootstrap interval or of a correction for bias
- [x] **A truth at the edge.** The same pattern twice estimated at 0.933, 7 of 2,000 intervals
  holding 1, no check on the estimate able to fire; the estimate and each interval end held
  inside 0 and 1. BDA3 p. 90 and the pattern's pages for `boundary_limit`
- [x] **The detections floor, the rule and the designs.** 400 detections from the smoothing
  run; the range of overlap and the limits on peaks written at #13's gate; four standard and
  five hard designs, none of which breaks an assumption, where the pattern has `closure_case`
  and `heterogeneity_case`; 100 and 200 detections 4.3 and 2.4 points low with every check
  passing, so whether a check should see them. The pattern's pages for `standard_rule`,
  `hard_case_measured` and `recovery_false_alarm`; Rethinking ch. 3, BDA3 ch. 4 and ch. 10
- [x] **Two estimators and a count of 50.** The paper's estimator 1 below 50 detections of the
  scarcer species and estimator 4 from 50, the count a package's help page gives and the paper
  does not; the same count as the sample check's limit. The pattern's pages for
  `sample_checks`; `research/references.csv`'s rows for the paper, for any sentence on what it
  says
- [x] **What the estimate assumes, and what the data may hold.** Each detection its own event,
  one pattern over the places and dates pooled, and times read against the sun: the article
  states the three and `?pk_history_times` the first, and the fit's help none. Times in
  radians, a missing time refused, a warning where every time is below 1, a fit refused for
  memory. BDA3 ch. 8 on how data were collected, the pattern's pages for `visits_independent`,
  `missing_visit` and `no_pooling`
- [x] **The simulator and the truth it is held to.** Any number of von Mises peaks where the
  rule allows two, one detection allowed where the fit needs two, a peak too sharp refused,
  Best and Fisher's sampler with uniform draws below a concentration of 1e-6; the true overlap
  by the trapezoidal rule on 65,536 times, the target the overlap of the patterns and not of
  the detections drawn. The pattern's pages for `sim_truth` and `estimand_parameter`
- [x] **The arithmetic.** A density as a trigonometric series with terms under 1e-12 left out,
  512 times of day, the largest concentration read (500) and given (1e5), Newton's method with
  `uniroot()` behind it. BDA3 ch. 10 and ch. 13 where they bear, and the verdict `no bearing`
  or `outside the books` where they do not, each "the books do not" by its word family

## Phase 3: The file, the entry and the pattern's rows

The review changed this part: the order (the claims run and the pattern's rows written before
overlap's rows, an issue filed after its claims are run), the pattern rows of decision 2, the
owners of decision 9, what holds the pattern file's counts, and all four models in the closing
check.

- [x] If move 25's or move 26's pull request has merged: `git merge origin/main`, run the check
  one model at a time, read move 25's verdict on the pattern's rows for a rule fixed before
  its results (decision 6), and grep for the heading of `research/recovery.md` this read cites
- [x] Run each claim about the code on the code before it is written, in a row or in an issue:
  a fit at 2, 49, 50 and 400 detections, and unequal sizes either side of 50; `nboot` of 0,
  below its floor, at it, and 999; two levels; the same pattern twice and the same data twice;
  a time of exactly 2π; `pk_diag_gof(fit, nsim = 0)` and `predict(fit)`. Record each run in
  `findings.md`
- [x] File the issue each `should change` row and each open question needs (decision 7), its
  draft in `findings.md` first and read against the public rules before it is filed. Two
  candidates: the fit's help is silent on what the estimate takes as given, where the article
  and the step before it are not; and whether a check should see 100 or 200 detections near
  the top of the range
- [x] The pattern's rows of decision 2, first: a second anchor on the existing row for each of
  the two lines on a fit with no design, and a new row for the convergence rows not run and
  for `recovery_no_gof`, each read against its pages, in the pattern file's table and the
  pattern's `choices`. Then what counts the pattern's rows: "Fifty-six choices" in words in "In
  brief", the header line that records each added row, the verdict tallies, the pattern's
  `n_pages` (by each citation a new row makes), and `research/references.md`'s count of rows
  that are `outside the books` if a new row is one
- [x] In `data-raw/bayesian_alignment_check-model.R`, read an entry's optional `csvs_own`, by
  `exists("csvs_own", inherits = FALSE)` as `pattern` is read, so the other models' runs do not
  stop: each file named is under `research/`, exists, has no `model` column, and is read whole
  into that model's number pool; each of those three is a failure the check reports. Show it
  red first: a number of `recovery_interval.csv` that is in no other pool (0.908, 0.8865 or
  0.8885) written in the stub fails as in no recovery CSV, and passes once the entry names the
  file. Say what the setting is in the header of `data-raw/bayesian_alignment_check.R` (under
  NUMBERS, and where it says what the pool of a model beside the pattern is) and in the body's
  comment on the pool. No comment added to either check file holds the text of a failure call
- [x] Write the table under `## The choices` in `research/bayesian_alignment_overlap.md`: one
  row per choice with its `file:line`, what it does against the books, and one verdict. Rows
  under the pattern's names where overlap makes the choice again (`interval_level`, `aic`,
  `sample_checks`, `sim_truth`, `standard_rule`, whose text holds 2 and 5 as digits,
  `estimand_parameter`, and any other the read finds). Three names are made differently here
  and each row says so: `recovery_live` (the live seed is its own, and a fit draws random
  numbers), `recovery_false_alarm` (the test asserts exactly 0, and the only checks that run
  are two counts the design fixes), `hard_case_measured` (one limit is taken from the bar).
  Its own rows for: no likelihood, the convergence rows not run, the goodness-of-fit row not
  run and the `nsim = 1` that makes it give its reason, peek's own code held to two packages,
  the kernel and its rule, the two estimators and the count of 50, both smoothing constants
  and the rule that chose one, the bootstrap, the interval kept and the rule that chose it,
  the floor on `nboot`, the estimate held inside 0 and 1, the resamples the designs draw, the
  inputs, the simulator's limits, the hard designs, and the arithmetic. About 30 rows is
  expected, and is not a target
- [x] Fill the entry: `choices` with each anchor a whole line of its file, `owners` for the 18
  settings (the five shared ones `pattern:<row>`; the four checks not run by decision 9, with
  the comment that says why), `pattern`, `mentions` (`aic` at 3, in the pattern's words),
  `every` where a row is about every one of several lines, `csvs_own`, `numbers_other`
- [x] Write the prose from the rows and the pages: the header line (**Verified**, **Issues**,
  **Produced by**, **Status**), "In brief" (what was read, what stands, where it differs, what
  should change, what this is not), "The questions, one at a time" with each principle and
  where the estimator stands, "What should change", "Limits of this read", and "The pages
  read". No `file:line` outside the table. Every quote in the checked form; a principle the
  pattern file quotes is cited by its page and not quoted again; set `n_quotes` and `n_pages`
  from the file. Under 3,000 prose words where it can
- [x] Change "Activity overlap: not yet read (#56)" under "The models" in the pattern file to
  name the file
- [x] `Rscript data-raw/bayesian_alignment_check.R <model>` for each of the four models, one
  at a time, each PASS, with `settings: 18` on overlap's run; a difference from 18 is read and
  recorded, not pinned over

## Phase 4: The planted defects

The review changed this part: what each new case expects, and where the counts start.

- [x] In `data-raw/bayesian_alignment_mutate.py`, add a case for each failure `csvs_own` can
  report (a file named that is not there, whose expected text is a pair, since the numbers the
  file held then fail too; a file named that has a `model` column) and one that takes the file
  out of overlap's entry and sees a number of the interval run that is in no other pool fail;
  update the docstring where it says what a case of a model beside the pattern is. No case is
  edited for `models` gaining a name. The batch's list of files does not name this one: the
  pull request says the edit follows from the check's new failures
- [x] Write the expected counts in `findings.md` before the run, from Phase 1's baseline run
  and what this branch adds: overlap's own-file run and its two pins, the cases and failures
  of `csvs_own`, and a row or more in the pattern's fixture
- [x] Commit, then run `python3 data-raw/bayesian_alignment_mutate.py` from the tree as
  committed and hold its last lines to those counts

## Phase 5: The places that name it

The review changed this part: counts are taken from the files, and two more places are named.

- [x] `research/README.md`: a row for the new file, and each alignment file's count of choices
  taken from its table (the three there are stale at the baseline: 55, 37 and 35 where the
  tables have 56, 36 and 36); the pull request says the other two were corrected
- [x] `CLAUDE.md`, above the marker: the check "covers occupancy, multi-scale occupancy and
  removal" gains activity overlap (#56), and what an entry may hold gains `csvs_own`
- [x] `research/references.md` and any other research file that counts the reads' verdicts or
  names which models are read: grep for each count this branch changes, in digits and in
  words, and restate it
- [x] `research/lessons.md`, under "The references and the reads against the two books": what
  this read learned that #80's should start from
- [x] `data-raw/logs/bayesian_alignment/README.md`, if a log of this branch is named for one
  question
- [x] The research files' word count check on the new file and the pattern file; the counts
  into `findings.md`
- [x] `lintr` on the two check files, compared with `origin/main`'s per file, linter and line

## Phase 6: Review, logs, archive

The review changed this part: how a merge of move 25 or 26 is resolved, what the closing list
holds for a number and for "before", the wider diff, and how the scan is run.

- [ ] `git fetch` and merge `origin/main` if it moved; if a cited line moved, run the check one
  model at a time and renumber from its "cites X but its anchor is at Y" lines, then read every
  `file:line` in prose against the code. If move 25 merged since Phase 3: a conflict in the
  pattern's `n_pages`, its lists of pages read, its header or `research/references.md`'s count
  takes both sides' changes (the sum of the two changes to a count, the union of the pages),
  its verdict is read (decision 6), the read is made again where it bears, and one reader reads
  the re-read in a clone. If move 26 merged: grep for the heading of `research/recovery.md`
  this read cites, and re-point it
- [ ] `/code-check branch`, readers in a clone named `peek`; fix what each round finds
- [ ] The list that ends the loop: every sentence the branch wrote or changed in the research
  files, taken from the diff, each with what it rests on (a line of code run, a page, a CSV
  cell, a bundle, a run, the order of commits for a "before"), and none resting on a comment
  or on `research/recovery.md`'s prose alone. Every number of any form (points, a count of
  Monte Carlo errors, "7 of 2,000") has its cells or bundle and the expression, evaluated: the
  check reads only numbers of three or more decimals (0.59 of a Monte Carlo error is 0.58 from
  the CSV's rounded cells and 0.59 from the bundle; 0.221 is 0.2205 in its cell)
- [ ] `git diff --stat origin/main...HEAD -- R tests vignettes inst man NAMESPACE DESCRIPTION
  data-raw/recovery_run.R data-raw/overlap_smoothing.R data-raw/overlap_interval.R` prints
  nothing
- [ ] `data-raw/public_scan.py --only tree`, run as its header says with its terms from outside
  the repository, on the committed tree, after the commit that holds the planning files; reword
  what it finds
- [ ] After the last commit that changes a file the check reads: the full check
  (`Rscript data-raw/bayesian_alignment_check.R`, four models, PASS) and the planted defects,
  each from a tree as committed, their logs under `data-raw/logs/bayesian_alignment/` named
  `<date>_i56_*`; hold each log's md5 lines to the files as committed
- [ ] `/planning-archive`, with Measurement and Evidence in the archive README, then
  `/gh-pr-push` (`Fixes #56`)

## Owed at the end (reported, done after merge)

- [ ] `research/lessons.md` passed its line of 3,000 prose words with this branch's four lessons
  (3,106, from 2,999); the next backlog sweep proposes what is done with it
- [ ] #80's body says where its read starts: this read's archive, what its review found, and
  the `csvs_own` setting its two files need
- [ ] The next backlog sweep places the issues this read files

## Validation

- [ ] Tests: the suite is not run where the diff touches no file it reads (Phase 6's diff); the
  check on four models and its planted defects are this branch's tests, and both are logged
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The entry and the file:** the check on overlap fails first on the stub (Phase 1, recorded
  against the 24 lines predicted) and passes at the end with 18 settings owned; it passes on
  all four models, one at a time in Phase 3 and in one run in Phase 6.
- **`csvs_own`:** red first on a number of the interval run that is in no other pool, and held
  by its planted cases.
- **Each quote:** found on its printed page by the check. **Each page cited without a quote:**
  read on its page for the sentence that cites it, listed page by sentence in `findings.md`.
- **Each "the books do not":** the word family searched, a known hit found by the same search,
  the hits and what each page says, in `findings.md`.
- **Each number:** of three or more decimals, a cell of overlap's or occupancy's rows of the
  recovery CSVs or of the interval run's file, by the check, or an exception the entry names
  with its producer; of any other form, its cells and expression in Phase 6's list.
- **Each sentence about the code:** a run of the code across the settings it does not state.
- **The check's guards:** the planted-defects runner, its counts written before the run from a
  baseline run of this branch's own.
- **Nothing a bundle or the suite reads moved:** Phase 6's diff against `origin/main`, so no
  bundle, logged run or mutation table is owed.
