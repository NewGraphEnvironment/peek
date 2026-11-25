# Progress — Backlog move 4: The models against the two books (#69)

## Session 2026-11-25

- Plan-mode exploration — phases approved by user, with two gate questions answered: #64 and
  #39 here and the rest split; one file per model
- Created branch `69-backlog-move-4-the-models-against-the-tw` off origin/main
- Scaffolded PWF baseline from issue #69 with approved phases

## Phase 0, 2026-11-25

- Completed: the richness review filed as #80 from the plan's draft and attached to the
  `track:detection` umbrella (#9) after #56; #69's body edited (scope, `## Decisions`, its member
  table cut to #39 and #64, which is what `members_check.sh --list` now reads); a `## Decisions`
  entry for the layout written into #64, #39, #52 and #56, and each of the three reads' "If we do
  it" now names its own file; `planning/backlog.md` records the split.
- Corrected from the plan: the draft's "3 defaults, 3 elements, 7 check names" became "every
  default, each element, the name of each check" before #80 was filed, since the check also asks
  for the settings every model shares and `any` is no check (`findings.md`, "Measured for the
  plan"). And the plan said the split is recorded "in move 4's carry line only": that left #52
  and #56 named in the Order table's batch cell and in section 4's text, so
  `backlog_moves.sh unplaced` read only #80 as unplaced. The batch cell, the Moves row's count
  and section 4's text were changed too; it now reads #52, #56 and #80 as unplaced, and `list`
  and `lanes` still parse.
- Plan review: spawned in the background at 15:17 UTC, a Plan agent, read-only; not waited on.
- Commits: this one.
- Next: Phase 1, the consolidation of `research/bayesian_alignment.md` (#64).
