# Plan review of the backlog sweep 2026-12-22 (#149)

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan, the drafted text, the issues, the open pull requests and the reader's
code on 2026-12-22 (UTC). Each finding was checked before it was folded.

## Findings and verdicts

1. **Blocker: #148 is already built, in pull request #150**, so the drafted move 16 (batch 20: #148
   and #126) would have told a session to build it again. Confirmed: #150 was opened at 03:24 UTC,
   during the draft, closes #148 and has no conflict with `main`. Fixed: the move, its batch, its
   Order row and its umbrella are gone; #148 is a single, built in #150; #126 stays a single.
2. **Gap: #128 does not settle the clock a dropped row's time is on.** Confirmed in its diff: the
   move to UTC is the read's last step, after the drops, and covers the records and the deployments
   only. Folded: a question in #126's bullet.
3. **Gap: #126's body changed at 03:26 UTC** and now lists `model_only` among its reasons, so it
   follows #150 too; the images of a deployment the bundle lacks are still not in its list.
   Confirmed. Folded in the bullet and in `findings.md`.
4. **Gap: no "merged since" case for #150, and the build re-lists issues only.** Confirmed. Folded
   in Phase 1, with a listing of the open pull requests.
5. **Gap: the research check's counts go stale if a pull request merges first**, and #128 may take
   `research/records.md` over the check's limit. Folded: the build runs the check again after the
   merge and leaves a newly flagged file for the next pass. The file's size on #128 was not
   measured again here.
6. **Ordering: #150 belongs first in the top three.** Confirmed: the only one of the three pull
   requests with no conflict; #128 conflicts with it in seven files. Folded.
7. **Assumption: the check `id_model` counts images of an animal species, not every image.**
   Confirmed. The sentence is gone from the paragraph.
8. **Assumption: 785 is picture rows, not images.** Confirmed. Folded in `findings.md`.
9. **Acceptance: the lanes, the umbrella count and the commit subject follow finding 1.** Folded.

Checked and held, by the review: the measurements, the conflicts with `main`, that no logged run is
owed, the frozen set, no closure missed, and nothing private in the text.

## Files the plan names

```
planning/backlog.md
planning/active/findings.md
R/pk_records_wi.R
R/records-wi-checks.R
R/records-wi.R
R/records-columns.R
research/records.md
research/lessons.md
research/dependencies.md
```
