# The write-up's sentences, each checked (#92, write-up review round 2)

One line per item of `writeup-claims.md`, in its order: `<file> <n>. | <source> | <value there> | ok` or `| WRONG: <why>`. Bundles read from a clone at `eec39ef` installed into a scratch library; the article rendered from that install and read as text; the alignment check run on the clone (`multiscale`, PASS).

## research/recovery.md

research/recovery.md 1. | header: compare log 20261127_i92_runs_compare_main.txt (recovery_multiscale: parts that differ: rule); git diff 2858c0e...HEAD research/*.csv empty; rule: recovery_rule_multiscale; R/recovery-multiscale.R recovery_form_choose() | rule 35/0.3-0.5/0.1-0.9/0.93/0.8/samples 3/resampled 0.5; form_choose returns share only (samples = 3 fixed in recovery_form_multiscale) | WRONG: "three parts ... each by a rule of its own written before its grid was run" lists "the three samples a site" among them; no rule sets the three (recovery_form_choose() returns only share 0.5 or 1, samples fixed at 3), it is the floor's line, which the same sentence says was chosen after both lines were seen
research/recovery.md 2. | recovery_multiscale.rds facts long_weak; designs table | site detection 0.837, kind hard; long_weak rows unchanged in recovery_designs.csv (no CSV diff) | ok
research/recovery.md 3. | findings.md "Each design's place against the new rule"; recovery_multiscale.rds | four standard designs meet every part; hard designs keep their breaks; floor 0.93 (0.96 at #68) | ok
research/recovery.md 4. | recovery.md designs table (long_weak); recovery_multiscale.rds summary | psi +0.008, theta +0.000, p -0.001 | ok
research/recovery.md 5. | data-raw/multiscale_starts.R:1-38; starts log header | 80 sites, 4 samples, 3 replicates; theta 0.9/0.99/0.997/1; psi 0.5/0.95; p 0.2/0.5/0.9; 25 each; seed 20261126 | ok
research/recovery.md 6. | 20261127_i92_multiscale_starts_scan.txt "in all" | 53; 16; 72 | ok
research/recovery.md 7. | same log | code from zero 0 in 49 of 53 | ok
research/recovery.md 8. | old text 2858c0e research/recovery.md:1059-1066 (46, 11, 86; the 6.2 / 0.98 survey), carried unchanged | 46, 11, 86 | ok
research/recovery.md 9. | R/recovery-multiscale.R:267 theta_high | 0.97, 40 sites, 5 samples | ok
research/recovery.md 10. | R/recovery-multiscale.R recovery_floor_multiscale | detection 0.84-0.96, sites 35/40/60, one number of samples, theta solved | ok
research/recovery.md 11. | recovery_floor_choose() | lowest value with every cell at and above inside (margin >= 2) at every site count; fallback 0.96 | ok
research/recovery.md 12. | data-raw/multiscale_samples.R:244-260 distances | psi/theta/p bias and coverage; site and sample bias, calibration, coverage | ok
research/recovery.md 13. | history of #68 (CLAUDE.md "A margin reads every number its verdict reads") | coverage left out until #68 | ok
research/recovery.md 14. | logs 20261125_i68_*, 20261127_i92_*; findings Phase 4 evidence run (42 kinds identical, only line differs) | grid margins identical | ok
research/recovery.md 15. | samples_multiscale.rds floor$choice; kinds grid rows 19-27 | floor 0.93 qualified; min margin 3.33 at 0.93+; 0.90: -6.6, -2.6 at 35, 40 | ok
research/recovery.md 16. | R/recovery-multiscale.R:46-50 comment; plan | line chosen at #92's gate after both seen | ok
research/recovery.md 17. | recovery_form_choose(), written at #92's gate | form rule decides the share | ok
research/recovery.md 18. | samples_multiscale.rds floor$context | floor 0.96, qualified FALSE | ok
research/recovery.md 19. | kinds context rows 28-38 (35, 40 sites, 0.84-0.93) | nearest site_bias/site_calibration; values 0.0203 to 0.0549 | ok
research/recovery.md 20. | kinds rows 40-41 | site_bias 0.0139/0.0123; nearest sample_coverage | ok
research/recovery.md 21. | kinds rows 40-41 | theta 0.8547; flagged 0.0698, 0.0586; theta_coverage 0.8961, 0.9041; sample_coverage 0.8912, 0.9022 | ok
research/recovery.md 22. | kinds row 40 (margin -2.99, meets FALSE); row 22 (3 samples 0.93, +3.33) | as stated | ok
research/recovery.md 23. | meets_rule() mean(detect_once) over all sites; recovery_form_cells() mean_detection over all sites; rule samples 3 for resampled; tail: 2858c0e probe sentence, three samples at 0.90 at 35 sites -6.6 | as stated | ok
research/recovery.md 24. | recovery_form_choose() and recovery_form_multiscale | every admitted cell inside (margin 2) else share 1 | ok
research/recovery.md 25. | form$facts; kinds rows 43-51 several | 18/20/30; p 0.6 (rest 2), 0.9 (rest 1); detection 0.93/0.96 | ok
research/recovery.md 26. | recovery_form_cells() solve, checked by hand | 18/17 at p 0.6, theta 0.9: 0.921 < 0.93; p 1, theta 0.9: 0.951 (35), 0.950 (40, 60) < 0.96 | ok
research/recovery.md 27. | form$choice qualified TRUE, share 0.5; reps 10000, psi 0.5 | all nine inside | ok
research/recovery.md 28. | kinds row 43 | theta 0.7188, site_calibration margin 5.16; rule psi range claim history (2858c0e rule psi_high 0.7) | ok
research/recovery.md 29. | recovery_psi_range_multiscale and _choose() | psi 0.3-0.7, samples 3/5, detection 0.93, sites 35/40/60, walk from 0.5 | ok
research/recovery.md 30. | recovery_psi_range_choose() walk() | end stays at centre where next misses | ok
research/recovery.md 31. | range$choice psi_low 0.3, psi_high 0.5; reps 10000, p 0.6 | 0.3 to 0.5 | ok
research/recovery.md 32. | kinds rows 67, 68, 70 | site_bias 0.0239, 0.0205, 0.0224; nearest site_bias; margins -4.45, -0.68, -3.06 | ok
research/recovery.md 33. | kinds site_bias by psi (35/5: 0.0116, 0.0130, 0.0160, 0.0224, 0.0338) | grows with psi | ok
research/recovery.md 34. | kinds rows 73-77 nearest | site_bias x4, site_calibration (row 75) | ok
research/recovery.md 35. | task_plan.md:74-75; issue #86 body (floor depends on occupancy) | as stated | ok
research/recovery.md 36. | range facts psi max 0.7 | unmeasured beyond the grid | ok
research/recovery.md 37. | R/pk_fit_multiscale.R likelihood (pre-existing wording) | product over sites | ok
research/recovery.md 38. | shared_multiscale.rds facts; log 20261127_i92_multiscale_shared_pairs.txt | replicates 3, psi 0.5, p 0.6, reps 10000 | ok
research/recovery.md 39. | shared facts$designs; shared log header | balanced 5/0.6, fewer 3/0.65 (0.9399), rarer 9/0.3 (0.9485), all in_rule TRUE | ok
research/recovery.md 40. | shared kinds rows 1, 9, 17 margin | 22.41, 21.68, 23.83 | ok
research/recovery.md 41. | multiscale_shared.R draw guards (findings Phase 3 red); kinds held_* columns | six classes | ok
research/recovery.md 42. | shared kinds correlation rows psi_mean | 0.500 to 0.504 | ok
research/recovery.md 43. | shared kinds psi_sd/psi_se at correlation 1 | 0.0794/0.0563 = 1.41; 0.0821/0.0608 = 1.35; 0.0817/0.0592 = 1.38 | ok
research/recovery.md 44. | shared kinds psi_coverage, margin | <0.9 at 0.75 and 1 on all; margin at 0.5: -0.30, +1.60, +1.43 | ok
research/recovery.md 45. | shared kinds states_meet TRUE, theta/p coverage >= 0.95 at every correlation; carry facts theta 0.6/0.65/0.3 | as stated | ok
research/recovery.md 46. | shared carry rows psi_mean | 0.565 to 0.623 | ok
research/recovery.md 47. | shared kinds flagged all 0; 24 kinds x 10000 | 0 of 240,000 | ok
research/recovery.md 48. | git show --stat 680d507 (#90's commit): no file under R/ | as stated | ok
research/recovery.md 49. | range table; range$choice | measured 0.3-0.7 at 0.93; misses at 0.6 | ok
research/recovery.md 50. | kinds rows 69, 72, 71 | 60 sites +7.5, +11.8; 5 samples 40 sites +3.1 | ok
research/recovery.md 51. | range facts detection 0.93 only | no higher floor measured | ok
research/recovery.md 52. | recovery_multiscale.rds facts psi | all 0.5 | ok
research/recovery.md 53. | recovery designs facts (theta_high hard at 0.97; sample detection of standard designs >= 0.936) | as stated | ok
research/recovery.md 54. | floor grid (2 and 3 samples); form lines rest 2 and 1, psi 0.5 | as stated | ok
research/recovery.md 55. | kinds rows 4, 7, 11, 12 | 3/1 at 12 of 40 and 30 of 100 | ok
research/recovery.md 56. | kinds rows 4/7 (0.668), 11/12 (0.385), resampled 0.3 | as stated | ok
research/recovery.md 57. | recovery_multiscale.rds built$commit | 962c446 | ok
research/recovery.md 58. | recovery_multiscale.rds built$date | 2026-11-27T02:50:12Z | ok
research/recovery.md 59. | none needed | ok
research/recovery.md 60. | samples kinds grid/context at 0.84 | -16.1, -14.5, -2.9 / -19.5, -17.7, -9.4 | ok
research/recovery.md 61. | 0.87 | -11.8, -9.5, +0.7 meets / -15.5, -14.1, -4.4 | ok
research/recovery.md 62. | 0.90 | -6.6, -2.6, +7.2 / -10.8, -9.4, +2.1 | ok
research/recovery.md 63. | 0.93 | +3.3, +5.9, +16.7 / -4.1, -0.8, +10.2 | ok
research/recovery.md 64. | 0.96 | +17.3, +18.6, +24.2 / -3.0, +0.8 meets, +13.1 | ok
research/recovery.md 65. | none needed | ok
research/recovery.md 66. | none needed | ok
research/recovery.md 67. | form rows 43-45 | +5.16, +7.38, +20.85 | ok
research/recovery.md 68. | form rows 46-48 | +16.55, +19.94, +23.42 | ok
research/recovery.md 69. | form rows 49-51 | +19.26, +22.37, +24.11 | ok
research/recovery.md 70. | none needed | ok
research/recovery.md 71. | none needed | ok
research/recovery.md 72. | range psi 0.3 rows 52-57 | +10.9, +14.4, +21.3 / +15.3, +17.5, +23.8 | ok
research/recovery.md 73. | psi 0.4 rows 58-63 | +9.2, +11.8, +22.9 / +11.7, +14.9, +22.8 | ok
research/recovery.md 74. | psi 0.5 grid rows 22-24 and range rows 64-66 | +3.3, +5.9, +16.7 / +5.7, +7.8, +17.7 | ok
research/recovery.md 75. | psi 0.6 rows 67-72 | -4.5, -0.7, +7.5 / -3.1, +3.1, +11.8 | ok
research/recovery.md 76. | psi 0.7 rows 73-78 | -11.6, -8.6, -0.3 / -12.0, -6.9, +3.1 | ok
research/recovery.md 77. | none needed | ok
research/recovery.md 78. | none needed | ok
research/recovery.md 79. | shared row 1 | 0.5013, 0.9528, 0.05704, 0.05666 | ok
research/recovery.md 80. | shared row 2 | 0.5020, 0.9277, 0.06355, 0.05658 | ok
research/recovery.md 81. | shared row 3 | 0.5003, 0.8991, 0.06941, 0.05649 | ok
research/recovery.md 82. | shared row 4 | 0.5026, 0.8702, 0.07505, 0.05640 | ok
research/recovery.md 83. | shared row 5 | 0.5020, 0.8511, 0.07937, 0.05632 | ok
research/recovery.md 84. | shared row 9 | 0.5028, 0.9559, 0.06115, 0.06113 | ok
research/recovery.md 85. | shared row 10 | 0.5038, 0.9314, 0.06743, 0.06106 | ok
research/recovery.md 86. | shared row 11 | 0.5021, 0.9047, 0.07293, 0.06094 | ok
research/recovery.md 87. | shared row 12 | 0.5026, 0.8820, 0.07800, 0.06092 | ok
research/recovery.md 88. | shared row 13 | 0.5032, 0.8652, 0.08209, 0.06077 | ok
research/recovery.md 89. | shared row 17 | 0.5004, 0.9533, 0.05958, 0.05951 | ok
research/recovery.md 90. | shared row 18 | 0.5022, 0.9296, 0.06620, 0.05947 | ok
research/recovery.md 91. | shared row 19 | 0.5009, 0.9042, 0.07157, 0.05934 | ok
research/recovery.md 92. | shared row 20 | 0.5012, 0.8774, 0.07757, 0.05923 | ok
research/recovery.md 93. | shared row 21 | 0.5007, 0.8529, 0.08165, 0.05916 | ok
research/recovery.md 94. | none needed | ok
research/recovery.md 95. | none needed | ok
research/recovery.md 96. | shared row 6 | 0.5731, 0.7478, 0.5715, false_presence 0.1181 | ok
research/recovery.md 97. | shared row 7 | 0.6074, 0.5435, 0.5824, 0.1693 | ok
research/recovery.md 98. | shared row 8 | 0.6233, 0.4272, 0.6513, 0.1989 | ok
research/recovery.md 99. | shared row 14 | 0.5646, 0.8317, 0.6281, 0.0940 | ok
research/recovery.md 100. | shared row 15 | 0.6008, 0.6482, 0.6356, 0.1487 | ok
research/recovery.md 101. | shared row 16 | 0.6219, 0.4815, 0.7018, 0.1981 | ok
research/recovery.md 102. | shared row 22 | 0.5717, 0.7776, 0.2912, 0.1126 | ok
research/recovery.md 103. | shared row 23 | 0.6035, 0.5901, 0.3020, 0.1631 | ok
research/recovery.md 104. | shared row 24 | 0.6173, 0.4836, 0.3463, 0.1983 | ok

## research/bayesian_alignment_multiscale.md

research/bayesian_alignment_multiscale.md 1. | alignment check at eec39ef in a clone (PASS: 37 rows, What should change 0 rows) | issues and status as stated | ok
research/bayesian_alignment_multiscale.md 2. | alignment file "What should change": None; standard_rule row read again | one row | ok
research/bayesian_alignment_multiscale.md 3. | 2858c0e rule detected 0.96; samples kinds row 40 (two samples at 0.96, 35 sites, misses); floor 0.93; min inside margin 3.33 | as stated | ok
research/bayesian_alignment_multiscale.md 4. | starts log "in all" | 53 of 600 | ok
research/bayesian_alignment_multiscale.md 5. | recovery_designs.csv / designs table: largest standard bias +0.004, lowest coverage 0.943; #49 kinds at 0.808 miss | as stated | ok
research/bayesian_alignment_multiscale.md 6. | floor 0.93, form share 0.5 qualified, range 0.3-0.5 (psi 0.6 misses on site_bias) | as stated | ok
research/bayesian_alignment_multiscale.md 7. | R/recovery-multiscale.R:46-50; form rule written at the gate | as stated | ok
research/bayesian_alignment_multiscale.md 8. | samples kinds in_rule TRUE: 31 of 78; min margin 3.3306 | 31, 3.33 | ok
research/bayesian_alignment_multiscale.md 9. | kinds outside the rule with margin >= 2: rows 7 (100), 21, 36, 39, 42 (60) and range rows 69, 71 (40), 72, 78 | 5 + 4 = 9 | ok
research/bayesian_alignment_multiscale.md 10. | form kinds rows 49-51 (3/1, in_rule TRUE, theta 0.860, 0.863, 0.863, margins 19-24); R/recovery-multiscale.R:34 calls theta 0.85 "near its ceiling" | theta near the 0.9 ceiling measured inside the rule | WRONG: "admits surveys no one measured: theta near its ceiling" — three form cells inside the rule have theta 0.86, which the package's own comment calls near the ceiling, and meet by 19 or more; research/recovery.md says only that no design is near it
research/bayesian_alignment_multiscale.md 11. | in_rule kinds all meets TRUE | 31 of 31 | ok
research/bayesian_alignment_multiscale.md 12. | long_weak: designs table, all quantities meet | as stated | ok
research/bayesian_alignment_multiscale.md 13. | rows theta_high_case, low_p_case verdicts | aligned | ok
research/bayesian_alignment_multiscale.md 14. | What should change: None; standard_rule aligned | as stated | ok
research/bayesian_alignment_multiscale.md 15. | R/pk_fit_multiscale.R:499 multiscale_keep (margin 1e-3); recovery_starts.csv multiscale 0 on standard designs, occupancy long_weak 0.049; starts log 53 of 600 | as stated | ok
research/bayesian_alignment_multiscale.md 16. | rule vector R/recovery-multiscale.R:23; recovery_form_choose() returns share only | values right | WRONG: "Three parts were chosen on measurements, each by a rule written before its grid was run: ... the three samples and the half of the sites" — no rule sets the three (it is the floor's line, chosen after results, as the row's last sentence says); the form's rule decides only the half
research/bayesian_alignment_multiscale.md 17. | R/recovery-multiscale.R:198 (check run by the alignment check) | anchor holds | ok
research/bayesian_alignment_multiscale.md 18. | tests/testthat/test-recovery-multiscale.R:17 | anchor holds; 1,000 surveys | ok
research/bayesian_alignment_multiscale.md 19. | R/recovery-multiscale.R:200 | anchor holds | ok
research/bayesian_alignment_multiscale.md 20. | R/recovery-multiscale.R:344 | anchor holds | ok
research/bayesian_alignment_multiscale.md 21. | designs table stop_after_positive: +0.000, +0.004, +0.003 | as stated | ok
research/bayesian_alignment_multiscale.md 22. | designs table one_sample psi +0.043, theta -0.057; flags sites_resampled 1.000 | as stated | ok
research/bayesian_alignment_multiscale.md 23. | designs table theta_high: boundary 0.316, coverage 0.617 / 0.902 | as stated | ok
research/bayesian_alignment_multiscale.md 24. | designs table low_p psi +0.039 / +0.037 | as stated | ok
research/bayesian_alignment_multiscale.md 25. | long_weak site detection 0.837; findings (breaks detected only); psi +0.008 | as stated | ok

## research/public.md

research/public.md 1. | recovery_multiscale.rds built commit 962c446 2026-11-27 | as stated | ok
research/public.md 2. | recovery_multiscale.rds built$commit 962c446, built$date 2026-11-27; recovery_occupancy.rds (the row above, "rebuilt at 867fa09") built 867fa09 2026-11-25 | 4 standard, 14 quantities, 4 hard right; artifact cell "the same build" | WRONG: "the same build" points at occupancy's bundle, rebuilt at 867fa09 on 2026-11-25; the multi-scale bundle is #92's, at 962c446 on 2026-11-27

## research/README.md

research/README.md 1. | alignment file "In brief" (37, 24, 13) and check output (37 rows) | as stated | ok

## NEWS.md

NEWS.md 1. | recovery_rule_multiscale (2858c0e: samples 2, detected 0.96, psi_high 0.7; now 3, 0.93, 0.5) | as stated | ok
NEWS.md 2. | R/recovery-multiscale.R:46-50; floor$facts samples 3, context 2 | as stated | ok
NEWS.md 3. | samples kinds in_rule all meet | 31 of 31 | ok
NEWS.md 4. | range kinds psi 0.6 misses on site_bias; shared kinds fewer/rarer coverage under the bar from 0.75 | as stated | ok

## CLAUDE.md

CLAUDE.md 1. | data-raw/multiscale_shared.R exists and runs (log 20261127_i92_*) | as stated | ok
CLAUDE.md 2. | recovery_form_choose(), recovery_psi_range_choose(); data-raw/multiscale_samples.R writes floor, form, range | as stated | ok
CLAUDE.md 3. | data-raw/runs_launch.sh (clone per run, R_PARALLEL_PORT), runs_collect.sh refusals before copy, runs_compare.R | as stated | ok
CLAUDE.md 4. | data-raw/runs_list.tsv; runs_collect-check log (9 of 9 refusals shown) | as stated | ok
CLAUDE.md 5. | runs_collect.sh header and logs_only branch | as stated | ok

## vignettes/multiscale.Rmd

vignettes/multiscale.Rmd 1. | render: "all but three of them fixed before any result ... at least 35 sites, at least half of them with three or more samples; 30% to 50% ... 80% ... 93%"; first_floor 0.8, first_samples 2, first_psi_high 0.7 (2858c0e rule) | as rendered | ok
vignettes/multiscale.Rmd 2. | render; issue #86 body (range set because only psi 0.5 was measured); #88 (0.96 admitted a miss) | "Surveys simulated at that floor missed the bars, so each of the three was set by a rule ..." | WRONG: the "so" makes the misses at the 80% floor the reason all three were set by rule; the range was set because occupancy was measured only at 50% (#86), and the three samples came from 96% with two samples admitting a miss (#88)
vignettes/multiscale.Rmd 3. | render "all 31 kinds"; guard n_inside == 31, min(inside_rule$margin) > 3; kinds min margin 3.33 | 31, with room | ok
vignettes/multiscale.Rmd 4. | render: 35 sites, three, 30% to 50%, 10% to 90%, 93% | as rendered | ok
vignettes/multiscale.Rmd 5. | render "80%, two and 70%"; 2858c0e rule | as rendered | ok
vignettes/multiscale.Rmd 6. | none needed | ok
vignettes/multiscale.Rmd 7. | render "three ... 93%"; floor$choice 0.93; grid rows 13-20 (35, 40 sites at 0.84-0.90 all miss) | as rendered | ok
vignettes/multiscale.Rmd 8. | render "three samples counted" | as rendered | ok
vignettes/multiscale.Rmd 9. | R/recovery-multiscale.R:46-50 | as stated | ok
vignettes/multiscale.Rmd 10. | floor$context qualified FALSE | as rendered | ok
vignettes/multiscale.Rmd 11. | render "96% ... 35 sites still misses, 40 narrowly"; rows 40 (-2.99), 41 (+0.79) | as rendered | ok
vignettes/multiscale.Rmd 12. | context rows 28-38 nearest site_bias/site_calibration, psi bias over 0.02 at 0.84 | as stated | ok
vignettes/multiscale.Rmd 13. | render "85%"; row 40 theta 0.8547 | as rendered | ok
vignettes/multiscale.Rmd 14. | render "7% ... 6% ... 89.6% and 90.4% ... 90%"; rows 40-41 flagged 0.0698, 0.0586, theta_coverage 0.8961, 0.9041 | as rendered | ok
vignettes/multiscale.Rmd 15. | render "three samples? ... at least half"; rule resampled 0.5 | as rendered | ok
vignettes/multiscale.Rmd 16. | recovery_form_choose() | as stated | ok
vignettes/multiscale.Rmd 17. | render "93% or 96%"; form facts detection | as rendered | ok
vignettes/multiscale.Rmd 18. | render "60% ... 90% ... at the floor alone"; recovery_form_cells() drops 0.93 at p 0.6 and 0.96 with one at the rest | as rendered | ok
vignettes/multiscale.Rmd 19. | render "All 9"; form$choice cells all inside | as rendered | ok
vignettes/multiscale.Rmd 20. | render "50% ... 30% to 70%"; every kind before the range line has psi 0.5 | as rendered | ok
vignettes/multiscale.Rmd 21. | render "three and five ... 30%, 40%, 50%, 60% and 70%"; range facts | as rendered | ok
vignettes/multiscale.Rmd 22. | render "From 30% to 50%"; range cells psi <= 0.5 all inside | as rendered | ok
vignettes/multiscale.Rmd 23. | render "three surveys miss ... 2 percentage points"; rows 67, 68, 70 site_bias 0.024, 0.021, 0.022 | as rendered | ok
vignettes/multiscale.Rmd 24. | kinds site_bias rising with psi | as stated | ok
vignettes/multiscale.Rmd 25. | render "50% ... 30% to 50%"; table rows 4, 11 (3/1 at 12 of 40) miss the bars | as rendered | ok
vignettes/multiscale.Rmd 26. | render "only 67%" (row 4, 0.668); shared row 7 carried lower 0.30 at a half of 0.6 | as rendered | ok
vignettes/multiscale.Rmd 27. | render "three ... 65% ... nine ... 30%"; shared facts$designs; detection 0.940, 0.949 vs 93% | as rendered | ok
vignettes/multiscale.Rmd 28. | shared rows 9-16, 17-24 against 1-8 | as stated | ok
vignettes/multiscale.Rmd 29. | render "90.5% and 90.4% ... 86.5% and 85.3%"; shared rows 11, 19, 13, 21; balanced 0.5 is 0.8991 | as rendered | ok
vignettes/multiscale.Rmd 30. | render "56.5% to 62.2% and 57.2% to 61.7% ... 50%"; shared rows 14-16, 22-24 | as rendered | ok
vignettes/multiscale.Rmd 31. | render "above 50% ... 60% missed"; rule psi_high 0.5 | as rendered | ok
vignettes/multiscale.Rmd 32. | render; range rows 69, 72 (60 sites meet at 60%), 71 vs 68 (5 vs 3 samples at 40); guard untried-guards (range_cells ordered sites fastest, so the paired subsets align); range facts detection 0.93 only | as rendered | ok

## data-raw/logs/recovery_run/README.md

data-raw/logs/recovery_run/README.md 1. | data-raw/runs_list.tsv columns (name, command, log_dir, log_stem, bundle, merge, csv) | as stated | ok
data-raw/logs/recovery_run/README.md 2. | runs_launch.sh (clone named peek, R_PARALLEL_PORT, wait); runs_collect.sh:6-16, 44-66 refusals before any copy | as stated | ok
data-raw/logs/recovery_run/README.md 3. | runs_collect.sh header and logs_only branch (stopped run's log said so) | as stated | ok
data-raw/logs/recovery_run/README.md 4. | data-raw/runs_compare.R usage | as stated | ok
data-raw/logs/recovery_run/README.md 5. | planning/archive/2026-11-issue-68-multiscale-open-questions/scripts (launch.sh, collect.sh, compare.R) | as stated | ok
data-raw/logs/recovery_run/README.md 6. | 20261127_i92_runs_collect-check.txt (pass case, refusals 1-9, five names held) | as stated | ok
data-raw/logs/recovery_run/README.md 7. | 20261126_i92_recovery_mutate_multiscale-rules.txt: commit ec9300d, 35 mutations, "35 of 35 mutations noticed" | as stated | ok
data-raw/logs/recovery_run/README.md 8. | bundle log run later | as stated | ok
data-raw/logs/recovery_run/README.md 9. | 20261127_i92_recovery_mutate_multiscale-rule.txt: commit 8ff5eed, "3 of 3 mutations noticed" | as stated | ok
data-raw/logs/recovery_run/README.md 10. | 20261127_i92_recovery_run_multiscale.txt commit 962c446; compare log (ms: parts that differ: rule); no CSV diff | as stated | ok
data-raw/logs/recovery_run/README.md 11. | 20261127_i92_runs_compare_main.txt against origin/main | as stated | ok
data-raw/logs/recovery_run/README.md 12. | 20261127_i92_recovery_mutate_multiscale-bundle.txt: 4 of 4, each red on "...package's floor is that answer" or "...package's rule is them" | as stated | ok

## data-raw/logs/multiscale_samples/README.md

data-raw/logs/multiscale_samples/README.md 1. | 20261127_i92_ logs: grid lines have samples 3, context 2; 20261125_i68 the reverse | as stated | ok
data-raw/logs/multiscale_samples/README.md 2. | samples kinds columns psi, p; lines form and range | as stated | ok
data-raw/logs/multiscale_samples/README.md 3. | 20261127_i92_multiscale_samples_occupancy.txt: commit 656be18, rule line detected 0.96, samples 2 | as stated | ok
data-raw/logs/multiscale_samples/README.md 4. | findings Phase 4 evidence run (runs_compare: 42 kinds identical, only line) | as stated | ok
data-raw/logs/multiscale_samples/README.md 5. | evidence log answers: floor 0.93 qualified; form all nine inside; range 0.3-0.5, misses at 0.6 rows 35/3, 40/3, 35/5 on site_bias | as stated | ok
data-raw/logs/multiscale_samples/README.md 6. | bundle at 962c446, not 656be18 | as stated | ok
data-raw/logs/multiscale_samples/README.md 7. | diff of the two logs: only resampled and in_rule move (plus header lines); rule line 0.93, samples 3, psi_high 0.5 | as stated | ok

## data-raw/logs/multiscale_shared/README.md

data-raw/logs/multiscale_shared/README.md 1. | 20261127_i92_multiscale_shared_pairs.txt commit 962c446, three designs, 24 kinds; compare log ("8 keys in common: every number identical: TRUE"); control margins 22.4, 21.7, 23.8 | as stated | ok

## data-raw/logs/multiscale_starts/README.md

data-raw/logs/multiscale_starts/README.md 1. | none needed | ok
data-raw/logs/multiscale_starts/README.md 2. | data-raw/multiscale_starts.R:1-38, printed counts | as stated | ok
data-raw/logs/multiscale_starts/README.md 3. | recovery.md "The two starts" and alignment two_starts quote 53, 16, 72, 49 | as stated | ok
data-raw/logs/multiscale_starts/README.md 4. | data-raw/log_name.R naming | as stated | ok
data-raw/logs/multiscale_starts/README.md 5. | none needed | ok
data-raw/logs/multiscale_starts/README.md 6. | log headers carry commit and machine | as stated | ok
data-raw/logs/multiscale_starts/README.md 7. | none needed | ok
data-raw/logs/multiscale_starts/README.md 8. | ls data-raw/logs/multiscale_starts: first file 20261127_i92_multiscale_starts_scan.txt, started 2026-11-27T00:29:18Z | first file dated 2026-11-27 | WRONG: "from 2026-11-26, the first file here": the first file is dated 2026-11-27, the UTC date its run started
data-raw/logs/multiscale_starts/README.md 9. | both logs: commits 656be18 and 962c446; /usr/bin/diff of the counts lines: identical | as stated | ok

202 items, 6 wrong

## Round 3: the items new since round 2

Read from a clone at `d83ab38` installed into a scratch library; the article rendered from that install and read as text; the alignment check run on the clone (`multiscale`, PASS, 37 rows). Numbering is `writeup-claims.md` as regenerated at `d83ab38`.

research/recovery.md 1. | compare log data-raw/logs/recovery_run/20261127_i92_runs_compare_main.txt (recovery_multiscale: parts that differ: rule; machine the same TRUE); recovery_multiscale.rds built 962c446, 2026-11-27T02:50:12Z, Apple M4 Max; the other four bundles 867fa09, 2026-11-25, Apple M4 Max; issue titles #86 #88 #89 #90 #91; recovery_rule_multiscale (35, 0.3-0.5, 0.1-0.9, 0.93, 0.8, samples 3, resampled 0.5); main's recovery_floor_multiscale$samples 2; recovery_form_choose() returns share; R/recovery-multiscale.R:1-8, 40-49 | three parts: floor (0.8, 0.96 at #68, 0.93 at #92, its line chosen after both lines were seen, two samples until #92), share (form rule at #92's gate), range (0.3-0.7 until #92) | ok
research/bayesian_alignment_multiscale.md 10. | sample detection in every kind of samples_multiscale.rds 0.936 or 0.999, shared_multiscale.rds 0.936, standard designs 0.936 or more as planned; form kinds at psi 0.5 only; range and shared surveys have the same samples at every site | nothing measured near the 0.8 floor on sample detection; the half-the-sites surveys only at 0.5 | ok
research/bayesian_alignment_multiscale.md 16. | rule vector R/recovery-multiscale.R:24; recovery_form_choose() returns share only; shared_multiscale.rds designs balanced/fewer/rarer inside the rule (test-recovery-bundle.R:394-402 holds them so), 16 of 24 kinds meets FALSE | values and provenance right | WRONG: "every kind measured inside the rule meets the bar with room": the shared-water surveys are inside the rule and 16 of their 24 kinds miss (balanced, correlation 0.5: coverage of psi 0.899; carried DNA 1: 0.427)
research/bayesian_alignment_multiscale.md 17. | R/recovery-multiscale.R:199 `fit = function(sim) pk_fit_multiscale(sim, nsim = 0)` | gof off | ok
research/bayesian_alignment_multiscale.md 19. | R/recovery-multiscale.R:201 truth = c(psi, theta, p) | as stated | ok
research/bayesian_alignment_multiscale.md 20. | R/recovery-multiscale.R:345 theta_differs; recovery_multiscale.rds gof: 4 scenarios, stops ran 0, nsim 99 | three run, one not, 99 each | ok
research/bayesian_alignment_multiscale.md 21. | R/recovery-multiscale.R:208 stops list; summary stop_after_positive bias 0.000285, 0.003516, 0.003113 | +0.000, +0.004, +0.003 | ok
research/bayesian_alignment_multiscale.md 22. | R/recovery-multiscale.R:267; summary one_sample psi +0.043072, theta -0.056928; flags sites_resampled 1.0000 | as stated | ok
research/bayesian_alignment_multiscale.md 23. | R/recovery-multiscale.R:268; flags theta_high boundary: theta 0.3160; summary theta coverage 0.617, coverage_rest 0.902 | as stated | ok
research/bayesian_alignment_multiscale.md 24. | R/recovery-multiscale.R:269; summary low_p psi bias 0.038668, bias_rest 0.036617; flags any 0.2240 | +0.039, +0.037, most pass | ok
research/bayesian_alignment_multiscale.md 25. | R/recovery-multiscale.R:248; long_weak site detection 0.837; psi bias 0.008119 | 0.84, +0.008 | ok
research/public.md 2. | recovery_multiscale.rds summary: 4 standard designs, 14 standard rows all meets_bar, 4 hard; built 962c446, 2026-11-27 | as stated | ok
vignettes/multiscale.Rmd 2. | render ("Surveys simulated at that floor missed the bars; a floor raised to 96% still allowed two samples a site that missed; and occupancy had been simulated at 50% alone."); issue #86 body (a probe for #68's plan review, 2,000 surveys a kind, simulated occupancy 0.3, 0.5 and 0.7, and at 0.7 the site state missed by 2.7 errors); main's research/recovery.md (the same probe) | first two clauses true (samples grid, 96% with two samples at 35 sites misses) | WRONG: occupancy had been simulated at 30% and 70% before #92, by the probe #86 cites as its reason; "measured" (no logged run) is what was true
vignettes/multiscale.Rmd 3. | render; R/recovery-multiscale.R:40-49; rule 0.93, samples 3, psi_high 0.5; range kinds at 0.6: 35/3, 40/3, 35/5 miss | as stated | ok
data-raw/logs/multiscale_starts/README.md 8. | ls: first file 20261127_i92_multiscale_starts_scan.txt, started 2026-11-27T00:29:18Z | 2026-11-27 | ok

Round 2's six wrong items, read again after 6966a70:

research/recovery.md 1. (round 2 WRONG) | as item 1 above | the three samples no longer listed as set by a rule; the line named as chosen after results | ok now
research/bayesian_alignment_multiscale.md 10. (round 2 WRONG) | as item 10 above | "theta near its ceiling" removed; what remains is true | ok now
research/bayesian_alignment_multiscale.md 16. (round 2 WRONG) | as item 16 above | the three samples no longer listed as set by a rule | ok now on that point; WRONG on another (item 16 above)
research/public.md 2. (round 2 WRONG) | built 962c446, 2026-11-27 | the artifact cell names #92's build | ok now
vignettes/multiscale.Rmd 2. (round 2 WRONG, then one item) | render; #86 body | the "so" now has three reasons | WRONG: one of the three reasons is untrue (item 2 above)
data-raw/logs/multiscale_starts/README.md 8. (round 2 WRONG) | ls | 2026-11-27 | ok now

Items round 2 marked ok that are wrong now, on the shared-water measurement (round 2 read them against samples_multiscale.rds alone):

research/bayesian_alignment_multiscale.md 3. | shared_multiscale.rds: three designs inside the rule (80 sites, psi 0.5, sample detection 0.936, site detection 0.984/0.940/0.949, every site 3 or more samples), 16 of 24 kinds miss | WRONG: "every survey measured inside the rule now meets the bar with room"
research/bayesian_alignment_multiscale.md 11. | same | WRONG: "no survey measured inside the rule misses, so it is aligned"
NEWS.md 3. | same; the article calls those surveys "each inside the conditions" | WRONG: "Every survey measured inside the conditions meets the bars"

203 items checked in all, 5 wrong now

## After round 3: the five items wrong, fixed and checked (2026-11-27, by the session)

The claim "every survey measured inside the rule meets the bar" is cut back to surveys of
independent sites, which is what was measured to meet: the 31 kinds of the samples measurement
inside the rule (all meet, least margin 3.33), the 4 standard designs (all meet; their nearest
number 8.3 Monte Carlo errors from its line) and the 3 shared-water controls (margins 22.4, 21.7,
23.8). Sites that share water break an assumption the rule does not read (`visits_independent`).

research/bayesian_alignment_multiscale.md 3. | the three sources above | as stated | ok
research/bayesian_alignment_multiscale.md 11. | the three sources above; shared_multiscale.rds kinds with dependence: 16 of 24 miss | as stated | ok
research/bayesian_alignment_multiscale.md (the `standard_rule` row) | the three sources above | as stated | ok
NEWS.md 3. | the three sources above | as stated | ok
vignettes/multiscale.Rmd 2. | research/recovery.md "What this does not show" before #92 called the psi 0.7 run a probe, "not a measurement"; every bundle at 2858c0e has psi 0.5 | "occupancy away from 50% had not been measured" | ok
tests/testthat/test-recovery-bundle.R:338 (a comment, outside the list) | `recovery_form_choose()` returns `share`; `samples` is the form's fact, the floor's line | as stated | ok

203 items checked in all, 0 wrong now.
