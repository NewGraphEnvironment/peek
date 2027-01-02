# Progress — Backlog sweep 2027-01-01 (#191)

## Session 2026-12-31

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `191-backlog-sweep-2027-01-01` off origin/main
- Scaffolded PWF baseline from issue #191 with the drafted phases
- Plan review by three readers: 36 findings, no blocker, all folded (`review-plan.md`)
- #193 and #194 were filed during the review, and are placed as moves 34 and 35
- Next: parked 2026-12-31; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#191 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `191-backlog-sweep-2027-01-01`,
parked 2027-01-01 by `/planning-init peek#191 park review`, branched from origin/main at 96e2553.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[191-backlog-sweep-2027-01-01]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-191 191-backlog-sweep-2027-01-01 and cd there
git checkout 191-backlog-sweep-2027-01-01   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- planning/backlog.md CLAUDE.md data-raw/bayesian_alignment_check-model.R data-raw/bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- data-raw/bayesian_alignment_mutate.py data-raw/logs/bayesian_alignment data-raw/logs/overlap_interval   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- data-raw/logs/overlap_smoothing data-raw/logs/recovery_run data-raw/logs/richness_range data-raw/logs/richness_units   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- data-raw/recovery_mutate.R data-raw/recovery_tables.R data-raw/runs_list.tsv inst/vignette-data/interval_overlap.rds   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- inst/vignette-data/range_richness.rds inst/vignette-data/recovery_overlap.rds inst/vignette-data/recovery_richness.rds   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- inst/vignette-data/smoothing_overlap.rds inst/vignette-data/units_richness.rds man/pk_diag_sample.Rd man/pk_fit_overlap.Rd   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- man/pk_fit_richness.Rd man/pk_sim_overlap.Rd man/pk_sim_richness.Rd NEWS.md R/pk_diag_sample.R R/pk_fit_overlap.R   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- R/pk_fit_richness.R R/pk_sim_overlap.R R/pk_sim_richness.R R/recovery-overlap.R R/recovery-richness.R   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- research/bayesian_alignment_multiscale.md research/bayesian_alignment_overlap.md research/bayesian_alignment_removal.md   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- research/bayesian_alignment.md research/lessons_results.md research/lessons.md research/public.md research/README.md   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- research/recovery_designs.csv research/recovery_flags.csv research/recovery_interval.csv research/recovery_range_theirs.csv   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- research/recovery_range.csv research/recovery_smoothing.csv research/recovery.csv research/recovery.md   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- research/references.csv research/references.md tests/testthat/test-pk_sim_overlap.R tests/testthat/test-pk_sim_richness.R   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- tests/testthat/test-recovery-bundle.R tests/testthat/test-recovery-overlap-designs.R   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- tests/testthat/test-recovery-overlap-hard.R tests/testthat/test-recovery-overlap.R   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- tests/testthat/test-recovery-richness-designs.R tests/testthat/test-recovery-richness.R vignettes/overlap.Rmd   # plan files that moved on main since the park
git diff --name-only 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3 origin/main -- vignettes/richness.Rmd R/records-wi.R tests/testthat/helper-records.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-191.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/191 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-01 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #191 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:191-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:191-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:191-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-31, the build

- Resumed: nothing had moved on `origin/main` since the park, and the plan had no open decisions.
- The go's re-read printed two edited issues and one new pull request. #187 gained two more sentences of the same help to set
  right, now in batch 36 with the files that hold copies of the first. #27 holds the owner's answers the plan already had. Move
  22 has pull request #195, whose workbook reader batch 41 now names.
- The pass is written: 30 of 30 placed. Umbrellas filed: #196 (move 31), #197 (move 32), #198 (move 33). The twelve
  members' bodies name their move and batch; #185, #186 and #194 were set right as planned.
- Code-check round 1, two readers: four findings, all in text added at the go, all held and fixed.
- Move 22 merged while round 1 ran (pull request #195, 0.12.0) and closed #27. The file places #27 under its closed
  section, and batches 35, 40 and 41 and the Verified paragraph say what holds since.
- Code-check round 2, two readers: four findings, three of them inside round 1's fixes, all held and fixed: the sentence on
  iNEXT's rounding was cut, and a list of rows to read again became a rule that names them all. So the loop ends on an enumeration.
- #185's list of lessons grew while the review ran, so the file, its title and its body no longer count them.
- Code-check round 3, the enumeration: every sentence, row and Touches path the pass added, 320 units numbered by script, read by
  three readers, each unit with a verdict. Seven findings, one of them inside round 2's fix, all held and fixed. Where
  `task_plan.md`'s report words a batch otherwise, `planning/backlog.md` is what holds.
- Another session's edit of #187 had dropped its pointer to move 31, and it was put back. All twelve are read again before the push.
- Code-check round 4, one reader: the 15 units round 3's fixes changed, each with a verdict, and none false. The loop ends here.
- The repo's own scan of public text, this branch beside `origin/main`: nothing new on the branch. Plan archived.
