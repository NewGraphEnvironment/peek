# Progress — Going public: the bar a release clears first, and the steps of the flip (#8)

## Session 2026-11-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate (soul#928)
- Created branch `8-going-public-the-bar-a-release-clears-fi` off origin/main
- Scaffolded PWF baseline from issue #8 with the drafted phases
- Next: parked 2026-11-23; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#8 from its parked PWF baseline. Repo ~/Projects/repo/peek, branch `8-going-public-the-bar-a-release-clears-fi`,
parked 2026-11-23 by `/planning-init peek#8 park review`, branched from origin/main at eac8ed0.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/peek && git fetch -q origin
git worktree list | grep -F '[8-going-public-the-bar-a-release-clears-fi]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-8 8-going-public-the-bar-a-release-clears-fi and cd there
git checkout 8-going-public-the-bar-a-release-clears-fi   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only eac8ed085bf1edb0df0a0e83134dd8e72c39a4c6 origin/main -- planning/active/task_plan.md planning/active/findings.md planning/active/progress.md planning/archive/ research/public.md   # plan files that moved on main since the park
git diff --name-only eac8ed085bf1edb0df0a0e83134dd8e72c39a4c6 origin/main -- research/README.md research/recovery.md research/dependencies.csv data-raw/recovery_mutate.R data-raw/logs/recovery_run/   # plan files that moved on main since the park
git diff --name-only eac8ed085bf1edb0df0a0e83134dd8e72c39a4c6 origin/main -- inst/vignette-data/ DESCRIPTION README.md _pkgdown.yml .github/workflows/pkgdown.yaml .claude/visibility CLAUDE.md   # plan files that moved on main since the park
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
answer, and write a fork you meet yourself under that same heading.
Where ~/Projects/repo/soul/skills/_shared/coordinator_lease.sh ledger holds a
`decisions:peek#8` note, its newest one dated 2026-11-23 UTC or later holds my answers
(a row's first column is epoch seconds: read it in UTC), joined by " | ": each is a
decision's number, its first words and my option. Record each under the decisions and do
not ask it. One whose words do not match its numbered decision is not an answer: ask that one.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```
