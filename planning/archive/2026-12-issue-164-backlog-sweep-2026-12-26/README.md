## Outcome

A backlog pass that places the two issues filed since the last one: #162, pictures filed under the wrong
deployment, as move 18, and #161, several taxa read as one species, as move 19. Each is its own umbrella
and its own pull request, since they share the mutation table and the notes but no code. No closure was
proposed and no issue filed. Four singles whose wait had gone, or changed, were reworded (#27, #132, #137,
#139). Pull request #163 (move 14) merged between the park and the build, so the pass was written with move
14 ticked, #59 and #131 listed as closed, and move 19 free to start. One comment on each of #162 and #161
points at its batch.

## Measurement

- 28 issues were open at the report and 26 at the build; every one of the 28 has a place, this pass's own
  issue apart.
- #161's example, run on 0.8.0 and again on 0.9.0, gives the misses its body shows. `history_state()` over
  two names differs from the issue's rule in two cases, and in one of them the issue's rule is the wrong
  one. Batch 23 carries both.
- The plan's first draft said that two pooled rows must be one a time "or the table check refuses them".
  Run, the check accepts one row a pass, and the times are lost later; the batch says so.
- Moves 17, 18 and 19 share files in each of their three pairs. None is a wait.

## Evidence

`findings.md` for the probes, `review-plan.md` for the plan's review, and `review-round*.md` for three
rounds of `/code-check` (one finding, in the plan's own text, and two clean rounds).

Closed by: the pull request for branch 164-backlog-sweep-2026-12-26
