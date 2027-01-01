## Checklist read

- code-check-python.md: read from file in full; no Python is changed in this diff.
- code-check.md: the prose of the 14 headings under "Mechanisms", without the table rows and evidence blocks, plus "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; the other 23 headings from the index only.
- code-check-r.md: "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`paste()` with a zero-length argument returns length ONE, not zero", "`tryCatch(warning = )` DISCARDS the value the expression produced"; the other 141 headings not read beyond the index.
- code-check-shell.md (81 headings), code-check-spatial.md (103): none by heading, no shell or spatial code in the diff.

index, diff and changed files read from file (of `changed` and `diff`, the parts that concern the PCR readers)

## Findings

Where the readers return a table, it is right: equal to a brute-force one on every random file read. All five are one mechanism again: the refusal now asks about the rows a file lists, and its words, its place in the code and the sentences about it still speak of PCRs that were run.

- **[severity: bug]** R/records-pcr.R:266-290 (`pcr_apart()`), called at 199: a file is now refused over a species that had no PCR run in the sample, which the code before this fix read rightly and with no word. Run, long: pike 0, 0, 0 on wells 1 to 3, and char listed on wells 4 to 6 with every result blank. It stops with "Each was run in PCRs of its own, and every one would leave the other species unknown". Both halves are false: char was run in none, and wells 4 to 6 get no row, so pike stays a 0. The same stop comes from one blank row for a species not assayed (`O,1,none,char,`), and from a sample with no result for either species, which would not be in the table at all. With those blank rows deleted the same file reads, against the help's "whether the file lists it with an empty result or leaves it out" (pk_records_pcr_long.R:23-24). In the random files, 59 of the 354 refused were refused only for such pairs. The gate's words are "each species in its own wells", and its reason is that negative samples would read unknown; neither holds here. Compare the listed labels, as now, but only between species that each have a result in the sample. Tried in a copy: these three files read as before the fix, wells apart still stop, labels blank in turn still read with the warning, and the two test files pass.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** R/records-pcr.R:283-287 (the refusal's words): a long file that leaves out its failed PCRs, which the help allows, reaches them with labels that are already right. Run: pike's PCR 1 is 0 and its PCR 2 failed, char's PCR 1 failed and its PCR 2 is 0. Listed with blanks, the file reads, both species unknown in that sample. With the two failed rows left out it stops, says "Each was run in PCRs of its own" and tells the user to label from the first. Doing so pairs pike's PCR 1 with char's PCR 2, and the history reads 0 and 0 where the listed file gives `NA` and `NA`. The code cannot tell the two cases apart, so the message should offer both remedies: if the labels are already the same PCRs for each species, list the ones that failed with an empty result.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/records.md:181-183, and R/pk_records_pcr_wide.R:5-7 with its `man/` page: the two readers "share every rule (`R/records-pcr.R`), so one survey in both shapes reads to one table where the long file numbers each sample's PCRs from 1", and the long reader "writes the same table from the same results where that file labels each sample's PCRs 1, 2, 3". The refusal is now the long reader's alone. Run: pike in PCRs 1 to 3 and char in 4 to 6 of one sample; the wide file reads with a warning and the long one stops, both numbered from 1. In the random surveys written long with labels 1, 2, 3 and the blanks left out, 207 of 1,438 stopped where the wide file read; the other 1,231 agree. The bullet below, "So two species the file labels 1 to 3 and 4 to 6 ...: refused", is the long reader's too. Say that the long reader refuses species that share no label and the wide one warns.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** CLAUDE.md:124 ("`R/records-pcr.R`, whose `pcr_records()` any later PCR reader ends in") and the comment above `pcr_records()`, R/records-pcr.R:213-217: before this fix `pcr_records()` held the refusal; it is now in `pcr_table()`. Run: `pcr_records()` on pike in wells 1 to 3 and char in 4 to 6, all negative, returns 12 rows, 6 of them `NA`, with the warning alone. So the next reader built as CLAUDE.md says (#104, whose laboratory export is the likeliest to hold species in wells of their own) loses the refusal the gate decided, and nothing says so. Say in both places that a reader asks `pcr_apart()` first, on every row its file lists, or that it ends in `pcr_table()`.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_pcr_wide.R:30-31 (and `man/`): "one of them is unknown in a history that reads a sample's PCRs together, unless a PCR was positive" is false two ways. Run: pike `1,1,1` and char `0,0,` blank; a PCR was positive, and char is still `NA`, since only the species' own positive settles it. Run: pike `0,,0` and char `,0,`; both are `NA`, not one. Say that a species missing from some of them is unknown there unless one of its own PCRs was positive. The reader's warning is narrower ("The species is unknown ... unless one was positive") and holds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Also checked

- **Random files:** 1,500 surveys of 1 to 4 species, 1 to 6 PCRs, 1 or 2 sites and samples, each written wide and long (a fifteenth of them as workbooks), with blanks, species missing from samples, wells of a species' own, rows left out and rows shuffled. Every outcome agrees with a brute-force version that shares no code with the package: refused or read, the count in the refusal and in the warning, the site warning, and each cell of the table. No dates were drawn.
- **The two published surveys:** the comparison run again on this code gives the committed log but for its time, commit and seconds taken, and ends "differences: none".
- **Help files:** roxygen in a copy gives both `man/` pages byte for byte.
- **Tests:** the two readers' files pass, 24 tests, none skipped.
- **Private text:** the fixes' added lines were searched for home and temporary paths, ssh, addresses and e-mail; none found.

## The set

Cut by script: the branches from the parse tree, the sentences of (c) from the added lines. Size: 143. "Run" means measured on this commit, "read" held against the code or file it is about.

### (a) The functions the fixes changed or added, and their branches

1. `pcr_read()`, both or neither of `taxon` and `species` — both readers; tests, true, unchanged
2. `pcr_read()`, `species` empty — run wide; true
3. `pcr_read()`, an argument holding "" — run on all 6 long and all 5 wide arguments; each stops and names the argument
4. `pcr_read()`, a result column that is an id too — tests, both shapes; true
5. `pcr_read()`, `what` with no `sheet` — CSV and one-sheet workbook, both shapes; "The file"
6. `pcr_read()`, `what` with a `sheet` — workbook, both shapes; "The sheet"; a `sheet` with a CSV, or one the workbook lacks, stops before it
7. `pcr_read()`, a column absent — long CSV, wide workbook with a sheet; true
8. `pcr_read()`, row numbers from the file or counted — a CSV with empty lines (tests) and a workbook; true
9. `pcr_read()`, no rows left — wide CSV, workbook with and without `sheet`; stops
10. `pcr_read()`, an id or species missing — long: visit, replicate, species; wide CSV and workbook: visit; stops with the right row
11. `pcr_read()`, `taxon` or `species`, `date` or none — both taken; random files and tests
12. `pcr_once()`, a repeat — long and wide, CSV and sheet; stops. No repeat: every random file
13. `pcr_table()`, no result anywhere — 86 random files, and CSV, workbook and sheet by hand; stops
14. `pcr_table()`, a site lost or none, one or several — random files; the warning is there exactly where brute force says
15. `pcr_records()`, a PCR on two dates — tests; unchanged by the fixes
16. `pcr_records()`, rows added and their order — random files; each cell equal to brute force
17. `pcr_records()` reached without `pcr_table()` — **false** to what CLAUDE.md and its comment promise: finding 4
18. `pcr_partial()`, samples found — random files; its count equals brute force in all 957 files warned and all 1,561 read quietly
19. `pcr_sample_label()` — both callers, by hand; names the first such sample
20. `pcr_apart()`, long, refuses by the listed labels — 354 random files refused, the same 354 brute force refuses by "no listed label in common", with the same count of samples
21. `pcr_apart()`, long, against the gate's reason — **bug**: 59 of the 354 for a species with no result alone: finding 1
22. `pcr_apart()`, two species apart and a third sharing with both — test and random files; refused
23. `pcr_apart()`, wide — 1,500 random files; never refuses
24. `pcr_apart()`, one species in the file — random files; never refuses, and `combn()` is not reached
25. `pcr_partial_said()`, nothing to say or a warning — random files, both shapes, both file kinds; exactly the samples the help names
26. `pk_records_pcr_long()`, `result` of several names — tests; stops
27. `pk_records_pcr_wide()`, `result` twice, `NA` or empty — tests, and by hand; two "" stop as "names a column twice: .", an odd message that still stops, not reported

### (b) The message texts the fixes changed, by route

28. `` `<argument>` holds "", which names no column`` — long: site, visit, replicate, result, taxon, date — run each; true
29. the same — wide: site, visit, taxon, date, and one of several results — run each; true
30. "The file <name> has no column" — long CSV — run; true
31. "The sheet <s> of <name> has no column" — wide workbook, and the long test — run; true, and lists that sheet's columns
32. "holds no rows" — wide CSV, one-sheet workbook, one sheet of two — run; true on each, the sheet named where given
33. "holds no PCR with a result" — wide CSV, workbook, one sheet of two — run; true on each
34. "Every row needs one, a row with no result too." — long: visit, replicate, species — run; true
35. the same — wide CSV and workbook: visit — run; true, and no longer asks a sample for its PCR
36. "repeats a PCR" with the file or the sheet — long — run both; true
37. "repeats a sample" with the file or the sheet — wide — run both; true
38. "two species share no replicate label" — long, real wells apart, CSV and sheet — run; true, and the remedy reads
39. the same — long, a species listed and never run in the sample — **false**: finding 1
40. the same — long, a sample with no result for either species — **false**: finding 1
41. the same — long, failed PCRs left out — **misleads**: finding 2
42. the same — wide — not reachable
43. "a species was run in some of the PCRs" — long, labels shared in part — run; true, the remedy says "If"
44. the same — long, blank in turn — run; true
45. the same — wide, blank in turn, and species in columns of their own — run; true, and its remedy is the columns'
46. the same — `pcr_records()` called directly — run; true words, but the refusal is gone: finding 4

### (c) The sentences the fixes wrote or changed

47. long help: "Each PCR has a row for every species in the file, with `detected` 1, 0, or `NA` where that species was not run in it." — run or read against the code; true
48. long help: "`count`, `effort` and `time` are missing:" — run or read against the code; true
49. long help: "a PCR result has none." — run or read against the code; true
50. long help: "**A PCR that was run for no species has no row,** whether the file lists it with an empty result or leaves it out." — true of the table; listing and leaving out now differ in whether the long file reads: finding 1
51. long help: "So in a file of one species, two negatives and a PCR that was not run are a sample of two negatives." — run or read against the code; true
52. long help: "A site left with no PCR is not in the table, and a warning names it." — run or read against the code; true
53. long help: "**A species that was not run in a PCR another species was run in has a row there with `detected` `NA`,** since ..." — run or read against the code; true
54. long help: "That holds for a species not assayed in the sample at all, and for one whose own PCR failed." — run or read against the code; true
55. long help: "So where a species has two negatives and a third PCR that only another species has a result for, the sample is ..." — run; `NA`, and the warning counts 1 sample
56. long help: "For that, `replicate` must name a sample's PCRs the same way for each species." — run or read against the code; true
57. long help: "Where the file gives a sample's two species no label in common (1 to 3 for one, 4 to 6 for the other), every PCR ..." — true where both species were run there; not where one has no result: finding 1
58. long help: "The reader refuses such a file, and says to label each species' PCRs from the first within the sample." — run; stops and says so, and it stops on more files than the sentence names: finding 1
59. long help: "The read stops, naming the first case, on: a result that is not 0, 1 or a code of `na`; a row with no site, visit, ..." — each stop reached by a test or by hand; the one on shared labels also as finding 1
60. long help: ""Undetermined" is refused too:" — run or read against the code; true
61. long help: "in qPCR it can mean a negative or a PCR that failed, and the file's author knows which." — run or read against the code; true
62. wide help: "Each PCR has a row for every species in the file, with `detected` 1, 0, or `NA` where that species was not run in it." — run or read against the code; true
63. wide help: "`count`, `effort` and `time` are missing:" — run or read against the code; true
64. wide help: "a PCR result has none." — run or read against the code; true
65. wide help: "The file's other columns are not carried:" — run or read against the code; true
66. wide help: "join them to the table by `site` and `visit`." — run or read against the code; true
67. wide help: "To change a site's name, change `x$site` after the read." — run or read against the code; true
68. wide help: "**A PCR that was run for no species has no row:** an empty cell among a sample's results is no result, not a negative." — run; true
69. wide help: "A sample with no result for any species was not taken, and is not in the table." — run with char blank and pike run, and with both blank; true
70. wide help: "A site left with no PCR is not in it either, and a warning names it." — run or read against the code; true
71. wide help: "**A species that was not run in a PCR another species was run in has a row there with `detected` `NA`,** since ..." — run or read against the code; true
72. wide help: "That holds for a species not assayed in the sample at all, and for one whose own PCR failed." — run or read against the code; true
73. wide help: "Where a sample's species had different PCRs run, the reader warns, with the count of samples:" — run on random files; true
74. wide help: "one of them is unknown in a history that reads a sample's PCRs together, unless a PCR was positive." — **false** two ways: finding 5
75. wide help: "So if each species was run in columns of its own, put each species' results in the same columns first." — run: moved to the same columns, the file reads with no warning and no `NA`
76. NEWS.md: "A PCR run for no species has no row, and a species not run in a PCR that another was is unknown there, never a zero ..." — run or read against the code; true
77. records.md: "Both take a CSV or a workbook, name the file's columns by argument, and share every rule (`R/records-pcr.R`), so one ..." — **false**: finding 3
78. records.md: "The two published surveys below are one of each." — read against the comparison script; true
79. records.md: "**A PCR run for no species has no row,** listed with an empty result or not listed." — run or read against the code; true
80. records.md: "As an `NA` row it would turn a sample of two negatives and a failed PCR from a 0 into an `NA` in a history that ..." — run both ways; `NA` with the row, 0 without; true
81. records.md: "**A species not run in a PCR that another was has an `NA` row there,** not assayed or its own PCR failed, or the ..." — run or read against the code; true
82. records.md: "So two species the file labels 1 to 3 and 4 to 6 would leave every negative sample unknown:" — true of the long reader only: finding 3
83. records.md: "refused." — the long reader only: finding 3
84. records.md: "Other species run in different PCRs of a sample are read, with a warning that counts the samples." — run; true
85. R/records-pcr.R comment: "A PCR file's columns, checked and read: a list of id a data frame of `row` (the file's), `survey`, the columns of ..." — run or read against the code; true
86. R/records-pcr.R comment: "`survey`, `site`, `visit`, `replicate`, `start`, `taxon` and `detected`, which is missing where the species was not ..." — run or read against the code; true
87. R/records-pcr.R comment: "Those rows are left out, so a PCR run for no species has no row in the table, and one run for another species gets ..." — run or read against the code; true
88. R/records-pcr.R comment: "A site left with no PCR is said." — run or read against the code; true
89. R/records-pcr.R comment: "`what` is the file, or the sheet, as a message names it." — run or read against the code; true
90. R/records-pcr.R comment: "Each PCR gets a row for each of `taxa` it has none for, `detected` missing:" — true; says nothing of the refusal it no longer holds: finding 4
91. R/records-pcr.R comment: "the species was not run there (not assayed in the sample, or its own PCR failed), and without the row the table ..." — run or read against the code; true
92. R/records-pcr.R comment: "Columns beyond the table's are kept, and are missing on the rows added." — run or read against the code; true
93. R/records-pcr.R comment: "Rows are by PCR, in the order each first stands in `d`." — read against the code, and the cells by random files; true
94. R/records-pcr.R comment: "The samples in which a species has a row for some of the sample's PCRs and not for others:" — random files; true
95. R/records-pcr.R comment: "a list of `sample`, each row's, and `part`, the samples, as numbers." — run or read against the code; true
96. R/records-pcr.R comment: "`unit` and `taxon` are each row's." — run or read against the code; true
97. R/records-pcr.R comment: "A sample as a message names it." — run or read against the code; true
98. R/records-pcr.R comment: "A replicate's label stands for one PCR, or each species' own of that number." — read against the code; true
99. R/records-pcr.R comment: "Where the file gives two species of a sample no label in common, each was run in PCRs of its own, and the rows ..." — **false** for a species listed and not run: finding 1
100. R/records-pcr.R comment: "refused." — run or read against the code; true
101. R/records-pcr.R comment: "Asked of every row the file lists, those with no result too:" — run or read against the code; true
102. R/records-pcr.R comment: "two species that share their labels, and lost a different PCR each, were not run apart." — run; true
103. R/records-pcr.R comment: "A sheet with a column for each PCR lists every one for every species, so it is never refused here, and ..." — 1,500 random wide files; true
104. R/records-pcr.R comment: "a pair of species of one sample with no PCR between them, or nothing" — run or read against the code; true
105. R/records-pcr.R comment: "Say how many samples a species was run in some of the PCRs of and not in others." — run or read against the code; true

### (d) Sentences the fixes did not touch that speak of the changed behaviour

106. R/pk_records_pcr_wide.R:5-7, "writes the same table from the same results" — **false** since the change: finding 3
107. R/pk_records_pcr_long.R, "The table keeps the structure the file has" — read; true
108. R/pk_records_pcr_long.R, two kinds of workbook cell read as empty, "a PCR that was not run" — read; true
109. R/pk_records_pcr_long.R examples and their comments — run; the output is what the comments say
110. R/pk_records_pcr_wide.R examples and their comments — run; the output is what the comments say
111. R/records-pcr.R:1-5, "nothing here knows which of the two it came from" — read; true of the code
112. R/records-pcr.R above `pcr_once()`, asked before rows with no result go — read; true
113. CLAUDE.md:53-54, what the two readers read — true
114. CLAUDE.md:123-124, `pcr_records()` is what any later reader ends in — **misleads** since the change: finding 4
115. CLAUDE.md, a taxon a unit could not assess needs an `NA` row from the reader — true
116. vignettes/peek.Rmd, the sources read — true
117. vignettes/peek.Rmd, "The readers write it" (the `NA` row) — true
118. NEWS.md, the first two sentences on the readers — true
119. NEWS.md, arrays of 30 x 4 x 3 — not touched by the change
120. research/records.md, a reader writes an `NA` row for a taxon not assessed — true
121. research/records.md, a result is 0, 1 or a code — true
122. research/records.md, a PCR listed twice is refused — true
123. research/records.md, other columns are not carried — true
124. research/records.md, the counts of the two surveys — comparison run again; the same
125. research/records.md, goby table, a PCR not run has no row — one species; true
126. research/records.md, pike table, a species not assayed gets `NA` rows — true
127. research/lessons.md, test a reader's `NA` rows in both histories — true
128. research/boundary.md, the two readers' row and header — true
129. research/public.md, readers checked against real tables — comparison run again; true
130. research/dependencies.md, readxl for the two readers — true
131. data-raw/logs/records_pcr_compare/README.md — read; true, and the log reproduces
132. data-raw/records_pcr_compare.R header — read; true
133. data-raw/fixtures_pcr.R header — read; true
134. data-raw/recovery_mutate.R, the `what` of the rows on shared labels — read; true

### (e) The mutation rows, each planted in its own copy

135. unmutated copy — 24 tests, none red, none skipped
136. `pcr-apart-run` — red: species in wells of their own; the edit found one place and the file parses
137. `pcr-sheet-unsaid` — red: a workbook ... names its columns as it does; the edit found one place and the file parses
138. `pcr-wells-part-silent` — red: 3 tests, species in wells of their own among them; the edit found one place and the file parses
139. `pcr-wells-apart` — red: species in wells of their own; the edit found one place and the file parses
140. `pcr-wells-apart-all` — red: species in wells of their own; the edit found one place and the file parses
141. `pcr-unit-pasted` — red: one site spelled in Latin-1 and in UTF-8; the edit found one place and the file parses
142. `pcr-column-empty` — red: one test of each reader; the edit found one place and the file parses
143. `pcr-row-place` — red: a CSV is read to its last row; the edit found one place and the file parses
