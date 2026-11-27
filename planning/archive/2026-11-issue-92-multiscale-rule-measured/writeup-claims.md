# The write-up's sentences, taken from the diff (#92)

Every sentence the branch added or changed in the prose files, by construction: the `+` lines of
`git diff -U0 2858c0e...HEAD` per file, joined, and cut at sentence ends; in the article, lines inside
code chunks left out (the article's inline values are read on its render). Table rows are kept as
one row each. A row is verified when its source and the value there are named and agree.

Total: 203; 15 new or changed since round 2 checked it.

## research/recovery.md (104)

1. three earlier models' rows identical in every column and activity overlap's added; all five made on 2026-11-23 at #14's `050c61d`, on the same machine, the four earlier models' rows identical in every column they had and richness's added; all five made on 2026-11-25 at #68's `867fa09`, on the same machine, with occupancy's, removal's, activity overlap's and richness's rows identical in every column and multi-scale's changed only for `long_weak`: its kind, in the three CSVs that carry one, and its row gone from the starts table, which lists standard designs; multi-scale's made on 2026-11-27 at #92's `962c446`, on the same machine, with the rule's floor, form and range applied, every number and CSV row as they were and only the bundle's rule changed · **Issues:** #3 (single-season occupancy, and the method); #19 (what a between two); #40 (a search that stops short: fixed for multi-scale occupancy in #68, and #85 for occupancy); #68 (with #40: one check of a formula's terms, #44; the rule's floor on site detection, #49, and #86 for its range of psi; sites that share water, #50); #92 (the rule read on three samples a site, #88, its range of psi, #86, sites that share water on two more designs, #90, a seeded producer for the two starts' counts, #89, and the driver for the runs, #91) · **Produced by:** `data-raw/recovery_run.R <model>`, which writes The rule for a standard design (`recovery_rule_multiscale`), read on a survey's mean over its sites and on the replicates the protocol planned: at least 35 sites; psi from 0.3 to 0.5; theta from 0.1 to 0.9; a probability of at least 0.93 that the samples and replicates taken at a site detect the species where it is; at least 0.8 that a sample's replicates show DNA that is in it; and at least half the sites with three or more samples. #11's plan wrote it before any result, but for three parts chosen later on measurements, each by a rule of its own written before its grid was run: the floor on site detection, 0.8 in #11's plan, 0.96 from #68 and 0.93 from #92, read on three samples a site, a line chosen after both lines' results had been seen ("The floor on site detection", below), so two samples until #92; the half of the sites that need the three samples ("How much of a survey needs three samples"); and the range of occupancy, 0.3 to 0.7 until #92 ("The range of occupancy").  [NEW SINCE ROUND 2]
2. The floor put `long_weak`, at 0.84, outside the rule: it is a hard case from #68 on, with every number it had as a standard design.
3. The rest of the designs kept their place through each change. the rule's 0.93 (0.96 when #68 made it a hard case).
4. It meets the bar all the same: psi +0.008, theta +0.000, p -0.001, of where the other ends, and it can be either.
5. `data-raw/multiscale_starts.R` (#89) counts how often, on the 24 settings of a scan first made by hand for #68's first review: 80 sites, 4 samples and 3 replicates; theta 0.9, 0.99, 0.997 and 1; psi 0.5 and 0.95; p 0.2, 0.5 and 0.9; 25 surveys each from one seed, both searches of every survey held to the fit's own (`data-raw/logs/multiscale_starts/20261127_i92_*`).
6. Of the 600 surveys, the data's start ended more than 0.001 ahead, and was kept, in 53, 16 of them fits with no failed check; the start of zeros was more than 0.001 ahead in 72.
7. The optimiser's code does not mark the search that stopped short: from zero it was 0 in 49 of the 53 surveys where the data's start was ahead.
8. (The scan by hand, unseeded, read 46, 11 and 86.) A survey of this kind is a test: there the search from zero stops at a theta of 1 without converging, 6.2 lower in log-likelihood than the search from the data ends, at 0.98, with no check failed.
9. `theta_high`, at 0.97 with 40 sites and 5 samples, is not such a design.
10. **The rule that chooses the floor** was written at #68's gate before its grid was run, and The grid: a site detection of 0.84, 0.87, 0.90, 0.93 and 0.96 at 35, 40 and 60 sites, with one number of samples at every site and theta solved for each.
11. The floor is the lowest value at which every kind at it and at every larger value meets what a standard design is held to with a margin of at least 2 Monte Carlo errors, at every number of sites; where no value qualifies, 0.96.
12. The margin is of the number nearest its line among all the verdict reads: the bias and the coverage of psi, theta and p, and the bias, calibration and coverage of both states.
13. Until #68 it left coverage out: no verdict then measured needed one, each kind that missed having a bias or a calibration outside its line.
14. The grid was measured on 2026-11-25 with two samples a site and with three (`data-raw/logs/multiscale_samples/20261125_i68_*`), and again on 2026-11-27 for #92, every number the same (`20261127_i92_*`).
15. "yes" is inside, with a margin of 2 or more: - **Read on three samples a site the rule gives 0.93, and that is the floor (#92).** Every kind from 0.93 up is inside by 3.3 errors or more; at 0.90 a survey of 35 or 40 sites misses.
16. The rule reads one line, and which line was chosen at #92's gate after both had been seen, so that choice was made on results.
17. What keeps it honest is the rule below, written before its run, which says how much of a survey must have the three samples.
18. - **Read on two samples a site no value qualifies**, and from #68 to #92 the floor was that reading's fallback, 0.96.
19. Up to 0.93 a survey of 35 or 40 sites misses on the site state, as at 0.808: its bias or calibration is 0.020 to 0.055.
20. At 0.96 the bias is inside with room, and what misses is coverage.
21. Two samples reach 0.96 only with theta at 0.855, and theta is then estimated at its boundary in some fits, which report no interval: 7.0% of fits of 35 sites and 5.9% of 40 fail a check, theta's coverage is 0.896 and 0.904, and the sample state's 0.891 and 0.902, against 0.90.
22. So the floor of 0.96 admitted a survey measured to miss (35 sites, two samples) and turned away one measured to meet with room (three samples at 0.93).
23. A site with two samples now counts towards the floor on site detection, a mean over every site, and not towards the share of sites the rule asks to have three. do better than two or three of high theta at the same site detection: a probe at 2,000 surveys had 12 samples a site at 35 sites meeting at 0.90, narrowly, and at 0.93. ### How much of a survey needs three samples The rule asks for at least half the sites with three or more samples.
24. Whether "half" may stand was decided by a rule written at #92's gate before its run (#88; `recovery_form_multiscale`, `recovery_form_cells()` and `recovery_form_choose()`): it stands only if every weakest survey the wording admits is inside by 2 errors, and any cell outside makes it "every site".
25. The weakest such surveys have three samples at half the sites, rounded up (18 of 35, 20 of 40, 30 of 60), and fewer at the rest, with theta solved so that the mean site detection over all the sites is 0.93 or 0.96: two samples at the rest with p 0.6, and one with p 0.9.
26. With one sample at the rest, 0.93 at p 0.6, and 0.96 at any p, need a theta above the rule's 0.9, so the wording does not admit those surveys and they are not measured.
27. Measured on 2026-11-27, 10,000 surveys each, psi 0.5: Every cell is inside, so the wording stays "half".
28. The nearest is three samples at 18 of 35 sites and two at the rest, at 0.93, theta 0.719, where the site state's calibration is 5.2 errors from its line. ### The range of occupancy Every design has psi 0.5, and until #92 the rule claimed 0.3 to 0.7.
29. Its range is now chosen by a rule written at #92's gate before its run (#86; `recovery_psi_range_multiscale`, `recovery_psi_range_choose()`): occupancy 0.3, 0.4, 0.5, 0.6 and 0.7, with three and with five samples at every site, at the floor's site detection, 0.93, at 35, 40 and 60 sites; each end of the range is the farthest value from 0.5 at which every cell at it, and at every value between it and 0.5, is inside by 2 errors.
30. Where 0.4 or 0.6 misses, that end stays at 0.5.
31. Measured on 2026-11-27, 10,000 surveys each, p 0.6: - **So the rule's occupancy runs from 0.3 to 0.5.** The low end is the grid's own.
32. The high end stays at 0.5: at 0.6 three cells miss, each on the site state's bias, +0.024 (35 sites, three samples), +0.021 (40, three) and +0.022 (35, five) against its line of 0.02.
33. The site state at a site with no positive is the probability it holds the species all the same, which grows with occupancy, and so does its bias.
34. Every miss at 0.7 is on the site state too.
35. - **Not taken:** the range the plan expected, 0.3 to 0.7; and a floor on site detection that rises with occupancy (#86's second option), a second form to measure, at twice the kinds.
36. Occupancy above 0.5 is unmeasured beyond this grid.
37. The fit multiplies its likelihood over sites.
38. `data-raw/multiscale_shared.R` (#50, #90) measures with 3 replicates, psi 0.5 and p 0.6, 10,000 surveys a kind through the recovery harness (`data-raw/logs/multiscale_shared/20261127_i92_*`, bundled as `inst/vignette-data/shared_multiscale.rds`).
39. It does so on three designs, each inside the rule: `balanced`, the balanced design's 5 samples a site and theta 0.6 (#50); and two named at #92's gate before their run, near the rule's edges (#90): `fewer`, 3 samples a site and theta 0.65, a site detection of 0.940, and `rarer`, 9 samples a site and theta 0.3, 0.949.
40. Each design's kind with no dependence is its control, and the script stops unless every control meets the bar: they do, by 22.4, 21.7 and 23.8 errors.
41. A control cannot see a fault in the dependence itself, so the script also stops unless each kind's surveys were drawn as it names: the correlation between a pair's states, and the share of samples that held DNA at each of the six classes of site the draw tells apart (an upper site with the species and without; a lower site by its own state and the upper's).
42. On every design the estimates do not move.
43. The interval is too narrow, since the standard error is that of 80 independent sites whatever the pairs do: at a correlation of 1 the estimates spread 1.41, 1.35 and 1.38 times it, near the square root of 2.
44. Coverage is under the bar from a correlation of 0.75 on, on all three; at 0.5 `balanced` is under it by 0.3 Monte Carlo errors, and `fewer` and `rarer` over it by 1.6 and 1.4, so at 0.5 each verdict is narrow.
45. Theta, p and both states stay inside their lines. the share of sites that hold it, and theta against what a site's own DNA gives (0.6, 0.65 and 0.3), though with DNA carried in more samples than that hold it at a site with the species.
46. Occupancy runs high on every design, by about as much on each.
47. **No fit in either set failed a check**: 0 of 240,000.
48. Nothing in a fit says its sites were hard case and no row of the sample check; #90 added the two designs and changed nothing under `R/`.
49. - **Occupancy above 0.5.** The range is measured from 0.3 to 0.7 at the floor, with three and five samples a site ("The range of occupancy", above), and the rule stops at 0.5 because surveys at 0.6 miss on the site state.
50. In that grid more sites and more samples help: at 0.6 every survey of 60 sites meets the bar, and five samples at 40 sites do; but the rule keeps one range for every size.
51. Whether a higher floor on site detection holds the bar there is not measured.
52. Every design is at 0.5.
53. - **The other corners of the rule.** No design is near the high end of theta or the floor on sample detection.
54. The floor on site detection is measured ("The floor on site detection", above) with two and with three samples a site, and the weakest surveys "half the sites with three or more samples" admits are measured with two and with one at the rest ("How much of a survey needs three samples"), at psi 0.5 alone.
55. (`data-raw/multiscale_samples.R`) has three samples at 12 of 40 sites, and at 30 of 100, and one at the rest.
56. Both are outside the rule on site detection (0.668 with theta 0.6, 0.385 with theta 0.3) and on the share of sites with three or more samples (0.3).
57. | commit | `962c446` |
58. | date | 2026-11-27T02:50:12Z |
59. | site detection | 3 samples: 35, 40, 60 sites | 2 samples: 35, 40, 60 sites |
60. | 0.84 | no (-16.1), no (-14.5), no (-2.9) | no (-19.5), no (-17.7), no (-9.4) |
61. | 0.87 | no (-11.8), no (-9.5), meets, narrowly (+0.7) | no (-15.5), no (-14.1), no (-4.4) |
62. | 0.90 | no (-6.6), no (-2.6), yes (+7.2) | no (-10.8), no (-9.4), yes (+2.1) |
63. | 0.93 | yes (+3.3), yes (+5.9), yes (+16.7) | no (-4.1), no (-0.8), yes (+10.2) |
64. | 0.96 | yes (+17.3), yes (+18.6), yes (+24.2) | no (-3.0), meets, narrowly (+0.8), yes (+13.1) |
65. | at the rest | site detection | 35 sites | 40 sites | 60 sites |
66. |---|---|---|---|---|
67. | 2 samples, p 0.6 | 0.93 | yes (+5.2) | yes (+7.4) | yes (+20.8) |
68. | 2 samples, p 0.6 | 0.96 | yes (+16.6) | yes (+19.9) | yes (+23.4) |
69. | 1 sample, p 0.9 | 0.93 | yes (+19.3) | yes (+22.4) | yes (+24.1) |
70. | psi | 3 samples: 35, 40, 60 sites | 5 samples: 35, 40, 60 sites |
71. |---|---|---|
72. | 0.3 | yes (+10.9), yes (+14.4), yes (+21.3) | yes (+15.3), yes (+17.5), yes (+23.8) |
73. | 0.4 | yes (+9.2), yes (+11.8), yes (+22.9) | yes (+11.7), yes (+14.9), yes (+22.8) |
74. | 0.5 | yes (+3.3), yes (+5.9), yes (+16.7) | yes (+5.7), yes (+7.8), yes (+17.7) |
75. | 0.6 | no (-4.5), no (-0.7), yes (+7.5) | no (-3.1), yes (+3.1), yes (+11.8) |
76. | 0.7 | no (-11.6), no (-8.6), no (-0.3) | no (-12.0), no (-6.9), yes (+3.1) |
77. | design | correlation | psi, mean | coverage of psi | spread of the estimates | mean reported standard error |
78. |---|---|---|---|---|---|
79. | `balanced` | 0 | 0.501 | 0.953 | 0.0570 | 0.0567 |
80. | `balanced` | 0.25 | 0.502 | 0.928 | 0.0636 | 0.0566 |
81. | `balanced` | 0.5 | 0.500 | 0.899 | 0.0694 | 0.0565 |
82. | `balanced` | 0.75 | 0.503 | 0.870 | 0.0750 | 0.0564 |
83. | `balanced` | 1 | 0.502 | 0.851 | 0.0794 | 0.0563 |
84. | `fewer` | 0 | 0.503 | 0.956 | 0.0612 | 0.0611 |
85. | `fewer` | 0.25 | 0.504 | 0.931 | 0.0674 | 0.0611 |
86. | `fewer` | 0.5 | 0.502 | 0.905 | 0.0729 | 0.0609 |
87. | `fewer` | 0.75 | 0.503 | 0.882 | 0.0780 | 0.0609 |
88. | `fewer` | 1 | 0.503 | 0.865 | 0.0821 | 0.0608 |
89. | `rarer` | 0 | 0.500 | 0.953 | 0.0596 | 0.0595 |
90. | `rarer` | 0.25 | 0.502 | 0.930 | 0.0662 | 0.0595 |
91. | `rarer` | 0.5 | 0.501 | 0.904 | 0.0716 | 0.0593 |
92. | `rarer` | 0.75 | 0.501 | 0.877 | 0.0776 | 0.0592 |
93. | `rarer` | 1 | 0.501 | 0.853 | 0.0817 | 0.0592 |
94. | design | share of theta carried | psi, mean (0.5) | coverage of psi | theta, mean | sites with a positive that did not hold the species |
95. |---|---|---|---|---|---|
96. | `balanced` | 0.25 | 0.573 | 0.748 | 0.572 | 0.118 |
97. | `balanced` | 0.5 | 0.607 | 0.543 | 0.582 | 0.169 |
98. | `balanced` | 1 | 0.623 | 0.427 | 0.651 | 0.199 |
99. | `fewer` | 0.25 | 0.565 | 0.832 | 0.628 | 0.094 |
100. | `fewer` | 0.5 | 0.601 | 0.648 | 0.636 | 0.149 |
101. | `fewer` | 1 | 0.622 | 0.481 | 0.702 | 0.198 |
102. | `rarer` | 0.25 | 0.572 | 0.778 | 0.291 | 0.113 |
103. | `rarer` | 0.5 | 0.604 | 0.590 | 0.302 | 0.163 |
104. | `rarer` | 1 | 0.617 | 0.484 | 0.346 | 0.198 |

## research/bayesian_alignment_multiscale.md (25)

1. rows it moved were read again; #88 was the row that should change, read again when #92 changed the rule's floor, form and range; #81 the question this read files, #83 the question its branch's review files of two of the pattern's rows, and #38 is **Status:** read complete, read again after #68 merged, and the rule's row read again for #92; no row should change.
2. **What changed.** One row: the rule that calls a design standard.
3. Its floor on site detection was below where the bar is measured to hold (#49); #68 raised it from 0.8 to 0.96, which still admitted a kind of survey measured to miss (#88). #92 read the floor on three samples a site, 0.93, and set the share of sites that need them and the range of occupancy, each by a rule written before its run, and every survey measured inside the rule now meets the bar with room (`standard_rule`).
4. No row should change. either search can stop at the ceiling short of the other: in a seeded scan of 600 such surveys it was the kept fit in 53 (`data-raw/multiscale_starts.R`, #89).
5. The rule keeps the better of two ends and does not *Where it stands.* Most of the rule was written before any result, which is the pattern's practice, and every standard design meets the bar: the largest bias is +0.004 and the lowest coverage 0.943. surveys at its first floor on site detection, 0.8, outside the bar (#49).
6. Three parts of the rule are now chosen on measurements, each by a rule written before its grid was run: the floor, read on three samples a site (0.93); the share of sites that need the three samples, which stayed at half once the weakest surveys that wording admits were all measured inside the bar; and the range of occupancy, cut from 0.3 to 0.7 to 0.3 to 0.5, since surveys at 0.6 miss on the site state (`research/recovery.md`, "The floor on site detection" and the two sections after it).
7. Which line the floor is read on was chosen after both lines were seen; the rule for the share was written to test that choice.
8. Every kind of survey measured inside the rule, 31 of the 78 the script measures, meets the bar by 3.33 errors or more.
9. Nine outside it meet too, by 2 errors or more: five surveys of 60 or 100 sites a floor turns away (on site detection or on the samples a site), since the rule's floors do not change with the number of sites, and four at occupancy 0.6 or 0.7, past its range, three of them at 60 sites and one at 40.
10. The rule also admits surveys no one measured: sample detection near its floor, and the half-the-sites surveys at an occupancy other than 0.5 (`research/recovery.md`, "What this does not show").  [NEW SINCE ROUND 2]
11. Simulating a design is how the book finds where it works, and no survey measured inside the rule misses, so it is **aligned** (`standard_rule`).
12. The one standard design the floor turned away, `long_weak`, meets the bar all the same (`long_weak_case`).
13. The other hard designs are **aligned** (`theta_high_case`, None.
14. The row that should change at the first read, the rule that calls a design standard (#88), was read again once #92 changed the rule's floor, form and range, and it is aligned.
15. | `two_starts` | `R/pk_fit_multiscale.R:499` | Fitted from two starts, every coefficient at zero and a crude estimate from the data; the first is kept unless the other's log-likelihood is more than `0.001` higher, and a start that errors is dropped. The book asks for more than one start sometimes, not always (BDA3 ch. 13, p. 311). The second is the kept fit in 0.000 of fits on every standard design, where occupancy's is in 0.049 of fits on one, and in 53 of 600 surveys with theta near 1 in a seeded scan (`data-raw/multiscale_starts.R`, `research/recovery.md`). | aligned |
16. | `standard_rule` | `R/recovery-multiscale.R:24` | A design is standard with at least 35 sites, psi from 0.3 to 0.5, theta from 0.1 to 0.9, a chance of at least 0.93 that a site holding the species gives a positive, at least 0.8 that a sample's replicates show DNA that is in it, and at least half the sites with three or more samples. Three parts were chosen on measurements, each by a rule written before its grid was run: the floor, first 0.8, then 0.96 (#49), now 0.93 read on three samples a site, a line chosen after both were seen; the half of the sites with three samples, kept once every weakest survey that wording admits met the bar (#88); and the range of occupancy, first 0.3 to 0.7, cut to 0.5 where surveys at 0.6 miss on the site state (#86). Simulation is how a design is shown to work (Rethinking ch. 3, p. 61), and every kind measured inside the rule meets the bar with room; some larger surveys outside it meet too. The line the floor is read on was chosen after both were seen. | aligned |  [NEW SINCE ROUND 2]
17. | `recovery_gof_off` | `R/recovery-multiscale.R:199` | Every recovery fit runs with the goodness-of-fit check off, as the pattern's do, and the check's power is measured apart. | no bearing |  [NEW SINCE ROUND 2]
18. | `recovery_live` | `tests/testthat/test-recovery-multiscale.R:17` | 1,000 surveys a design, live, from the logged run's seed: many simulated data sets (BDA3 ch. 10, p. 270). | aligned |
19. | `estimand_parameter` | `R/recovery-multiscale.R:201` | The truth an estimate is held to is the value a survey was simulated from (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). With one sample a site the product of psi and theta is held too. | aligned |  [NEW SINCE ROUND 2]
20. | `heterogeneity_case` | `R/recovery-multiscale.R:345` | The goodness-of-fit check's power is measured on three scenarios, with a fourth it is not run on: its operating characteristic (BDA3 ch. 4, p. 91), at 99 simulated surveys each. | aligned |  [NEW SINCE ROUND 2]
21. | `stop_case` | `R/recovery-multiscale.R:208` | A standard design stops a sample's replicates at its first positive, and its estimates meet the bar (biases of +0.000, +0.004 and +0.003): measured for this model on a design held to the bar, where the pattern measured occupancy by a probe. What is skipped depends only on what earlier replicates showed (BDA3 ch. 18, p. 450). | aligned |  [NEW SINCE ROUND 2]
22. | `one_sample_case` | `R/recovery-multiscale.R:267` | One sample a site: only the product of psi and theta is in the data. It is recovered, and the split is where the search stopped (psi +0.043, theta -0.057), with `sites_resampled` failing on every fit. A parameter the data cannot settle, measured and said (BDA3 ch. 4, p. 89 and Rethinking ch. 6, p. 169). | aligned |  [NEW SINCE ROUND 2]
23. | `theta_high_case` | `R/recovery-multiscale.R:268` | DNA in nearly every sample: theta is flagged at its boundary in 0.316 of fits, which report no interval for it, so its coverage is 0.617 over all fits and 0.902 among the rest. The flag is the right one for an estimate at the edge (BDA3 ch. 16, p. 412). | aligned |  [NEW SINCE ROUND 2]
24. | `low_p_case` | `R/recovery-multiscale.R:269` | Few replicates at low detection: psi runs +0.039 high over all fits and +0.037 among the fits with no failed check, so for most of them no check says so. Found by simulating the design (Rethinking ch. 3, p. 61); a pass is not a statement that an estimate is sound. | aligned |  [NEW SINCE ROUND 2]
25. | `long_weak_case` | `R/recovery-multiscale.R:248` | Many samples with DNA in few: a site holding the species gives a positive with a chance of 0.84, so the design has been outside the rule since its floor rose to 0.96 and is under it at 0.93, and the tests name that floor as the one condition it breaks. It is measured inside the bar all the same, with psi +0.008 high. A design the rule turns away is still simulated and said (Rethinking ch. 3, p. 61). | aligned |  [NEW SINCE ROUND 2]

## research/public.md (2)

1. **Verified:** 2026-11-23, at `eac8ed0` on `main`; the richness row on 2026-11-24, at #14's head, the references row the same day, at #67's, and the guard row the same day, at `06c5ff5` (#63), with #67's rows at `38da9ef` on 2026-11-25, and the multi-scale row's counts at #68's `867fa09` the same day and again at #92's `962c446` on 2026-11-27 · **Issues:** #8 (the bar and the flip), #9
2. | Multi-scale occupancy recovers known values | the same bar | met: 4 standard designs, 14 quantities, all inside; 4 hard designs (one, `long_weak`, was standard until the rule's floor on site detection rose from 0.8, #49; the floor is 0.93 since #92) | `research/recovery.md`, "Multi-scale occupancy"; `inst/vignette-data/recovery_multiscale.rds`, rebuilt at #92's `962c446` on 2026-11-27 | |  [NEW SINCE ROUND 2]

## research/README.md (1)

1. | [`bayesian_alignment_multiscale.md`](bayesian_alignment_multiscale.md) | Multi-scale occupancy read against the same two books: 37 choices, 24 of them the pattern's made again in this model's own code and 13 its own (among them peek's own likelihood on the log scale, its gradient and optimiser, the form its search is made on, the second unseen state, the four hard designs), each with its line and a verdict, and a page where the verdict is about the books; the row that should change at the first read, the rule that calls a design standard, read again for #92 and aligned, and the question it files. Held by the same check, as its second model |

## NEWS.md (4)

1. - The conditions a multi-scale survey is held to now ask for three samples at half the sites or more and a site that holds the species giving a positive at least 93% of the time, and allow occupancy from 30% to 50%, where they asked for two samples and 96% and allowed up to 70%.
2. Each was set by a rule written before the surveys that set it were run, but for one choice made on their results: the floor is read on surveys with three samples a site, picked after surveys with two and with three had both been seen.
3. Every survey measured inside the conditions meets the bars.
4. At occupancy 60% some surveys miss: at the sites with no positive the probability that the species is there runs high. [The article](https://newgraphenvironment.github.io/peek/articles/multiscale.html) has the three tables, and measures sites that share water on two more surveys, with three samples a site and with nine, where the interval for occupancy is too narrow in the same way (#88, #86, #90).

## CLAUDE.md (5)

1. `data-raw/multiscale_shared.R` measures sites that share water.
2. Since peek#92 that floor is read on three samples a site, and the share of sites that must have them and the range of occupancy are each chosen the same way (`recovery_form_choose()`, `recovery_psi_range_choose()`), all three measured by `data-raw/multiscale_samples.R`.
3. Since peek#91 a script starts and collects them: `data-raw/runs_launch.sh <commit> <dir> [name ...]` clones the checkout once a run and gives each a port, `data-raw/runs_collect.sh [--logs-only] <commit> <dir>` refuses a run not finished at that commit before it copies anything back, and `data-raw/runs_compare.R <ref or dir>` says what moved in each bundle.
4. The runs are the rows of `data-raw/runs_list.tsv`; `data-raw/runs_collect-check.sh` shows each refusal red.
5. A run that stopped on what it measured is collected with `--logs-only`.

## vignettes/multiscale.Rmd (33)

1. all but three of them fixed before any result was seen: at least `r say(rule[["sites"]])` sites, at least half of them with `r number_words[rule[["samples"]]]` or more samples; a species at `r psi_range()` of sites, with its DNA in `r pct(rule[["theta_low"]])` to - **Three conditions were set by measurement.** The that a site holding the species give a positive `r pct(first_floor)` of the time, with `r number_words[first_samples]` samples at half the sites, and allowed a species at up to `r pct(first_psi_high)` of sites.
2. Surveys simulated at that floor missed the bars; a floor raised to `r pct(fl$context$floor)` still allowed two samples a site that missed; and occupancy had been simulated at `r pct(shared$psi)` alone.  [NEW SINCE ROUND 2]
3. So each of the three was set by a rule written before its surveys were run, but for one choice made on the results, which number of samples the floor is read on: the floor is now `r pct(rule[["detected"]])`, with `r number_words[rule[["samples"]]]` samples at half the sites or more, and occupancy stops at `r pct(rule[["psi_high"]])`, since some surveys at `r pct(next_psi)` missed.  [NEW SINCE ROUND 2]
4. In the measurement those rules read, all `r n_inside` kinds of survey inside the conditions meet the bars, the closest with room.
5. "How many samples does a site need?" has those. seen but for three of its numbers: - at least `r say(rule[["sites"]])` sites, at least half of them with `r number_words[rule[["samples"]]]` or more samples; - a species at `r psi_range()` of sites, with its DNA in `r pct(rule[["theta_low"]])` to `r pct(rule[["theta_high"]])` of the samples taken where it is; species gives a positive at least `r pct(rule[["detected"]])` of the time.
6. The floor on that last chance, the `r number_words[rule[["samples"]]]` samples and how many sites need them, and the upper end of occupancy were not set in advance: they were `r pct(first_floor)`, `r number_words[first_samples]` and `r pct(first_psi_high)`, and "How many samples does a site need?" says how each came to be what it is. is the lowest such chance at which every survey, at that value and at every higher one, meets the bars with room, and the grid's highest value if none does.
7. "With room" means not narrowly.
8. With `r number_words[fl$facts$samples]` samples a site the rule puts the floor at `r pct(fl$choice$floor)`: every survey from there up meets the bars with room, and under it no survey of 35 or 40 sites meets them.
9. That is the floor the conditions now have, with `r number_words[fl$facts$samples]` samples counted.
10. Which number of samples the rule is read on was chosen after both columns had been seen, so that choice was made on results; the next rule, written before its surveys were run, tests it.
11. With `r number_words[fl$facts$context]` samples a site no value of the grid qualifies.
12. At its highest, `r pct(top)`, a survey of 35 sites still misses the bars, and one of 40 meets them narrowly.
13. The cause is not the one lower down, where occupancy and the answer to "was it here?" run high.
14. Two samples reach `r pct(top)` only where `r pct(top_kind(35)$theta)` of samples carry the DNA, near the top of what that share can be.
15. A fit whose estimate of it comes back stuck at the edge of its range fails the `boundary` check and reports no interval for it, and an interval sites and `r pct(top_kind(40)$flagged)` of 40 fail a check, and the interval for DNA in a sample holds the truth in `r pct(top_kind(35)$theta_coverage, 1)` and `r pct(top_kind(40)$theta_coverage, 1)` of surveys, against the bar's `r pct(b$bar[["coverage"]])`.
16. **How many of the sites need `r number_words[fm$facts$samples]` samples?** The conditions ask for at least half.
17. Whether half is enough was settled by a rule written before its surveys were run: the weakest surveys "half" allows must all meet the bars with room, or the conditions would ask for `r number_words[fm$facts$samples]` samples at every site.
18. Those surveys have `r number_words[fm$facts$samples]` samples at half the sites, rounded up, and fewer at the rest, with the share of samples that carry the DNA set so that, on average over all the sites, a site that holds the species gives a positive `r pct(fm$facts$detection[1])` or `r pct(fm$facts$detection[2])` of the time.
19. With one sample at the rest, replicates that show the DNA `r pct(fm$facts$p[1])` of the time reach the floor only with DNA in more samples than the conditions allow, so that row has replicates that show it `r pct(fm$facts$p[2])` of the time, and is at the floor alone.
20. All `r nrow(form_cells)` meet the bars with room, so the conditions keep "at least half".
21. **Over what occupancy?** Every survey so far has a species at `r pct(shared$psi)` of sites, and the conditions first allowed `r pct(rule[["psi_low"]])` to `r pct(first_psi_high)`.
22. A rule written before its surveys were run walked out from `r pct(psr$facts$centre)`: surveys at the floor, with `r and(number_words[psr$facts$samples])` samples at every site and a species at `r and(pct(psr$facts$psi))` of sites, and each end of the range the farthest share at which every survey at it, and at every share between it and `r pct(psr$facts$centre)`, meets the bars with room.
23. From `r pct(psr$choice$psi_low)` to `r pct(psr$facts$centre)` every survey meets the bars with room.
24. At `r pct(next_psi)`, `r number_words[sum(!at_next$meets)]` surveys miss, and each misses on the answer to "was it here?": at the sites with no positive, the fit's chance that the species is there anyway runs high, by more than the bar's `r bar_pts` percentage points, as it did below the first floor.
25. That chance grows with occupancy, and so does how far it runs high.
26. So the upper end of the range stays at `r pct(rule[["psi_high"]])`, and the conditions allow a species at `r psi_range()` of sites. survey misses two of the conditions, and it misses the bars too.
27. Fewer than half its sites have three samples, and where most samples carry the DNA its samples give a site that holds the carried is given as a share of the `r pct(bal$theta)` of samples a site's own DNA is in: at a half, `r pct(0.5 * bal$theta)` of the samples at a lower site without the species, DNA is in `r pct(bal$theta)` of its samples.
28. **Two more surveys.** The same was measured on two surveys chosen before they were run, each inside the conditions and near the floor on site detection: `r number_words[others$samples[1]]` samples a site with DNA in `r pct(others$theta[1])` of them, and `r number_words[others$samples[2]]` with DNA in `r pct(others$theta[2])`.
29. Both show what the balanced survey shows.
30. The estimates do not move as the pairs agree, and the interval for occupancy holds the truth less often: at a correlation of 0.5 in `r pct(on(others$design[1], 0.5)$psi_coverage, 1)` and `r pct(on(others$design[2], 0.5)$psi_coverage, 1)` of surveys, narrowly over the bar where the balanced survey is narrowly under it, and where the two sites of a pair always agree in `r pct(on(others$design[1], 1)$psi_coverage, 1)` and `r pct(on(others$design[2], 1)$psi_coverage, 1)`.
31. Carried DNA puts the estimates of occupancy at `r pct(min(on(others$design[1], carry = TRUE)$psi_mean), 1)` to `r pct(max(on(others$design[1], carry = TRUE)$psi_mean), 1)` and `r pct(min(on(others$design[2], carry = TRUE)$psi_mean), 1)` to `r pct(max(on(others$design[2], carry = TRUE)$psi_mean), 1)`, where the truth is `r pct(sh$facts$psi)`. from contamination, or a covariate on detection in a replicate held to the bar.
32. And above `r pct(rule[["psi_high"]])` occupancy the conditions stop because some surveys at `r pct(next_psi)` missed.
33. More sites and more samples help there, as the table of occupancy shows, but the conditions keep one range for every size of survey, and whether a higher floor on site detection holds the bars there was not tried.

## data-raw/logs/recovery_run/README.md (12)

1. From peek#91 (2026-11-26) the logged runs made side by side are started and collected by three scripts that read one list, `data-raw/runs_list.tsv`: a row a run, with the command after `Rscript`, the log directory and stem it is kept under, the bundle it writes, the model whose rows `data-raw/recovery_run-merge.R` merges, and any other CSVs it writes to `research/`.
2. `data-raw/runs_launch.sh <commit> <directory> [name ...]` clones the checkout at the commit once a run, each clone named `peek`, gives each run a port of its own for its workers, and waits for them all; `data-raw/runs_collect.sh [--logs-only] <commit> <directory>` refuses, before it copies anything, a run that failed, a clone or log not of the commit, a log with no `started` or `finished` line, a checkout not at the commit or with uncommitted changes under what the runs read, and a branch with no issue number to name the logs by; it then copies each bundle, names each log by the UTC date its run started, and merges the CSVs.
3. `--logs-only` copies the logs alone, for a run whose bundle is not kept, and takes the log of a run that stopped on what it measured, said to be a stopped run's.
4. `data-raw/runs_compare.R <ref or directory>` says, bundle by bundle, what moved against `main` or against an evidence run's bundles.
5. They replace the drivers each branch since peek#12 wrote by hand; peek#68's are kept in its archive.
6. `yyyymmdd_i<N>_runs_collect-check.txt` is `data-raw/runs_collect-check.sh`: in a scratch clone, a launch and collect of two stub runs that must pass, then each of the collect's refusals planted in turn and required to stop it with nothing copied, and the list's merged runs held to the merge script's own five names.
7. `20261126_i92_recovery_mutate_multiscale-rules.txt` is the 35 rows peek#92 added or re-anchored that name a fast test file or the rule's test (`ms-floor-*`, `ms-form-*`, `ms-range-*`, `ms-rule-samples`), run by id at `ec9300d`: 35 of 35 noticed.
8. Its rows that name the bundle's tests run once the bundles are rebuilt.
9. `20261127_i92_recovery_mutate_multiscale-rule.txt` is the three rows on the rule's own line (`ms-rule-sites`, `ms-rule-detected`, `ms-rule-samples`), re-anchored once the answers were applied and run by id at `8ff5eed`: 3 of 3 noticed.
10. `20261127_i92_recovery_run_multiscale.txt` is multi-scale occupancy's run on peek#92's branch at `962c446`, on the Apple M4 Max, launched and collected by `data-raw/runs_launch.sh` and `runs_collect.sh` beside the samples, shared-water and starts scripts, after the rule's floor, form and range were applied: every number of every design and the fingerprint as `main` had them, and the CSVs byte for byte; only the bundle's rule moved.
11. `20261127_i92_runs_compare_main.txt` is `data-raw/runs_compare.R origin/main` on those bundles: what moved in each, read against what the plan said before the runs could move.
12. `20261127_i92_recovery_mutate_multiscale-bundle.txt` is the four rows peek#92 added or re-anchored that name the bundle's tests (`ms-floor-bundle-value`, `ms-rule-range`, `ms-form-bundle-rule`, `ms-range-bundle-rule`), run by id once the bundles were rebuilt: 4 of 4 noticed, each by the test that holds the package's rule to the bundle's answer, beside the digests.

## data-raw/logs/multiscale_samples/README.md (7)

1. From peek#92 (2026-11-27) the line `grid` is three samples a site, the line the floor's rule reads, and `context` two; in the logs before that date it is the other way round.
2. A kind also carries its own occupancy and p, and two lines are added: `form`, the weakest surveys the wording "half the sites with three or more samples" admits, and `range`, occupancy from 0.3 to 0.7 with three and five samples a site at the floor.
3. `20261127_i92_` is the evidence run for peek#92 at `656be18`, on the Apple M4 Max, launched and collected by `data-raw/runs_launch.sh` and `runs_collect.sh --logs-only`, with the rule still at its old values (0.96, two samples).
4. Its 42 kinds shared with the run before it came back with every number as it was.
5. The three rules' answers: the floor 0.93, qualified (every kind at it and above inside by 2 Monte Carlo errors with three samples a site); the wording "half", every one of the form's nine cells inside; and occupancy from 0.3 to 0.5, the high end held at the centre because three cells at 0.6 miss on the site state's bias (35 sites with three and with five samples, 40 with three).
6. Its bundle is not kept: the rule is applied, and the script run again.
7. `20261127_i92_02_` is the run for the bundle, at `962c446`, with the three answers applied to the rule (0.93, three samples at half the sites or more, occupancy 0.3 to 0.5): every number of every kind as the evidence run printed, with only `resampled` and `in_rule` read again on the new rule (`data-raw/runs_compare.R` against the evidence run's bundle).

## data-raw/logs/multiscale_shared/README.md (1)

1. `20261127_i92_multiscale_shared_pairs.txt` is the script at peek#92's `962c446` on the Apple M4 Max, on three designs (`balanced`, and `fewer` and `rarer`, named at peek#92's gate before their run), eight kinds each: `balanced`'s eight came back with every number as `_02_` printed them, and every design's control met the bars.

## data-raw/logs/multiscale_starts/README.md (9)

1. # The two starts of a multi-scale fit Logs of the scan of where the two searches of `pk_fit_multiscale()` end apart, on surveys with theta near 1.
2. - **What produced these.** `data-raw/multiscale_starts.R` (peek#89): 24 settings of theta, psi and p at 80 sites, 4 samples and 3 replicates, 25 surveys each from one seed; both searches of every survey, held to the fit's own, and how often each start ended more than 0.001 ahead, how many of the fits kept from the data's start failed no check, and the optimiser's code from zero where the data's start was ahead.
3. It writes no bundle: the log is the record, and the counts `research/recovery.md` ("The two starts") and `research/bayesian_alignment_multiscale.md` (`two_starts`) quote are its.
4. - **The filename.** `yyyymmdd_i<N>_multiscale_starts_scan.txt`: the UTC date the run started, the issue of the branch it ran on (none on the default branch), the script, and what it counts.
5. A second run on one day carries a sequence number after the issue.
6. - **Why they are kept.** Each is the contemporaneous record of a measurement: the commit and machine it ran on and every count the pages quote.
7. They are evidence, not leftovers.
8. Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-11-27, the first file here.  [NEW SINCE ROUND 2]
9. `20261127_i92_multiscale_starts_scan.txt` is the first run, at `656be18`, beside the samples script's evidence run; `_02_` is the run at `962c446`, beside the bundles' runs: the same counts, line for line.
