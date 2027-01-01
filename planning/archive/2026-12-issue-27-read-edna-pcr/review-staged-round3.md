## Checklist read

- `code-check-python.md`: in full (the diff changes no Python of its own).
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (tables skipped) and "Documentation Staleness". The other 24 headings not read.
- `code-check-r.md`, by heading: "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`paste()` with a zero-length argument returns length ONE, not zero"; "Cross-function consistency for label/string normalization"; "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "Base name shadowing in formal args". The other headings not read.
- `code-check-shell.md` and `code-check-spatial.md`: index lines only, none names anything this diff uses.
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** R/pk_history_build.R:79-83 (and the same lines of man/pk_history_build.Rd) — the section "Order" says rows are the order a `site` covariate table must be in, that with `visit = "replicate"` a site's visits follow "in the order below", and that "Visits are in time order where their units have a `start`". With `visit = "replicate"` a site's visits are not in that site's time order. They are in one order for the survey: each label by its earliest `start` at any site. So where sites share labels and took them in different orders, a site's rows are out of time order. Run: site a takes m in June and z in July, site b takes z in May and m in August; the rows are a / z, a / m, b / z, b / m. A reader who follows the sentence and sorts the covariate table by site and `start` gets wrong rows with no error. Run on 150 sites with two visits each: 162 of 300 rows out of step, and the slope of occupancy on the covariate, drawn at 1.5, is estimated at 0.42 that way and 1.38 with the table matched to `rownames()`. The behaviour is old (the code before gives the same rows) and the sentence is old, but the diff rewrote this paragraph, and its new lines 86-87 are right about `replicate = TRUE` only. Possible fix, in words only: say that with `visit = "visit"` or `"replicate"` a label has one place for the whole survey, by its earliest `start` at any site, so a site's own visits can be out of time order, and that a covariate table for `visit = "replicate"` is matched to the row names.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** R/pk_history_build.R:103-107 (and the same lines of man/pk_history_build.Rd) — "The label of a row of `fit$states$sample` is read from `visits` at that row's `site` and `sample`" is true only if the fit was given the history whole. `site` is the row of the `y` the fit was passed. The bullet before it says a subset loses its labels, "so keep the history as it was built", which sends a reader who fitted a subset to the whole history's `visits`, where the same numbers name other samples, with no error. Run: for a fit of `h[3:30, , ]`, the first row of `fit$states$sample` is the third site's first sample, and the recipe on the history as built returns the first site's. Where the fit itself leaves a site out the sentence holds (all 116 rows right). Possible fix: add that this is for a fit given the whole history, and that after a subset of one's own the same rows and columns of `visits` are taken first.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## How it was measured

- 500 random surveys of 1 to 4 sites against an ordering written apart from the package's: labels shared and unique, numeric-looking (1, 10, 2; 01; 1e1; 0x1F), accented and mixed, `start` on all, some or no units, 474 with unknown results, rows shuffled. 0 failures. The first run reported 1,203, all from the check comparing a named vector with an unnamed one; fixed and re-run.
- 1,350 calls without `replicate = TRUE` (every other mode, 444 of them refusals): identical to the code before.
- The examples run as one script, and `tests/testthat/test-pk_history_build.R` passes.

## The set

Size: 132 (61 sentences of the help page, 59 lines of the examples, 5 claims of the NEWS bullet, 7 claims of the comments). Split by script from the file; `NEW` is a sentence with a line the diff wrote, `old` one it did not. Two or more sentences on one line are marked `NEW` together. Left out: section headings, the export tag, and 23 old sentences of the help page that do not speak of columns, slices, visits, replicates, labels, order or the array.
116 hold, or are true under a condition that costs no wrong result; 13 old ones describe modes the change does not touch and were only shown to be unaffected; 3 are in the findings (lines 79-83 and 106-107).

### (a) and (b): the help page

1. old L3-5: Turns a table of detection records into the history a fit takes: one row per site, one column per visit, 1 where the taxon was detected, 0 where the visit was made and it was not, and `NA` where no visit was made or the visit cannot say.
   - holds (500 surveys; a cell is its unit's own result)
2. old L6-7: With `replicate = TRUE` each visit's replicates are kept apart, as a third dimension, and the result goes straight into [pk_fit_multiscale()].
   - holds (the array went into `pk_fit_multiscale()` and ran)
3. old L7-9: With `count = TRUE` and `visit = "replicate"` each cell holds the number caught, from the table's `count`, and the result goes straight into [pk_fit_removal()].
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
4. old L12-13: What counts as one look is a choice, made with `visit`:
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
5. old L15-16: `"visit"`: rows are sites and columns are the table's visits, such as the water samples taken at a pond.
   - true only if `replicate = FALSE`; with `TRUE` the columns are places, which the section "Replicates kept apart" says. Not a finding
6. old L16-16: A visit's replicates are read together.
   - true only if `replicate = FALSE`, as before the change. Not a finding
7. old L17-19: `"replicate"`: rows are a site on one visit and columns are that visit's replicates, such as the passes of one electrofishing visit or the PCR replicates of one water sample.
   - holds (500 surveys: one row per site and visit, one column per replicate label)
8. old L20-21: A whole number of days: rows are sites and columns are consecutive periods of that length, such as weeks of camera days.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
9. old L21-24: Periods are counted from midnight on the survey's first day, the same for every site, and a column is named by the date it begins; or, with `from = "site"`, from each site's own first `start`: see "Where periods begin".
   - holds (example bundle: columns 7 days apart, named by date, the first the day of the first `start`)
10. old L30-32: A day begins at midnight on the cameras' clock where the table says what that clock was: its times are instants in UTC, and a column `utc_offset` holds the hours each row's clock was ahead of UTC, as [pk_records_wi()] writes it.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
11. old L35-36: In a table with no such column a day is a UTC day, so dropping a column of offsets gives UTC days.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
12. old L40-40: With visits of a number of days, `from` says where the first period begins.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
13. old L43-44: A column is the same dates at every site, and a site has a short visit in any period it had a camera out for only part of, so often at both ends.
   - holds (same run as item 9)
14. old L47-49: Columns are named `"1"`, `"2"` and so on: the site's first period, its second, not a date, so a `visit` covariate holds in column 2 each site's value for its own second period, which began `visit` days after the site's first `start`.
   - holds (example bundle: names are 1 to the number of columns)
15. old L49-50: The history is as wide as the longest site, gaps between its units included.
   - holds (example bundle: 13 columns, and the longest site spans 13 weeks)
16. old L54-56: With visits of a number of days, a site has a visit wherever a unit was out for any part of the period, so a camera set two days before a week ends gives a visit of two days, which detects less than a full week.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
17. old L56-58: `min_share` leaves such a visit out: a visit whose site was out for less than that share of the period is `NA`, whether or not it detected the taxon, since leaving out only the short visits that saw nothing would raise the detection rate.
   - holds (example bundle, `min_share = 0.5`: 4 visits left out, 2 with a detection)
18. old L63-64: A site left with no visit keeps its row, so a `site` covariate table stays in step; [pk_fit_occupancy()] drops it with a warning.
   - first half holds (rows kept at `min_share = 1`, though no site there lost every visit); the warning not run
19. old L64-66: With `min_share = 0`, the default, every visit is kept, and [pk_history_days()] gives each visit's days out, so a fit can keep the short ones and let detection depend on them.
   - holds for the shape of `pk_history_days()`; the rest is not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
20. old L69-72: Each survey unit says one of three things about the taxon: detected (a row for it with `detected` 1), unknown (a row for it with `detected` `NA`, or no row for it in a unit whose no-taxon row is `NA`), or not detected (anything else: the unit is in the table, so it was surveyed).
   - holds (500 surveys with rows for the taxon, 474 with unknowns)
21. old L72-73: A cell that takes in more than one unit is 1 if any of them detected the taxon, otherwise `NA` if any is unknown, otherwise 0.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured. With `replicate = TRUE` no cell takes in more than one unit
22. old L73-73: A cell with no unit is `NA`.
   - holds (500 surveys)
23. old L75-76: A species that an assay did not test for, or that a catch code hides, needs an `NA` row in the table: see [pk_records_check()].
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
24. old L79-80: Rows are in the text order of the site names, and that is the order a `site` covariate table must be in; with `visit = "replicate"` a site's visits follow in the order below.
   - **misleading, finding 1**: with `visit = "replicate"` a site's visits are not in the site's own time order
25. NEW L81-83: Visits are in time order where their units have a `start`; visits that share one, or have none, are ordered by their label, as numbers where every label is a number and as text otherwise.
   - **true only if** read over the whole survey (`visit = "visit"` and `"replicate"`), or within a site (`replicate = TRUE`): finding 1. The label half holds (500 surveys against a separate ordering, with labels 1, 10, 2; 01 and 1; 1e1; accented; mixed)
26. NEW L83-84: Replicates are ordered by their label alone, so with `visit = "replicate"` pass 2 is the second column at every site.
   - true only if pass 1 is somewhere in the survey and every label is a number: labels 1, 2, 10, x give columns 1, 10, 2, x. The columns carry the labels, so not a finding
27. NEW L86-87: With `replicate = TRUE` the same order is taken within each site for its visits, and within each visit for its replicates: see "Replicates kept apart".
   - holds (500 surveys, `start` on all, some or no units)
28. NEW L90-91: With `replicate = TRUE` a column is a place, not a label: column 1 is each site's first visit and slice 1 each visit's first replicate.
   - holds (same run)
29. NEW L91-93: So the array is as wide as the site with the most visits and as deep as the visit with the most replicates, whether a laboratory numbers its samples 1, 2, 3 at each site or gives every sample in the survey an id of its own.
   - holds (same run, labels shared and unique; 1 x 1 x 1 too)
30. NEW L95-95: The labels come back as two attributes of the array:
   - holds
31. NEW L95-96: `visits`, a matrix of sites by visits, and `replicates`, an array of the history's own shape.
   - holds (500 surveys: shapes and dimnames)
32. NEW L96-97: Each holds text, and `NA` where there is no visit or replicate.
   - holds (500 surveys: text, `NA` exactly where there is no unit; a unit that cannot say keeps its label)
33. NEW L97-97: Three things follow:
   - holds (three items)
34. NEW L99-99: **Gaps are closed.**
   - holds (500 surveys: no gap inside a site or a visit)
35. NEW L99-100: A sample of which only PCRs 4, 5 and 6 were run fills slices 1 to 3, so a slice is not the same well, or the same gear, in every sample.
   - holds (code read, and the test file's sample c, which passes)
36. NEW L100-102: A covariate of the visits or the replicates is built from the two attributes, never from the column or slice number: see the examples.
   - holds (the two recipes, item 96 to item 110)
37. NEW L103-104: **A subset of the array loses its labels,** as any subset of an R array loses its attributes.
   - holds (`h[1:3, , ]` and `h[, , 1, drop = FALSE]` keep only dim and dimnames; only the empty index `h[]` keeps the labels)
38. NEW L104-105: A fit that leaves out a site with no sample subsets it too, so keep the history as it was built.
   - holds (one site all unknown: the fit's `data$y` has no labels; with none left out it has them)
39. NEW L106-106: **A fit names a sample by its column.**
   - holds
40. NEW L106-107: The label of a row of `fit$states$sample` is read from `visits` at that row's `site` and `sample`.
   - **true only if** the fit was given the history whole: finding 2. Whole, with a site left out by the fit, all 116 rows had the right label
41. old L117-117: @param visit What one visit is:
   - holds
42. old L117-118: `"visit"`, `"replicate"`, or a whole number of days, 1 or more.
   - holds
43. old L118-118: Default `"visit"`.
   - holds
44. old L119-121: @param replicate `TRUE` keeps the replicates of each visit apart, for a model with two levels of repeats, such as water samples (the table's visits) each run as several PCR replicates.
   - holds
45. old L121-121: It needs `visit = "visit"`, and a `replicate` for every survey unit.
   - holds (code read: both refusals)
46. NEW L121-122: Default `FALSE`.
   - holds
47. NEW L122-123: Visits are numbered within their site and replicates within their visit, and the labels come back as attributes: see "Replicates kept apart".
   - holds (500 surveys)
48. NEW L123-125: With `FALSE` and `visit = "visit"` a column is still a label, so there an id unique to each sample gives a column for every sample in the survey.
   - holds (500 surveys: the columns are the distinct labels)
49. old L126-127: @param min_share With `visit` a number of days, the share of a period, from 0 to 1, a site must have been out for to have a visit in it: see "Short visits".
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
50. old L127-128: Default 0, which keeps every visit.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
51. old L128-128: Only with `visit` a number of days.
   - holds (code read)
52. old L131-131: `"site"` only with `visit` a number of days.
   - holds (code read)
53. old L132-133: @param count `TRUE` gives the number caught in each cell, from the table's `count`, for a model of counts such as removal: the passes of an electrofishing visit as the columns.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
54. old L133-134: It needs `visit = "replicate"`.
   - holds (code read)
55. old L134-135: A cell is the sum of the taxon's counts in its rows, 0 where the pass was fished and caught none, and `NA` where it cannot say.
   - not affected by the change: without `replicate = TRUE` the code before and the code now gave identical results on 1,350 calls. Whether it was true before is not re-measured
56. old L135-136: A row that detected the taxon with no `count` is refused.
   - holds (code read)
57. old L138-140: @return An integer matrix of 0, 1 and `NA`, with one row per site (or per site and visit, named `site / visit`, for `visit = "replicate"`) and one column per visit, named by the visit's label, by the date it begins or, with `from = "site"`, by its number.
   - holds, "visit" read as what `visit` makes one: with `"replicate"` the name is the replicate's label
58. NEW L140-144: With `replicate = TRUE`, an integer array with one row per site, a column for each place a site's visits take and a slice for each place a visit's replicates take, both named `"1"`, `"2"` and so on, in the orders above; a site with fewer visits than the most, or a visit with fewer replicates, has `NA` in the rest.
   - holds (500 surveys: integer, names, `NA` in the rest). "In the orders above" is printed before the section Order, as it was
59. NEW L144-144: Its attributes `visits` and `replicates` hold the labels.
   - holds
60. NEW L145-146: With `count = TRUE`, the same matrix as `visit = "replicate"` gives, holding the number caught.
   - holds (example, and 1,350 calls)
61. old L148-151: @seealso [pk_history_matrix()] for several taxa at once, a site's visits read together, [pk_records_pool()] for several names read as one species, [pk_history_days()], [pk_history_units()], [pk_fit_occupancy()], [pk_fit_multiscale()], [pk_records_check()], [pk_effort_tally()]
   - holds (reference list)

### (c): the lines of the examples

62. old L154: `` x <- readRDS(system.file("extdata", "records_example.rds", package = "peek")) ``
   - runs, as part of the whole block
63. old L156: `` # weeks of camera days as the visits ``
   - runs, as part of the whole block
64. old L157: `` y <- pk_history_build(x, taxon = "Odocoileus hemionus", visit = 7) ``
   - runs, as part of the whole block
65. old L158: `` y ``
   - runs, as part of the whole block
66. old L160: `` # the same records, cut into fortnights ``
   - runs, as part of the whole block
67. old L161: `` pk_history_build(x, taxon = "Odocoileus hemionus", visit = 14) ``
   - runs, as part of the whole block
68. old L163: `` # cameras set and taken down part way through a week: weeks a site was out for less than ``
   - runs, as part of the whole block
69. old L164: `` # half of are left out, two of them with a detection ``
   - holds (run: 1 1 0 0)
70. old L165: `` wi <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example") ``
   - runs, as part of the whole block
71. old L166: `` every <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7) ``
   - runs, as part of the whole block
72. old L167: `` half <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7, min_share = 0.5) ``
   - runs, as part of the whole block
73. old L168: `` every[is.na(half) & !is.na(every)] ``
   - runs, as part of the whole block
74. old L170: `` # weeks counted from each site's own first start, and the day each site's third week began ``
   - holds (run)
75. old L171: `` own <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7, from = "site") ``
   - runs, as part of the whole block
76. old L172: `` own[, 1:4] ``
   - runs, as part of the whole block
77. old L173: `` began <- tapply(as.numeric(wi$start), wi$site, min)[rownames(own)] ``
   - runs, as part of the whole block
78. old L174: `` as.Date((began + (3 - 1) * 7 * 86400) / 86400, origin = "1970-01-01") ``
   - runs, as part of the whole block
79. old L176: `` if (requireNamespace("unmarked", quietly = TRUE)) { ``
   - runs, as part of the whole block
80. old L177: `` fit <- pk_fit_occupancy(y, nsim = 0) ``
   - runs, as part of the whole block
81. old L178: `` fit$estimates ``
   - runs, as part of the whole block
82. old L179: `` } ``
   - runs, as part of the whole block
83. old L181: `` # two water samples at each of two ponds, each run as two PCR replicates ``
   - runs, as part of the whole block
84. old L182: `` no_time <- as.POSIXct(NA, tz = "UTC") ``
   - runs, as part of the whole block
85. old L183: `` pcr <- data.frame( ``
   - runs, as part of the whole block
86. old L184: `` survey = "ponds", site = rep(c("a", "b"), each = 4), ``
   - runs, as part of the whole block
87. old L185: `` visit = rep(c("s1", "s2", "s1", "s2"), each = 2), replicate = rep(c("1", "2"), 4), ``
   - runs, as part of the whole block
88. old L186: `` start = no_time, end = no_time, effort = NA_real_, effort_unit = NA_character_, ``
   - runs, as part of the whole block
89. old L187: `` time = no_time, taxon = "goby", detected = c(1L, 0L, 0L, 0L, 0L, 0L, 0L, 0L), ``
   - runs, as part of the whole block
90. old L188: `` count = NA_real_ ``
   - runs, as part of the whole block
91. old L189: `` ) ``
   - runs, as part of the whole block
92. old L190: `` pk_history_build(pcr, taxon = "goby") # a sample's replicates read together ``
   - holds (run)
93. NEW L191: `` h <- pk_history_build(pcr, taxon = "goby", replicate = TRUE) # and kept apart ``
   - holds (run)
94. NEW L192: `` h[, , "1"] ``
   - holds (run)
95. NEW L193: `` attr(h, "visits") # which sample each column is, at each pond ``
   - holds (run)
96. NEW L195: `` # a covariate of the samples, known by sample: each put in the column its label has at its site ``
   - holds (500 surveys: every value under its own label at its own site)
97. NEW L196: `` litres <- data.frame(site = c("b", "b", "a", "a"), visit = c("s1", "s2", "s1", "s2"), litres = c(2, 1, 1.5, 2)) ``
   - runs, as part of the whole block
98. NEW L197: `` labels <- attr(h, "visits") ``
   - runs, as part of the whole block
99. NEW L198: `` row <- match(litres$site, rownames(labels)) ``
   - runs, as part of the whole block
100. NEW L199: `` column <- mapply(function(i, visit) match(visit, labels[i, ]), row, litres$visit) ``
   - holds (500 surveys; also a table read by `read.csv()` with sites 1 to 12, and `site` or `visit` a factor: 0 wrong cells of 36)
101. NEW L200: `` volume <- array(NA_real_, dim(labels)) ``
   - holds (shape of `visits`, 1 x 1 too)
102. NEW L201: `` volume[cbind(row, column)] <- litres$litres ``
   - holds (same run); a sample the history does not hold stops with an error
103. NEW L202: `` volume ``
   - runs, as part of the whole block
104. NEW L204: `` # the same of the replicates, where a visit's two are a PCR and a seine haul and one visit had ``
   - holds (run)
105. NEW L205: `` # the haul alone: slice 1 is the haul there, so the gear is read from the labels ``
   - holds (run: pond b's second sample has 1 in slice 1 and `NA` in slice 2)
106. NEW L206: `` gear <- pcr ``
   - runs, as part of the whole block
107. NEW L207: `` gear$replicate <- rep(c("pcr", "seine"), 4) ``
   - runs, as part of the whole block
108. NEW L208: `` g <- pk_history_build(gear[-7, ], taxon = "goby", replicate = TRUE) ``
   - runs, as part of the whole block
109. NEW L209: `` seine <- array(as.integer(attr(g, "replicates") == "seine"), dim(g)) ``
   - holds (500 surveys: `NA` exactly where no replicate)
110. NEW L210: `` seine["b" == rownames(g), , ] ``
   - holds (run: rows 0 1 and 1 NA)
111. NEW L212: `` # the label of a sample a fit names by its column ``
   - holds (run)
112. NEW L213: `` sample <- data.frame(site = c(1, 2), sample = c(2, 1)) # two rows such as fit$states$sample holds ``
   - holds (the fit's table has `site` and `sample`, rows and columns of `y`)
113. NEW L214: `` attr(h, "visits")[cbind(sample$site, sample$sample)] ``
   - holds (run: s2, s1)
114. old L216: `` # three electrofishing passes at one reach: the catch on each ``
   - runs, as part of the whole block
115. old L217: `` ef <- data.frame( ``
   - runs, as part of the whole block
116. old L218: `` survey = "creek", site = "reach 1", visit = "2024-08", replicate = c("1", "2", "3"), ``
   - runs, as part of the whole block
117. old L219: `` start = no_time, end = no_time, effort = 300, effort_unit = "s", time = no_time, ``
   - runs, as part of the whole block
118. old L220: `` taxon = "coho", detected = 1L, count = c(23, 9, 4) ``
   - runs, as part of the whole block
119. old L221: `` ) ``
   - runs, as part of the whole block
120. old L222: `` pk_history_build(ef, taxon = "coho", visit = "replicate", count = TRUE) ``
   - runs, as part of the whole block

### (d): the first bullet of NEWS.md

121. NEW NEWS.md: `pk_history_build(replicate = TRUE)` numbers a site's visits and a visit's replicates by position, so the array is as wide as the site with the most visits, not as the number of labels in the survey
   - holds (500 surveys)
122. NEW NEWS.md: 30 sites of 4 samples and 3 PCRs, each with an id of its own, give 30 x 4 x 3 where they gave 30 x 120 x 360
   - holds (both codes run: those two shapes)
123. NEW NEWS.md: This changes what a script gets back: the array's columns and slices are named "1", "2" and so on, no longer by label, and the labels are in two attributes, `visits` and `replicates`
   - holds (500 surveys)
124. NEW NEWS.md: Find a sample by its label there, and rebuild from them any `sample` or `replicate` covariate that was built by the old columns
   - holds (item 96 to item 110)
125. NEW NEWS.md: the help page shows how
   - holds

### (e): the comments the diff wrote or moved

126. NEW L309-311: a row is keyed by the places of its site and visit among the labels, not by their text
   - holds (code read; moved, not reworded)
127. NEW L309-311: a name spelled in Latin-1 and in UTF-8 is one row in any locale, and a " / " inside a site or visit joins nothing
   - holds (the package's own tests pass; a site "b / c" was in the 500 surveys)
128. NEW L371: The history with each visit's replicates kept apart, one cell to a unit
   - holds (500 surveys)
129. NEW L371-373: A visit's column is its place among its own site's visits and a replicate's slice its place among its own visit's, so the array is as wide as the site with the most visits, whatever the labels are
   - holds (500 surveys)
130. NEW L373-375: The labels are kept beside it, `NA` where there is no unit, since a place is not a name: place 2 is one visit at one site and another at the next
   - holds (500 surveys)
131. NEW L392: The same of a table with no rows
   - holds (run: 0 x 0 x 0, `visits` 0 x 0, `replicates` 0 x 0 x 0, text)
132. NEW L398: The place of each label among the distinct labels of its own group, in `history_order()`
   - holds (code read, and the 500 surveys)
