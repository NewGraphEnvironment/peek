# Progress — Backlog move 12: text keys before a radix sort (#129)

## Session 2026-12-17

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `129-backlog-move-12-text-keys-before-a-radix` off origin/main
- Scaffolded PWF baseline from issue #129 with the drafted phases
- Next: parked 2026-12-17; paste the block under ## Phase 1, 2026-12-17
- Members check: `FREE #118`. Main had not moved since the park (no plan file differed); the issue's author is OWNER and holds no answered-at-the-gate subsection.
- Tests first: the three files run red before the fix. New tests error with "Character encoding must be UTF-8, Latin-1 or bytes" (history, events, effort first-key tests); the two-spellings tests fail on values: events `1 1 2` in the session's locale and `2 1 3` in C for `1 2 3`, effort `v3 v1 v2` in both for `v1 v2 v3`.
- `text_rank()` beside `text_order()`; `history_sorted()`, the pair sort, events (ranks used by the sort and the group) and both effort sorts go through it. The three files and `test-pk_history_times.R` pass.
- Helpers added to `tests/testthat/helper-records.R`: `unmarked()`, `bytes_of()`, `in_both_locales()`.
- Same outputs before and after: histories (visit, 7 days, with `min_share`), events and the three tallies are `identical()` on `main` and the branch, on the example bundle and on a shuffled copy with `\u` names (the by-replicate histories error on both: the example has no replicate).

## Phase 2, 2026-12-17
- Eight rows re-pointed, seven added (five restoring a sort, two for the two-spellings tests); 804 rows, every source found exactly once.
- NEWS bullet under a new development heading.

## Code-check, 2026-12-17
- Round 1 (`review-round1.md`): two fragile findings. The pasted keys that split in a C locale are #135, on `main` too; the rank followed whichever spelling came first, fixed in `text_rank()`.
- Round 2 (`review-round2.md`), inside round 1's fix: `history_sorted()` still had the defect, since the conversion sat in `text_rank()`; moved into `text_order()`. The events' mixed-spelling test sat outside the window, so the grouping half was unguarded: test moved inside it, row `events-group-pasted` added.
- Round 3 (`review-round3.md`), with the mechanism (equality by `match()`, order and group identity from one spelling's bytes) and a 25-row enumeration of every text key in the five files plus `records_unit_key()`: every sort goes through `text_order()`; every other site is an equality or a pasted key, the pasted ones being #135. One narrow finding, a Latin-1 native session, out of NEWS's claim (a UTF-8 locale); it and three more pasted keys are written into #135's body.
- Mutation rows after round 2: 121 of 121 noticed (`data-raw/logs/recovery_run/20261217_i129_recovery_mutate_rows.txt`). Full `devtools::test()` before the rounds: 0 failed, 0 errors, 611 tests, 1 skipped; the four affected test files pass after round 2's fixes.
- Public scan of the tree (terms from the first-user repo's issue, the conventions floor copied without the name GitHub has since made public): the same hits on HEAD and on `origin/main`, none added.

### Resume into a fresh session

### Resume

```
Continue peek#129 from its parked PWF baseline. Repo ../peek, branch `129-backlog-move-12-text-keys-before-a-radix`,
parked 2026-12-17 by `/planning-init peek#129 park review`, branched from origin/main at 71545b9.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ../peek && git fetch -q origin
git worktree list | grep -F '[129-backlog-move-12-text-keys-before-a-radix]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-129 129-backlog-move-12-text-keys-before-a-radix and cd there
git checkout 129-backlog-move-12-text-keys-before-a-radix   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 71545b9b804461a41fe57d6990fdf963ab4b2bfa origin/main -- R/pk_history_build.R R/pk_events_group.R R/pk_effort_tally.R R/pk_history_times.R tests/testthat/helper-records.R   # plan files that moved on main since the park
git diff --name-only 71545b9b804461a41fe57d6990fdf963ab4b2bfa origin/main -- tests/testthat/test-pk_history_build.R tests/testthat/test-pk_events_group.R tests/testthat/test-pk_effort_tally.R   # plan files that moved on main since the park
git diff --name-only 71545b9b804461a41fe57d6990fdf963ab4b2bfa origin/main -- tests/testthat/test-pk_history_times.R tests/testthat/test-recovery-bundle.R tests/testthat/test-references.R   # plan files that moved on main since the park
git diff --name-only 71545b9b804461a41fe57d6990fdf963ab4b2bfa origin/main -- data-raw/recovery_mutate.R data-raw/public_scan.py NEWS.md research/lessons.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-129.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/129 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-17 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-17 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #129 outside a code span (add it with
gh pr edit if not), wait for the PR's checks in one foreground Bash call with a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```
