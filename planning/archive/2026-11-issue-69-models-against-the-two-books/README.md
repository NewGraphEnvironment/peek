# Backlog move 4: the models against the two books (#69, carrying #64 and #39)

## Outcome

`research/bayesian_alignment.md`, the read of peek's pattern against *Statistical Rethinking*
and *Bayesian Data Analysis*, was consolidated by a rule written before the edit (a fact is
said once: what the code does, and its line, in the row the check holds; the principle, its
quotes and the reading across rows in the prose), and multi-scale occupancy was read against
the same two books in a file of its own, `research/bayesian_alignment_multiscale.md`. The
check that holds such a file to its books and to the code became two files, each model's
settings and a loop (`data-raw/bayesian_alignment_check.R`) and the check of one model's file
(`data-raw/bayesian_alignment_check-model.R`), and reads both models. At the gate the owner
split the move: #64 and #39 here, and #52, #56 and #80 (richness, filed here) each their own
pull request; and chose a file per model over sections of one. No file under `R/` or `tests/`
changed.

What the multi-scale read found: what is new in kind stands (a likelihood on the log scale, a
gradient written out, BFGS, both unseen states given back). The goodness-of-fit statistic
differs as occupancy's does, and more sharply, since it cannot see theta that differs among
sites and BDA3 has that case exactly (#81 asks whether a second statistic is wanted). One row
should change, and its issue was already open (#49, the rule's floor on site detection).

What was learned is mostly about the review. Six rounds, none clean. The mechanism, in round
3's words: a statement written from another statement of the fact, and not from the thing it
is about. It showed as sentences that count or quantify, as attributions to a book or a help
page that was not opened for that sentence, and in the scripts as one fact written twice with
nothing holding the copies equal. Three things each cost a round and are worth keeping:

- **A sentence found short of a page again after its rewording is cut, not reworded a third
  time.** Two rows' sentences on what the books lack went that way, and the passages are
  listed once, in #83, each quotation found on its page by a script.
- **An enumeration whose candidate set is a list of words is an instance of what it lists.**
  The first set kept 12 of the 14 sentences already found; the one that held was every
  sentence, no filter. And a negative about a book ("neither book ...") is searched by a word
  family over the whole text, not by a phrase: three phrases missed a page one word finds.
- **The account of a review is written from `git log` and the round files.** Round 6's
  findings were all in the notes' own counts of what earlier rounds had done.

## Measurement

- **The consolidation.** 6,955 prose words to 4,660 by `research_check.sh`, still above its
  line of 3,000 (the gate's estimate was 3,200 to 3,500; the eleven principles with their
  quotes are 1,433 words kept whole). 53 rows with the same verdicts (aligned 31, differs 9,
  differs by design 4, no bearing 3, outside the books 6), 27 quotes to 25, 124 page citations
  to 118, the same 15 and 24 pages. 41 `file:line` citations in the prose, which no check
  held and fourteen of which had gone stale, to none. Eight rows gained a fact that only a
  deleted sentence had held.
- **The multi-scale file.** 37 rows: 26 the pattern's choices made again in this model's code,
  11 its own; aligned 22, differs 7, differs by design 3, no bearing 2, outside the books 2,
  should change 1. Four quotes, 57 page citations over 13 pages of Rethinking and 15 of BDA3,
  2,128 prose words (the gate's estimate was 1,000 to 1,500). 29 settings asked of the
  package: 18 made in the model's own files and owned by its rows, 11 made in files every
  model shares and owned by the pattern's rows.
- **The check.** PASS on both models in about 10 seconds. Its planted defects: 103 of 103
  after the consolidation, 105 after the split (14 lines of the log different from before,
  each stated before the run), 113 with the second model, 116 of 116 at the end, with 68
  failures the check can report, 66 seen red and 2 excused, in about 3 minutes 20 seconds on
  the M1 Max. Each count was written down before its run.
- **The review.** Nine agents: a plan review (no blocker; ten gaps, most in the check's
  design) and eight reviewers over six rounds, with 17, 13, 6, 6, 3 and 6 findings, each read
  against what it names and fixed. Three guards in the scripts failed toward pass and have a
  planted case now. Round 4 ran all 241 entries of the enumeration: 234 held.
  `review-enumeration.md` has every sentence the branch wrote or changed (250), with what each
  rests on, and says how the loop ended: by decision after round 6, which found nothing untrue
  of the code, the books or the measurements.

Wrong turns, kept:

- **The split dropped the line that reads the file**, and an entry's `md` took the name the
  body uses for the file's lines: 87 failures on the first run, which the check's own counts
  caught.
- **A line printed after the verdict failed all 105 planted cases**, the clean fixture's
  among them: the runner reads the last line as the verdict.
- **`diff` is a shell function here** and printed a coloured `git diff`: two comparisons were
  made again with `/usr/bin/diff`. And a scratch script named `enum.py` would not start,
  shadowing the standard library's.
- **The logs were committed, and then the file they name was edited**, so a log named a file
  one commit old while the notes said the logs were of the final files. Both reviewers of
  round 1 found it. The logs are written last.
- **"Sets it aside" was put into a row from deleted prose without opening the page**, which
  does not say it; round 2 opened the page.
- **A universal negative survived two rounds on a search of three phrases** ("numbers neither
  book sets"; BDA3 p. 465 sets a tolerance).
- **The plan asked for each passage to be found in knowledge's `statistics` store.** The store
  was searched once and gives no page; the passages were found in the PDFs' own text by page.
  Four places in the notes said otherwise until round 1 read them side by side.
- **The gate's two word estimates were both low**, and the plan's "25 settings" for
  multi-scale was 29: the check also asks for the settings every model shares.

## After `main` merged (2026-11-26)

Move 3 (#68, pull request #87) merged while this pull request waited, so the alignment check
owed between the two moves fell to this branch. `origin/main` was merged in (three conflicts:
the pattern file, the check script and `planning/backlog.md`). On the merged code the check
passed on the pattern file once the 23 citation cells `main` had renumbered were carried in
by row id, and reported 36 problems on the multi-scale file.

- 32 rows had only moved and were given their lines again.
- Read again against the new code and `research/recovery.md`: the call that makes the
  search, the two starts (`multiscale_keep()`), the covariance (carried back from the columns
  searched), and the rule, whose floor on site detection #49 put at 0.96. `standard_rule`
  stays `should change`, now under #88: at the floor the rule still admits a survey measured
  to miss and turns away one measured to meet.
- Two rows are new: `search_form`, the search on an orthogonal form of each design (#40),
  against Rethinking ch. 4, p. 111 and BDA3 ch. 14, p. 356, each read on its page; and
  `long_weak_case`, the design the new floor made a hard case.
- Two rows left the file, `offset_refused` and `no_pooling`: since #44 the refusal is one
  helper in `R/utils.R`, a file every model shares, so the pattern's rows read it.
- The file is 37 rows still, 24 under the pattern's names and 13 its own: aligned 24, differs
  5, differs by design 3, no bearing 2, outside the books 2, should change 1; 59 page
  citations, and no number outside the recovery CSVs. The numbers under Measurement, above,
  are the first read's.
- One reader of the re-read, in a clone (`review-reread.md`): four findings, none in a new
  row's facts, each fixed. One sentence still said the whole rule was written before any
  result; one said this model changes nothing in the shared checks, where the Hessian the
  convergence check reads is now the search's; two quantifiers in the note on the re-read
  itself; and a lead-in that had BDA3's page say more than it does. That is ten agents for
  this issue.
- One planted case named a row the re-read removed and was pointed at another. The check on
  both models and its planted defects, 116 of 116, were run again from a tree as committed
  (`data-raw/logs/bayesian_alignment/20261126_i69_*`).
- `review-verdict.md` is the branch review's, of the tree before `main` was merged.

## Evidence

- `data-raw/logs/bayesian_alignment/20261125_i69_*`: the check on both models at `a116249`
  and its planted defects at the commit after, each from a tree as committed; `git log
  --follow` on each has the earlier runs of the day.
- `data-raw/logs/bayesian_alignment/20261126_i69_*`: the same two runs on the code `main`
  brought in, after the multi-scale rows were read again.
- In this directory: `review-plan.md`; `review-round1.md` to `review-round6.md`, with `1b` and
  `2b` for the second reviewer of those rounds; `review-enumeration.md` and the two scripts
  under `enumeration/` that make its table; `review-verdict.md`; and `findings.md`, which has
  each phase's counts and what each round found.

The verdict layer is the two research files and `research/README.md`'s rows for them.

## Owed

- The next `/backlog-sweep` places #52, #56 and the richness issue: this plan leaves
  them unplaced by the backlog's own rule
- `/gh-pr-merge` ticks move 4; mark #69 done by hand only if the tick leaves it open
- The bodies of #11, #12, #13 and #14 each send a reader to the section "What this means
  for each model", which is gone once this merges: a word in each lead-in, that the
  paragraph below it is the section as it stood (review, round 1)
- `CLAUDE.md` dates #21's answer 2026-11-20 and the pattern file 2026-11-18, both from
  before this branch: read which is meant and make them agree
- #83, the two verdicts the review found pages against: the owner's, and one short pull
  request once answered
- `research/recovery.md` still says of a rule that stops after a batch that "the check
  fails its sound surveys", the sentence round 3 cut back in the new file to the 20
  surveys measured; it is not in this branch's diff (round 5)
- `CLAUDE.md`, "What peek#69 added": the three lessons under Outcome, written after the merge
  as #63's were
- Whether a seventh reader of the review's own account is wanted is the owner's; the pull
  request asks

Closed by: the pull request for branch `69-backlog-move-4-the-models-against-the-tw`, which
fixes #64 and #39 and carries move 4 (#69).
