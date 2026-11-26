# Progress — Backlog move 4: The models against the two books (#69)

## Session 2026-11-25

- Plan-mode exploration — phases approved by user, with two gate questions answered: #64 and
  #39 here and the rest split; one file per model
- Created branch `69-backlog-move-4-the-models-against-the-tw` off origin/main
- Scaffolded PWF baseline from issue #69 with approved phases

## Phase 0, 2026-11-25

- Completed: the richness review filed as #80 from the plan's draft and attached to the
  `track:detection` umbrella (#9) after #56; #69's body edited (scope, `## Decisions`, its member
  table cut to #39 and #64, which is what `members_check.sh --list` now reads); a `## Decisions`
  entry for the layout written into #64, #39, #52 and #56, and each of the three reads' "If we do
  it" now names its own file; `planning/backlog.md` records the split.
- Corrected from the plan: the draft's "3 defaults, 3 elements, 7 check names" became "every
  default, each element, the name of each check" before #80 was filed, since the check also asks
  for the settings every model shares and `any` is no check (`findings.md`, "Measured for the
  plan"). And the plan said the split is recorded "in move 4's carry line only": that left #52
  and #56 named in the Order table's batch cell and in section 4's text, so
  `backlog_moves.sh unplaced` read only #80 as unplaced. The batch cell, the Moves row's count
  and section 4's text were changed too; it now reads #52, #56 and #80 as unplaced, and `list`
  and `lanes` still parse.
- Plan review: spawned in the background at 15:17 UTC, a Plan agent, read-only; not waited on.
- Commits: this one.
- Next: Phase 1, the consolidation of `research/bayesian_alignment.md` (#64).

## Phase 1, 2026-11-25

- Completed: `research/bayesian_alignment.md` consolidated by a rule committed before the edit
  (`3d1e699`): 6,955 prose words to 4,588, 53 rows with the same verdicts, 27 quotes to 25, 124
  page citations to 119, no `file:line` left in the prose. The starting list is in #18's
  archive; "The models" replaces the four paragraphs written before the models were built. The
  check lost its starting-list guard, with the fixture's rows and the planted case.
- Measured: the check PASS at `908292c` and the planted defects 103 of 103 at the commit after
  it, each from a tree as committed (`data-raw/logs/bayesian_alignment/20261125_i69_*`); the
  check takes 8 seconds and the planted defects 2 minutes 45 seconds on the M1 Max.
- The gate's estimate of 3,200 to 3,500 words was low: the principles and their quotes are
  1,433 words kept whole, and the file is still above the research check's line of 3,000.
- Plan review: returned during this phase, no blocker; `review-plan.md` has each finding with
  its verdict, and Phase 2's boxes were rewritten for it (`908292c`). #68, #69 and #39 carry
  what it decided. #14's owed box for the richness issue is ticked in its body (#80).
- Commits: `3d1e699`, `77ffdd3`, `908292c`, the check's log, and this one.

## Phase 2, 2026-11-25

- Completed: the check is two files. `data-raw/bayesian_alignment_check.R` holds each model's
  settings as one entry of `reviews` and the loop; `data-raw/bayesian_alignment_check-model.R`
  is the check of one model's file, moved as text. The pinned counts are held for any file;
  `MD=` needs the one model it stands in for; a run of fewer models writes no log.
- Measured: occupancy's output equal to Phase 1's log from the first quote to PASS; the
  planted defects 105 of 105, the numbers stated before the run, and 14 lines of its log
  different from Phase 1's, each one stated before the run.
- Two wrong turns, both in `findings.md`: the split dropped the line that reads the file (87
  failures on the first run), and a line printed after the verdict failed all 105 planted
  cases. And `diff` is a function in this shell: `/usr/bin/diff` from here on.
- Left for Phase 3, with their planted cases: a setting owned by a pattern row, and the ids a
  model's file reuses from the pattern.
- Commits: `02c2f09`, `b6708e4` and its neighbours, the two logs, and this one.

## Phase 3, 2026-11-25

- Completed: `research/bayesian_alignment_multiscale.md`, 37 rows (26 under a pattern's name,
  11 its own), four new quotes, 57 page citations, 1,999 prose words; `multiscale` is the
  check's second model, with 29 settings, 18 owned by its own rows and 11 by the pattern's; the
  two guards Phase 2 left (a setting owned by a pattern row; the names a file takes from the
  pattern) are in the body with their planted cases.
- Verdicts: aligned 22, differs 7, differs by design 3, no bearing 2, outside the books 2,
  should change 1 (`standard_rule`, #49, open before the read). Filed: #81, whether a second
  goodness-of-fit statistic is wanted, since the one there is cannot see theta that differs
  among sites.
- Measured: the check PASS on both models; the planted defects 113 of 113, 65 failures, 63
  seen red, 2 excused, as stated before the run; every earlier case's lines unchanged.
- Not as the plan asked: the books were searched on six topics before the starting list was
  written, and by the PDFs' own text, the store being searched once (`findings.md` says which
  pages that gave, and that no row came from them). And the
  plan's "a run of fewer models writes no log" and the two `MD=` refusals are shown by hand,
  not by planted cases.
- In step: the pattern file's "The models", `research/README.md`, `CLAUDE.md`, the check's
  header, the logs' README.

## Phase 4, 2026-11-25

- Completed: `/code-check branch`, six rounds (16:17 to 18:29 UTC), each round's reviewers in
  clones; findings 17, 13, 6, 6, 3 and 6, every one read against what it names and fixed.
  Rounds 1 and 2 had a reviewer of the scripts and a reader of the files; rounds 3 to 6 one
  reviewer each.
- The scripts: three guards that failed toward pass, each with a planted case now (a tripwire
  that reached only the pattern's files; an entry no run read; a tripwire's words written
  twice). 116 planted defects, 68 failures the check can report, 66 seen red, 2 excused.
- The files: about twenty sentences cut back to what was measured or read; four facts written
  back into rows of the pattern file; and two rows' sentences on what the books lack deleted
  after their rewordings were each found short of a page again. #83 lists the passages and
  asks the owner both verdicts.
- The loop was stopped by decision, not by a clean round. `review-enumeration.md` lists every
  sentence the branch wrote or changed, 250, with what each rests on; round 4 ran all 241
  then in it, and rounds 5 and 6 what changed after. Round 6 found nothing untrue of the code,
  the books or the measurements. `review-verdict.md` records the stop.
- Nine agents: the plan review and eight reviewers, past the working bound of about five.
- Final: the check PASS on both models at `a116249`, each log's md5 equal to its file's; the
  planted defects at the commit after; no lint the scripts did not have on `origin/main`
  (none on either); no file under `R/` or `tests/` in the diff; `origin/main` unmoved.
- Filed in this work: #80 (richness's read), #81 (a second goodness-of-fit statistic for
  multi-scale), #83 (two verdicts of the pattern file).
- Next: `/planning-archive`, then `/gh-pr-push`.

## After the archive: `main` merged in, 2026-11-26
- `/gh-pr-merge` found `main` 58 commits ahead: move 3 (#68) and the Wildlife Insights reader
  had merged. The check owed between moves 3 and 4 fell to this branch.
- Completed: the merge (`d13a1fa`); the multi-scale rows read again (`7bd0a00`); a planted
  case repointed (`7661ed5`); one reviewer's four findings fixed; the logs of 2026-11-26.
- The archive README, "After `main` merged", has what changed in the file and why.
