# Progress — Backlog move 14: the species by units matrix, for richness (#131)

## Session 2026-12-25

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `131-backlog-move-14-the-species-by-units-mat` off origin/main
- Scaffolded PWF baseline from issue #131 with the drafted phases
- Next: parked 2026-12-25; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#131 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `131-backlog-move-14-the-species-by-units-mat`,
parked 2026-12-25 by `/planning-init peek#131 park review`, branched from origin/main at 9c47b48.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[131-backlog-move-14-the-species-by-units-mat]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-131 131-backlog-move-14-the-species-by-units-mat and cd there
git checkout 131-backlog-move-14-the-species-by-units-mat   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 9c47b48e7767729643dbd9af92b469280385f145 origin/main -- R/pk_history_build.R R/pk_history_units.R R/records-columns.R R/pk_fit_richness.R R/pk_sim_richness.R R/recovery-richness.R   # plan files that moved on main since the park
git diff --name-only 9c47b48e7767729643dbd9af92b469280385f145 origin/main -- R/recovery.R tests/testthat/helper-records.R tests/testthat/test-pk_history_build.R tests/testthat/test-recovery-bundle.R   # plan files that moved on main since the park
git diff --name-only 9c47b48e7767729643dbd9af92b469280385f145 origin/main -- tests/testthat/test-references.R data-raw/richness_range.R data-raw/runs_list.tsv data-raw/runs_compare.R   # plan files that moved on main since the park
git diff --name-only 9c47b48e7767729643dbd9af92b469280385f145 origin/main -- data-raw/runs_collect-check.sh data-raw/recovery_mutate.R data-raw/bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only 9c47b48e7767729643dbd9af92b469280385f145 origin/main -- inst/vignette-data/recovery_richness.rds vignettes/richness.Rmd research/records.md research/recovery.md   # plan files that moved on main since the park
git diff --name-only 9c47b48e7767729643dbd9af92b469280385f145 origin/main -- research/lessons.md NEWS.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-131.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the conventions repo's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/131 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-25 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-25 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #131 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:131-backlog-move-14-the-species-by-units-mat&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:131-backlog-move-14-the-species-by-units-mat&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:131-backlog-move-14-the-species-by-units-mat&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Phase 1, 2026-12-26

- Resumed; `origin/main` still at 9c47b48, nothing to merge; the members re-check for batch 18 gives `FREE #59`
- `pk_history_matrix()` with its tests (red before it, green after), and `history_state()` lifted out
  of `pk_history_build()`: 1,580 histories over both example tables and 80 drawn ones `identical()` in
  `origin/main` and on the branch, 330 of them refusals with the same message
- A warning's text is escaped by R itself in a C locale, so only the refusal's names are tested there
- Next: Phase 2, the two repeat-visit designs measured both ways

## Phase 2, 2026-12-26

- `data-raw/richness_units.R` run at 332575c on the M4 Max the other bundles name, 36 seconds: pooled
  29.06 against 24.13 with visits as units at 15 sites (truth 30), its interval holding 30 in 90.5%
  against 77.5%; at 60 sites 31.36 against 30.25, 95.6% against 92.2%. The 15-site answer holds, by 16
  combined errors, so the choice of columns stands
- One pooled estimate varies more (root mean square error 11.4 against 8.9, and 6.1 against 4.7)
- Two bundle tests, each shown red by hand (a line added to the script; one mean moved by 3); the
  script's own stop shown red by a pooling that needs two visits; `runs_collect-check.sh` 9 of 9
- Next: Phase 3, the article, the research files, NEWS and the mutation rows

## Phase 3, 2026-12-26

- The richness article, `research/records.md`, `research/recovery.md`, `research/lessons.md`, `NEWS.md`
  and the mutation rows (29 new, 5 re-pointed; every one of the 910 checked against the tree)
- `/code-check branch`: round 1 found two help sentences, round 2 six sentences, round 3 four (two of
  them inside round 2's fix: the root mean square error called a "typical miss"), so the loop ends by an
  enumeration, round 4, over `d985b3a`. Fixes at faf4e2d, 2e1cff8, d52ae7e; d985b3a rewraps a help line
- 114 mutation rows on the files touched, 114 noticed, at 2e1cff8
- The whole suite at faf4e2d, in 8 groups with knowledge 0.22.1 in a private library: 679 tests, 5,813
  expectations, none failed, one skipped as expected. `R CMD check` at 2e1cff8: Status OK
- `pkgdown::check_pkgdown()`, the alignment check of the three models (PASS each) and the public scan
  (nothing the branch adds, once this file's one line was reworded); `lintr` against `origin/main` leaves
  one note on a test helper, as other tests have
- Round 4, the enumeration: 206 sentences taken by script, 122 of them claims in scope, 118 held and
  four gave three wording fixes (one inside round 3's fix), made in the commit after this entry
- Next: record the verdict with the review skill's own block (`ENDED=enumeration`, `ROUNDS=4`,
  `INSIDE=yes`, the set "the 122 claims about what a unit is and does"), archive (the README is drafted
  from this file), open the pull request (`Bump: minor`, closes #59 and #131), and watch its checks
