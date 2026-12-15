# Progress — Units larger than a deployment, and short first and last visits, in detection histories (#79)

## Session 2026-12-15

- Plan-mode exploration — phases approved by user
- Created branch `79-units-larger-than-a-deployment-and-short` off origin/main
- Scaffolded PWF baseline from issue #79 with approved phases
- Next: parked 2026-12-15; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#79 from its parked PWF baseline. Repo: the peek checkout, branch `79-units-larger-than-a-deployment-and-short`,
parked 2026-12-15 by `/planning-init peek#79 park`, branched from origin/main at 7c1ee06.
Run these in order, and stop at the first that fails; each failure means what it says:

cd <the peek checkout> && git fetch -q origin
git worktree list | grep -F '[79-units-larger-than-a-deployment-and-short]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-79 79-units-larger-than-a-deployment-and-short and cd there
git checkout 79-units-larger-than-a-deployment-and-short   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions are settled: do not re-plan and do not re-ask them. The Plan-agent
review has not run: spawn it in the background as you start Phase 1 (planning.md
item 3), and fold its findings in when it lands; a headless run spawns it as the
headless sentence below says.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/79 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #79 outside a code span (add it with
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
- Completed: `pk_history_units()` (`by`, `cuts`), its tests red first (18 blocks), in `records_steps`
- The example found a recycling bug no hand test reached; a 19th test reaches it, red before the fix
- Next: Phase 2, `min_share`

## Phase 2, 2026-12-15
- Plan review landed beside Phase 1 (`review-plan.md`); its fold-ins committed first (40ac8f4): no
  `event` on a made row, tests for an uncut and a zero-length deployment, a season example
- Completed: `min_share` in `pk_history_build()` (`history_short()`), tests red first (3 blocks);
  "Short visits" section; example on the Wildlife Insights example, where four weeks are left out
- Next: Phase 3, documentation

## Phase 3, 2026-12-15
- Completed: help of `pk_records_wi()` (join `event_name` by `visit`) and `pk_history_times()`
  (take times before units); the article's "It does not make units" names the function; NEWS
  under a development heading; CLAUDE.md's exports; `check_pkgdown()` clean; lint clean on the
  changed files against a scratch install of the branch
- Next: Phase 4, the measurement on both surveys

## Phase 4, 2026-12-15
- Completed: `data-raw/history_units_measure.R` (be0c900), logs
  `data-raw/logs/history_units_measure/20261215_i79_*` with a README, and `research/records.md`'s
  section. Both surveys reproduce the planning prototype to the third decimal; the season units
  are the report's, 1,255 from 1,332 pieces, piece for piece; every detection and day out kept
- Found: one calendar makes every unit's history as wide as the survey, 203 weeks (season) and
  472 (place-year, nine years), and the season cuts more than double the short weeks
- Next: Phase 5, mutation rows, `/code-check branch`, close

## Phase 5, review, 2026-12-15
- `/code-check branch`: 3 rounds, ended on an enumeration (`review-enumeration.md`, 49 cases)
  - Round 1: a numeric `by` value's `NA` written as the text "NA" (5fd6d6f)
  - Round 2: the measurement script's fixes neither refused nor counted, and two sentences past
    their data (7cb3169; logs rerun at it, numbers unchanged)
  - Round 3: a blank `by` value let through, inside round 1's fix; a made row's `count` type
    (d847ed5)
- Mutation rows: 81 at 5b7c074, then round 3's three at d847ed5, all noticed
- Whole suite at 69a3a7e, before the review's fixes: 606 blocks, 0 red, 1 skipped
- Verdict: `review-verdict.md` at 88d32f2
- Main had not moved (no merge needed). Final tree 204aa33: whole suite 606 blocks, 0 red, 1
  skipped (#51's, waits on unmarked); `R CMD check` 0 errors, 0 warnings, 1 note (could not
  verify the current time); vignettes rebuilt OK. Public scan of the tree: no hit the branch adds
