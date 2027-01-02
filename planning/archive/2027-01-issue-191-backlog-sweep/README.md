## Outcome

A backlog sweep: `planning/backlog.md` places all 30 open issues the pass read, twelve of them in six new moves (30 to 35,
batches 35 to 41), with no closure. Umbrellas filed for three of them: #196, #197 and #198; #185, #193 and #194 are their own.
While the pass was under review move 22 merged and closed #27, and two issue bodies were edited by another session. What was
learned: a batch that repeats a list or a count from an issue still being worked on goes stale within the hour, so the batch
points at the issue's list instead; and a body the pass has edited is read again before the push, since another session's
write can drop the line it added.

## Measurement

- By #186's script, value lines of a model's constants that no row of the alignment read cites: 1 of 2 in occupancy, 12 of 15 in
  multi-scale occupancy, 2 of 3 in removal, 0 of 29 in overlap. #186 did not have the first three numbers; batch 39 is sized by them.
- #187's two new examples, run with iNEXT 3.0.2: the first has iNEXT's interval start at the 28 species observed. The second runs from
  35 to 43.5 in the fit, where iNEXT's own starts at 35.6. The pass first said both held of iNEXT, which was wrong.
- The review: four rounds, eight reports. Rounds 1 to 3 found 4, 4 and 7 things, all fixed, several of them inside the fixes of the round before; round 3
  gave a verdict to each of 320 sentences, rows and paths, and round 4 to the 15 its fixes changed, with none false.

Closed by: the pull request for branch 191-backlog-sweep-2027-01-01
