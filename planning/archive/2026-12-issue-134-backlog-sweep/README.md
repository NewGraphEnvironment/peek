## Outcome

The backlog pass of 2026-12-17, planned and parked as #134, then written at the go after move 12
(#129) had merged in pull request #138. `planning/backlog.md` places every open issue of the
frozen set of 32: #135 (Latin-1 names that stop or split the history steps) in a new move 15,
umbrella #140, batch 19, which move 13 now waits on; #132 (consolidate `research/lessons.md`) a
single; #118 and #129, closed by move 12's merge, under "Closed and transferred". No closure was
proposed. #137 and #139, filed after the report, are left for the next pass. The next move is
`/planning-init #140`. Learned: a parked pass can outlive the move its new batch follows, so at
the go its premises are measured again on the merged tree; and a prose count of an overlap must
say what it counts (the second in `research/lessons.md`, "Git, shell and the machines").

## Measurement

#135's two failures, reproduced from its body on the tree with move 12 merged (`main` at
`711c941`, v0.4.1): a Latin-1 visit label still stops `pk_history_build()` with `invalid multibyte
string`, and in a C locale the two-spelling site still gives `NA` where the taxon was detected,
with `pk_effort_tally(by = "day")` returning 20 rows for one site over ten days. Move 12 changed
only the sorts' order keys, so batch 19 stands as drafted, with the facts the merge changed.

Closed by: the pull request for branch 134-backlog-sweep-2026-12-17
