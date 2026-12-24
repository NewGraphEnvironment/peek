# Progress — Backlog move 13: a history's calendar, on the cameras' clock (#130)

## Session 2026-12-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `130-backlog-move-13-a-history-s-calendar-on` off origin/main
- Scaffolded PWF baseline from issue #130 with the drafted phases
- Next: the plan gate passed; the build goes on in this session

### Resume

```
Continue peek#130 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `130-backlog-move-13-a-history-s-calendar-on`,
parked 2026-12-24 by `/planning-init peek#130 park review`, branched from origin/main at 2febeef.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[130-backlog-move-13-a-history-s-calendar-on]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-130 130-backlog-move-13-a-history-s-calendar-on and cd there
git checkout 130-backlog-move-13-a-history-s-calendar-on   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 2febeef20f297206f919e27dd0ac1abaed74f656 origin/main -- R/pk_history_build.R R/pk_effort_tally.R R/pk_history_units.R R/pk_history_times.R R/pk_records_wi.R R/records-wi.R   # plan files that moved on main since the park
git diff --name-only 2febeef20f297206f919e27dd0ac1abaed74f656 origin/main -- R/records-columns.R R/recovery.R tests/testthat/test-pk_history_build.R tests/testthat/test-pk_effort_tally.R   # plan files that moved on main since the park
git diff --name-only 2febeef20f297206f919e27dd0ac1abaed74f656 origin/main -- tests/testthat/test-pk_history_units.R tests/testthat/test-pk_records_wi.R tests/testthat/test-recovery-bundle.R   # plan files that moved on main since the park
git diff --name-only 2febeef20f297206f919e27dd0ac1abaed74f656 origin/main -- data-raw/history_units_measure.R data-raw/logs/history_units_measure data-raw/recovery_mutate.R research/records.md   # plan files that moved on main since the park
git diff --name-only 2febeef20f297206f919e27dd0ac1abaed74f656 origin/main -- research/lessons.md vignettes/wildlife-insights.Rmd vignettes/peek.Rmd _pkgdown.yml CLAUDE.md NEWS.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-130.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the conventions repo's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/130 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-24 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-24 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #130 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:130-backlog-move-13-a-history-s-calendar-on&state=open' --jq '.[0].number')" --jq .mergeable_state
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

built on 2026-12-24 by the plan session: PLAN-GATE pass 130-backlog-move-13-a-history-s-calendar-on base=main sha=2febeef20f297206f919e27dd0ac1abaed74f656 n=130

## Phase 1, 2026-12-24 (UTC)

- Completed: `records_clock()`, read by the history, the day and week tally and the cuts; the reader's range written once; help of four functions. Members #122, #123 and #125 free
- Tests: 12 new blocks, red on `main`'s code first; the four touched files 889 pass
- Next: Phase 2

## Phase 2, 2026-12-24 (UTC)

- Completed: `pk_history_build(from = )`; `history_periods()` and `history_out()`, the one place periods are cut and time out is counted
- Tests: 5 new blocks, red first. 210 results on tables with no offset (example records, example bundle, the two camera surveys; lengths 1 to a million days, shares 0 to 1, tallies, cuts) `identical()` to `main`'s
- Next: Phase 3

## Phase 3, 2026-12-24 (UTC)

- Completed: `pk_history_days()`, listed in `records_steps`, `CLAUDE.md`'s function list and the history's help; `check_pkgdown()` finds no problem. Members #122, #123 and #125 free
- Tests: 8 blocks, red first, 95 checks pass; the bundle tests still pass, so no model's digest moved
- Next: Phase 4

## Phase 4, 2026-12-24 (UTC)

- Completed: `data-raw/history_units_measure.R` measures three calendars and three fits; run on the three surveys side by side, inputs the same as #79's by sha256; `research/records.md` revised in place
- Evidence: `data-raw/logs/history_units_measure/20261224_i130_*`; every count is the prototype's
- Next: Phase 5

## Phase 5, 2026-12-24 (UTC)

- Completed: both articles, `NEWS.md`, 32 new mutation rows and 22 re-pointed, `research/lessons.md`; five review rounds, no defect in the code, nine findings in what the pages said of it. The claim that a site has one short visit at most was found short in three rounds and cut
- `main` had not moved, so there was nothing to merge
- Evidence: `data-raw/logs/recovery_run/20261224_i130_*`, 149 of 149 noticed. Whole suite 5,683 pass, 0 fail, 1 known skip; `R CMD check` one note (new submission); lint adds nothing; `check_pkgdown()` finds no problem
- Next: the pull request
