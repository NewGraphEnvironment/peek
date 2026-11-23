# Progress — Going public: the bar a release clears first, and the steps of the flip (#8)

## Session 2026-11-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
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

## Phase 1, 2026-11-23

- Resumed at the worktree `peek-8`; nothing moved on main since the park. The owner's answers 1 (a)
  and 3 (a) recorded from the ledger note; decision 2 stays open until the counts are read.
- `research/public.md`: the bar as ten rows. Met: the four models' recovery (bundles at
  `413bfde`) and every dependency public (all on CRAN or base, checked 16:33 UTC). Not met:
  richness (#14), the literature check, the readers' table checks, the full mutation run after
  #14, a tagged release.
- Filed #60, the literature check, and attached it to #9 after #14.
- Commit: `0cca621`

## Phase 2, 2026-11-23

- `data-raw/public_scan.py`: one process over history (481 commits on origin's refs, pull
  heads fetched), the tree, `CLAUDE.md` either side of the marker, 43 issues and 17 pull
  requests through GraphQL (edits and renamed titles included), and the newest Actions log of
  each workflow. 44 s.
- First GraphQL run failed: 50 items a page with nested edits over GitHub's node limit. Ten a
  page, and the script stops if a page is cut.
- Counts written to `research/public.md`; the places, the terms and the same counts in an issue
  in the private first-user repo.

## Phase 3, 2026-11-23

- "The flip" in `research/public.md`: nine steps, each line number read from the files at
  `eac8ed0` (`_pkgdown.yml` 3 to 12; the workflow 1 to 2, 22 to 41, 44, 49 to 54; `README.md`
  29 to 30; `CLAUDE.md` 3 to 5, 27 to 35, 321).
- #8's body rewritten once: the bar as the ledger's rows, no chef or crate wait, #60, no private
  repo named.
- Planning files cleaned of private names (findings' copy of #8's old body replaced by the new
  one); the ledger's own descriptive phrases reworded so a re-run does not count them. The scan
  re-run at 16:41 UTC: no hit in `planning/active/`, `research/public.md` or the script; the
  ledger and the private issue carry the re-run's counts.
