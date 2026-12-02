## Checklist read

From the index: "# Code Check Conventions" (all Mechanisms and "Rules that stand alone" headings, in particular "A guard's scope, escape hatches, and remedies", "One fact derived twice", "Documentation Staleness"); "# Code Check — R" headings scanned, none applied.

## What was checked and holds

- Level step: `line` = 0.05 + 2 sqrt(0.05 x 0.95 / 1000) = 0.0638 (log, and bundle `level_line` 0.06378405), one-sided (`<=`), read on `holds` and `holds_two`; both candidates eligible (0.037/0.036 and 0.046/0.046). Matches the prose and "under the line of 0.0638".
- Power steps: `best_of()` at three passes among the eligible, then at two among those left; `prefer` = chisq_sites last. At p_differs both are 1.000 (error 0, difference 0, both stay); at differs_two both 0.881 (difference 0, both stay); decided at `prefer` (log and bundle `step = "prefer"`). So "tied with it at every step of the rule" holds, and "the rule's last step took the per-site chi-square" holds.
- Table: every number matches `20261202_i109_02_removal_gof_choose.txt`, the M1 Max log `20261202_i109_removal_gof_choose.txt` (identical numbers, so "the same numbers, first on the Apple M1 Max" holds) and `inst/vignette-data/gof_removal.rds` `$rows` (built on Apple M4 Max).
- "at two passes the two are the same statistic": checked algebraically; with shares s1, s2 and site total T, mean_pass = T (y2/T - s2)^2 / (s1 s2) = (y2 - T s2)^2 / (T s1 s2) = chisq_sites, and both drop T = 0 sites. Holds.
- "five scenarios above, 1,000 surveys each with 99 simulated, both on the same surveys": matches `recovery_gof_removal()` (5), `surveys <- 1000L`, `nsim <- 99L`, and `read_all()` reading all statistics on each survey.
- 0.150 against 0.066 (p falls by pass, pooled vs per-site): matches the log.

## Findings

- **[severity: claim]** data-raw/removal_gof_choose.R:22-25 — the script's header still describes the rule the way research/recovery.md did before 28ac118: "then the highest power where p differs among sites at three passes, then at two; a tie left goes to chisq_sites". The rule (`recovery_gof_choose_removal()`, R/recovery-removal.R:153-161 and `best_of()`) keeps every eligible candidate within 2 errors of the highest, so "the highest power" does not choose; this is the same sentence 28ac118 corrected, left in its other copy.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: claim]** research/recovery.md:1765-1767 — "within 2 Monte Carlo errors of the highest" reuses the term the same sentence just defined for the level step (the error of one share at 0.05, sqrt(0.05 x 0.95 / 1000) = 0.0069). The code's tie error is the error of the difference, taken as if unpaired, sqrt((b(1-b) + p(1-p)) / surveys) (R/recovery-removal.R:183-185, comment at :157-159), about sqrt(2) times one share's error near equal shares. A reader applying the error just defined gets a narrower tie band than the rule uses; the step-for-step description leaves out the one choice the code comment calls out ("which is wider than it is"). Not decisive on this run (both differences are 0), so it changes no conclusion, only the rule as stated.
  - **Rule:** none
