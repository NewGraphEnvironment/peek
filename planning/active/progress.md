# Progress — Backlog sweep 2026-12-27 (#167)

## Session 2026-12-27

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `167-backlog-sweep-2026-12-27` off origin/main
- Scaffolded PWF baseline from issue #167 with the drafted phases
- Next: parked 2026-12-27; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#167 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `167-backlog-sweep-2026-12-27`,
parked 2026-12-27 by `/planning-init peek#167 park review`, branched from origin/main at 89a39d5.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[167-backlog-sweep-2026-12-27]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-167 167-backlog-sweep-2026-12-27 and cd there
git checkout 167-backlog-sweep-2026-12-27   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 89a39d5f95b17b3057696ed5d097a3d3937cb317 origin/main -- planning/backlog.md planning/active/backlog_edits.py R/pk_diag_gof.R R/pk_fit_occupancy.R R/pk_fit_multiscale.R   # plan files that moved on main since the park
git diff --name-only 89a39d5f95b17b3057696ed5d097a3d3937cb317 origin/main -- R/pk_fit_removal.R R/recovery.R man/pk_diag_gof.Rd man/pk_fit_occupancy.Rd man/pk_fit_multiscale.Rd   # plan files that moved on main since the park
git diff --name-only 89a39d5f95b17b3057696ed5d097a3d3937cb317 origin/main -- tests/testthat/test-pk_fit_occupancy.R tests/testthat/test-pk_records_check.R data-raw/recovery_mutate.R   # plan files that moved on main since the park
git diff --name-only 89a39d5f95b17b3057696ed5d097a3d3937cb317 origin/main -- data-raw/logs/history_units_measure/README.md research/bayesian_alignment.md research/bayesian_alignment_multiscale.md   # plan files that moved on main since the park
git diff --name-only 89a39d5f95b17b3057696ed5d097a3d3937cb317 origin/main -- research/references.csv research/references.md research/lessons.md research/records.md research/recovery.md   # plan files that moved on main since the park
git diff --name-only 89a39d5f95b17b3057696ed5d097a3d3937cb317 origin/main -- research/boundary.md research/dependencies.md research/README.md vignettes/removal.Rmd DESCRIPTION CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-167.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the
conventions repo's conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/167 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-27 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-27 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #167 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:167-backlog-sweep-2026-12-27&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:167-backlog-sweep-2026-12-27&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:167-backlog-sweep-2026-12-27&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-29

- Resumed at the parked commit 0ed8f40; merged `origin/main`. Of the plan's files only `CLAUDE.md` had
  moved, in its synced conventions, and the sentence batch 25 names still stands. No open decision.
- The go's re-read: 26 of 26 frozen issues open, none new. #161 was edited, with the owner's answers to
  its own plan's three questions; nothing here rests on them.
- The pass written from the parked edit script; every frozen issue placed. No section per
  move was added to a file several moves edit: moves 18 and 19 are held, so only move 20 would have had
  one. `NEWS.md` and the README of `data-raw/logs/recovery_run/` take each move's lines in one place, so
  each of moves 18, 19 and 20 to merge puts the next in conflict there, for its own session to resolve.
- Move 20's umbrella filed as #170; the bodies of #166, #132 and #65 edited as the plan has them. Every
  open move ticks on a copy, the lanes print the six clashes, the scan is clean.
- `/code-check branch`, rounds 1 to 3: two findings each, all fixed. The first: another repo's issue had
  closed since the park. The second: #97's line pointed at finished work, and #65's open choice was
  called settled. The third: batch 26 was said to hold files every branch adds to, and the sentence
  round 2 reworded was wrong again, so it was cut and #29's body given its order. A defect inside a fix, so
  round 4 is an enumeration.
- Round 4 walked every sentence of the pass, 372 of them split by script, in two halves: six false. Four in
  the planning files, corrected; batch 26's reason, wrong a second time, cut; #170's opening, given #145's
  condition. GitHub's hourly limit was nearly spent, so the round read saved copies.
- Round 5 read the 24 sentences those fixes changed: two false. One said the live re-read had been made
  before it was; the other, a list already corrected once, was cut to the fact the plan rests on.
- The live re-read ran on 2026-12-29 at 17:13Z, after the limit's reset: nothing new, no change of claim,
  and every frozen issue placed.
