# Code-check round 4 (#109): the write-up after the rebuilt bundles

## Checklist read

- `code-check.md`: "A guard that fails toward pass", "A guard's scope, escape hatches, and
  remedies", "Documentation Staleness", read in full; the rest by heading in the index (36 of 39
  not read in full).
- `code-check-r.md`: "Moving prose into a code chunk hides it from tools that scan the
  document", by its index line; 135 of 136 not read in full (none touch prose claims or
  article guards).
- `code-check-shell.md`, `code-check-spatial.md`: index only (76 and 100 headings not read): the
  diff has no shell or spatial code.
- `code-check-python.md`: index only (9 headings): the diff has no Python.

Method: each changed sentence and table cell was checked against the bundles
(`recovery_removal.rds` `$gof`, `$facts`, `$gof_scenarios`; `gof_removal.rds` `$rows`,
`$choice`; `samples_multiscale.rds` `$high`, `$kinds`, `$rule_high`, `$built`), the two
removal_gof logs, the samples log, the 2026-12-02 mutation log, and `R/recovery-removal.R`,
`R/recovery-multiscale.R`, `R/pk_fit_removal.R`, all read in a detached worktree of HEAD
(`08c4c43`). Checked and true: both hand-typed tables (removal candidates; "Above 0.5", every
cell and margin); the removal gof table and the "5 of 8" column; "every `gof` number is the one
the run before #109 measured"; "27.8% low"; "1.2 Monte Carlo errors apart" (1.23, error of the
difference as the rule takes it); "under the line of 0.0638"; "inside by 7.0 errors or more"
(7.02); "three cells are outside, each with 35 or 40 sites, on the site state"; "60 sites hold
the bar at 0.6 with three and five samples, and at 0.7 with five"; `n_inside == 49` (31 + 18
floor_high kinds in rule, closest margin 3.33); "eleven runs", "ten bundles", "2 hours"
(16:49:38 to 18:49:41); "10,000 read the same"; NEWS's two bullets; `nrow(d) == 8`,
`n_pass == 7`; the multi-scale "Above" chunk's guards; `detection_said()` and `psi_range()`.

## Findings

- **[severity: claim]** research/recovery.md:1771-1772 (and so 1776) — "A candidate is eligible
  where its share rejected where the model holds is within 2 Monte Carlo errors of 0.05" states
  a two-sided rule. `recovery_gof_choose_removal()` (R/recovery-removal.R:184-185) and its rule
  comment ("at most `level` and `margin` Monte Carlo errors") are one-sided:
  `rate <= 0.05 + 2 * sqrt(0.05 * 0.95 / surveys)`. Read as written, the very next table
  contradicts "Both candidates are eligible": the mean-pass statistic rejects 0.036 where the
  model holds at three passes, 2.03 errors below 0.05 (error 0.00689 at 1,000 surveys; lower
  line 0.0362), so it would be ineligible and the choice would be decided at the level step,
  not by the tie-break. "Under the line of 0.0638" two lines later is the code's rule; the
  defining sentence should say "at most 2 Monte Carlo errors above 0.05".
  - **Rule:** writing.md "State each claim by the code's definition"

- **[severity: claim]** vignettes/removal.Rmd:168-170 — "Where the capture probability fell from
  pass to pass, no check flags a survey but the goodness-of-fit check on the catch summed over
  the sites, which fails 12% of them" is false of the bundle since `gof_sites` exists: on
  `p_falls` the site-by-site row fails 0.070 of surveys (14 of 200), against 0.035 where the
  model holds. The guard at line 133 holds only the pooled row (`gof_at("p_falls") >
  gof_at("holds")`) and nothing about `gof_sites` on `p_falls`, so it passes on the false
  sentence. Line 614 ("No check but goodness of fit flags it") is fine, since it names both rows.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** vignettes/removal.Rmd:634 with its guard at 547 — "it sees a capture
  probability that falls by pass less often than the summed check does" (0.070 against 0.115)
  is a comparison, but its guard is `gof_at("p_falls", "gof_sites") < 0.2`, which passes with
  `gof_sites` anywhere from 0.115 to 0.2, where the sentence is false. Hold it with
  `gof_at("p_falls", "gof_sites") < gof_at("p_falls")`. Likewise line 629-630 "each fails about
  5% of surveys" covers the two-pass `gof_sites` row (0.020), held only by
  `gof_at("holds_two", "gof_sites") < 0.1`, which passes at 0.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: claim]** research/recovery.md:1696-1706 — stale copy of a fact this branch changed.
  The `p_differs` bullet still says "goodness of fit, not run there, fails 0.180 of such surveys
  (below)" and ends "So a goodness-of-fit statistic that keeps the sites apart is worth having;
  it is #105." Since #109 goodness of fit is two rows, and the site-by-site row fails 1.000 of
  these surveys (the table below, line 1738); the 0.180 is the pooled row's alone, and #105 is
  done. Same for line 1692 ("goodness of fit ... fails 0.115"), where `gof_sites` fails 0.070:
  both should name the pooled row, or give both.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: claim]** research/recovery.md:1022-1028 — stale copy. "#11's plan wrote it before
  any result, but for three parts chosen later on measurements ... and the range of occupancy,
  0.3 to 0.7 until #92" sits right under the rule paragraph this diff rewrote (lines 1015-1020).
  It now has a fourth part chosen on measurement, the floor above 0.5 (#109), and the rule's
  occupancy runs from 0.3 to 0.7 again, so "0.3 to 0.7 until #92" reads as if the range is no
  longer 0.3 to 0.7. The article now says four (multiscale.Rmd:384, 401, 854). Line 1404 has the
  same lag in a smaller way: "Its range is now chosen by a rule written at #92's gate", where the
  part above 0.5 is now chosen by #109's rule.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: claim]** research/lessons.md:116 — "the samples run (66 kinds) the last to end": the
  run simulated 102 kinds (`nrow(samples_multiscale.rds$kinds)` is 102, all distinct; the log
  has 102 rows at n = 10,000; 78 earlier plus 24 new, as recovery.md's header says). 66 is the
  planning estimate in progress.md (42 + 24). In the same bullet, "a probe of its new kinds at
  1,000 surveys" probed 36 kinds, the 24 new and the range's 12 at 0.93 (findings.md).
  - **Rule:** none

- **[severity: claim]** research/lessons.md:256 — "Run by id, two of 39 new rows went
  unnoticed": the mutation log ran 39 rows by id, but progress.md records them as 35 new and
  some re-pointed ("35 new, six re-pointed; 39 run by id"). "39 new rows" overstates the new
  ones; "two of the 39 rows run by id" is what the log shows.
  - **Rule:** none

- **[severity: claim]** vignettes/multiscale.Rmd:1669-1670 — the comment above the "What was not
  tried?" guards still says "occupancy is 50% in every design and goodness-of-fit scenario, and
  the conditions stop there: surveys at the next share measured missed". The conditions no
  longer stop at 50%: they reach 70% with the floors above 0.5, and the prose under the chunk
  (1686-1691) now says so. A stale copy, in a comment, of the fact this branch changed.
  - **Rule:** code-check.md "Documentation Staleness"

index, diff and changed files read from file
