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
3,000-word line of soul's research check (measured today with `research_check.sh`), and it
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
   mechanism): a fact is said once. What the code does, and its line, live in the row the
   check holds; the prose keeps each principle with its quotes and the reading across rows.
   A sentence is deleted only when a named row restates it or a named place outside the
   file keeps it. The word count that results is reported, not aimed at: my estimate is
   3,200 to 3,500, and if it lands above 3,000 the report says what set the floor.
4. **The check runs once per model's file, in one process** (mine, mechanism): each
   model's settings (file, pinned counts, choices, owners, small fit) sit in one named list;
   `Rscript data-raw/bayesian_alignment_check.R [model ...]` runs those named, every model
   by default; one log with a block per model. Every setting of a model is owned by a row
   in that model's own file, a check it shares with occupancy included.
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
      (T from `soul_published_tree`); any line but `FREE`, or a non-zero exit, stops the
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
- [ ] `Rscript data-raw/bayesian_alignment_check.R` prints PASS with 53 rows and 24
      settings, and `python3 data-raw/bayesian_alignment_mutate.py` ends ALL AS EXPECTED
- [x] `research_check.sh research/bayesian_alignment.md`: the word count, into
      `findings.md` beside the estimate
- [x] Bring what cites the file in step: `research/README.md`'s row, and `CLAUDE.md`'s
      "Read against two books" paragraph, which sends a model's plan to a section this
      phase removes

## Phase 2: the check takes a file per model

- [ ] In `data-raw/bayesian_alignment_check.R`, move occupancy's settings (`md`,
      `n_quotes`, `n_pages`, `numbers_other`, `choices`, `mentions`, `every`, `owners`,
      `tiny_fit`) into one entry of a named list, and run the body once per model named on
      the command line, every model in `models` by default. The `books` list keeps one
      line a book: `data-raw/references_check.R` reads it
- [ ] Per model: its file must exist; the numbers pool is that model's rows of the five
      CSVs; `mentions` counts that model's files under `R/`; every default, rule element
      and check name of that model is owned by a row of that model's file
- [ ] A model's file may reuse a pattern row's id for the same choice in its own code;
      ids declared that way are held to the pattern's `choices`, so a renamed pattern row
      fails the model's file
- [ ] The log: one file a run, a block per model headed by its name, one closing PASS or
      FAILED; `data-raw/log_name.R` unchanged
- [ ] Shown to move nothing: the occupancy block of this phase's log equals Phase 1's log
      line for line, the header lines aside (`diff`, result in `findings.md`)
- [ ] `data-raw/bayesian_alignment_mutate.py` and the fixture: a second small fixture
      model, and a case for each new failure (a model with no entry, a model whose file is
      missing, a setting of the second model no row of its file owns, an id declared the
      pattern's that the pattern lacks). The run's closing count of failures seen red
      names none unseen without its reason
- [ ] `data-raw/logs/bayesian_alignment/README.md`: what a log holds from this date

## Phase 3: multi-scale occupancy against the two books (#39)

- [ ] Before building: the member re-check of Phase 1, run again
- [ ] Read `R/pk_fit_multiscale.R`, `R/pk_sim_multiscale.R`, `R/recovery-multiscale.R`,
      the multi-scale recovery tests, `data-raw/multiscale_samples.R` and
      `research/recovery.md`'s multi-scale section line by line, and write the starting
      list into `findings.md` before a book is opened: the 25 settings, and each choice the
      code makes that no setting names (its own likelihood on the log scale with an
      analytic gradient; BFGS with its limits; a zero start and a crude one, kept by a
      margin of `1e-3`; the Hessian inverted for the covariance; three headline rows at
      the mean of each design; two states given back, `site` and `sample`; a statistic
      over each sample's count of positive replicates; `gof_skip` where replicates stop
      at a positive; four sample checks; the rule's eight elements; the hard cases;
      `goccu()` as oracle and not backend)
- [ ] The three things #39 names are each a question of the file: a statistic blind to
      theta that differs among sites; a second start that almost never ends elsewhere; a
      state table whose rows name their own parameters
- [ ] Find each passage in knowledge's `statistics` store (its md5 recorded; the header
      says so if it is no longer `75f15d9a…`), then read it on its printed page in the
      PDF. A quote only where a passage decides a row; a principle the pattern file
      already quotes is cited to that file's section, not quoted again
- [ ] Write `research/bayesian_alignment_multiscale.md`: the header line; in brief; the
      model's questions; "The choices" (a row for each pattern choice the model makes in
      its own code, by the pattern's id, and a row for each choice of its own); what
      should change; limits; the pages read
- [ ] Every number to three decimals is a cell of multi-scale's rows of the recovery CSVs,
      or is in `numbers_other` with the script that produced it named
- [ ] Add `multiscale` to `models` with its entry: anchors, owners for all 25 settings,
      its small fit, its `mentions` counts, its pinned quotes and pages
- [ ] File an issue for each `should change` row (decision 5) and name it in the row
- [ ] Run the check for both models (PASS) and the planted defects (ALL AS EXPECTED) from
      a tree as committed; commit the logs `<date>_i69_*`
- [ ] A claim-by-evidence list in `findings.md`: every sentence of "In brief" and every
      quantified sentence of the new file against its row, page or CSV cell
- [ ] In step: "The models" line in the pattern file, `research/README.md`'s new row,
      `CLAUDE.md`'s paragraph (the check covers occupancy and multi-scale; a model's read
      is its own file), and #39's body

## Phase 4: review and close

- [ ] `/code-check branch`: three rounds at least, reviewers in clones, with a reader of
      the two research files for meaning as #18 had; each round's file in the commit that
      fixes its findings
- [ ] `git diff --stat origin/main...HEAD -- R tests` is empty, so no bundle, logged run
      or mutation table is owed; `lintr::lint()` on the changed `data-raw/` R scripts adds
      no lint the files did not have on `origin/main`
- [ ] `git fetch` and merge `origin/main` if it moved; re-run the check and the planted
      defects if the merge touched a file a row cites
- [ ] `/planning-archive`, then `/gh-pr-push`

## Owed at the end (reported, done after merge)

- [ ] The next `/backlog-sweep` places #52, #56 and the richness issue: this plan leaves
      them unplaced by the backlog's own rule
- [ ] `/gh-pr-merge` ticks move 4; mark #69 done by hand only if the tick leaves it open

## Validation

- [ ] Tests pass (CI's `R-CMD-check` on the pull request; nothing under `R/` or `tests/` moves)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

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
