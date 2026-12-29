# Progress — Read several taxa as one species: should the history builder pool them? (#161)

## Session 2026-12-27

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `161-read-several-taxa-as-one-species-should` off origin/main
- Scaffolded PWF baseline from issue #161 with the drafted phases
- Next: parked 2026-12-27; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#161 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `161-read-several-taxa-as-one-species-should`,
parked 2026-12-27 by `/planning-init peek#161 park review`, branched from origin/main at d339964.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[161-read-several-taxa-as-one-species-should]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-161 161-read-several-taxa-as-one-species-should and cd there
git checkout 161-read-several-taxa-as-one-species-should   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- R/pk_records_pool.R R/records-columns.R R/pk_history_build.R R/pk_history_matrix.R R/pk_records_fdis.R R/pk_records_check.R   # plan files that moved on main since the park
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- R/pk_history_units.R R/pk_history_times.R R/pk_events_group.R NAMESPACE man/pk_records_pool.Rd man/pk_history_build.Rd   # plan files that moved on main since the park
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- man/pk_history_matrix.Rd man/pk_records_fdis.Rd _pkgdown.yml tests/testthat/test-pk_records_pool.R   # plan files that moved on main since the park
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- tests/testthat/test-pk_history_build.R tests/testthat/test-pk_history_matrix.R tests/testthat/test-pk_history_units.R   # plan files that moved on main since the park
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- tests/testthat/test-pk_records_fdis.R tests/testthat/test-recovery-bundle.R tests/testthat/helper-records.R   # plan files that moved on main since the park
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- research/records.md research/lessons.md CLAUDE.md NEWS.md data-raw/recovery_mutate.R data-raw/logs/recovery_run/README.md   # plan files that moved on main since the park
git diff --name-only d3399643aa8e6e4104d065193d2c2d3ce96e9a74 origin/main -- data-raw/bayesian_alignment_check.R planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-161.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/161 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #161 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:161-read-several-taxa-as-one-species-should&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:161-read-several-taxa-as-one-species-should&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:161-read-several-taxa-as-one-species-should&state=open' --jq '.[0].number')" --jq .mergeable_state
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

- Resumed. `main` had moved by #151 (merged) and a pre-commit hook; merged at `ca83aab`, no conflict. None of
  the files Phase 1 edits moved. For Phase 2: `tests_start()` now runs each mutation row's tests serially, and
  occupancy, multi-scale and overlap have `-hard` test files; both stand as the plan has them.
- The owner answered all three questions (a): recorded in `task_plan.md`.
- Phase 1: the tests were red without the function (16 of 16 tests), green with it. #161's example, each state by hand,
  30 drawn tables by six kinds of visit, 40 drawn for the matrix. The example camera bundle pooled two species: the
  weekly history equals the two put together. 100,000 rows of three names: 1.2 s of processor time.
- knowledge 0.23.7 is in a private library for this branch's runs (`R_LIBS`); other sessions were using the shared one,
  which still holds 0.19.0.
- `/code-check branch` round 1 (`db0d02e`): 7 findings, all fixed; three mutation rows went unnoticed, one of which
  planted no defect and was removed. Round 2 (`76241a9`): 3 findings, all fixed, one a crash on a column that is an
  array of one dimension.
- 159 mutation rows on the five files touched: all noticed. The alignment check: PASS.
- At `76241a9`: the whole suite, 713 tests, 0 failed, 1 skipped (a run of `goccu()` too large for unmarked, as on
  `main`), in 7 minutes 35 seconds at 4 test processes; `R CMD check` without its tests, examples included: OK.
- Round 3: 2 findings, both of wording, one inside round 1's rewording of the help on renaming. That sentence is cut,
  not reworded again. A defect inside a fix means the review ends by an enumeration: round 4 checks every sentence.
- Round 4, the enumeration: 531 sentences the branch wrote or changed, each with a verdict; 357 true, 8 false, 166 not
  a claim. Three findings, all of wording, none inside an earlier fix, all fixed. The pool's answers held in 1,800 more
  pools drawn from every mix of states.
