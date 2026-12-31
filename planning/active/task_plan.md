# Task: Backlog move 25: two questions the reads against the books left (#177)

**If we do it:** a user of `pk_fit_multiscale()` reads in its help what its goodness-of-fit check
cannot see, and two rows of the alignment read carry a verdict their pages bear out. **If we never
do:** the help stays silent where the article is not, and both rows keep a verdict that predates
the passages found.

Batch 30 of `planning/backlog.md`, members #81 and #83. One phase, one pull request.

## Decided at the gate

No one approved this plan in the pane that wrote it: it was parked for the coordinator's plan
gate on 2026-12-31. The three questions that are the owner's are under `## Open decisions`. What
follows was decided by the planning session on 2026-12-31, each a choice of mechanism. The plan
was reviewed before it was committed (`review-plan.md`), and each part below says what the
review changed.

- **One phase, in four parts.** The umbrella asks for one phase per batch, and the move has one
  batch. The parts are ordered so that the logs are written last.
- **The help sentence carries no number.** The article computes its rates from the bundle; a rate
  typed into a help page would be a second copy that agrees only until one is edited. The sentence
  says what the statistic counts and why that cannot show the misfit, and points to the article.
- **The help sentence claims only what is supported.** #81's algebra holds with the same number
  of samples at every site and of replicates in every sample, and the logged run measured one
  such scenario (40 sites, 5 samples, 6 replicates). The sentence is written to that scope. No
  new scenario is measured in this move.
- **No logged run and no mutation table.** The recovery digest reads each source file parsed and
  deparsed, so a comment line moves none (`R/recovery.R`, the comment above
  `recovery_code_digest()`), and the bundle test in the suite holds that. No code under `R/`
  changes what it does, so no row of the mutation table has a defect to restore.
  `data-raw/recovery_run.R` is read and never run in this move.
- **A help line moves cited lines.** Four rows of the pattern file cite a line of
  `R/pk_diag_gof.R`, twenty-four rows of multi-scale's cite a line of `R/pk_fit_multiscale.R`
  (one of them above the new sentence), and three rows of `research/references.csv` name lines
  of those two files that will move (the references entries at lines 72 to 74, 139 to 142 and
  144 to 147). The table rows are renumbered from the check's output. Nothing holds the
  references rows' line numbers, so those are read against the file and the lines printed.
- **The page for a rule fixed before its results goes on the `standard_rule` rows #83 names:**
  the pattern's and multi-scale's. The verdict of each stays `aligned` unless the page, open,
  says otherwise, and that would be a new open decision, not a change made here. Removal's row
  says the same thing ("Written before any result of this code") and is left as it is: #83 does
  not name it and the batch does not list its file. The pull request's body says so, for the two
  reads still to come (#56, #80).
- **A row cites the pages that decide its verdict,** each read on its printed page, and quotes
  one only where the passage decides the row, which is the file's own rule. A sentence of the
  form "no page says" is written only after a search of both books' whole text by a family of
  words, each hit read; otherwise the row says what was found and stops.
- **Under answer (b) to decision 1, #81 itself is the issue of its own** that the umbrella asks
  a split to file: it already holds the option, its pattern and the order (measure first), so no
  new issue is filed and #81 is dropped from this move instead.
- **`research/recovery.md` is not edited.** Move 26 is consolidating it.
- **Two other moves edit files this one edits.** Move 28 (#56, activity overlap against the two
  books) is in flight in the same lane on the pattern file, the check and its logs. Move 26
  (#65) is parked with a plan that edits a line of `R/pk_fit_multiscale.R`, all three alignment
  files, two sentences of `research/references.md` beside the one this move edits, and commits
  an alignment log. Neither waits on this move nor it on them. Origin's default branch is
  fetched and merged at the start, before the final run of the check, and before the pull
  request. After a merge that touched any of those files, the rows are carried by row id, the
  renumbering and the read of the references rows' lines are made again, and whichever of this
  move and move 28 merges second reads the first's verdict on a rule fixed before its results.
- **NEWS:** one bullet under a new `# peek (development version)` heading, no version changed,
  `Bump: patch` in the pull request's body.
- **Where it runs:** on a machine that holds the two books' PDFs, which the check reads. The
  machine this plan was written on has them: at `1f97127` the check passed for all three models
  in 10 seconds (2026-12-31).
- **A stale package, not installed here.** The installed copy of the package that reads the
  electrofishing files is older than three fish-reader tests need, so they skip on this machine.
  Nothing in this move touches what they read, and CI runs them.
- **Noticed and not changed.** `research/README.md` gives the pattern file 55 choices and
  multi-scale's 37; the check counts 56 and 36. The pull request's body names it.
- **Comments read.** #177 has one comment, the claim notice, which asks for nothing. #81 and #83
  have none.

## Open decisions

1. **#81: does multi-scale's goodness-of-fit check stay one statistic, with the two help pages saying what it cannot see, or is a second statistic measured?** In the logged run the check rejected 2% of surveys whose DNA was likelier in some sites' samples than in others', and 4.5% of sound ones; the article says so and the help pages do not. The backlog suggests the sentence; #81 itself recommends neither.
   - (a) Recommended: one statistic, as now. The two help pages gain the sentence, #81 closes
     with this move, and the published read says the choice was yours, with its date. A fit
     reports nothing new. It can be undone: a second statistic can be asked for later in an
     issue of its own.
   - (b) a second statistic, measured first. The help pages gain the same sentence now. #81
     leaves this move and stays open as the issue that measures a second statistic on the
     surveys already simulated. If the measurement says it has power, a multi-scale fit would
     later carry a second goodness-of-fit row, which costs that model's logged run. Nothing is
     built here, and #81 can still be closed later with no statistic.
   If not answered: the help pages gain the sentence, the read keeps pointing at #81 as an open question, and #81 leaves this move and stays open, by the same bookkeeping as (b); nothing is recorded as decided.
2. **#83: which verdict does `no_false_positive` carry, in the pattern's file and in multi-scale's?** Rethinking p. 9 calls a false detection of a species plausible, on pages about falsification that fit no model; p. 521 shows an error in a recorded presence entering a model, without the words false positive; both books have false positives of medical and significance tests; no page found puts a false detection in a model of detection. #83 recommends neither verdict, and the recommendation below is the planning session's.
   - (a) Recommended: `differs`. The published read then says the books treat a false detection
     and peek's models assume none, as it says of other rows where a book makes a general point
     the package does not act on. No code and no fit changes, no issue is filed, and a later
     read can change the verdict back. The weak point is that neither page is about a model of
     detection.
   - (b) `outside the books`, as now, with the passages named. The published read then says the
     books have a false positive in other settings and no model of detection with one. Nothing
     else changes, and a later read can change it.
   If not answered: both rows keep `outside the books` and name the passages, as (b).
3. **#83: which verdict does `bar_refuses` carry?** Rethinking p. 555 asks that an analysis be designed before the data are seen and run as planned, and allows a change to the plan that is documented and justified; the page is about a study, and no page found sets a rule for a simulation that refuses to write a result. #83 recommends no verdict, and the recommendation below is the planning session's.
   - (a) Recommended: `aligned`. The published read then says a bar fixed before the results and
     never loosened to pass is what p. 555 asks of a study, and that the book allows a
     documented change where the logged run refuses one. `research/references.md` already reads
     this row as aligned with a paper on simulation studies. No code changes, no issue is filed,
     and a later read can change the verdict back.
   - (b) `outside the books`, as now, with the pages named. The published read then says neither
     book sets such a rule. Nothing else changes, and a later read can change it.
   - (c) `differs`. The published read then says the book allows a documented change to the
     plan where the logged run refuses to write. No code changes, no issue is filed, and a later
     read can change it.
   If not answered: the row keeps `outside the books` and names the pages, as (b).

## Phase 1: Batch 30, two questions the reads left (#81, #83)

### Part A: before anything is written

The review changed this part: origin is merged here and not only noted, the baseline run is made
one model at a time so that it writes no log, and the lint count is taken before any edit.

- [ ] Before building: the backlog's members re-check for batch 30, as /planning-init step 4 gives it
- [ ] Read the owner's answers in #177's body, in its last `### Answered at the plan gate`
  subsection. Record each under "Decided at the gate" with its date, and move it out of
  `## Open decisions`. Ask what is still listed there before the checkbox that needs it.
- [ ] Fetch origin and merge its default branch if it moved, noting whether move 26's or move
  28's pull request is in it.
- [ ] Run the alignment check one model at a time (that writes no log) as the baseline, and
  record its counts in `findings.md` (at `1f97127`: PASS; quotes 25, 4 and 4; page citations
  124, 57 and 71; rows 56, 36 and 36).
- [ ] Lint `R/pk_diag_gof.R` and `R/pk_fit_multiscale.R` as they stand and record each file's
  lints by linter and source line, as the baseline the validation compares with.

### Part B: what the help says of multi-scale's check (#81)

The review changed this part: the references rows' line numbers are printed and recorded, since
no test holds them, and the bookkeeping of a drop names every cell it changes.

- [ ] `R/pk_diag_gof.R`: in the paragraph that begins "The check has little power to see some
  failures", say what a multi-scale fit's check does not see: DNA that is likelier in some
  sites' samples than in others', because the statistic counts positive replicates within a
  sample, with the scope decided above and a pointer to the multi-scale article. No number. Do
  not reflow the line `research/references.csv` anchors ("the statistic is the chi-square of
  MacKenzie and Bailey (2004): the").
- [ ] `R/pk_fit_multiscale.R`: the same, in `# Diagnostics`, after the paragraph on the
  goodness-of-fit check. Do not reflow the two lines `research/references.csv` anchors in the
  paragraph that names Nichols et al. and Schmidt et al.
- [ ] Hold each new sentence to the code before it stands: the statistic at
  `gof_statistic.pk_multiscale()` read line by line against the sentence, and the rates it rests
  on read from multi-scale's rows of `research/recovery_gof.csv` (`theta_differs` 0.02, `holds`
  0.045, `p_differs` 1).
- [ ] `devtools::document()`: `man/pk_diag_gof.Rd` and `man/pk_fit_multiscale.Rd` change and no
  other file under `man/` does.
- [ ] `NEWS.md`: a `# peek (development version)` heading and one bullet for #81.
- [ ] Run the check one model at a time. Renumber the rows that only moved, from its "cites X
  but its anchor is at Y" lines: the pattern's four that cite `R/pk_diag_gof.R`, and
  multi-scale's that cite `R/pk_fit_multiscale.R` below the new sentence. Then confirm by a
  search that no prose outside the two tables cites a line of either file.
- [ ] `research/references.csv`: for each row of the two files whose claim or note names lines,
  print the lines it names from the file, correct the three that moved, and record what was
  printed in `findings.md`. Run `tests/testthat/test-references.R` from the source tree with
  `NOT_CRAN=true`; it holds the anchors and not these numbers.
- [ ] `research/bayesian_alignment_multiscale.md`: the row `gof_statistic`, the part "Can the
  check see what the model adds?", "In brief" and the header say that the help pages now say it
  and where #81 stands, by decision 1: under (a) the decision, its date and the verdict
  `differs`; under (b) or no answer, that the question is open in #81. The row of that file in
  `research/README.md` ("and the question it files") is brought to the same.
- [ ] Only if decision 1 is answered (b) or not answered: #81 is dropped from this move on the
  branch. In `planning/backlog.md` its number comes out of batch 30's `Members` sentence and
  members table, and out of the `issues` cells of row 30 of the order table and of move 25's
  row in the moves table, whose counts fall to one; the batch's carry line notes the drop with
  its date; the backlog's listing of unplaced issues then names #81. That commit is pushed, and
  only then is #81's row taken out of #177's members table. #81's body is edited to say the
  help sentences landed and what is left.

### Part C: the two verdicts, read with the pages open (#83)

The review changed this part: removal's row is left out, what is run for `bar_refuses` is named,
the count in `research/references.md` that moves is told from the one that does not, and the
closing search reads lower case and one more file.

- [ ] Take both books' text by page once, as the lessons on the reads say, and read each passage
  #83 lists on its printed page: Rethinking pp. 8, 9, 49, 51, 97, 319, 521, 554 and 555, and
  where it names occupancy models, pp. 249 and 499; BDA3 pp. 16 to 19, 150 and 245. Record in
  `findings.md`, for each, the page, the sentence and what the passage is about. (A probe on
  2026-12-31 found each phrase #83 quotes on the page it names; that is a search, not the read.)
- [ ] For each sentence a row is to carry that says what the books do not have: search both
  books' whole text with a family of words, read each hit, and record the family and the hits.
  A sentence the search does not bear is not written.
- [ ] `no_false_positive`, the pattern's row and multi-scale's: the verdict by decision 2, and
  the sentence from the pages. Where the page, open, does not bear the verdict answered, write
  nothing to the row and put the question under `## Open decisions`.
- [ ] `bar_refuses`: the verdict by decision 3, and the sentence from the pages. What the row
  says the logged run refuses is held to the code two ways: `data-raw/recovery_run.R` read at
  the line the row cites and the stop below it, and `recovery_refused()` called, with the
  package loaded from the source tree, on a made-up summary of a standard design that misses the
  bar, one with a fit that raised an error, and one that meets it. The script itself is not run.
- [ ] `standard_rule`, in the pattern's file and multi-scale's: p. 555 cited where the row says
  the rule was written before its results. Multi-scale's row weighs its one choice made on
  results and said so against the documented change the page allows.
- [ ] The prose that names these rows or #83, each place read and brought to the verdicts as
  they stand: in the pattern file the header, "In brief" (among it "Nine more rows differ" and
  "none of those nine differences", and its list of what neither book teaches), "Is not detected
  the same as absent?", the part on recovery if `bar_refuses` joins its aligned rows, and
  "Limits of this review"; in multi-scale's the header and "In brief".
- [ ] "## The pages read" in each file changed lists every page now cited, and the entries of
  `data-raw/bayesian_alignment_check.R` carry the new `n_pages` and `n_quotes`, each taken from
  the check's own count and compared with a count made by hand of what was added.
- [ ] `research/references.md`: "Six of its rows have the verdict `outside the books`" and the
  sentences after it are brought to the verdicts as they stand (unchanged if decisions 2 and 3
  both end at `outside the books`). "Two of the nine" counts rows with no source in the store,
  not verdicts, and does not move; nor does the file's opening "the six rows #18 left outside
  its two books", which is what #18 did. The table keeps both rows, and their first cells stay
  as they are, since `research/references.csv` anchors them.
- [ ] A list of every claim this branch wrote or changed, each with what it was checked against:
  a search of `research/` (its README among it), `R/`, `man/`, `vignettes/` and `NEWS.md`,
  ignoring case, for `#81`, `#83`, "outside the books", "help pages", "question it files" and
  the counts in words (six, nine), each hit read and marked kept or changed in `findings.md`.
- [ ] Count each alignment file's words outside its tables before and after (2026-12-31: the
  pattern's 4,838, multi-scale's 2,759, removal's 3,221). Multi-scale's is held under 3,000, the
  line the organisation's length check for research files draws; the pattern's is over it
  already, so its growth is recorded and named in the pull request's body.

### Part D: review, tests, then the check and its logs

The review changed this part: the branch review, the suite and the lint come before the logs,
since a fix after them would change a file a log names; the check's log is committed before the
planted defects run, so that run is of the tree as committed; and the merge and the pull request
have checkboxes.

- [ ] Commit everything above. Fetch origin and merge its default branch if it moved. After a
  merge that touched the two files under `R/`, an alignment file, the check or
  `research/references.md`: carry rows by row id, renumber again from the check's output, print
  the references rows' lines again, and if move 28 merged, read its verdict on a rule fixed
  before its results beside this move's `standard_rule` rows (the check then runs four models).
- [ ] `/code-check branch`, its fixes committed.
- [ ] The whole suite from the source tree (`TESTTHAT_CPUS=4`), `test-references.R` and the
  recovery bundle tests among it; the two files' lints compared with Part A's baseline;
  `pkgdown::check_pkgdown()`; `devtools::document()` leaves no change.
- [ ] Run the alignment check for every model on the branch: PASS. Commit its log, this
  branch's log of the day.
- [ ] Run the planted defects (`python3 data-raw/bayesian_alignment_mutate.py`) from the tree as
  committed, its output written outside the tree and then copied in as its log: its head says
  the working tree is as committed, and every defect fails as expected. Time it against
  `date -u`.
- [ ] Commit that log, and hold each log's md5 lines to the files as committed.
- [ ] Run `data-raw/references_check.R` only if a row of `research/references.csv` changed its
  page or quote. None is planned.
- [ ] `python3 data-raw/public_scan.py --only tree` finds nothing; then `/planning-archive`.
- [ ] Fetch origin once more. If its default branch moved onto a file a log names, merge and
  make this part's runs again. Open the pull request: it closes #177 and #83, and #81 only
  under answer (a) to decision 1; its body carries `Bump: patch`, that removal's
  `standard_rule` row was left without the page, and the two stale counts in
  `research/README.md`.

## Validation

Each of these is made in Part D, in its order there.

- [ ] Tests pass
- [ ] `lintr::lint_package()` adds no lint in the two files under `R/`, against Part A's baseline
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The help sentences: the statistic's code read beside them, the rates read from
  `research/recovery_gof.csv`, and `man/` regenerated with no other page changed.
- No digest moved: the recovery bundle tests pass with no logged run made.
- Every cited line of a table: the alignment check passes for every model, and its planted
  defects all fail as expected, on the tree as committed.
- Every line a references row names: printed from the file and recorded, after the last merge.
- Every page: read on its printed page and recorded in `findings.md`; each quote held by the
  check; `n_pages` and `n_quotes` equal to the check's counts and to a count by hand.
- What the logged run refuses: `recovery_refused()` on three made-up summaries.
- Every count in words and every mention of #81 and #83: the list of claims in `findings.md`.
