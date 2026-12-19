# Progress — Backlog move 15: Latin-1 names in the history steps (#140)

## Session 2026-12-18

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `140-backlog-move-15-latin-1-names-in-the-his` off origin/main
- Scaffolded PWF baseline from issue #140 with the drafted phases
- Plan review ran before the baseline and was folded into `task_plan.md` (`review-plan.md`)
- Next: parked 2026-12-18; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#140 from its parked PWF baseline. Repo peek, branch `140-backlog-move-15-latin-1-names-in-the-his`,
parked 2026-12-18 by `/planning-init peek#140 park review`, branched from origin/main at 9b3d87d.
Run these in order, and stop at the first that fails; each failure means what it says:

cd <repo root> && git fetch -q origin
git worktree list | grep -F '[140-backlog-move-15-latin-1-names-in-the-his]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-140 140-backlog-move-15-latin-1-names-in-the-his and cd there
git checkout 140-backlog-move-15-latin-1-names-in-the-his   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 9b3d87d2d76874a3e46c2000daf70d1d107bb770 origin/main -- R/records-columns.R R/pk_records_check.R R/pk_history_build.R R/pk_effort_tally.R R/pk_history_units.R R/pk_history_times.R   # plan files that moved on main since the park
git diff --name-only 9b3d87d2d76874a3e46c2000daf70d1d107bb770 origin/main -- R/recovery.R tests/testthat/helper-records.R tests/testthat/test-pk_history_build.R tests/testthat/test-pk_effort_tally.R   # plan files that moved on main since the park
git diff --name-only 9b3d87d2d76874a3e46c2000daf70d1d107bb770 origin/main -- tests/testthat/test-pk_records_check.R tests/testthat/test-pk_history_units.R tests/testthat/test-pk_history_times.R   # plan files that moved on main since the park
git diff --name-only 9b3d87d2d76874a3e46c2000daf70d1d107bb770 origin/main -- tests/testthat/test-recovery-bundle.R data-raw/recovery_mutate.R data-raw/public_scan.py NEWS.md research/lessons.md   # plan files that moved on main since the park
git diff --name-only 9b3d87d2d76874a3e46c2000daf70d1d107bb770 origin/main -- research/records.md research/recovery.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-140.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/140 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-18 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-18 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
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
hand. After /gh-pr-push, check the PR body says Closes #140 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:140-backlog-move-15-latin-1-names-in-the-his&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/peek/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/peek/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/peek/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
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

## Session 2026-12-19

- Resumed in a worktree; merged `origin/main` (only `planning/backlog.md` and `research/lessons.md`
  had moved, so the plan stood); the issue's gate question needed no owner answer
- Phase 1 `49eaf58`: tests, red on `main` for the named causes (a Latin-1 label error; two-spelling
  `NA`, 20 rows, 4 weekly rows, a missing refusal; an unused `native_latin1` argument)
- Phase 2 `fb79296`: `history_order()` reads a number from ASCII labels only; `text_order()` takes
  `native_latin1`
- Phase 3 `54b51d6`: `records_key()` and `records_text()`; every step keys by place
- Phase 4: 5 rows re-anchored and 15 added; 25 of 25 noticed (`data-raw/logs/recovery_run/20261219_i140_*`),
  and all 822 rows' sources still found exactly once; NEWS and three lessons
- Next: the whole suite, `/code-check branch`, `/planning-archive`, `/gh-pr-push`
