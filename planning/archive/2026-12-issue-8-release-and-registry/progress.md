# Progress — Going public: the bar a release clears first, and the steps of the flip (#8)

## Session 2026-12-01

- Plan-mode exploration — phases approved by user (the flip's steps 8 and 9)
- Created branch `8-going-public-the-bar-a-release-clears-fi` off origin/main
- Scaffolded PWF baseline from issue #8 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-01

- Completed: NEWS as a short first-release summary (links checked); the dependency row and
  release row in `research/public.md`; Zenodo corrected (not on peek; the Plan review caught a
  misread webhook listing); issue #8's body gained decision 5 and the corrected rows
- Commits: fcc1959, 9332fc9, b755edb

## Phase 2, 2026-12-01

- Completed: peek's capabilities section (a pull request in the repo that holds the capabilities file); the registry row's
  `showcase` and `readme` (a pull request in the conventions repo; its check passes with the capabilities branch, fails without);
  peek's README Ecosystem table, byte-equal to a second render
- Next: Phase 3

## Phase 3, 2026-12-01

- `devtools::check()`: 0 errors, 0 warnings, 1 environmental note; the tree scan finds only the
  accepted lines
- `/code-check branch`: three rounds, ended on a clean round 3 with no defect inside a fix.
  Round 1: three claims short of their source (NEWS intervals; the capabilities entry's count of
  defects read as guards; step 9's stale README window), fixed. Round 2: the capabilities entry
  said nothing reads peek, and a sibling repo's script does, fixed there. Round 3: clean; its note
  on the dependency row's stale week taken. Verdict at `cde7388`
- Commits: fbd498c, 0dd213f, cde7388
- Next: `/planning-archive`, then `/gh-pr-push`
