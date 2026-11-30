# Review round 9: commit 43a708f (vignettes/richness.Rmd, the unit and the three forms)

## Checklist read

- `/tmp/codecheck.pg2PZW/code-check.md`, "## Mechanisms" H3 prose (table rows skipped), with the
  most attention on "A proxy is not the property" and "A guard's scope, escape hatches, and remedies".
- The conventions repo `conventions/writing.md`: "State each claim by the code's definition" and "Check that each
  guard covers the set its sentence names".

## What was checked, and held

- **iNEXT 3.0.2 `ChaoRichness()`** (printed from the namespace): first form when `f1 > 0 & f2 > 0`;
  second when `f1 > 1 & f2 == 0`; otherwise `S = D` with a normal-type interval from `var_obs`.
  Bullet 2's condition ("two or more found once and none twice") is the code's exactly.
- **One found once and none twice adds nothing:** yes. It falls to the `else` branch (S = D), and
  the second form would add `Q1 (Q1 - 1) / 2 = 0` anyway. Bullet 3's second case is right, and
  matches research/recovery.md ("none detected in exactly one unit, or one and none in exactly two")
  and the `pk_fit_richness()` help page.
- **"Its interval is short" in both of bullet 3's cases:** measured. Over 900 simulated surveys
  (600, 1,000 and 2,000 units; camera and even spreads; seed 5) the fit's interval width was, for
  Q1 = 0 (570 fits), median 0 and max 2.99 species; for Q1 = 1, Q2 = 0 (17 fits), 1.50 to 1.94
  species. No fit had a missing interval. Hand cases agree (Q1 = 1, Q2 = 0 at 15, 60 and 600
  units: upper ends 1.3 to 1.7 above the count observed; the first form on a similar survey:
  24 to 64.3). True in both cases.
- **"Known as Chao2" for the estimate as a whole:** consistent with the help page ("the estimator
  of Chao (1987), known as Chao2, in the form Colwell et al. (2012) give ... or plus ... where no
  species was detected in exactly two"). Not a finding.
- **Unit definition vs "takes three things as given"** (each unit drawn on its own; repeat visits
  are not such units) and "What was not tried?" (no units of different sizes): consistent.
- The changed passages carry no inline R and no guard; the session's render passed.

## Findings

- **[severity: fragile]** vignettes/richness.Rmd:263 — Bullet 1's condition, "Some species found
  twice", is not the code's: iNEXT uses the first form only where `f1 > 0 & f2 > 0`. A survey with
  none found once and some found twice (Q1 = 0, Q2 > 0, common in large surveys) meets bullet 1
  *and* bullet 3, after a lead-in saying the estimate "takes one of three forms, by those two
  counts". The estimate agrees either way (the first form adds 0^2 / (2 Q2) = 0), but the code
  routes that survey to the third form, with its short normal-type interval, not the first form's
  log-normal one, and research/recovery.md says "otherwise the species observed" for it. A reader
  with Q1 = 0 and Q2 = 3 is told two forms apply. Stating bullet 1 as "Some found once and some
  twice" makes the three conditions the code's and mutually exclusive.
  - **Rule:** the conventions repo's `conventions/writing.md`, "State each claim by the code's definition"; code-check.md, "A proxy is not the property".

- **[severity: fragile]** vignettes/richness.Rmd:234-237 against :795-802 and R/pk_sim_richness.R:8
  (man/pk_sim_richness.Rd) — The new definition says a station's whole deployment is one unit and
  its days are not separate units. The article's repeat-visit surveys ("60 sites, 10 visits each",
  "15 sites, 10 visits each") are fitted with each visit as a column, and `pk_sim_richness()`'s
  help page, which the article uses, says "a unit is one visit to one site". The article never says
  that those surveys count units as its own definition forbids, and "Where does it break?" explains
  the 15-site miss by the sites alone ("Visiting again finds the species that are there and tells
  nothing of the species that are somewhere else"). Measured here: the bundle's designs re-drawn
  400 times (seed 3), each fitted as drawn and again with each site's 10 visits pooled into one
  unit, as the new definition says. At 15 sites, split 24.4 species (bundle: 24.2), pooled 29.6
  (Monte Carlo SE 0.55), truth 30. At 60 sites, split 30.2 (bundle 30.3), pooled 31.1 (SE 0.28).
  So, read with the new definition, the 15-site miss comes mostly from counting visits as units,
  not from species absent from the sites, and a reader who follows the definition gets close to
  the truth where the article says the estimate breaks. Nothing in the diff is false, but the
  article now holds a definition and a break explanation that point different ways, with the
  simulator's help page on the other side. Possible fixes: say in "Where does it break?" that
  those surveys give each visit its own column, as the definition says not to; or measure the
  pooled form and say what it does. Either way, say "unit" the same way in the article and in
  `pk_sim_richness()`'s help ("one visit to one site" vs "one station across its whole
  deployment").
  - **Rule:** the conventions repo's `conventions/writing.md`, "State each claim by the code's definition" (one term, two definitions across an article and its sibling help page); none for the measurement.

Probes: scratchpad scripts `pool.R`, `third.R`, `neg.R` (session scratchpad, not committed).
