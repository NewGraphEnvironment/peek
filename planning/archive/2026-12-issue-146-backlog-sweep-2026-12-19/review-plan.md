# Plan review of the backlog sweep 2026-12-19 (#146)

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan, the drafted text, #145, the three pull requests then open, the open
batches and the code they name, on 2026-12-19. Each finding was checked before it was folded.

## Findings and verdicts

1. **Blocker: pull request #144 merged during the review, so the draft failed its own coverage
   check** (#135 and #140 sit only in a batch now ticked). Confirmed. Fixed: the branch was brought
   to the `main` that holds the merge and the tick, the set was frozen again at 32, and a line for
   the two is in "Closed and transferred". The plan says to drop no merged move's row or batch.
2. **Gap: the text and report described the state before #144.** Confirmed. Folded: every sentence
   was measured again on `9a42227`; #132's bullet is left as it was.
3. **Gap: the report did not say that no move can start.** Confirmed: `free` and `next` print
   `NONE`. Folded in the report and the paragraph.
4. **Gap: "the alignment check is run after" understates help text's cost.** Confirmed: 17 and 24
   rows cite the two files by line, and the check fails a moved one. Folded.
5. **Gap: #145's neighbours left out #81 and #83.** Confirmed from both bodies. Folded.
6. **Gap: the kept sites are named in more places than the text said.** Confirmed by running it:
   `fit$data$y` keeps the row names, and multi-scale has `fit$data$rows`. Folded in #145's body.
7. **Gap: the edit to #145's body is an owner's decision.** Declined: editing an issue body in our
   own repositories when a finding changes what would be built needs no asking, the edit decides
   nothing, and the issue's own two remedies stay in it. The plan now says what the edit changes.
8. **Gap: #145's new body was not scanned for private names.** Confirmed. Folded in Phase 1.
9. **Ordering: merge `main` first in every case.** Folded as Phase 1's first box.
10. **Ordering: what follows if #128 or #136 merges first was not spelled out.** Folded.
11. **Ordering: the top three after #144.** Folded: #128, #136, #99.
12. **Assumption: "nor its help says which sites" is strong for occupancy**, whose help names the
    row two sentences later. Confirmed. Folded: the help does not say the order is the same.
13. **Acceptance: the expected coverage and lanes lines.** Folded: 32, and `main`'s file.
14. **Acceptance: half of #145's test exists.** Confirmed: both fits hold `states$site$site` to the
    kept rows, and neither holds `fitted$psi` to that order. Folded. (Wrong: `/code-check` round 1
    found that a test of each fit holds it too.)

Checked and held, by the review: #145's measurements, that it is a single, the costs in logged runs,
the open batches' Touches lines, #99's and #137's claims, and no issue missing from the closures.

Added after the review: #130's body, which still waits on move 15.

## Files the plan names

```
planning/backlog.md
planning/active/findings.md
R/pk_fit_occupancy.R
R/pk_fit_multiscale.R
R/pk_history_build.R
R/records-columns.R
R/recovery.R
research/lessons.md
research/dependencies.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
```
