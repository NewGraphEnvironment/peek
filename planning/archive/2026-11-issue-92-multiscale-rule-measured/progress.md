# Progress — Backlog move 7: Multi-scale's rule, measured where it claims, and a driver for the runs (#92)

## Session 2026-11-26

- Plan-mode exploration — phases approved by user
- Created branch `92-backlog-move-7-multi-scale-s-rule-measur` off origin/main
- Scaffolded PWF baseline from issue #92 with approved phases
- Next: parked 2026-11-26; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#92 from its parked PWF baseline. Repo ~/Projects/repo/peek, branch `92-backlog-move-7-multi-scale-s-rule-measur`,
parked 2026-11-26 by `/planning-init peek#92 park review`, branched from origin/main at 2858c0e.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/peek && git fetch -q origin
git worktree list | grep -F '[92-backlog-move-7-multi-scale-s-rule-measur]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-92 92-backlog-move-7-multi-scale-s-rule-measur and cd there
git checkout 92-backlog-move-7-multi-scale-s-rule-measur   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- CLAUDE.md NEWS.md R/pk_fit_multiscale.R R/recovery-multiscale.R R/recovery.R data-raw/bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- data-raw/bayesian_alignment_check-model.R data-raw/bayesian_alignment_mutate.py data-raw/log_name.R   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- data-raw/logs/multiscale_samples/README.md data-raw/logs/multiscale_shared/README.md   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- data-raw/logs/multiscale_starts/README.md data-raw/logs/recovery_run/README.md data-raw/multiscale_samples.R   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- data-raw/multiscale_shared.R data-raw/multiscale_starts.R data-raw/recovery_mutate.R data-raw/recovery_run-merge.R   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- data-raw/recovery_run.R data-raw/recovery_tables.R data-raw/runs_collect-check.sh data-raw/runs_collect.sh   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- data-raw/runs_compare.R data-raw/runs_launch.sh data-raw/runs_list.tsv inst/vignette-data/recovery_multiscale.rds   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- inst/vignette-data/samples_multiscale.rds inst/vignette-data/shared_multiscale.rds   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/collect.sh   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/compare.R   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/launch.sh planning/backlog.md research/README.md   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- research/bayesian_alignment_multiscale.md research/public.md research/recovery.csv research/recovery.md   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- research/recovery_designs.csv research/recovery_starts.csv research/recovery_states.csv research/references.csv   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- tests/testthat/test-pk_fit_multiscale.R tests/testthat/test-recovery-bundle.R   # plan files that moved on main since the park
git diff --name-only 2858c0ec616e19d7e66808c8b68fd4f692bce013 origin/main -- tests/testthat/test-recovery-multiscale-designs.R tests/testthat/test-recovery-multiscale.R vignettes/multiscale.Rmd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
One exception: anything task_plan.md lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Where ~/Projects/repo/soul/skills/_shared/coordinator_lease.sh ledger --all holds a
`decisions:peek#92` note, its newest one dated 2026-11-26 UTC or later holds my answers
(a row's first column is epoch seconds: read it in UTC), joined by " | ": each is a
decision's number, its first words and my option. Record each under the decisions and do
not ask it. One whose words do not match its numbered decision is not an answer: ask that one.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-11-26: the driver (#91)
- runs_list.tsv, runs_launch.sh, runs_collect.sh, runs_compare.R, runs_collect-check.sh; the check under /bin/bash 3.2 found the collect's backslash mangled inside $( ) and the merge script's second assignment.
- Commits: 9a3ddfa; the check's log replaced after review round 1's fix (5580fa1).

## Phase 2, 2026-11-26: the rule's form as data, and the two rules (#88, #86)
- `samples` in the rule; the floor read on three samples; recovery_form_cells(), recovery_form_choose(), recovery_psi_range_choose() (renamed: richness had recovery_range_choose()); the samples script's form and range lines; 31 mutation rows.
- Commits: ec9300d; 35 rows by id noticed (4bf9eef).

## Phase 3, 2026-11-26: shared water on three designs, the seeded starts scan (#90, #89)
- Commits: 680d507, 4bbd2f8 (lint and the red-by-hand record).

## Phase 4, 2026-11-27: the code reviewed, then the evidence run
- Dry run found a kind at the floor read outside the rule by its last bit (3545120). /code-check branch: three rounds, ended on an enumeration (b866b53, 5580fa1, 26e2f95, verdict 7fff1b9). Suite: only the planned reds. Evidence run on the M4 Max at 656be18: floor 0.93, wording half, occupancy 0.3 to 0.5 (7c1e2cf).

## Phase 5, 2026-11-27: the answers applied
- Commits: 8ff5eed (the rule), b0dbd0b, 0923d6b; the rule's three rows by id, 3 of 3 (962c446).

## Phase 6, 2026-11-27: the final runs
- ms, samples, shared, starts at 962c446 on the M4 Max by the driver; everything moved as the plan said may move (5718ac1); the four bundle rows by id, 4 of 4 (4815fa1).

## Phase 7, 2026-11-27: the mutation table
- 666 of 666 noticed at 4815fa1 (f4342fb).

## Phase 8, 2026-11-27: the write-up and its review
- research/recovery.md, the alignment read (aligned now), the article, NEWS, CLAUDE.md, public.md, README.md (2628c81, 33f37fe, a7e8aa4, 448058f, 3607de8); three review rounds and the 203-sentence enumeration (cce1e6e, 6966a70, 2b6c470); alignment logs (5cec2f2, 3d59086); lessons (CLAUDE.md, 0c95027).
