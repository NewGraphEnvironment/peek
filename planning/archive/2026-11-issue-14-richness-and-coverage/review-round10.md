## Checklist read

- The conventions repo `conventions/writing.md`: "Each section, bullet and caption reads alone", "Define a term in its own
  place, before it is used", "State each claim by the code's definition", "Check that each guard covers
  the set its sentence names".
- The conventions repo `conventions/code-check.md`, "## Mechanisms" H3 prose: "A guard that fails toward pass", "A fixture
  that cannot reach the failure mode" (read in full); the rest skimmed for the prose rule only.
- Evidence read: `git diff 30c0373..2dc1a53 -- vignettes/richness.Rmd`; the whole of `vignettes/richness.Rmd`
  at 2dc1a53; `R/pk_fit_richness.R` (roxygen and `richness_core()`); `R/utils.R` `no_interval()`;
  `R/pk_sim_richness.R` (`n_visit`, one column per visit); `research/recovery.md` lines 1570-1590 and the
  richness designs table; `iNEXT:::ChaoRichness` printed from iNEXT 3.0.2; the bundle
  `inst/vignette-data/recovery_richness.rds`.
- Probe (scratchpad `neg.R`, not committed): 1,000 surveys of each of the 13 designs' facts, through
  `iNEXT::ChaoRichness()` as `richness_core()` calls it, counting fits whose standard error or upper end is
  not finite (so `no_interval()` blanks the interval) and fits in the third form.

## Findings

- **[severity: bug]** vignettes/richness.Rmd:803-804 — "where the definition of a unit above counts a
  site's visits as one" says something the definition does not say. The definition (234-237) counts one
  continuous deployment as one unit ("one station's 30 days are one unit, not 30"), and its own examples,
  "one net set, one water sample", make each visit's net set or sample a unit: a site visited ten times with
  a net or a water bottle has ten units by those examples. The conditions list (501, "each unit is at a site
  of its own") also presupposes that several units can sit at one site. What rules a site's visits out is
  the independence clause (236, "each sampling the community afresh") and the assumption at 293 ("Repeat
  visits to one site are not such units"), not the definition's counting. A reader holding the
  definition's examples reads 803 as contradicting them. The sentence holds if it points at the clause
  that does the work, e.g. "where the estimate takes units to be independent, which visits to one site are
  not (above)".
  - **Rule:** writing.md, "State each claim by the code's definition" (the definition here is the
    article's own: the sentence names it and covers a different set).
- **[severity: fragile]** vignettes/richness.Rmd:825 — "Four things." under "What was not tried?" is now one
  short: 812-813 says "Pooling each site's visits into one unit was not measured here", a fifth thing not
  tried, stated outside the section that counts them. A reader of "What was not tried?" alone (it is a
  linked heading) gets four, and the count is a quantifier nothing checks.
  - **Rule:** agent-operations.md, "Documents that share an ancestor corroborate nothing" (`all N` as words
    to check); writing.md, "Each section, bullet and caption reads alone".
- **[severity: fragile]** vignettes/richness.Rmd:248-251 and 271-272 — the interval definition says "For
  richness it runs from the species the survey observed ... to an upper end `iNEXT` computes", and the third
  Chao2 bullet says "its interval is short", both of every fit. In the third branch of `ChaoRichness()` the
  variance `var_obs` can come out below zero; `richness_core()` then calls `no_interval()` and the fit has
  the estimate with no standard error, lower or upper (the help page: "richness then has its estimate and
  no standard error or interval"; research/recovery.md:1586). The probe found it in 0 of 1,000 surveys of
  each of the 13 designs, so no number or figure in the article is touched; the sentence is about what a fit
  reports, and the code defines a case it does not cover. A clause ("where `iNEXT` can compute one") would
  hold it.
  - **Rule:** writing.md, "State each claim by the code's definition".
- **[severity: fragile]** vignettes/richness.Rmd:803-813 — "they measure what counting visits as units
  costs" gives a baseline for 60 sites (as close as 600 sites visited once) but not for 15: there the
  comparison stated is the species at the sites and the community, and the cause stated ("Visiting again
  finds the species that are there and tells nothing of the species that are somewhere else") is a cost of
  having 15 sites, which pooling the visits into 15 units would share (15 independent units, `few_units`,
  average about half the community). The same-size baseline that makes the miss a cost of counting visits,
  150 sites visited once (`one_fifty`, meets the bars), is not named. A reader cannot tell from the passage
  whether the 15-site miss is the cost of counting visits as units or of having few sites; the sentence at
  811-812 is supported either way (a species absent from every site visited is never detected, whatever is
  counted as a unit), so this is a framing gap, not a false sentence.
  - **Rule:** writing.md, "Each section, bullet and caption reads alone".

Checked and clean:

- **The three Chao2 bullets partition every survey.** `ChaoRichness()` (iNEXT 3.0.2) branches
  `f1 > 0 & f2 > 0` / `f1 > 1 & f2 == 0` / else. Bullet 1 "Some species found once and some twice" is the
  first; bullet 2 "Two or more found once and none twice" the second; bullet 3 "None found once, or one found
  once and none twice" is the complement: f1 = 0 (any f2) and f1 = 1 with f2 = 0. f1 = 1 with f2 > 0 falls in
  bullet 1, as in the code. No overlap, no gap. Bullet 3's last sentence is scoped to "no species found
  once" and claims nothing of the f1 = 1 case.
- **"meant to hold the true number in 95% of surveys"**: `level` defaults to 0.95, the article never sets
  it, and every other mention (answer bullet "built to hold the truth in 95% of surveys", the 30-survey
  caption "its 95% interval", "Coverage of the interval ... whose 95% interval holds the truth") agrees.
- **"Six words"**: the list has six bullets, each opening with one bolded defined term (a unit, a
  detection, the community, species richness, sample coverage, an interval); the other bold words are their
  statistical names.

## Enumeration

| claim | verdict | evidence |
|---|---|---|
| Six words carry the rest of this article | holds | six bullets, six defined terms (232-251) |
| A unit is one piece of a survey ... over however long it ran | holds | the fit takes a species x units matrix; nothing in it measures duration |
| one camera station across its whole deployment, one net set, one water sample | holds as examples; see finding 1 for what they imply about visits | |
| The estimate takes units to be independent, each sampling the community afresh | holds | help page "takes each unit as drawn at random and on its own"; article 292-293 |
| so one station's 30 days are one unit, not 30 | holds (illustration of the independence clause) | |
| An interval is a range around an estimate, meant to hold the true number in 95% of surveys | holds | `level = 0.95` default; never overridden in the article |
| Its statistical name is a confidence interval | holds | |
| For richness it runs from the species observed ... to an upper end iNEXT computes | holds in every simulated survey; omits the no-interval branch | finding 3; `richness_core()` `lower = chao[[1]]`, `upper = chao[[5]]`, `no_interval()` when not finite |
| which the community holds at least | holds | observed species are in the community by construction |
| Sample coverage is reported with no interval | holds | `richness_core()` coverage row `se/lower/upper = NA` |
| Chao2 takes one of three forms, by those two counts | holds | `ChaoRichness()` three branches on f1, f2 |
| Some found once and some twice: adds Q1^2 / (2 Q2), less a small correction for the number of units | holds | `(n - 1)/n * f1^2/(2*f2)` = X - X/n |
| Two or more found once and none twice: a second form built on the first count alone | holds | `(n - 1)/n * f1*(f1 - 1)/2` |
| None found once, or one once and none twice: adds nothing, the estimate is the count observed | holds | else branch `S_Chao1 <- D` |
| ... and its interval is short | holds where an interval exists; finding 3 | upper = D/(1-P) + z sqrt(var)/(1-P), P small |
| With no species found once, nothing in the data says one was missed | holds (scoped to f1 = 0) | |
| These two surveys count each visit as a unit of its own, as pk_sim_richness() does | holds | `pk_sim_richness()` builds `n_site * n_visit` columns, one per visit |
| where the definition of a unit above counts a site's visits as one | does not hold as written | finding 1 |
| they measure what counting visits as units costs | holds for 60 sites (baseline stated); baseline unstated for 15 | finding 4 |
| With 60 sites visited 10 times the estimate is as close as with 600 sites visited once | holds | `repeat_visits` bias +0.32, `six_hundred` +1.04 (recovery.md); guard `off(visits) < bar_count` |
| nearly every species is at one or more of 60 sites | holds (unchanged) | `richness_expected()` at_sites |
| With 15 sites it is not; X of 30 species expected at the sites; estimates average Y: above the species at the sites, well below the community | holds | guards `visits_few$mean > at_sites`, `< truth`, `bias < -4` |
| Visiting again finds the species that are there and tells nothing of the species elsewhere | holds | a species absent from every site has `held = 0` in `pk_sim_richness()`, whatever the unit count |
| Pooling each site's visits into one unit was not measured here | holds | no design in `R/recovery-richness.R` pools visits; every design's matrix comes from `pk_sim_richness()` |
| What was not tried? Four things | one short since 2dc1a53 | finding 2 |
| Answer bullet "Where the same 15 sites are visited 10 times each, they average ..." | holds; does not say how units are counted, and reads correctly once 803 is reached | |
| Assumption "Repeat visits to one site are not such units" (293) | holds; consistent with the new definition's independence clause | |
