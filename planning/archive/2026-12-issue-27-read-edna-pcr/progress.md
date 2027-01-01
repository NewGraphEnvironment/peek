# Progress — Read eDNA PCR replicates into detection records (#27)

## Session 2026-12-31

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `27-read-edna-pcr-replicates-into-detection` off origin/main
- Scaffolded PWF baseline from issue #27 with the drafted phases
- Next: parked 2026-12-31; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#27 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `27-read-edna-pcr-replicates-into-detection`,
parked 2026-12-31 by `/planning-init peek#27 park review`, branched from origin/main at 1f97127.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[27-read-edna-pcr-replicates-into-detection]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-27 27-read-edna-pcr-replicates-into-detection and cd there
git checkout 27-read-edna-pcr-replicates-into-detection   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- R/pk_history_build.R R/pk_history_matrix.R R/pk_fit_multiscale.R R/pk_records_check.R R/pk_records_fdis.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- R/records-columns.R R/records-wi.R R/recovery.R tests/testthat/test-pk_history_build.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- tests/testthat/test-pk_records_pool.R tests/testthat/test-pk_records_wi.R tests/testthat/test-recovery-bundle.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- tests/testthat/helper-records.R data-raw/recovery_mutate.R data-raw/records_fdis_compare.R data-raw/dependencies_measure.R   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/dependencies_candidates.csv data-raw/dependencies_tables.py data-raw/logs/dependencies_measure/README.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- data-raw/bayesian_alignment_check.R data-raw/public_scan.py research/records.md research/boundary.md research/public.md   # plan files that moved on main since the park
git diff --name-only 1f9712753ecce0538a7e8f10d9dabb2844780713 origin/main -- research/dependencies.md research/lessons.md vignettes/peek.Rmd DESCRIPTION NAMESPACE NEWS.md _pkgdown.yml CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-27.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/27 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #27 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:27-read-edna-pcr-replicates-into-detection&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:27-read-edna-pcr-replicates-into-detection&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:27-read-edna-pcr-replicates-into-detection&state=open' --jq '.[0].number')" --jq .mergeable_state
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

- Merged `origin/main` (0bdeb84). Of the files the plan names, `CLAUDE.md`, `research/lessons.md` and
  `data-raw/bayesian_alignment_check.R` moved, all for #56; nothing the plan edits in `R/` or the tests
  did, so the plan stands.
- Both open decisions were answered (a) on the issue; recorded in `task_plan.md`.
- Phase 1: tests first (6 of 39 red against the old code), then `history_array()` in
  `R/pk_history_build.R`. One plan item was written in another order than it reads: the phase is
  committed first and reviewed from the commit, so the reviewer has a tree that does not move.
- Phases 2 and 3: `pk_records_pcr_long()` and `pk_records_pcr_wide()` on `R/records-pcr.R`, committed
  together, since the mutation rows and the workbook fixture serve both. readxl passes every clause
  of the dependency rule. Three choices the plan left open: a file with no rows, or with no PCR that
  has a result, is refused rather than read as an empty table; a row with nothing in it is left out of
  a CSV too, as a spreadsheet saves one as commas; an empty cell is missing whatever `na` says.
- Phase 4: both published surveys read, every count and every cell as the scripts that fit them build
  them (`data-raw/logs/records_pcr_compare/20270101_i27_*`).
- Phase 1's own review: two rounds of findings in the help text, none in the code; round 3 is an
  enumeration of the help page's claims.
- Branch review: round 1 found 8 (two false help sentences, six fragile spots, no wrong table), round 2
  found 5, three of them inside round 1's fixes, so the loop ends by an enumeration. Merged `main`
  (0.11.2, which rewrote `vignettes/peek.Rmd`).
- Left as it is: two PCRs of one sample may carry different dates. The gate's rule is of one unit.
- To do: round 3 (enumeration) and its fixes, the verdict (`/code-check` step 4b), the whole suite with
  `TESTTHAT_CPUS=4`, the mutation rows by id, the public scan, `/planning-archive`, `/gh-pr-push`
  (`Bump: minor`), then the checks.
- Round 3 of the branch review, the enumeration, was started at 2027-01-01 03:12 UTC on 8d99f9a; its findings
  go to `planning/active/review-round3.md`. If that file is missing in a later session, run the round again:
  the set is every call that stops or warns in the two readers and `wi_csv_read(by_hand = TRUE)`, by each
  route that reaches it, every claim of the two help pages, and every sentence the branch wrote in the
  documents and the comments under `R/`. The verdict is then `enumeration`, 3 rounds or more, inside a fix: yes.
- The mutation rows to run by id: every `pcr-*`, `history-array-*` and `wi-csv-*` row, `wi-fixes-csv`,
  `records-readers-missing`, and the three `start-*` rows `main` brought, which need only still pass.
- Round 3, the enumeration: 277 members, 6 findings, all fixed. One changes what a file gets: species that
  share no label are now judged on the labels the file lists, as the gate's words say, not on the PCRs that
  gave a result, so a file where each species lost a different PCR is read with a warning. A sheet with a
  column for each PCR lists every label, so the wide reader warns and never refuses there.
- Round 4, an enumeration of round 3's fixes: 143 members, 5 findings, all fixed. The rule of round 3 refused
  a file over a species with no result in the sample; it now asks only species that have one there. Checked
  against a brute-force version on 996 random long files (refused, the count warned of, every cell): none wrong.
- Round 5, an enumeration of round 4's fixes and of both pages as they stand: 222 members, 220 hold, no fault
  in the code; two sentences for developers fixed. 1,491 random surveys agreed with a brute-force version, and
  all 48 `pcr-*` rows turned a test red. The loop ends here.
- The whole suite on round 3's commit (7a5b4b8): 6,711 pass, 0 fail, 4 skipped (three need knowledge 0.22.0,
  one is unmarked's limit on `goccu()`). It is run again on the commit that carries round 5's fixes.
- At 51edd94: the whole suite, 6,713 pass, 0 fail, the same 4 skipped; 139 of 139 mutation rows noticed
  (`data-raw/logs/recovery_run/20270101_i27_recovery_mutate_pcr.txt`); the comparison with the two published
  surveys, run again, "differences: none"; `pkgdown::check_pkgdown()`, no problems; the public scan of the
  branch beside `main`, nothing new.
