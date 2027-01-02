# Progress — Consolidate research/recovery.md, one section per model grown to 16,000 words (#65)

## Session 2026-12-31

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `65-consolidate-research-recovery-md-one-sec` off origin/main
- Scaffolded PWF baseline from issue #65 with the drafted phases
- Next: parked 2026-12-31; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#65 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `65-consolidate-research-recovery-md-one-sec`,
parked 2026-12-31 by `/planning-init peek#65 park review`, branched from origin/main at 1f97127.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[65-consolidate-research-recovery-md-one-sec]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-65 65-consolidate-research-recovery-md-one-sec and cd there
git checkout 65-consolidate-research-recovery-md-one-sec   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- research/recovery.md research/README.md research/public.md research/dependencies.md research/histories.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- research/references.md research/lessons_results.md research/bayesian_alignment.md research/bayesian_alignment_multiscale.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- research/bayesian_alignment_removal.md data-raw/recovery_tables.R data-raw/recovery_mutate.R data-raw/recovery_run.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/multiscale_starts.R data-raw/bayesian_alignment_check.R data-raw/public_scan.py   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/logs/recovery_run/README.md data-raw/logs/multiscale_samples/README.md data-raw/logs/multiscale_shared/README.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/logs/multiscale_starts/README.md data-raw/logs/multiscale_time/README.md data-raw/logs/overlap_interval/README.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/logs/overlap_smoothing/README.md data-raw/logs/removal_gof/README.md data-raw/logs/richness_range/README.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/logs/richness_units/README.md R/pk_fit_multiscale.R R/pk_fit_occupancy.R R/recovery-multiscale.R R/recovery.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- tests/testthat/test-pk_fit_overlap.R tests/testthat/test-recovery-bundle.R tests/testthat/test-recovery-occupancy.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- tests/testthat/test-recovery-occupancy-hard.R tests/testthat/test-recovery-multiscale.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- tests/testthat/test-recovery-multiscale-hard.R tests/testthat/test-recovery-removal.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- tests/testthat/test-recovery-overlap.R tests/testthat/test-recovery-overlap-hard.R tests/testthat/test-recovery-richness.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- planning/backlog.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-65.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/65 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #65 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:65-consolidate-research-recovery-md-one-sec&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:65-consolidate-research-recovery-md-one-sec&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:65-consolidate-research-recovery-md-one-sec&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-31, resumed

- Merged `origin/main` (`d7df1aa`, #56); no plan file that moved changes a phase
- Phase 1: every section moved unchanged into a file a model, with the check that holds it
- Phase 2: the ledger and its checks, the index, the guards' file; the earlier whole runs described in the log folder's README
- Phase 3 begun: occupancy and search condensed (working tree; their ledger rows and the commit come next)
- Phase 3: each file cut to what holds, all ten under 3,000 words; ledger green
- Phase 4: every citation points at the file that holds the passage; comment lines only under R/ and tests/; alignment check PASS
- Phase 5: main had not moved; ledger, research check, tables, alignment check and public scan (nothing added against main) all pass
- Validation: whole suite at 1e4230b, 730 tests, 0 failed, 4 skipped (knowledge older than 0.22.0 here, and unmarked 1.5.2 at 23 samples); bundle, references and names tests again after the review fixes, 41 passed
- /code-check branch: rounds 1 to 4 (cf910b4, b1df915, b669a9c, c460376), ended by enumeration; verdict in review-verdict.md
- Merged origin/main (v0.11.2, a5168dd). It added a second mutation row that edits a file outside `R/`, which made a sentence of `recovery_guards.md` untrue; corrected in 0f25d30
- The lesson from this review, what splitting a note loses, added to #132's in `research/lessons_results.md`
