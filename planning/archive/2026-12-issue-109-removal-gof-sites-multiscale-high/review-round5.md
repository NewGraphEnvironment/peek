# Code-check round 5: #109's write-up after 1de8299

## Checklist read

- `code-check.md`: read "A guard's scope, escape hatches, and remedies", "Restore the bug and prove the guard fires", "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it", and found the headings "A proxy is not the property" and "One fact derived twice". 35 of its 39 `###` headings not read.
- `code-check-r.md`: read "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", and found the heading "Moving prose into a code chunk hides it from tools that scan the document". 135 of its 136 `###` headings not read.
- Index read whole.

## Sources

The two diffs (`fix.diff` for 1de8299, `diff` for the write-up since e23e9dd) and the rendered `removal.txt`. In a detached worktree of HEAD (since removed): `inst/vignette-data/recovery_removal.rds` (`$gof`, `$flags`), `gof_removal.rds`, `samples_multiscale.rds` (`$kinds`, `$high`, `$rule_high`), and `main`'s `samples_multiscale.rds` (78 kinds); `data-raw/logs/removal_gof/20261202_i109_*` (the two logs agree line for line on every share, eligibility and choice); `data-raw/logs/multiscale_samples/20261202_i109_*`; the start and finish times of the eleven 20261202 run logs; `R/recovery-removal.R` (`recovery_gof_rule_removal`, `recovery_gof_choose_removal`), `R/recovery-multiscale.R` (`recovery_psi_floor_*`, `recovery_rule_multiscale_high`, `recovery_in_rule_multiscale`), `R/pk_fit_removal.R` (`removal_chisq*`, `gof_skip.pk_removal`); `planning/active/progress.md` and `findings.md`. `multiscale.txt` in the scratchpad was rendered before 4de0123's last wording (its "still fall short" and "at it and above" are no longer in the source), so I checked the multi-scale sentences against `vignettes/multiscale.Rmd` at HEAD, not against that render.

## Part 1: the hunks of 1de8299

| hunk | verdict |
|---|---|
| lessons.md: "102 kinds, 24 of them new"; "a probe of the 36 kinds its new rule reads, at 1,000 surveys, took 2 minutes on the M1 Max" | true: 102 rows in the bundle against 78 on `main`, 24 of them `floor_high`; findings.md says 36 kinds (24 new and the range's 12 at 0.93), 2 min on 8 workers |
| lessons.md: "Two of the 39 rows run by id went unnoticed" | true: progress.md says 39 run by id, 37 noticed at first |
| recovery.md: "four parts chosen later", with the range "0.3 to 0.7 until #92 and 0.3 to 0.5 since" and "the floor above 0.5, which since #109 reaches 0.7 again" | true |
| recovery.md: "Its range at the floor is chosen by a rule written at #92's gate" | true |
| recovery.md `falling_p`: `gof` 0.115 and `gof_sites` 0.070, against 0.045 and 0.035 | true (bundle) |
| recovery.md `p_differs`: `gof` 0.180 and `gof_sites` "every one"; "since #109 it is `gof_sites`" | true: 1.000 of 200 |
| recovery.md eligibility: "at most 0.05 and 2 Monte Carlo errors, at three passes and at two (a share below 0.05 is eligible however far below)" | true: `eligible <- rate("holds") <= line & rate("holds_two") <= line`, one-sided |
| multiscale.Rmd untried-guards comment | true, and held by the chunk's own guards (`rule[["psi_high"]] == 0.5`, `next_psi > psi_high`, `max(floors_high$psi) == max(psr$facts$psi)`) |
| removal.Rmd answer guard: `gof_at("p_falls", "gof_sites") > s_holds`, `< gof_at("p_falls")` | holds the new sentence (7% against 4%, and seldom). It fails if the site-by-site share fell to the holds share or rose past the pooled one. `removal.txt` shows the new text, so the chunk renders |
| removal.Rmd answer text: "no check flags a survey but goodness of fit, and that seldom: ... 12% ... 7%, against 4% and 4%" | true: 0.115, 0.070, 0.045, 0.035; `flag("falling_p") == 0` |
| removal.Rmd hard guards: `abs(holds_two gof_sites - 0.05) <= 0.04`; `p_falls gof_sites < p_falls gof` | the first holds "each fails about 5%" (an accepted tradeoff), the second "less often than the summed check does"; each fails when its sentence would be false |

No hunk adds a false claim or a broken expression.

## Part 2: every statement of a number, count, comparison or quantifier about the goodness-of-fit rows or the floor above 0.5

| file | statement | verdict |
|---|---|---|
| NEWS.md | `gof_sites` "sees a capture probability that differs among sites, which the pooled `gof` row sums away" | true: 1.000 against 0.180 |
| NEWS.md | "it runs at two passes, where `gof` cannot" | true (`gof_skip.pk_removal`; neither row runs where the catch did not fall) |
| NEWS.md | "`pk_diag_gof()` returns a row for each statistic a model has" | true (`gof_checks`) |
| NEWS.md | "at least 96% of the time at 60% occupancy and 98% at 70%" | true (`rule_high`) |
| lessons.md | "rebuilt ten bundles"; "removal's pooled row came back identical" | true: ten `recovery_*`/other bundles at e23e9dd; the `gof` rows match `main`'s table |
| lessons.md | "eleven runs side by side took 2 hours ... the samples run (102 kinds, 24 of them new) the last to end; a probe of the 36 kinds ... 2 minutes" | true: eleven logs started 16:49:38Z, samples finished last at 18:49:41Z; counts as in Part 1 |
| lessons.md | "set to what 1,000 surveys a kind read, and 10,000 read the same"; "margins ... about a third" | true: the probe read 0.96 and 0.98 (findings.md); margins in MC errors scale by sqrt(10), and the probe's large ones (2.59, 2.99) are 0.37 and 0.31 of the run's (7.02, 9.70) |
| lessons.md | "Two of the 39 rows run by id went unnoticed" | true |
| recovery.md header | "every number as it was but removal's ... the samples run 24 kinds more" | true |
| recovery.md designs table | "5 of 8" checks run | true: 8 rows, optimiser, gof and gof_sites not run |
| recovery.md flags table | `gof_sites` not run on every design | true (`ran` 0) |
| recovery.md `falling_p` | "None of the five checks the recovery fits run flags it"; 0.115/0.070 against 0.045/0.035 | true |
| recovery.md `p_differs` | "No check the recovery fits run flags any fit"; 0.180, "every one" | true |
| recovery.md Goodness of fit | `gof` "one degree of freedom at three passes, and none at two"; `gof_sites` "runs at two passes too"; neither where the catch did not fall | true of `R/pk_fit_removal.R` |
| recovery.md gof table | the ten rows | true, every share and median p equal to `b$gof` |
| recovery.md | "`gof_sites` holds its level at three passes and at two, rejects every survey where p differs ... at three passes and 0.885 at two, and sees a p that falls by pass no better than `gof` does" | true: 0.035, 0.020, 1.000, 0.885; 0.070 against 0.115 |
| recovery.md | "Every `gof` number is the one the run before #109 measured" | true: the old table's 0.045/0.115/0.180 and medians |
| recovery.md | "27.8% low" | true (-0.278) |
| recovery.md | "1,000 surveys each with 99 simulated", "the five scenarios" | true (log) |
| recovery.md | eligibility, one-sided | true |
| recovery.md:1766 | "then the highest share rejected where p differs among sites at three passes wins, then at two; a tie left goes to ..." | **false**: see finding 1 |
| recovery.md | "the same numbers, first on the Apple M1 Max" | true: both logs agree on every share |
| recovery.md candidates table | 15 values | true (log `_02_`) |
| recovery.md:1780 | "Both candidates are eligible, under the line of 0.0638, and tie on both powers" | true: 0.037/0.036 and 0.046/0.046 under 0.05 + 2·sqrt(0.0475/1000) = 0.0638; 1.000/1.000 and 0.881/0.881 |
| recovery.md | "0.150 against 0.066" | true |
| recovery.md:1784 | "the mean-pass statistic, which matched it on every scenario but the falling p, where the two are 1.2 Monte Carlo errors apart (0.066 and 0.053)" | **false** in its first half: see finding 2. The 1.2 is true (0.013 / 0.0106) |
| recovery.md rule paragraph:1016 | "psi from 0.3 to 0.7"; "0.93 up to psi 0.5, 0.96 up to 0.6 and 0.98 up to 0.7" | true of the rule as `recovery_in_rule_multiscale()` reads it (the named `recovery_rule_multiscale` alone holds `psi_high` 0.5, and the sentence names `recovery_rule_multiscale_high` beside it) |
| recovery.md | "four parts chosen later on measurements" | true |
| recovery.md range | "at 0.6 three cells miss ... +0.024, +0.021, +0.022" | unchanged and outside this branch's numbers; the three misses agree with the bundle (site_bias at 35/3, 40/3, 35/5) |
| recovery.md Above 0.5 | grid "0.6 and 0.7, at 0.93, 0.96 and 0.98, three and five samples, 35, 40 and 60 sites" | true (`recovery_psi_floor_multiscale`) |
| recovery.md Above 0.5 | rule: lowest detection at which every cell at it and above is inside by 2 errors, never below a lower floor; the range climbs while each has one; "0.55 reads 0.6's", above 0.7 outside; "the one reader of the rule since #109" | true of `recovery_psi_floor_choose()` and `recovery_in_rule_multiscale()` |
| recovery.md Above 0.5 | "10,000 surveys each, p 0.6" | true (`built$reps`, log) |
| recovery.md Above 0.5 table | 36 cells | true: every verdict and margin to one decimal matches `high$choice$cells`; "meets, narrowly (+1.5)" is the one cell that meets with margin under 2 |
| recovery.md | "floor is 0.96 at 0.6 and 0.98 at 0.7 ... runs to 0.7" | true |
| recovery.md | "Every cell at and above each floor is inside by 7.0 errors or more" | true: min 7.02 |
| recovery.md | "At 0.7 and 0.96 three cells are outside, each with 35 or 40 sites, on the site state as at 0.93" | true: 35/3 site_bias, 40/3 site_calibration (meets, margin 1.46), 35/5 site_bias |
| recovery.md | "set before the run to what a probe of 1,000 surveys a kind read: the same answer" | true |
| recovery.md Not taken | "At 0.93, 60 sites hold the bar at 0.6 with three and five samples, and at 0.7 with five" | true (+7.5, +11.8; +3.1; 0.7/3/60 is -0.3) |
| recovery.md does-not-show | "measured at 0.6 and 0.7 only"; "60 sites hold the bar at 0.6 at the lower floor" | true |
| multiscale.Rmd answer | "all but four", "Four conditions were set by measurement" | true |
| multiscale.Rmd answer | "96% of the time at 60% and 98% of the time at 70% occupancy" | true |
| multiscale.Rmd answer | "all `n_inside` kinds ... meet the bars, the closest with room", `n_inside == 49` | true: 31 before, plus the 18 high cells now inside the rule (0.6 at 0.96 and 0.98, 0.7 at 0.98), all inside, min margin 7.02 > 3 |
| multiscale.Rmd above 50% | "the lowest of 93%, 96% and 98% at which every survey at that chance or a higher one ... meets the bars with room; never less than a lower share asks; the range climbs while each share has one" | true |
| multiscale.Rmd above 50% | "At 60% every survey meets the bars with room once ... 96% ..., and at 70% once ... 98%"; "three surveys of 35 and 40 sites miss the bars or meet them without room" | true, and held (`n_short == 3`, `short_sites == c(35, 40)`, min margin > 5) |
| multiscale.Rmd untried | "above 70% nothing was measured"; "measured at 60% and 70% only, and a share between them is asked for the higher one's"; "the conditions ask every size of survey for the same floor" | true |
| removal.Rmd answer | "The checks flag the first and the third, and seldom the second" | true as the bullet goes on to say: the third is flagged by `gof_sites` (100%), the second seldom (12%, 7%) |
| removal.Rmd answer | 100% against 4%; 12% and 7% against 4% and 4% | true (rounded from 1.000, 0.035, 0.115, 0.070, 0.045) |
| removal.Rmd example | eight checks, seven pass, the optimiser not run | true as rendered (`nrow(d) == 8`, `n_pass == 7`) |
| removal.Rmd checks | "Neither is run where the catch did not fall ... With two passes where the catch fell, `gof` is not run ... and `gof_sites` is" | true of `gof_skip.pk_removal` |
| removal.Rmd Where it breaks | falling p: "No check but goodness of fit flags it, and that seldom" | true |
| removal.Rmd Where it breaks:626 | "Goodness of fit site by site flags nearly every such survey" | true at the floor of what was measured: every survey at three passes, 88.5% at two; guard `s_differs > 0.95` |
| removal.Rmd gof section | "each fails about 5%" | accepted tradeoff |
| removal.Rmd gof section | summed check "seldom sees" falling or differing capture; site-by-site "sees capture that differs among sites, at three passes and at two, where the summed check cannot run; it sees a capture probability that falls by pass less often than the summed check does" | true (0.115, 0.180; 1.000, 0.885; 0.070 < 0.115), each held |
| removal.Rmd Table 4 | five rows, two columns, "not run" at two passes; caption "200 ... 30 sites, 3 passes but where the row says two, and 40 fish" | true |

## Findings

- **[severity: claim]** research/recovery.md:1766: "then the highest share rejected where p differs among sites at three passes wins, then at two; a tie left goes to the per-site chi-square". The code does not let the highest share win outright. `best_of()` in `recovery_gof_choose_removal()` keeps every candidate whose share is within `margin` (2) Monte Carlo errors of the best, the error of the difference taken as if from different surveys. That is how the rule's own header comment (R/recovery-removal.R:157-160) states it. As written, the sentence says a candidate one error below the best loses at this step, where the code calls it a tie and goes on. The same holds for "then at two". Here the outcome is the same, because the measured powers were exactly equal. But the sentence is the rule's description, and it is false for every near tie.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression drops the condition that made it true)
- **[severity: claim]** research/recovery.md:1784: "the mean-pass statistic, which matched it on every scenario but the falling p". Where the model holds at three passes, the two candidates read 0.037 and 0.036 (the table four lines above, and the `_02_` log). So they did not match on every scenario but the falling p. If "matched" means "within Monte Carlo error", the falling p's 1.2 errors match too, and the contrast the sentence draws goes away. Either the sentence names the holds scenario as well, or it says what "matched" means.
  - **Rule:** none

index, diff and changed files read from file
