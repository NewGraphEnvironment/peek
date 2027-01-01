# Progress — Make Get started show what a survey missed, on a survey a reader can rerun (#47)

## Session 2026-12-31

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `47-make-get-started-show-what-a-survey-miss` off origin/main
- Scaffolded PWF baseline from issue #47 with the drafted phases
- Next: parked 2026-12-31; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#47 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `47-make-get-started-show-what-a-survey-miss`,
parked 2026-12-31 by `/planning-init peek#47 park review`, branched from origin/main at 1f97127.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[47-make-get-started-show-what-a-survey-miss]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-47 47-make-get-started-show-what-a-survey-miss and cd there
git checkout 47-make-get-started-show-what-a-survey-miss   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- vignettes/peek.Rmd data-raw/records_example.R data-raw/recovery_mutate.R R/recovery-occupancy.R R/pk_sim_occupancy.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- R/pk_records_check.R R/pk_history_build.R R/pk_history_days.R R/pk_history_matrix.R R/pk_history_times.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- R/pk_effort_tally.R R/pk_events_group.R R/records-columns.R tests/testthat/test-recovery-bundle.R NEWS.md _pkgdown.yml   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-47.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/47 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #47 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:47-make-get-started-show-what-a-survey-miss&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:47-make-get-started-show-what-a-survey-miss&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:47-make-get-started-show-what-a-survey-miss&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2027-01-01 (UTC)

- Resumed. None of the files the plan names moved on `main` since the park; merged
  `origin/main` (#56's read of overlap, no file this plan edits). The one open decision was answered (a)
- Phase 1: `data-raw/records_start.R`, run twice to one checksum, writes `inst/extdata/records_start.rds`
  (200 rows, 1.9 kB). On the seed fixed at the park, deer were seen at 25 of 60 sites (42%), fitted at 52%
  (35% to 68%) and held 31 (52%); six sites held deer and never showed one. Two mutation rows, not one:
  the design's detection changed, and its weeks, since the first leaves two of the three tests green
- Phase 2: the article rewritten on the shipped survey. Each of the 58 conditions in its 8 `stopifnot()`s
  was broken once by a scratch script that runs the article's code, plants a defect before each and
  reads which condition stops it; all 58 stopped. The sentence that the history is cell for cell the one
  drawn went: the script that builds the file holds it
- Phase 3, the checks, at `7cb0bed` side by side from a frozen copy: the whole suite, 6,518 passes and 4
  skips, none of a test this branch adds (7 min 50 s); `R CMD check`, no error, warning or note (8 min 30 s),
  with the test of the page's visible code run and not skipped there; `pkgdown::check_pkgdown()` clean; the 3
  mutation rows noticed and all 4 new tests red under one; the page's visible code, run by `Rscript` in an
  empty folder against the scratch install, prints the page's estimates. Lint found 2 lines `main` does not
  have, both fixed. On the site's page the printed table ran off its box, so it lost its `visit` column
- `/code-check branch`, four rounds (`review-round1.md` to `review-round4.md`): 1, 3, 2 and 0 findings, all
  fixed. Most were a sentence or a guard over all sites that the four cut-short ones break. Round 3 found one
  inside round 2's fix, a `CLAUDE.md` sentence on what the test holds, cut rather than reworded again, so the
  loop ended on a walk of the 131 sentences the branch wrote, listed by script from the diff
