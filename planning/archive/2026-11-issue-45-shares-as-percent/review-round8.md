# Code-check round 8 of #45: the delta c5e04fd..8eaeef5 (vignettes/occupancy.Rmd), terminal enumeration

## Checklist read

- `code-check-python.md` (read in full): no Python in the delta, so nothing applies.
- `code-check-r.md` (by heading): "A duplicate knitr chunk label fails the build", "ggplot2
  legends and labels", "`[[` on a named ATOMIC vector with an absent key is an error"
  (`labels[[worst$design]]`), "`paste()` with a zero-length argument returns length ONE"
  (`pcts()`, `say()`).
- `code-check-shell.md`, `code-check-spatial.md` (by heading): no index line names a tool or
  shape the delta uses.
- `code-check.md`: the prose of every H3 under `## Mechanisms`, with weight on "A guard's
  scope, escape hatches, and remedies", "One fact derived twice" and "Restore the bug and prove
  the guard fires"; also "An assertion that matches an interpolated value cannot see the claim
  around it" under Rules that stand alone.
- writing.md (from the CLAUDE.md index): "State each claim by the code's definition", "Check
  that each guard covers the set its sentence names".
- Read in full: `vignettes/occupancy.Rmd`, the delta, round 7's findings and the diff of
  8eaeef5. Also read each design's facts and the header comment in `R/recovery-occupancy.R`,
  and `meets_rule()` in `tests/testthat/test-recovery-occupancy.R`.
- Rendered the article from a detached worktree at 8eaeef5 (`rmarkdown::render`, OK). Stripped
  the HTML to text and read it. Removed the worktree; the checkout was not touched.
- Probe: the bundle's facts and flags, and the answer-guards `stopifnot()` run on facts with
  `rare$p` changed to 0.1.

Design facts (bundle): small 20 sites, 5 visits, psi 0.5, p 0.3 (p* 83%). Rare 175, 3, 0.1, 0.3
(p* 66%). low_p 100, 3, 0.5, 0.1 (p* 27%). closure 100, 8, 0.5, 0.3, turnover 0.3. falling_p
150, 3, 0.7, p 0.6/0.4/0.2 (p* 80.8%). split 80, 4, p 0.9, psi a step at elev 0. Flags (any):
low_p 28.4%, small 1.75%, rare 1.60%, closure 11.75%, falling_p 0.45%, falling_p_by_pass
0.05%, split 100%.

## Findings

**[low]** vignettes/occupancy.Rmd:173-174 (with the guard at 149-155): bullet 3's new phrase,
"the fits with detection of 10% on 3 visits", names its survey by the two numbers alone. Its
28% belongs to that survey only while no other survey tried has the same detection on the same
visits. Today that holds (rare is 30% on 3, falling_p falls to 20% on 3), so the rendered
article maps exactly. Nothing holds it, though. With `f$rare$p` set to 0.1, every guard in
`answer-guards` still passes (probed): `missed(rare)` is still `c("psi", "detected")`. Bullet 2
would then describe two surveys at "detection of 10%" on 3 visits, and bullet 3 would hand the
28% to the words that fit both, which is the round-7 defect back again. This is the same
mechanism the review has chased: the words name a set and nothing maps it to the variable the
number reads. Fix (one line in the `stopifnot()` at 149): no other hard design shares low_p's
detection and visits, e.g.
`sum(vapply(f[unique(hard$design)], function(x) identical(x$p, f$low_p$p) && identical(x$visits, f$low_p$visits), logical(1))) == 1`.
**Rule:** code-check.md, "A guard's scope, escape hatches, and remedies"; writing.md, "Check
that each guard covers the set its sentence names".
**Inside a round-7 fix?** yes (8eaeef5 brought in the phrase, and with it the claim that it
names one survey).

Nothing else. Every row below that can be read against the conditions maps exactly.

## Enumeration

Definitions the article gives: bullet 1's three conditions are at least 60 sites (sites), the
species at 30% to 70% of sites (psi), and p* of at least 80% (detected). The model either matches
how the survey was drawn or does not. The test's `breaks_assumption` and the R header say closure,
falling_p and split meet all three conditions and break the model instead. falling_p_by_pass
meets them and matches the model, so it is standard (blue).

| # | line | words (rendered) | could be read to cover | number / guard reads | verdict |
|---|---|---|---|---|---|
| 1 | 191 (fig 1 legend, blue) | "the conditions above, with a model that matches" | standard designs + falling_p_by_pass (meets all three, model matches) | `psi$kind == "standard"`; tests hold every standard design to the rule | maps exactly |
| 2 | 192 (fig 1 legend, red) | "the other surveys tried" | low_p, small, rare, closure, falling_p, split | `kind == "hard"` rows with a psi row: all but split; caption says split has no row; guard 118, 186 | maps exactly |
| 3 | 33-39 (fig 1 y-axis) | "Low detection, few visits", "Small survey", "Rare species", "Species moves between visits", "Detection falling by pass", "Falling by pass, fitted by pass" | each its design ("few visits" also fits rare's 3 visits) | `labels[design]` | out of scope: labels unchanged since c5e04fd. "Low detection, few visits" is an accepted tradeoff. The new text does not contradict the others: "Rare species" is a name, and bullet 2 gives its two misses |
| 4 | 210-223 (fig 1 caption) | "Blue marks are surveys that meet the conditions in the answer, fitted with a model that matches… Red marks are the other surveys tried"; "The survey with a covariate that splits the sites has no row" | as rows 1-2; split | as rows 1-2; guard 186 | maps exactly |
| 5 | 161-167 (bullet 1) | "surveys of at least 60 sites, … 30% to 70% …, at least 80% …, fitted with a model that matches" | the standard designs, falling_p_by_pass; excludes closure, falling_p, split by the model clause | `std` (kind standard); `worst`, `cover_lo/hi` over std | maps exactly. (Aside: the covariates design's per-elevation truths, 27% and 73%, show as blue points outside "30% to 70%". The condition is the share of sites, `mean(truth$psi)` in the test, and these words are unchanged in substance since c5e04fd, so out of scope) |
| 6 | 168 (bullet 2 lead) | "On the other surveys tried, the estimate of occupancy, where there is one, is off, most often high" | all six hard | `hard_psi` (guard 115), split the one without a psi row (118), `!meets_bar` (44) | maps exactly |
| 7 | 169 | "a survey of 20 sites" | below 60 sites: small only | `f$small$sites`; `missed(small) == "sites"` | maps exactly |
| 8 | 169-170 | "a species at 10% of sites, looked for on 3 visits with detection of 30%" | psi below 30% and p* 66%: rare only (misses psi + detected) | `f$rare`; `missed(rare) == c("psi","detected")` | maps exactly |
| 9 | 170-171 | "detection of 10% with 3 visits" | p* 27%: low_p only (misses detected) | `f$low_p`; `missed(low_p) == "detected"` | maps exactly |
| 10 | 171-172 | "surveys fitted with a model that does not match how they were drawn: a species that moves between visits, detection that falls from pass to pass, and a covariate that splits the sites" | closure, falling_p (the model clause excludes falling_p_by_pass), split | `setequal(hard designs, …)` (150); the test's `breaks_assumption` | maps exactly |
| 11 | 173-174 (bullet 3) | "28% of the fits with detection of 10% on 3 visits" | low_p only, at today's facts | `flag("low_p")` (126) | maps exactly, but uniqueness is unguarded (the finding above) |
| 12 | 174-175 | "2% of the small survey's and of the rare species'" | small (only design below 60 sites), rare (only design below 30%) | `flag("small")`, equal at whole percents to `flag("rare")` (127) | maps exactly |
| 13 | 175-176 | "12% where the species moves between visits" | closure | `flag("closure")` | maps exactly |
| 14 | 176 | "under 1% where detection falls from pass to pass" | falling_p. Read wider, falling_p_by_pass too (0.05%), still under 1% | `flag("falling_p")` in (0, 0.01) (154) | maps (the wider reading is also true) |
| 15 | 176-177 | "every fit where a covariate splits the sites" | split | `flag("split") == 1` (154) | maps exactly |
| 16 | 177 | "A fit can pass every check run and still be off" | any hard fit | small/rare `bias_rest` at whole percents (134-137) | maps (an existence claim) |
| 17 | 674-676 (hard table lead) | "a survey that misses at least one of the conditions, or one fitted with a model that does not match … The last row is the one above it fitted correctly" | rows: low_p, small, rare (miss), closure, falling_p (mismatch), falling_p_by_pass (the last row, named as the exception) | `hard_tab` rows | maps exactly |
| 18 | 681-682 (table) | "Low detection, few visits: 100 sites, 3 visits, detection 10%" | low_p | `low`, `flag("low_p")` | maps (label accepted) |
| 19 | 683 | "Small survey: 20 sites, 5 visits" | small | `small_psi`, `flag("small")` | maps exactly (no p given, so a reader cannot check detection here; not a contradiction) |
| 20 | 684-687 | "Rare species: occupancy 10%, 175 sites, 3 visits, detection 30%" | rare (psi + detected) | `rare_psi`, `flag("rare")`; `length(f$rare$p) == 1` | maps exactly (round-7 fix; renders "detection 30%") |
| 21 | 688-694 | "Species moves between visits: … 30% chance …" | closure | `clo_visit`, `flag("closure")` | out of scope: unchanged |
| 22 | 695-696 | "Detection falling by pass (60%, 40%, 20%), fitted as if every pass had the same detection" / "The same surveys, fitted with a detection for each pass" | falling_p / falling_p_by_pass | `fall`, `fixed` | out of scope: unchanged |
| 23 | 716-722 (hard table caption) | "Surveys that miss a condition or are fitted with a model that does not match them, and in the last row the same surveys fitted with one that does" | as row 17 | as row 17 | maps exactly |
| 24 | 727-768 (bullets under "Where does it break?") | "Low detection, few visits", "A small survey and a rare species", "A species that moves between visits", "Detection falling by pass", "A covariate that splits the sites" | each its design | `low`, `small_psi`/`rare_psi`, `clo_*`, `fall`/`fixed`, `split_*` | out of scope: unchanged since c5e04fd. Checked against the new text: "98% or more pass" agrees with bullet 3's 2%; the split bullet's 100% `boundary_fitted` agrees with "every fit" (the any-check flag is 1); "not in the table above" agrees with row 17 |
| 25 | 393-395 | "'Where does it break?' has surveys that pass every check run on them and still run high" | small, rare | guard 130-137 | out of scope: unchanged, and not contradicted |
| 26 | 516, 525, 571 | "The conditions in the answer above…", "The surveys in the table below meet those conditions", "Surveys that meet the conditions" | standard designs in table 2 (falling_p_by_pass sits in table 3, and nothing says table 2 is all of them) | `in_table` | maps (not one of the six; listed because it names the conditions) |

Round-7 fixes checked: bullet 3's phrase renders "28% of the fits with detection of 10% on 3
visits" and names low_p alone at today's facts (finding above: unguarded). The rare row renders
"detection 30%" and is guarded to a single `p`. Neither fix brought in a mismatch with the rendered
table, figure or bullets.
