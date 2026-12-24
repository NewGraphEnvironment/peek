## Outcome

The backlog pass of 2026-12-22: every one of the 33 open issues in its frozen set is placed in
`planning/backlog.md` (#149, the pass itself, is named only in its paragraph). One issue was new,
#148 (leave out the detections only Wildlife Insights' model identified). It was built in pull
request #150 while the plan was being drafted, and merged and released in 0.5.0 before the pass was
written, so it is recorded as closed. #126 (keep the detections the reader drops) now carries the two
questions its body leaves open, and waits on pull request #128 alone. No move, batch or closure was
proposed. No move can start until #128 merges, which frees move 13. #151, filed while the plan
waited, is left for the next pass.

What was learned: a plan parked for a few hours goes stale at the open pull requests first. The Plan
review found #150 where the draft had made a move of the issue it closes, and the "merged since"
cases written into Phase 1 then covered its merge without planning again.

## Measurement

- Pull request #128 conflicts with `main` in seven files, three of them before #150 merged; #136 in
  one, as before (`git merge-tree` against `3fe2ba2`).
- On the example bundle, 74 of 785 picture rows that are not blank are the model's alone; leaving them
  out takes the records from 529 to 502, and in a history by weeks loses *Tapirus bairdii* one cell.
- Three review rounds, one finding each, all in the planning files and none in `planning/backlog.md`.

Closed by: the pull request for branch 149-backlog-sweep-2026-12-22
