# Progress — pk_records_wi() keeps the camera's local clock, and pk_history_times() reads it as UTC (#121)

## Session 2026-12-15

- Plan-mode exploration — phases approved by user
- Created branch `121-pk-records-wi-keeps-the-camera-s-local-c` off origin/main
- Scaffolded PWF baseline from issue #121 with approved phases
- Next: parked 2026-12-15; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#121 from its parked PWF baseline. Repo `../peek` beside this one, branch `121-pk-records-wi-keeps-the-camera-s-local-c`,
parked 2026-12-15 by `/planning-init peek#121 park`, branched from origin/main at 7c1ee06.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ../peek && git fetch -q origin
git worktree list | grep -F '[121-pk-records-wi-keeps-the-camera-s-local-c]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-121 121-pk-records-wi-keeps-the-camera-s-local-c and cd there
git checkout 121-pk-records-wi-keeps-the-camera-s-local-c   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions are settled: do not re-plan and do not re-ask them. The Plan-agent
review has not run: spawn it in the background as you start Phase 1 (planning.md
item 3), and fold its findings in when it lands; a headless run spawns it as the
headless sentence below says.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/121 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-15 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-15 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #121 outside a code span (add it with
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

## Phase 1, 2026-12-15
- Completed: `utc_offset` in `pk_records_wi()` (`wi_offset_read()`), the move as the last step,
  the `deployments` attribute, checks `time_utc_offset` and `time_offset_longitude`; tests red
  then green; the left-out read compared with `main` on the example bundle
- Commits: c282f48

## Phase 2, 2026-12-15
- Completed: the refusal in `pk_history_times()` before positions are read; tests red (7) then
  green, the issue's case among them (01:05:53 by the mean sun)
- Next: Phase 3, documentation

## Phase 3, 2026-12-15
- Plan review landed (`review-plan.md`): no blocker; folded in as the file says, Phase 4 reordered
- Filed #125 (days on the cameras' clock, `track:detection`, relates to #9)
- Completed: help of both functions, the bundle example run for real, the article's section
  "Which clock are the times on?" (its four new guards shown red on altered copies, the
  as-written copy rendered), records.md, NEWS, the two reference rows' line numbers, empty-input
  tests; `check_pkgdown()` clean; no lint on the changed files against a scratch install
- Next: Phase 4

## Phase 4, 2026-12-15
- `/code-check branch`: five rounds and three enumerations (`review-round1.md` to
  `review-round5.md`, `review-enumeration.md`); ended on an enumeration, findings inside earlier
  fixes in rounds 2 to 5. Two passages were cut rather than reworded a third time: records.md's
  paragraph on what the steps do with `utc_offset`, and the sign check's reach in hours (help,
  check comment, records.md). Verdict at ec8bf74
- Merged `main` after #79 merged (PR #124, v0.4.0): conflicts in the help, records.md and NEWS,
  both sides kept; `pk_history_units()` named among the steps that count UTC days; whole suite
  5,222 pass, 1 expected skip
- 21 mutation rows (24f79ab); run with every `wi-`, `times-`, `units-` and `share-` row by id,
  141 rows, log `data-raw/logs/recovery_run/20261215_i121_recovery_mutate_clock.txt`
- Round 6 over the merge and the rows: two row descriptions and records.md's units sentence;
  closing enumeration (row descriptions against the log, main's added lines); verdict at
  249479d, six rounds, ended on an enumeration
- `R CMD check` (on 543ae6d; later commits only in data-raw/, research/, planning/, all
  build-ignored): 0 errors, 0 warnings, 1 note (unable to verify current time)
- Mutation rows re-run with their final descriptions: 141, all noticed; each new test red under
  at least one row
- `public_scan.py --only tree` (on a copy of the conventions without a repo GitHub has made
  public): only the five standing hits on `main`, none in this branch's files

## Merge of main after 0.5.0, 2026-12-24
- Merged `main` after #148 (PR #150, v0.5.0) and the Latin-1 work (#129, #140): conflicts in the
  reader, its help, the test helper, the times-of-day tests, NEWS and two research headers.
  `pk_records_wi()` keeps `model_only` in its released fourth place and takes `utc_offset` after
  it; NEWS keeps #121's entry under the development heading above 0.5.0; both sides' tests kept
  (76395a9)
- Whole suite 5,368 pass, 0 failed, 1 expected skip; `R CMD check` 0 errors, 0 warnings, 0 notes;
  `pkgdown::check_pkgdown()` clean
- Mutation rows of the reader and every step after it, both sides' (299): all noticed
  (`data-raw/logs/recovery_run/20261224_i121_recovery_mutate_merge.txt`); the 5 history tests no
  row turned red were on that list before the merge too
- Code-check round 7 over the resolution (`review-round7.md`): clean; verdict extended
