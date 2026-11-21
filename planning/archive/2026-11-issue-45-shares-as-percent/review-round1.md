# Code-check round 1: #45 (shares as percent in the articles)

## Checklist read

- code-check-python.md: in full (none of it applies; no Python in the diff).
- code-check-r.md, by heading: read 6 sections. "Moving prose into a code chunk hides it from tools that scan the document"; "A duplicate knitr chunk label fails the build, and reading the diff will not find it"; "ggplot2 legends and labels: a key for an unused factor level, and ggrepel labels that must avoid each other"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks". 120 not read.
- code-check-shell.md, by heading: read 0. 72 not read (the diff has no shell).
- code-check-spatial.md, by heading: read 0. 94 not read (the diff has no spatial code).
- code-check.md: read the prose of all 14 H3s under `## Mechanisms`, plus "An assertion that matches an interpolated value cannot see the claim around it". 23 other headings not read.

## How I checked it

- Rendered `occupancy.Rmd` and `records.Rmd` with `rmarkdown::render()` from a scratch copy, against the installed peek. Both knit cleanly, every `stopifnot()` passes, and there are no duplicate chunk labels.
- Stripped the rendered HTML of `<pre>`, `<code>` and scripts, then scanned the prose, captions and table cells for decimals and "N in M". The only decimal left is the bridge sentence "60% as 0.6", plus the build date and DOIs. There is no "percentage point", and "of the truth" appears only in the sentence that negates it.
- Checked each inline number against the bundle. The answer reads 50.7% vs 50.0% (long_weak psi), coverage 94% to 97%, then 28%, 2% and 12%. The bar is worked as 48% to 52% and 13% to 17%. The states lines read 14.1% vs 12.5%, and 14.1% held 12.4%. The bullets read 47% vs 50%, 54% vs 50%, 13% vs 10%, 77% vs 50% and 84%, and 76% vs 70%.
- Confirmed `cal$mean - cal$calibration` is the share occupied, against `states_summary()`. Confirmed `low$truth + low$bias_rest` is the mean of the passing fits, against `recovery_run()`.
- Looked at figure 1. Circles, dots and segments draw, the closure pair is in the stated order, and the 0–100% axis labels are right.

## Findings

- **[severity: fragile]** vignettes/occupancy.Rmd:129-130: "So a fit that passes every check can still run high." This sentence is new to the answer, and no guard holds it. It is a claim about fits with no failed check, which is the bundle's `bias_rest`. No `stopifnot()` in the article reads `bias_rest` for small, rare or closure. `answer-guards` checks only `bias` (all fits) and the flag rates. The one `bias_rest` guard (`low$bias_rest < 0`) points the other way. Today the sentence holds: `bias_rest` is +0.031 for small, +0.016 for rare and +0.243 for closure. But a rebuild where the flagged fits carry the excess would leave the sentence false and the build green. The same unguarded claim is older at line 347 ("surveys that pass every check and still run high"). A fix: add `round(100 * (small_psi$truth + small_psi$bias_rest)) > round(100 * small_psi$truth)` (or the closure equivalent) to `answer-guards`, at the precision the sentence implies. The rule broken is writing.md "Check that each guard covers the set its sentence names".
  - **Rule:** none

- **[severity: fragile]** vignettes/occupancy.Rmd:634: the hard table's closure row now reads "whether it is at a site is drawn afresh before each visit, with a 30% chance". The simulator's `turnover` is "Probability that a site's state is drawn again before each visit after the first" (`R/pk_sim_occupancy.R:24`). It is the chance of a redraw, not of presence; the redraw itself uses psi = 50%. The new wording says the redraw happens before every visit. "With a 30% chance" then reads as the chance the species is there, which contradicts the 50% truth printed in the same row. The old wording ("drawn afresh before a visit with probability 0.3") made the probability the redraw's. Suggested wording: "each site's state has a 30% chance of being drawn afresh before each visit after the first". The rule broken is writing.md "State each claim by the code's definition".
  - **Rule:** none

- **[severity: fragile]** vignettes/occupancy.Rmd:161-170, 174: figure 1 draws a `geom_segment()` from each truth to its average estimate, in the row's colour. The caption names the open circle, the filled dot and the colours, but not this line. On the red rows the line is the most visible mark, and it is what the reader reads as the gap. The rule broken is writing.md "A caption names every mark the figure draws".
  - **Rule:** none

- **[severity: fragile]** vignettes/occupancy.Rmd:467-469: in `range-guards`, `ex_wide * b$bar[["bias"]] < b$bar[["bias"]]` cannot fail. The same `stopifnot()` has already asserted `ex_wide == 0.5`, so this reduces to `0.5 < 1`. The sentence it is meant to hold ("it is not 2% of the truth, which would be a narrower bar") is true of any share under 100%, so the guard decorates rather than protects. Either drop it, or have it hold something that can move, such as the bar being additive as `meets_bar` computes it (`R/recovery.R`).
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** vignettes/records.Rmd:193-215: the new CLAUDE.md rule asks for "one sentence where [decimals] first meet the prose ('the code writes 60% as 0.6')". This article now writes shares as percents (lines 80-81, 206-207, 228-229). But it prints `fit$estimates` and the fortnight estimates as decimals, with no bridge sentence. A reader sees 0.3-ish values in the output and "31%" in the prose beside them. occupancy.Rmd has the bridge at line 232; records.Rmd needs its own, because each article stands alone. The rule broken is the CLAUDE.md "Numbers in an article" rule added in this diff.
  - **Rule:** none
