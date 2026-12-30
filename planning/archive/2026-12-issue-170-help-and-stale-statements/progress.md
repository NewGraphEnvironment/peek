# Progress — Backlog move 20: what the help, an article and the notes say that no longer holds (#170)

## Session 2026-12-29

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `170-backlog-move-20-what-the-help-an-article` off origin/main
- Scaffolded PWF baseline from issue #170 with the drafted phases
- Next: parked 2026-12-29; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#170 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `170-backlog-move-20-what-the-help-an-article`,
parked 2026-12-29 by `/planning-init peek#170 park review`, branched from origin/main at 3e5b871.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[170-backlog-move-20-what-the-help-an-article]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-170 170-backlog-move-20-what-the-help-an-article and cd there
git checkout 170-backlog-move-20-what-the-help-an-article   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- R/pk_diag_gof.R R/pk_fit_occupancy.R R/pk_fit_multiscale.R R/pk_fit_removal.R R/recovery.R man/pk_diag_gof.Rd   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- man/pk_fit_occupancy.Rd man/pk_fit_multiscale.Rd tests/testthat/test-pk_fit_occupancy.R   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- tests/testthat/test-pk_fit_multiscale.R tests/testthat/test-recovery-bundle.R tests/testthat/test-references.R   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- data-raw/recovery_mutate.R data-raw/bayesian_alignment_check.R data-raw/bayesian_alignment_check-model.R   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- data-raw/public_scan.py data-raw/logs/recovery_run/README.md data-raw/logs/bayesian_alignment/README.md   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- research/bayesian_alignment.md research/bayesian_alignment_multiscale.md research/references.csv research/references.md   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- research/recovery.md research/boundary.md research/dependencies.md research/dependencies.csv research/lessons.md   # plan files that moved on main since the park
git diff --name-only 3e5b8716f1c4559d01da0bfa6408efef99a0a9a2 origin/main -- vignettes/removal.Rmd CLAUDE.md DESCRIPTION NAMESPACE NEWS.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-170.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the
conventions repo's planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/170 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-29 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-29 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #170 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:170-backlog-move-20-what-the-help-an-article&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:170-backlog-move-20-what-the-help-an-article&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:170-backlog-move-20-what-the-help-an-article&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-30

- Resumed: merged `origin/main` (#161, #162; no conflict). Of the plan's files, only `CLAUDE.md`, `DESCRIPTION`,
  `NAMESPACE`, `NEWS.md`, `research/lessons.md`, the run log's README, `data-raw/recovery_mutate.R` and the backlog
  moved, none in a passage the plan edits
- The owner answered all three open decisions with (a). #81 has no answer, so nothing for it
- Phase 1: the test and its row at `20d708f` (the row's text rewrapped and logged again at `a2d2cee`); the row noticed by the new expectation alone (1 of 51 red). A first run
  named `state-site-shifted` too, which the plan did not ask for and which runs occupancy's whole recovery file; it
  was stopped, and the planned row run alone in 40 s
- The five models' digests are unchanged and the alignment check passes for its three models with 43 lines renumbered
- Phase 2: the five statements reworded; none of the six strings is left outside `planning/`. In
  `research/boundary.md` two groups are still to be built (the three other sources' readers, #28, and the Bayesian
  checks); the rest are in `NAMESPACE`. The rendered removal article reads "since its ends are rounded out to whole fish"
- Phase 3: `origin/main` had not moved. Three review rounds, each clean. Round 2 noted that multi-scale's c-hat does the
  same with many replicates: reproduced, and one sentence added to `?pk_diag_gof`. The whole suite: 44 files, one process
  each and 8 at once, none failed (4 minutes 40 seconds on the M4 Max). Four skips: `goccu()` past 22 samples, and three
  that need a newer knowledge than the 0.19.0 installed; those two files run again on knowledge 0.24.1 in a private
  library, nothing skipped. Lint adds none to `main`'s count, `pkgdown::check_pkgdown()` finds no problem, and the public
  scan finds nothing on the branch that `main` does not hold once the Resume block's one phrase was reworded
- A fourth, short round read the alignment log and the planning files: clean. Verdict written: 4 rounds, clean, no round
  found a defect inside a fix
- Archived; next: the pull request
