# Progress — Backlog move 9: The references from the group library (#94)

## Session 2026-11-28

- Plan-mode exploration — phases approved by user, with the recommendation to park until move 8's pull request (#106) merges
- Created branch `94-backlog-move-9-the-references-from-the-g` off origin/main
- Scaffolded PWF baseline from issue #94 with approved phases
- Next: parked 2026-11-28; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#94 from its parked PWF baseline. Repo ~/Projects/repo/peek, branch `94-backlog-move-9-the-references-from-the-g`,
parked 2026-11-28 by `/planning-init peek#94 park`, branched from origin/main at c2d014b.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/peek && git fetch -q origin
git worktree list | grep -F '[94-backlog-move-9-the-references-from-the-g]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-94 94-backlog-move-9-the-references-from-the-g and cd there
git checkout 94-backlog-move-9-the-references-from-the-g   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions are settled: do not re-plan and do not re-ask them. The Plan-agent
review has not run: spawn it in the background as you start Phase 1 (planning.md
item 3), and fold its findings in when it lands.
One exception: anything task_plan.md lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Where ~/Projects/repo/soul/skills/_shared/coordinator_lease.sh ledger --all holds a
`decisions:peek#94` note, its newest one dated 2026-11-28 UTC or later holds my answers
(a row's first column is epoch seconds: read it in UTC), joined by " | ": each is a
decision's number, its first words and my option. Record each under the decisions and do
not ask it. One whose words do not match its numbered decision is not an answer: ask that one.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1 and Phase 4, 2026-11-29
- Completed: the seven works checked against the library (six in, Seber and Le Cren 1967 not); Seber and Le Cren read in JSTOR's read-only view and its sentence reworded (the Zippin contrast dropped); the three works knowledge#274 filed and Morris, Kellner and Taylor read against the library's PDFs; `references.md` brought up to date. 146 of 146 rows of library works held to a page and a quote.
- Next: tests and the rewrite of `data-raw/vignette_bib.R` (Phases 2 and 3), then the library item and note for Seber and Le Cren, the bar's wording in `research/public.md`, and Phase 5.

## Phases 2, 3 and 5, 2026-11-29
- Completed: `data-raw/vignette_bib.R` rewritten to read the group library through the Web API (`ZOTERO_API_KEY`), with its guards shown red by hand (an unknown key, a work with no item, another work's item, a DOI that differs, no key); the articles' keys are the library's; `references_sources.csv` names each work's item; two new tests (a library item per cited work, no suffix inside a family name) shown red; Guillera-Arroita (2010) cited in the occupancy article; the five articles render from an install of the branch; `references_mutate.R` plants the not-read case by the source's copy (29 of 29 red); NEWS, `research/public.md`, `references.md` and the bodies of #60 and #73 brought up to date. The alignment check was not run: nothing under `R/` but a roxygen sentence moved.
- Not done: the library item and note for Seber and Le Cren (1967), which needs the owner's draft approval; Chao (1987) pages and the Bayesian Data Analysis title, which the library holds differently (the library's to mend, owner's call); `/code-check branch`, `/planning-archive`, `/gh-pr-push`.
