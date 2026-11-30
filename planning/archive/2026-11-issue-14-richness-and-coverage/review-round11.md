## Checklist read

- The conventions repo `conventions/writing.md` rules named in the brief: "State each claim by the code's definition", "Check that
  each guard covers the set its sentence names", "A caption names every mark the figure draws" (and "Each section,
  bullet and caption reads alone").
- The conventions repo `conventions/code-check.md`, "## Mechanisms" H3 prose: "A guard that fails toward pass", "A proxy is not the
  property", "Restore the bug and prove the guard fires", "One fact derived twice".
- Evidence read: `git show 824235c 9e1264b -- vignettes/richness.Rmd`; `vignettes/richness.Rmd` at HEAD (setup,
  answer-guards, "What does it estimate?", fig-fit, "Where does it break?", "What was not tried?");
  review-round10.md; `R/pk_fit_richness.R:199-207` and `R/utils.R:24-27` (`no_interval()`);
  `R/pk_sim_richness.R:105-107`; the bundle `inst/vignette-data/recovery_richness.rds` (summary, facts,
  descriptions, built).
- Render: HEAD in a detached worktree, installed to a scratch library, `rmarkdown::render()` into the scratch
  directory (`scratchpad/r11.Msy1ss/out/`); `fig-fit-1.png` read. Worktree removed after.

## Findings

- **[severity: fragile]** vignettes/richness.Rmd:829-830 — "Nor does any survey pool each site's visits into one
  unit, as the definition of a unit asks" re-asserts, one section over, the reading round 10's finding 1 rejected and
  824235c removed from 806-807. The definition (235-238) asks that units be independent; its station example pools
  one station's days, but its "one net set, one water sample" examples make each visit's net set or sample a unit.
  It does not ask for pooling: pooling is one way to meet the independence clause (keeping one visit per site is
  another). The same commit now says at 806-807 that what rules visits out is independence, and at 829 that the
  definition asks for pooling. CLAUDE.md (peek#14) names exactly this shape: the same overstatement one clause over.
  It holds if it says what pooling would buy, e.g. "pool each site's visits into one unit, which would make the
  units independent".
  - **Rule:** writing.md, "State each claim by the code's definition" (the article's own definition).
- **[severity: fragile]** vignettes/richness.Rmd:159 and 813-814 — the new sentence prints
  "`r units_of("one_fifty")` sites each visited once" and sets it as "the same number of units at sites of their
  own" beside `repeat_few`. The guard holds the unit count (`units_of("repeat_few") == units_of("one_fifty")`) and
  the gap, but not the two facts the sentence states or depends on: that `one_fifty` has 150 sites and one visit
  each (`units_of()` is sites x visits, so 15 x 10 also passes, and the sentence would then print "150 sites each
  visited once" falsely), and that the two surveys share a community (`f$one_fifty$spread == f$repeat_few$spread`),
  without which the comparison is not like for like. Neither is held anywhere else for `one_fifty` (line 147 holds
  only `units_of("one_fifty") == 150`; the `visits == 1` guard at 139 covers the standard designs only). Today's
  facts are right (bundle: `one_fifty` camera, 150 sites, 1 visit; `repeat_few` camera, 15 sites, 10 visits), so
  no printed word is wrong. Adding `f$one_fifty$visits == 1, f$one_fifty$spread == f$repeat_few$spread` to the
  guard closes it.
  - **Rule:** writing.md, "Check that each guard covers the set its sentence names".
- **[severity: fragile]** vignettes/richness.Rmd:250-251 — "For richness it runs from the species the survey
  observed ... to an upper end `iNEXT` computes, where it can compute one." "one" takes its nearest noun, an upper
  end, so the sentence reads as: the lower end is always the species observed, and the upper end exists where
  `iNEXT` can compute it. The code blanks the whole interval: `richness_core()` calls `no_interval()` when the
  standard error or the upper end is not finite, which sets `se`, `lower` and `upper` to `NA`
  (`R/pk_fit_richness.R:203`, `R/utils.R:24-27`). The third Chao2 bullet (272) places the clause on "its interval"
  and reads correctly. Unreached in every simulated survey (round 10's probe: 0 of 1,000 for each of 13 designs), so
  no number moves; "Where `iNEXT` can compute one, it runs from ..." would hold.
  - **Rule:** writing.md, "State each claim by the code's definition".

Checked and clean:

- **Figure 3 (9e1264b).** `order` is computed on the whole of `again` before the split, so the two layers keep one
  y order; `ex` is `again$survey == 1` on an integer column, so `again[ex, ]` and `again[!ex, ]` partition the 30
  rows with no NA and nothing dropped (`stopifnot(nrow(again) == 30)` holds before). The rendered PNG shows 29 grey
  rows and one blue row, ascending by estimate, the blue one drawn over the grey and the truth's line. The legend has
  two keys, "another survey" (small grey dot, thin bar) and "the example" (large blue dot, thick bar), matching
  what is drawn. `geom_vline()` with `xintercept` as a parameter does not inherit the colour mapping, so the truth
  is black, as before. The caption names the dot, the bar, the vertical line and the blue example; the size is a
  property of a named mark, not a new mark. Rendered caption: "holds the truth in 30 of the 30".
- **The new guard's margin.** Bundle (2,000 surveys each): `one_fifty` mean 30.143 (MCSE 0.239), `repeat_few` mean
  24.202 (MCSE 0.143). Gap 5.94 against the guard's 3: 2.94 species of room, 10.5 Monte Carlo errors of the gap
  (sqrt(0.239^2 + 0.143^2) = 0.279). The unit counts are equal (150 = 150). The guard fails if the sentence's
  contrast reverses or narrows below 3 species; it does not fail on the facts in finding 2.
- **"Five things"** counts five: units of different sizes; species mistaken; a community that changes; community
  size (30 or 62); pooling visits. Round 10's finding 2 is fixed.
- **"which visits to one site are not [independent]"**: `pk_sim_richness()` draws presence once per site
  (`held`, line 105) and repeats it across that site's visits (`at_unit`, 106), so a site's visits share whether a
  species is there. Round 10's finding 1 is fixed at 806-807.

## Enumeration

Rows marked (r10) are unchanged since round 10 and carry its verdict, re-read against HEAD.

| claim | verdict | evidence |
|---|---|---|
| Six words carry the rest of this article | holds (r10, unchanged) | six bullets, six bolded defined terms (234-251) |
| A unit is one piece of a survey ... however long it ran | holds (r10) | fit takes a species x units matrix; nothing measures duration |
| one camera station across its whole deployment, one net set, one water sample | holds as examples (r10) | bears on finding 1 |
| The estimate takes units to be independent, each sampling afresh; one station's 30 days are one unit | holds (r10) | help page; article 293 |
| An interval ... meant to hold the true number in 95% of surveys; a confidence interval | holds (r10) | `level = 0.95` default, not overridden |
| For richness it runs from the species observed ... to an upper end iNEXT computes, where it can compute one | holds where an interval exists; the clause's scope misreads | finding 3; `no_interval()` blanks lower too |
| which the community holds at least | holds (r10) | |
| Sample coverage is reported with no interval | holds (r10) | coverage row `se/lower/upper = NA` (206) |
| Chao2 takes one of three forms, by those two counts | holds (r10) | `ChaoRichness()` three branches |
| Some once and some twice: Q1^2 / (2 Q2), less a small correction for units | holds (r10) | `(n-1)/n * f1^2/(2 f2)` |
| Two or more once and none twice: a second form on the first count alone | holds (r10) | `(n-1)/n * f1(f1-1)/2` |
| None once, or one once and none twice: adds nothing, estimate = count observed | holds (r10) | else branch `S_Chao1 <- D` |
| ... its interval, where iNEXT can compute one, is short | holds | clause now scoped to the interval; 0 of 13,000 probe surveys lacked one (r10) |
| With no species found once, nothing in the data says one was missed | holds (r10) | |
| These two surveys count each visit as a unit of its own, as pk_sim_richness() does | holds | `pk_sim_richness()` builds `n_site * n_visit` columns (106-107) |
| where the estimate takes units to be independent, which visits to one site are not | holds | `held` shared across a site's visits (105-106); article 236, 293 |
| With 60 sites visited 10 times, as close as 600 sites visited once | holds (r10) | `repeat_visits` bias +0.32, `six_hundred` +1.04; guard `off(visits) < bar_count` |
| nearly every species is at one or more of 60 sites | holds (r10) | `richness_expected()` |
| With 15 sites it is not; 23.3 of 30 expected at the sites; estimates average 24.2: above the sites, well below the community | holds (r10) | guards `visits_few$mean > at_sites`, `< truth`, `bias < -4`; description "23.3 at the sites" |
| The same number of units at sites of their own, 150 sites each visited once | holds today; guard covers the count, not "150 sites, once each" or the shared community | finding 2; facts `one_fifty` camera/150/1, `repeat_few` camera/15/10 |
| ... give estimates averaging 30.1 | holds | bundle mean 30.143; guard gap > 3, margin 10.5 MCSE |
| Visiting again finds the species that are there and tells nothing of those elsewhere | holds (r10) | a species with `held = 0` at every site is never detected |
| The coverage estimate runs X points high here, its largest miss in the table | holds (unchanged) | guards `max(abs(cov$bias[!= repeat_few])) < 0.01`, `repeat_few > 0.01` (756) |
| What was not tried? Five things | holds | five named |
| No survey has units of different sizes | holds | `pk_sim_richness()` has one `p` per species, every unit alike |
| None has species mistaken; none has a changing community | holds | simulator draws neither |
| every community has 30 or 62 species | holds | spreads in `range_richness.rds`; `second$truth == 62` guard; others 30 |
| Nor does any survey pool each site's visits into one unit | holds | no design pools; every matrix from `pk_sim_richness()` |
| ... as the definition of a unit asks | does not hold as written | finding 1 |
| the two that visit sites again count each visit as a unit | holds | `repeat_visits`, `repeat_few` have `visits = 10`; only two designs with visits > 1 |
| Figure 3 caption: thirty surveys, same community of 30, in the order of their estimates | holds | `nrow(again) == 30`; `order` from sorted estimate; PNG |
| dot = estimate, bar = 95% interval starting at the observed | holds | `stopifnot(all(again$lower == again$observed))` |
| The vertical line is the truth; the example is in blue | holds | PNG: black line at 30, one blue row, legend matches |
| The interval holds the truth in N of the 30 | holds | computed `holds`; rendered 30 of 30 |
