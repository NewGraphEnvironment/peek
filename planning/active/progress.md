# Progress — Going public: the bar a release clears first, and the steps of the flip (#8)

## Session 2026-11-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `8-going-public-the-bar-a-release-clears-fi` off origin/main
- Scaffolded PWF baseline from issue #8 with the drafted phases
- Next: parked 2026-11-23; paste the block under ### Resume

The resume prompt pasted at the park ran the preflight in the branch's worktree and named
local paths; it is not kept here, since `planning/` turns public at the flip.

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
