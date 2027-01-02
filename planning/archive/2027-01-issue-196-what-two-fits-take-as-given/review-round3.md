## Checklist read
- code-check-python.md: in full.
- code-check-r.md: 13 headings read (Moving prose into a code chunk; A duplicate knitr chunk label; `tolerance` in testthat is RELATIVE; Numeric routines that err at their edge; `$` on a list partial-matches; `expect_false(identical(x, y))`; `c(name = x)` keeps `x`'s own name; Under `R CMD check`; A `data-raw/` script must load the source tree; A `pkg::` call in a test; Inserting a helper between a roxygen block and its function; Tests that silently do not run; `[[` on a named ATOMIC vector). The other headings of the index were not read.
- code-check-shell.md: no section read beyond the index (the diff has no shell).
- code-check-spatial.md: no section read beyond the index (the diff has no spatial code).
- code-check.md: the prose of all 14 H3 under `## Mechanisms`, table rows and evidence blocks skipped; also Documentation Staleness, and An assertion that matches an interpolated value cannot see the claim around it. The other headings were not read.
- index and diff read from file. Of `changed`, the bundle itself was not opened: the same files were read in the repository or a clone of HEAD, R/pk_fit_richness.R, tests/testthat/test-pk_fit_richness.R and the two alignment files at length, the rest in the passages the diff touches and by search.

## Findings
- **[severity: fragile]** R/pk_fit_richness.R:91-92 (and man/pk_fit_richness.Rd:114-115) — The help gives two averages, 15.1 over all fits and 14.3 over the fits that passed both checks, and cites `vignette("richness")` for them. The article prints only the first. Rendered from this commit, its text has one "14.3", and that is the width of the interval for 60 sites visited 10 times, another survey. For the many-rare community it gives no average among the fits that pass: the nearest sentence says only that at 15 units the ones that pass are further off. The value itself is right (research/recovery.csv: 30 - 15.749 = 14.251) and a hidden guard in vignettes/richness.Rmd holds it, so the number will not drift; what fails is the pointer, which sends a reader to a page that does not have the number and has an unrelated 14.3. Either the article's "Many rare species" paragraph states the average among the fits that pass, or the citation moves to follow the 15.1 alone. Not a sentence an earlier round changed.
  - **Rule:** none

Nothing else found. What was run, in a clone of HEAD in the scratch folder:
- data-raw/bayesian_alignment_check.R: PASS, five models. data-raw/references_check.R: PASS, 145 of 145 rows held.
- test-pk_fit_richness.R, test-references.R, test-recovery-bundle.R, test-names.R, test-peek-package.R: no failure, error or skip. The rest of the suite was not run.
- Both articles render, so every stopifnot() holds; each of the three the branch added is silent as written and fires on planted contrary values (numbers 110, 115, 121).
- devtools::document() (roxygen2 7.3.3) changes no file under man/, and checkRd() is clean on the three pages.
- data-raw/recovery_mutate.R: all 1,088 rows still find each edit string exactly once.
- Merge of origin/main: the NEWS.md bullets sit under the development heading, above main's 0.12.1, whose bullet is whole; main's changes to the two alignment files and to research/README.md are all in HEAD.
- Stale copies, lines folded, outside planning/ and data-raw/logs/: none says the old thing ("starts above them wherever", "a little above" of the centre, "It is short" unqualified, "three things" for overlap, "same factor on each term", coverage by hand from the papers in every case). The logs under data-raw/logs/ carry the old test title, as records.
- Private text in the added lines outside planning/: searched for home paths, host names, private repository names, client and course words by pattern; nothing found. data-raw/public_scan.py was not run (it needs a terms file kept outside the repository).

## The enumeration
1. holds: iNEXT 3.0.2: own lower end 35.639 above 35 observed, 28 at 28
2. holds: merge commit and release history: same heading form as every earlier development section; 0.12.1 (main's) sits below it, DESCRIPTION 0.12.1
3. holds: help: four list items
4. holds: help bullet 4; main's help and article had no such sentence
5. holds: recovery.csv hundred 0.75124, two_hundred 0.77049 of 0.79411; flags any = 0
6. holds: help section; Q1 drives the estimate, so one more Q1 adds its square's step over 2 Q2
7. holds: many_rare bias_rest: 14.25 of 30; none_twice case for the interval
8. holds: delta4 from 50 (overlap_switch); recovery.csv; at 200 the two pairs past 2 points have overlaps of 79% and 88%
9. holds: section Diagnostics exists in pk_fit_overlap
10. holds: many_rare 60 units: 14.25 of 30
11. holds: section Diagnostics exists in pk_fit_richness
12. holds: heading, rendered by roxygen 7.3.3 with no Rd change
13. holds: four items; no row of fit$diagnostics reads any
14. holds: pk_events_group() exists and groups bursts
15. holds: every detection weighted 1/n in one pattern
16. holds: assumption
17. holds: formals(pk_history_times)$time is "sun"
18. holds: assumption; estimator has no detection term
19. holds: kernel is read from detection times alone
20. holds: run: detections_a and _b are the only rows with a verdict, the rest NA
21. holds: overlap_switch 50; recovery_rule_overlap 400
22. holds: recovery.csv, recovery_flags.csv; 'nearly coincide' is the article's own phrase for this pair
23. holds: all 45 pairs at 100 and smoothing 1.5: nine past 2 points, lowest truth 65.4% (changed by an earlier round; holds now)
24. holds: Chat.Sam source: Q0 form at Q2 = 0; Table 2 note, p6.txt line 997; equal to 1 by both where Q1 is 0 too
25. holds: assumption; matches the article's third item
26. holds: Chao2 form
27. holds: diagnostics rows are coverage and seen_twice only
28. holds: grid of T, Q1, Q2 at six levels: at 0.95 hidden up to 0.0227 added, shown from 0.0238; the second form never hides; 13,446 random surveys
29. holds: can, and does where the estimate adds more than that
30. holds: ChaoRichness third branch: centre D/(1 - P), above D; not in p1, p2, p3, p5, p6
31. holds: centre 35.41 and upper end 36.58 for 32 of 35 in 20 units
32. holds: run: fit gives 35 to 43.547; iNEXT 35.639; centre 39.59
33. holds: NaN found with none detected once, and with one once and none twice: both are the paragraph's case
34. holds: many_rare, few_units, sixty
35. short: 15.1 and 14.3 are right (recovery.csv 15.120 and 14.251), but the article it points to does not print 14.3; see the finding
36. holds: ran both halves; 35.639 in the none-added half (the comment an earlier round changed; holds now)
37. holds: check run in a copy: PASS, both anchors one whole line each
38. holds: same run
39. holds: same run; richness entry, 36 rows for 36
40. holds: same run
41. holds: as 1; comment only
42. holds: 33 rows, 11 under pattern names; #181 answered, #180 open in the file
43. holds: 36 rows, 12 under pattern names; #188 answered, #189 open in the file
44. holds: header
45. holds: rows whose words changed in the diff: those three
46. holds: body agrees: one row, two questions, one answered
47. holds: check: 0 rows should change
48. holds: main's text of the help and article
49. holds: help and article each list four
50. holds: #180 cited as open wherever it stands
51. holds: no new check row in the code; help carries the numbers
52. holds: help of both pages
53. holds: help bullet 4, article bullet 4
54. holds: rows detection_even, hard_designs, pooled_pattern
55. holds: as 52
56. holds: help, article; recovery designs: no bursts, no clock shift
57. holds: both PDFs searched (independent events, repeated measurements, clustered, same individual, time of day, sunrise, camera, burst): only models with a level per cluster (Rethinking 15, 400; BDA3 211) and time of day as a covariate (Rethinking 435, 441; BDA3 397), none for an estimate with no model
58. holds: help list
59. holds: both rows exist and cite pages
60. holds: accepted at the plan
61. holds: help and article bullet 4
62. holds: check: 0 rows
63. holds: help list against main's article
64. holds: bundle digests unchanged: test-recovery-bundle.R passes
65. holds: header
66. holds: rows whose words changed in the diff: those five (an earlier round changed this; complete now)
67. holds: body agrees
68. holds: check: 0 rows
69. holds: main's help
70. holds: help section What the estimate is of
71. holds: #189 cited as open
72. holds: no new check row; help carries the averages
73. holds: help Diagnostics
74. holds: help has all three
75. holds: run: 28, 28.02, 28.000
76. holds: help, The interval
77. holds: run: 35 to 43.547, coverage and seen_twice both TRUE
78. holds: help, second paragraph of The interval
79. holds: help has 15.1 and 14.3
80. holds: help names that design by its units and shares
81. holds: help and article
82. holds: Rethinking p. 8 quote held by the check
83. holds: no design has a wrong record (facts)
84. holds: check: 0 rows
85. holds: help
86. holds: bundle digests unchanged
87. holds: chao2_by_hand, coverage_by_hand
88. holds: p5.txt eq. 12; upper end tested in both forms
89. holds: ChaoRichness source; the test's two inequalities
90. holds: iNEXT source; each has a tolerance test
91. holds: as 28
92. holds: source: max(D, ...)
93. holds: as 31
94. holds: 35.639
95. holds: run: 35.639, 43.547
96. holds: p5.txt
97. holds: measured above
98. holds: p6.txt
99. holds: p6.txt line 997: one form, no condition
100. holds: the test at 'Chao's (1987) variance has no factor'
101. holds: Table 2 note
102. holds: Chat.Sam
103. holds: functions run; 13 tests pass
104. holds: run, passes
105. holds: run, passes; no mutation row or check names the old title
106. holds: four bullets
107. holds: pk_sim_overlap draws on the clock given
108. holds: as 18
109. holds: as 19
110. holds: guard: control silent; fires on a pair of overlap under 40% past 2 points low, too few other pairs, either mean, the switch
111. holds: five counted
112. holds: every design draws from its pattern directly
113. holds: chunk runs before the sentences; sp() defined above it
114. holds: run: 28.000
115. holds: guard: control silent; fires on a lower end shown at 28.02, one hidden at 13.049, an own start at 35, another upper end, a long none_many
116. holds: third branch
117. holds: 36.58 against 43.547; NaN case is 'can compute one'
118. holds: as 29
119. holds: as 28, at the article's 95%
120. holds: as 29
121. holds: guard: control silent; fires on either average and on a share moved off 1 in 500
122. holds: test file
123. holds: test file, Chat.Sam
124. holds: test file: numbers of the two hold to 1e-4 and 1e-12
