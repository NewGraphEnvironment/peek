# Progress — Read richness and sample coverage against Statistical Rethinking and BDA3 (#80)

## Session 2026-12-31

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `80-read-richness-and-sample-coverage-agains` off origin/main
- Scaffolded PWF baseline from issue #80 with the drafted phases
- Next: parked 2026-12-31; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#80 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `80-read-richness-and-sample-coverage-agains`,
parked 2026-12-31 by `/planning-init peek#80 park review`, branched from origin/main at d7df1aa.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[80-read-richness-and-sample-coverage-agains]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-80 80-read-richness-and-sample-coverage-agains and cd there
git checkout 80-read-richness-and-sample-coverage-agains   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- data-raw/bayesian_alignment_check.R data-raw/bayesian_alignment_check-model.R data-raw/bayesian_alignment_mutate.py   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- data-raw/bayesian_alignment_fixture.R data-raw/pages_read.R data-raw/public_scan.py data-raw/recovery_run.R   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- data-raw/richness_range.R data-raw/richness_units.R data-raw/logs/bayesian_alignment/README.md   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- research/bayesian_alignment.md research/bayesian_alignment_overlap.md research/bayesian_alignment_removal.md   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- research/bayesian_alignment_multiscale.md research/recovery.md research/recovery.csv research/recovery_flags.csv   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- research/recovery_range.csv research/recovery_range_theirs.csv research/README.md research/references.md   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- research/references.csv research/references_sources.csv research/records.md research/lessons.md research/lessons_results.md   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- CLAUDE.md README.md R/pk_fit_richness.R R/pk_sim_richness.R R/recovery-richness.R R/pk_diag_convergence.R   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- R/pk_diag_boundary.R R/pk_diag_gof.R R/pk_diag_sample.R R/fit-object.R R/recovery.R R/utils.R vignettes/richness.Rmd   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- inst/vignette-data/units_richness.rds tests/testthat/helper-recovery.R tests/testthat/test-recovery-richness.R   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- tests/testthat/test-pk_fit_richness.R tests/testthat/test-recovery-bundle.R tests/testthat/test-references.R   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- planning/archive/2026-12-issue-56-overlap-against-the-two-books/enumeration/constants_anchored.R   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- planning/archive/2026-12-issue-56-overlap-against-the-two-books/enumeration/enumeration_write.py   # plan files that moved on main since the park
git diff --name-only d7df1aab755f75989d14187061eebc1d121e8a60 origin/main -- planning/archive/2026-12-issue-56-overlap-against-the-two-books/enumeration/sentences_list.py   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-80.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/80 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-31 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-31 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #80 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:80-read-richness-and-sample-coverage-agains&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:80-read-richness-and-sample-coverage-agains&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:80-read-richness-and-sample-coverage-agains&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/peek/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/peek/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/peek/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2027-01-01 (UTC), on the M4 Max

- Resumed from the parked baseline: `origin/main` had not moved, the issue holds no answer and
  the plan no open decision, so the plan stands as parked
- Phase 1: the four current models PASS at the baseline, the planted defects at the baseline
  are 131 runs, 125 defects and 68 of 70 seen red, and the check on richness with an empty
  entry and a stub file fails on the 23 lines predicted, with 17 settings
- Phase 2: both books searched by page for sixteen word families, each page a row will cite
  read on its text, the pattern's 58 rows sorted (12 made again here, 15 shared and read on a
  fit, 4 shared with nothing to read, 27 with nothing to hold), the order of #14's commits
  read, and the fit, the simulator and the shared bar run on the cases the rows name. Two
  things the plan had wrong: a row has one file, so the logged run's lines go on the pattern's
  `recovery_logged`; and the first rule for a standard design was replaced after the
  prototype's fits, not before any fit
- Phase 3: three issues filed (#187 should change, #188 and #189 questions); the pattern file
  gained two rows for what richness put into shared code and three rows a sentence;
  `research/bayesian_alignment_richness.md` written, 36 rows, with its entry; the two range
  files shown red and kept; the constants' lines 23 of 24 cited; the check passes on each of
  the five models, richness with 17 settings
- Phase 4: the planted defects from the tree as committed at `0407938`: 134 runs, 127 defects
  each failing as expected, 68 of the check's 70 failures seen red, as written before the run
- Phase 5, first box done early, at a capture pass after the session's context was summarised:
  #185's body gained seven lessons of this read under a heading of its own (items 8 to 14);
  `research/lessons.md` is not edited. What the summary carried and no file held is in
  `findings.md` under "Carried from the session's summary"
- Phase 5: the research index and `CLAUDE.md` name the fifth read; no other copy of a changed
  count; no new lint
- Phase 6, in flight (2027-01-01 UTC). Done: `origin/main` has not moved (`d7df1aa`); the
  branch touches nothing under `R/`, `tests/`, `vignettes/`, `inst/`, `man/` (the plan's
  `git diff --stat`, 0 lines); the public scan of the committed tree adds nothing to main's
  rows; four review rounds by five readers, each in a clone named `peek`:
  - round 1 (`review-round1.md`, 10 findings) and 1b (`review-round1b.md`, 3), fixed at `f6f42de`
  - round 2 (`review-round2.md`, 4, two inside round 1's fixes), fixed at `c88eb14`
  - round 3, the enumeration round (`review-round3.md`, 12, with the mechanism), fixed at
    `4e16a37`; the list `review-enumeration.md` (191 units) at `2b52f48`
  - round 4 (`review-round4.md`, 9 findings, none a bug), **not yet fixed**
  What each round found and how it was fixed is in `findings.md`, "Phase 6, round N".
  #187's body gained the help's two other sentences (round 3); #185's body has this read's
  lessons 8 to 14.

  **Left to do, in order:**
  1. Fix round 4's nine findings, each reproduced first and written from the thing
     (`review-round4.md` has the commands): (1) row `wrapped_package`, the section sentence and
     two entries: the second form of coverage in the tests is iNEXT's arrangement, with no row
     of `research/references.csv`, so "both forms of coverage from the papers" is one form, and
     "their variance" must not reach coverage; (2) row `interval_none_added`: cut "and not
     otherwise" (found short twice: cut, do not reword); (3) "between Chao's (1987) by the
     units' factor and by its square" rests on a test comment: rest it on the test's assertion
     line and say the paper's variance is not a row of the references file, or cut the
     attribution; (4) #187's new section: the article has the unqualified form too
     (`vignettes/richness.Rmd` near lines 295, 308, 698), and "the width grows" is not general:
     edit the body; (5) copies of the two interval sentences and of the variance sentence in
     files this branch does not change (`research/recovery.md`, `CLAUDE.md` lines 26 to 27,
     `data-raw/richness_range.R`, the tests' header comment): record them in #187's body and
     in `findings.md`, change none outside this branch's scope except `CLAUDE.md` if it is
     this branch's own sentence; (6) the list's head says more than the script does: narrow
     the head to what is held, take "computed here ... held to these words" off units whose
     words nothing holds, and make the four entries carry what their units say; (7) `prov()`:
     a page in `AGAIN` must be credited only at the round its read is recorded for, and the
     clause must be the whole sentence up to the citation; (8) the summary's "19 phrases":
     count the sorting's phrases apart, and hold the overlap entry's 11 names to be pattern
     rows; (9) `findings.md` round 3: "(7)" over eight items.
  2. Commit as `Code-check round 4 fixes (#80)`, set the list's next round commit, rewrite the
     list (`BASE` defaults to the merge-base with `origin/main` here), commit, run the
     round-file scan on each commit that carries a round file. Round 4's findings are inside
     round 3's fixes, so the loop ends on the list and not on a clean round; units written in
     round 4's fixes are marked as read by no one and rest on their entries (as #56's did).
     Keep `research/bayesian_alignment_richness.md` at or under 3,000 prose words (it is at
     3,000) and the check passing on all five models.
  3. `/code-check` step 4b's verdict block: ENDED=enumeration, ROUNDS=4, INSIDE=yes, ESET="the
     191 units the branch wrote in the research files, the research index and CLAUDE.md, each
     with what it rests on". Never by hand.
  4. Logs: the full check (`Rscript data-raw/bayesian_alignment_check.R`, five models) and the
     planted defects (`python3 data-raw/bayesian_alignment_mutate.py`), each from the tree as
     committed, under `data-raw/logs/bayesian_alignment/20270101_i80_*` (the runner's pins for
     richness are `n_quotes` 5 and `n_pages` 77; expected 134 runs, 127 defects, 68 of 70).
  5. Add to #185's body the lessons of the review (a fix is written from the thing and a clause
     found short twice is cut; a row on what the help says is written from the help's lines;
     the list credits a page from a recorded read, never from the unit's round; a count in
     words needs a held phrase; the sorting is typed where a script can count it).
  6. `/planning-archive` (README with Measurement and Evidence: a draft is in the session's
     scratchpad and can be rebuilt from `findings.md`), the public scan again on the tree with
     the archive (terms rebuilt outside the repository), then `/gh-pr-push` (`Fixes #80`,
     `Bump: none`; say what the read filed: #187, #188, #189; which edits follow from the check;
     why `research/lessons.md` did not change; the review's spend: five readers, 38 findings),
     then the resume instruction's checks: `Closes #80` in the body, `mergeable_state`, CI.
     The merge stays with the owner.
- Phase 6, round 4 fixed (2027-01-01 UTC): `117f273` (the nine findings), the list rebuilt at
  `dae1a92` (191 units; three written in round 4's fixes and read by no one). Steps 1, 2 and 5
  of the list above are done; #185's body has lessons 8 to 20 and #187's the help's sentences
  and their copies. Left: steps 3 (the verdict block), 4 (the two logs), 6 (archive, scan, PR).
  For the pull request's account, decided and not filed: the flags inside the standard range
  are not held to the pattern's 0.05; a fit whose interval is the normal one no paper gives
  gets no issue of its own; that any model's logged run reads iNEXT's version is said on the
  pattern's `recovery_logged`; #14's closed body keeps #18's sentence that counting species
  never seen is outside both books, with `research/references.md` and the pattern file saying
  where the books have it; BDA3 pp. 227 to 228 is one more passage of the kind the file lists
  and is not cited.
- Phase 6 done but for the archive and the pull request (2027-01-01 UTC). `origin/main` had
  moved (a reader for PCR replicates and a release): merged in at `b2ab003` with no conflict,
  no cited line moved, and the check passes on the merged tree. The list names its new base
  (`385b0b8`, the same 191 units). The full check (five models, PASS) and the planted defects
  (134 runs, 127 of 127 as expected, 68 of 70 failures seen red) were run from the merged tree
  as committed and logged (`c52d21d`, `8e3b830`); each log's md5 lines are the committed
  files'. The verdict was written by `/code-check` step 4b's block: ended by enumeration, 4
  rounds, reviewed at `8e3b830`. The public scan of the committed tree adds no row to main's.
