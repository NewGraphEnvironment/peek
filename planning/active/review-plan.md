# Plan review of the backlog sweep 2026-12-26 (#164)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, the drafted patch, the two new issues, the placed issues the patch rewords,
both open pull requests and the code the batches name, on 2026-12-26. Findings 1, 2, 4 and 8 were
reproduced on copies before they were folded; the rest were read against the issue or the text.

## Findings and verdicts

1. **Assumption: `history_state()` was said to give #161's rule but for one case.** Confirmed: it gives no
   counts, and there are two cases, in one of which #161's written rule is the wrong one. Folded in
   batch 23, the comment on #161 and `findings.md`.
2. **Assumption: "one a time and not one a pass, or the table check refuses them".** Confirmed false: the
   check accepts one row a pass, and the times are lost later. Folded in batch 23.
3. **Gap: the comment on #161 goes stale if #163 merges first.** Confirmed. Folded in Phase 1.
4. **Gap: the "Closed since" line left out seven issues.** Confirmed from the closing references of pull
   requests #157 and #158. Folded.
5. **Gap: batch 23's Touches lacked the history builder's test, and option 1 reaches
   `pk_history_matrix()`.** Confirmed. The test is added; the function is named in the text, since its
   file is not on `main` yet.
6. **Ordering: the reason for move 19's wait was overstated.** Confirmed: under the second option only a
   test needs the helper. The wait stays, with that reason. Move 18 needs none.
7. **Scope: batch 22's gate reopened what #162 settles.** Confirmed in its body. Narrowed to the field's
   name, two runs in one deployment, and the check.
8. **Acceptance: what the build does if a pull request merges first.** Confirmed: after move 17's tick one
   hunk of seven fails. Folded in Phase 1, with the counts, the heading and a missing tick.
9. **Assumption, minor: renamed codes are refused only at one time.** Confirmed. Folded.

Checked and held, by the review: the patch gives the draft exactly; the placed count, the ticks and the
six clashes; batch 22's Touches and its claims on the reader; that neither move owes a logged run; the
state of both pull requests; the reworded singles; no closure missed; nothing private in the text. It
did not look at other repos' open work, which the planning session searched.

## Files the plan names

```
planning/backlog.md
planning/active/backlog_draft.patch
planning/active/findings.md
R/records-wi.R
R/pk_records_wi.R
R/records-wi-checks.R
R/records-columns.R
R/pk_history_build.R
R/pk_records_fdis.R
tests/testthat/test-pk_records_wi.R
tests/testthat/helper-wi.R
tests/testthat/test-pk_history_build.R
data-raw/recovery_mutate.R
data-raw/logs/recovery_run/README.md
vignettes/wildlife-insights.Rmd
vignettes/removal.Rmd
research/records.md
research/lessons.md
research/recovery.md
research/boundary.md
research/dependencies.md
CLAUDE.md
```
