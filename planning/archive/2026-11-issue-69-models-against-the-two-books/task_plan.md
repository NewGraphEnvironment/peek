# Task: Backlog move 4: The models against the two books (#69)

**If we do it:** multi-scale occupancy, removal, activity overlap and richness are each read
against *Statistical Rethinking* and BDA3 with rows the alignment check holds, and
`research/bayesian_alignment.md` is consolidated before it grows by four models. **If we never
do:** the review covers occupancy only.

Move 4 of `planning/backlog.md`. This branch, `69-backlog-move-4-the-models-against-the-tw`, cut
from `origin/main` at `d13a138`, carries #64 and #39 in one pull request; #52, #56 and richness's
review were split from it at the gate (decision 1). No file under `R/` or `tests/` changes.

## Context

`research/bayesian_alignment.md` reads the pattern every model follows against the two
books, on occupancy only: 53 rows, 27 quotes, 124 page citations, each held by
`data-raw/bayesian_alignment_check.R`, whose `models` vector is still `"occupancy"`. Four
models have been built since and none is read. The file is 6,955 prose words against the
3,000-word line of the conventions repo's research check (measured today with `research_check.sh`), and it
still carries what was written before those models existed: twelve starting predictions,
four paragraphs of advice to issues that have since merged, and a "what should change"
history whose six rows are all settled.

Move 4 batches five things: #64, #39, #52 (removal), #56 (activity overlap) and richness's
review, which #14's archive owes and nobody has filed. Measured for this plan, the check
would ask rows for 25 settings of multi-scale (6 defaults, 8 rule elements, 11 check
names), 16 of removal, 14 of overlap and 13 of richness.

## Decided at the gate

1. **Scope: #64 and #39 here; #52, #56 and richness each their own pull request after this
   one** (owner, 2026-11-25, by question). The pattern a model's read follows is seen on one
   model before it is copied three times.
2. **One file per model** (owner, 2026-11-25, by question).
   `research/bayesian_alignment.md` stays the pattern, read on occupancy, and holds the
   books' principles and quotes once. Each model gets
   `research/bayesian_alignment_<model>.md`. This departs from #64's wording ("the file"),
   and #64's body is edited to say so.
3. **What the consolidation cuts is decided by a rule written before the edit** (mine,
   mechanism): a fact is said once, and a fact only a deleted sentence held is first
   written into the row it belongs to (the review's Gap 7; `findings.md` has the rule whole). What the code does, and its line, live in the row the
   check holds; the prose keeps each principle with its quotes and the reading across rows.
   A sentence is deleted only when a named row restates it or a named place outside the
   file keeps it. The word count that results is reported, not aimed at: my estimate is
   3,200 to 3,500, and if it lands above 3,000 the report says what set the floor.
4. **The check runs once per model's file, in one process** (mine, mechanism): each
   model's settings (file, pinned counts, choices, owners, small fit) sit in one named list;
   `Rscript data-raw/bayesian_alignment_check.R [model ...]` runs those named, every model
   by default; one log with a block per model. Every setting of a model is owned by a row
   of that model's own file, or, where the code that makes it is in a file every model
   shares, by the pattern file's row (revised 2026-11-25 on the plan review's Scope 1: as
   first written, about seven pattern rows would have been repeated in every model's file).
5. **A `should change` verdict is filed as an issue, not fixed here**, as #18 did (#19 to
   #23). What a `pk_fit` carries or reports is filed as a question with options.
6. **Richness's review issue is filed from the draft at the foot of this plan**: approving
   the plan approves the draft.
7. **No comment on #69 or its members asks for anything**: none of the five issues has a
   comment (read 2026-11-25).

## Phase 0: the split, on record

- [x] Edit #69's body: `## Decisions` (1, 2, 5 above), the member table cut to #64 and
      #39, and one line naming #52, #56 and the richness issue as split from move 4
- [x] File the richness review issue (draft below), after re-reading each number in it
      against `research/recovery.md`, "Richness and coverage"; attach it to the
      `track:detection` umbrella with `umbrella.sh attach`
- [x] Edit #64, #39, #52 and #56: a `## Decisions` line each for the layout (decision 2)
      and, for #52 and #56, that each is its own pull request after this one and follows
      what #39 sets
- [x] `planning/backlog.md`: record the split by number in move 4's carry line only, then
      run `backlog_moves.sh list` and `unplaced` to show the table still parses and the
      three issues read as unplaced

## Phase 1: consolidate the pattern file (#64)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 69 69-backlog-move-4-the-models-against-the-tw --batch 4`
      (T from `<conventions repo>_published_tree`); any line but `FREE`, or a non-zero exit, stops the
      phase and goes under `## Open decisions`
- [x] Write the rule of decision 3 into `findings.md`, with the before counts: words by
      section, 53 rows, 27 quotes, 124 page citations, 39 pages listed
- [x] Confirm the four paragraphs of "What this means for each model" are in the bodies of
      #11, #12, #13 and #14 (owed by #18's archive) before deleting the section; a
      paragraph that is not there is written into its issue first
- [x] Revise `research/bayesian_alignment.md` by the rule:
      - "In brief" says what stands now; the account of six settled rows goes
      - each question keeps *The principle* with its quotes and *Where it stands*; *What
        peek does* goes, with its `file:line` citations that no check holds
      - each row of "The choices" states one current verdict; "until #N" stays only where
        a reader needs it
      - "The starting list" is deleted (its count is in #18's archive README)
      - "What this means for each model" becomes "The models": one line per model naming
        its file, or that it is not yet read and which issue reads it
      - "What should change" and "What to measure" are cut to what is open now (#38, #33)
      - the header line carries today's date, the issues and what produced the file
- [x] `findings.md` lists every deleted sentence group against the row or place that keeps
      it, and every quote or page citation that left, with why
- [x] In the check: `n_quotes` and `n_pages` re-pinned to the file, `n_starting` and its
      guard removed, the header comment brought in step; in
      `data-raw/bayesian_alignment_fixture.R` and `data-raw/bayesian_alignment_mutate.py`,
      the twelve starting rows and the "eleven starting rows" case removed
- [x] `Rscript data-raw/bayesian_alignment_check.R` prints PASS with 53 rows and 24
      settings, and `python3 data-raw/bayesian_alignment_mutate.py` ends ALL AS EXPECTED
- [x] `research_check.sh research/bayesian_alignment.md`: the word count, into
      `findings.md` beside the estimate
- [x] Bring what cites the file in step: `research/README.md`'s row, and `CLAUDE.md`'s
      "Read against two books" paragraph, which sends a model's plan to a section this
      phase removes

## Phase 2: the check takes a file per model

Revised 2026-11-25 by the plan review (`review-plan.md`): its Gaps 1 to 5, 9 and 10, Ordering 1,
Scope 1 and Acceptance 1 to 3 and 7 each changed a box here. The second model's planted cases
moved to Phase 3, since a model the check can run has to be one the package lists. The two
boxes left open here (a setting owned by a pattern row; the ids a file reuses from the
pattern) are guards only a second model reaches, and are written in Phase 3 with their cases.

- [x] In `data-raw/bayesian_alignment_check.R`, move occupancy's settings (`md`,
      `n_quotes`, `n_pages`, `numbers_other`, `choices`, `mentions`, `every`, `owners`,
      `tiny_fit`) into one entry of a named list, and run the body once per model named on
      the command line, every model in `models` by default. The `books` list keeps one
      line a book: `data-raw/references_check.R` reads it
- [x] The pinned counts are held for every model's file, whatever it is called: the test
      of the file's name on both counts goes (review, Gap 1)
- [x] `MD=<file>` stands in for one model's file, and is refused unless exactly one model
      is named; the runner names `occupancy`. A run with `MD=`, or of fewer models than
      `models` holds, writes no log, and a log's head names the models it ran (Gaps 2, 4)
- [x] Per model: its file must exist; the numbers pool is that model's rows of the five
      CSVs and the pattern model's (Gap 5: a model is read beside occupancy); `mentions`
      counts every file of that model under `R/`, the shared ones included, as it does
      now (Gap 3)
- [x] Every default, rule element and check name of a model is owned by a row of that
      model's file, or, where the code that makes it is in a file every model shares, by
      a row of the pattern file that the model's entry names, held to that file's row
      (Scope 1: 11 of multi-scale's 29 settings are shared, and a second row for each
      would say a fact twice)
- [x] A model's file may reuse a pattern row's id for the same choice in its own code. The
      model's entry lists them (`pattern = c(...)`), both ways: each listed id is one of
      the pattern's `choices`, and every id the file shares with the pattern is listed
      (Gap 10, Acceptance 7)
- [x] The log: one file a run, a block per model headed by its name, one closing PASS or
      FAILED; `data-raw/log_name.R` unchanged
- [x] Shown to move nothing: the planted-defects run on Phase 1's check and on this
      phase's, diffed, gives the same cases with the same FAIL lines, and the check's log
      for occupancy is equal line for line, the head aside. Stated before the run: 103
      cases, as Phase 1's, plus one for each failure this phase adds (Acceptance 1, 2)
- [x] In `data-raw/bayesian_alignment_mutate.py`: each substitution into the check's text
      asserts one match inside the entry it means; its count of the check's `bad()` calls
      reads every file the check's code is in; a case for each failure this phase adds
      that one model can show (a model with no entry, `MD=` with no model or two). Its
      docstring and the check's header say what is so after this phase (Gap 9,
      Acceptance 3)
- [x] `data-raw/logs/bayesian_alignment/README.md`: what a log holds from this date

## Phase 3: multi-scale occupancy against the two books (#39)

- [x] Before building: the member re-check of Phase 1, run again
- [x] Read `R/pk_fit_multiscale.R`, `R/pk_sim_multiscale.R`, `R/recovery-multiscale.R`,
      the multi-scale recovery tests, `data-raw/multiscale_samples.R` and
      `research/recovery.md`'s multi-scale section line by line, and write the starting
      list into `findings.md` before a book is opened: the 29 settings (the review's count
      from the check's code: 9 defaults, 2 elements of the bar, 8 of the rule, 10 check
      names; 11 of them made in files every model shares), and each choice the
      code makes that no setting names (its own likelihood on the log scale with an
      analytic gradient; BFGS with its limits; a zero start and a crude one, kept by a
      margin of `1e-3`; the Hessian inverted for the covariance; three headline rows at
      the mean of each design; two states given back, `site` and `sample`; a statistic
      over each sample's count of positive replicates; `gof_skip` where replicates stop
      at a positive; four sample checks; the rule's eight elements; the hard cases;
      `goccu()` as oracle and not backend)
- [x] The three things #39 names are each a question of the file: a statistic blind to
      theta that differs among sites; a second start that almost never ends elsewhere; a
      state table whose rows name their own parameters
- [x] Find each passage in knowledge's `statistics` store (its md5 recorded; the header
      says so if it is no longer `75f15d9a…`), then read it on its printed page in the
      PDF. (Done otherwise: the store was searched once and gives no page, so each
      passage was found in the PDFs' own text by page; `findings.md`, Phase 3.) A quote only where a passage decides a row; a principle the pattern file
      already quotes is cited to that file's section, not quoted again
- [x] Write `research/bayesian_alignment_multiscale.md`: the header line; in brief; the
      model's questions; "The choices" (a row for each pattern choice the model makes in
      its own code, by the pattern's id, and a row for each choice of its own); what
      should change; limits; the pages read. What the check asks of any file (review,
      Gap 6): a row that is aligned, differs or differs by design cites its page in the
      row; each book has a page cited; "What should change" is there even when empty; "The
      pages read" is last and lists only pages read for this file's rows
- [x] Every number to three decimals is a cell of multi-scale's or occupancy's rows of the
      recovery CSVs, or is in `numbers_other` with the script that produced it named
- [x] Add `multiscale` to `models` with its entry: anchors, owners for all 29 settings,
      its small fit, its `mentions` counts (`/aic/` 4, `/c.?hat/` 1, the prior's words 0,
      counted 2026-11-25), its pinned quotes and pages. (The entry carries the first and
      third: `/c.?hat/` is the pattern's row, which this file has not. Round 1 of the
      review found a c-hat line in multi-scale's own file then passed; the pattern's
      tripwires are now counted over a model's own files, where there must be none.)
- [x] The planted cases two models make possible, moved here from Phase 2 (review,
      Ordering 1): a pin of each count wrong on the second file; a setting of the second
      model no row owns; a pattern row named as owner that the pattern lacks; an id listed
      as the pattern's that it lacks; a shared id not listed; a model whose file is
      missing. The run's closing count names no failure unseen without its reason, and
      its numbers are stated in `findings.md` before it is run
- [x] File an issue for each `should change` row (decision 5) and name it in the row
- [x] Run the check for both models (PASS) and the planted defects (ALL AS EXPECTED) from
      a tree as committed; commit the logs `<date>_i69_*`
- [x] A claim-by-evidence list in `findings.md`: every sentence of "In brief" and every
      quantified sentence of the new file against its row, page or CSV cell
- [x] In step: "The models" line in the pattern file, `research/README.md`'s new row,
      `CLAUDE.md`'s paragraph (the check covers occupancy and multi-scale; a model's read
      is its own file), and #39's body

## Phase 4: review and close

- [x] `/code-check branch`: three rounds at least, reviewers in clones, with a reader of
      the two research files for meaning as #18 had; each round's file in the commit that
      fixes its findings
- [x] `git diff --stat origin/main...HEAD -- R tests` is empty, so no bundle, logged run
      or mutation table is owed; `lintr::lint()` on the changed `data-raw/` R scripts adds
      no lint the files did not have on `origin/main`
- [x] `git fetch` and merge `origin/main` if it moved; re-run the check and the planted
      defects if the merge touched a file a row cites
- [x] `/planning-archive`, then `/gh-pr-push`

## How Phase 4 went, against its boxes

Six rounds, nine agents with the plan review, and no round clean: the loop was stopped by
decision after round 6, whose findings were in the review's account of itself and not in what
the files say of the code, the books or the measurements (`review-enumeration.md`, "How the
loop ended"; `review-verdict.md`). `origin/main` did not move while the branch was built, so
nothing was merged in. The check's log and the planted defects' are of the last commit that
changed a file either reads (`a116249` and the commit after it).

## Owed at the end (reported, done after merge)

- [ ] The next `/backlog-sweep` places #52, #56 and the richness issue: this plan leaves
      them unplaced by the backlog's own rule
- [ ] `/gh-pr-merge` ticks move 4; mark #69 done by hand only if the tick leaves it open
- [ ] The bodies of #11, #12, #13 and #14 each send a reader to the section "What this means
      for each model", which is gone once this merges: a word in each lead-in, that the
      paragraph below it is the section as it stood (review, round 1)
- [ ] `CLAUDE.md` dates #21's answer 2026-11-20 and the pattern file 2026-11-18, both from
      before this branch: read which is meant and make them agree
- [ ] #83, the two verdicts the review found pages against: the owner's, and one short pull
      request once answered
- [ ] `research/recovery.md` still says of a rule that stops after a batch that "the check
      fails its sound surveys", the sentence round 3 cut back in the new file to the 20
      surveys measured; it is not in this branch's diff (round 5)

## Validation

- [ ] Tests pass (CI's `R-CMD-check` on the pull request; nothing under `R/` or `tests/` moves)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The consolidation lost nothing:** `findings.md` maps every deleted group to the row or
  place that keeps it; the check holds 53 rows and 24 settings before and after.
- **The refactor moved nothing:** occupancy's block of the log is equal before and after,
  line for line.
- **Each new guard fires:** a planted case for each, and the planted-defects run's own
  count of failures seen red.
- **The multi-scale file is true to code and books:** the check (rows on their lines,
  quotes on their pages, settings owned, numbers in the CSVs) and the claim-by-evidence
  list, which is what the check cannot see.
- **The word counts:** `research_check.sh` on both files, reported beside the estimates.

Runs on the M1 Max: both PDFs are in `~/Zotero/storage`, and `knowledge/data/rag/statistics.duckdb`
is in knowledge's main checkout. Times are taken with `date -u`; the planted-defects run
has no logged duration, so its first run is timed.

## Files

Modified: `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R`,
`data-raw/bayesian_alignment_mutate.py`, `data-raw/bayesian_alignment_fixture.R`,
`data-raw/logs/bayesian_alignment/README.md`, `research/README.md`, `CLAUDE.md`,
`planning/backlog.md`. Created: `research/bayesian_alignment_multiscale.md`, logs under
`data-raw/logs/bayesian_alignment/`. Read only: `R/pk_fit_multiscale.R`,
`R/pk_sim_multiscale.R`, `R/recovery-multiscale.R`, `R/recovery.R` (`recovery_sources`),
`data-raw/pages_read.R`, `data-raw/log_name.R`, `data-raw/references_check.R`.

## Draft: the richness review issue

**Title:** Read richness and sample coverage against Statistical Rethinking and BDA3

> **If we do it:** every choice in `pk_fit_richness()` and `pk_sim_richness()` has a row
> and a verdict in `research/bayesian_alignment_richness.md`, and
> `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers
> the pattern through occupancy and multi-scale occupancy, and the one fit in peek that
> sets part of its wrapped package's output aside on a measurement is unread against the
> two books.
>
> ## Problem
>
> #18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on
> single-season occupancy, and wrote a paragraph for richness that #14 was built to. #14
> put the review of the estimator itself in its own issue (its plan gate, decision 17), as
> #39 does for multi-scale occupancy, #52 for removal and #56 for activity overlap.
>
> What #14 measured that the review should read (`research/recovery.md`, "Richness and
> coverage"):
>
> - **There is no model.** iNEXT's estimators are wrapped, with no likelihood, no design
>   and no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and
>   say why. #18's paragraph says the nearest thing in the books is pooling the species'
>   detection probabilities, and that counting species never seen is outside both.
> - **The estimate is no lower bound.** The gate set a bar for a lower bound; a prototype
>   showed the estimate above the truth from about 150 units, and the bar was withdrawn
>   for the one a count is held to.
> - **The interval is not the wrapped package's.** Richness's interval starts at the
>   species observed, where iNEXT's starts above them wherever its estimate adds species,
>   a choice made on measured coverage.
> - **Sample coverage has no interval.** iNEXT's is built for the coverage surveys have on
>   average, and was measured against a survey's own coverage before it was set aside.
> - **The range of sizes was set by a rule written before its run**, read as written where
>   it disagreed with the exploratory runs (a floor of 600 units).
>
> ## Proposed Solution
>
> Add `richness` to `models` in `data-raw/bayesian_alignment_check.R`, write
> `research/bayesian_alignment_richness.md` in the shape #39 sets, with the rows the check
> then demands (the 3 defaults of the two exported functions, the 3 elements of
> `recovery_rule_richness`, the 7 check names), and re-run the check with its planted
> defects.
>
> ## Decisions
>
> - The review of this estimator is its own issue, not part of #14's pull request (#14's
>   plan gate, decision 17).
> - Its own pull request, after #69's: split from backlog move 4 at #69's gate (owner,
>   2026-11-25). One file per model (owner, 2026-11-25).
>
> Relates to #14, #18, #39, #52, #56, #69
