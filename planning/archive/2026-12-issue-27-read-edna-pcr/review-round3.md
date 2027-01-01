## Checklist read

- code-check-python.md: in full (no Python changed in this diff).
- code-check.md: the prose of all 14 headings under "Mechanisms", without the table rows and evidence blocks, plus "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; the other headings from the index only.
- code-check-r.md: "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "A library call that dispatches on a global option is not a pure function", "as.POSIXct on character infers ONE format for the whole vector", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "Cross-function consistency for label/string normalization"; the other headings from the index only.
- code-check-shell.md, code-check-spatial.md: none by heading, no shell script or spatial code in the diff.

index, diff and changed files read from file (of `changed`, the parts the diff touches; of data-raw/recovery_mutate.R, nothing).

## Findings

No input was found that gives a wrong table with no word. All six are the mechanism of the earlier rounds: a sentence written for one case (one species, wells of their own, the long shape, a workbook of one sheet) and reached by another.

- **[severity: bug]** R/records-pcr.R:262-270 (`pcr_shared()`'s refusal) and its comment, lines 242-245 — hits the message on species run in PCRs of their own, and this time on all four routes. The rows with no result are dropped before the labels are compared, so two species that share every label are refused as sharing none where their results are blank in turn. Run, long: `O,1,1,pike,0`, `O,1,2,pike,` (blank), `O,1,1,char,` (blank), `O,1,2,char,0`; run, wide: pike `0,,0` and char `,0,` in the same three columns. Both stop with "two species share no replicate label ... Each was run in PCRs of its own ... Label each species' PCRs from the first within the sample (1, 2, 3 for one and 1, 2, 3 for the other, or the same columns)". The labels are already that, so the remedy is a dead end, and someone who renumbers until the file reads pairs wells that are not the same well. The gate refuses species that share no label; this file shares them. Either compare the labels the file lists and read such a sample with the warning on part-shared labels, or keep the refusal and give this case its own words: no PCR has a result for both.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** R/pk_records_pcr_long.R:22-27, R/pk_records_pcr_wide.R:21-25 (and the two `man/` pages), research/records.md:185-187, NEWS.md ("A PCR that was not run has no row"), R/records-pcr.R:189-190 and 208-209 — "A PCR that was not run has no row, whether the file lists it with an empty result or leaves it out. A sample of two negatives and a PCR that was not run is a sample of two negatives" is true only where no other species has a result at that label. Run: pike `0,0,0` and char `0,0,` on wells 1 to 3, in both shapes. Char gets a row at well 3 with `detected` `NA`, and `pk_history_build(x, "char")` gives `NA`, not 0; the same char rows alone give 0. The reader warns, and the next paragraph's rule ("for every PCR in the file that was run for another species and not for it") covers it, so the table is as decided. But the help says a failed PCR and a species not assayed are kept apart, and here they are not: the reader of `records.md` is told that the `NA` this table holds is what the rule avoids. Say that a species' blank result beside another species' result counts as not assayed there. The same pages say each PCR has a row for every species "with `detected` 1 or 0" (long line 12, wide line 17), which the `NA` rows contradict.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_pcr_wide.R:25-26 (and `man/`) — "A row of the file with no result at all is a sample that was not taken, and is not in the table" is written for a file of one species. In a file with a `taxon` column, run with pike `0,0,1` and char all blank for one sample, char's row is in the table as three `NA` rows, and the sample was taken. No warning is given, since char had no PCR run there, so the help is the only place that could say it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/records-pcr.R:130-134 — hits the messages written for one shape. Both readers reach "Every row must say which PCR it is, those with no result too." In the wide shape a row is a water sample and never says which PCR it is; run on a wide CSV and a wide workbook with an empty sample cell, the sentence asks for something the file has no place for. It should ask for what the row is: its site and sample (and, in the long shape, its PCR) and species. No test holds the sentence on either route.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/records-pcr.R:103-104 — hits round 2's fix for an argument given as "". In the wide reader `result` is several names, and `result = c("p1", "", "p3")` stops with "`result` is empty: give the name of a column." `result` is not empty, one of its names is. Nothing wrong is read; the message is the long reader's. The tests give `""` to the long reader only.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/records-pcr.R:112-115, 121 and 193 — "The file pcr.xlsx has no column ...", "The file pcr.xlsx holds no rows" and "The file holds no PCR with a result" are said of one sheet. Run on a workbook whose sheet `results` holds rows and whose sheet `blank` holds a header, with `sheet = "blank"`: "The file t.xlsx holds no rows", which is false of the file and does not point at `sheet`, the argument to change. The lowest of these: the person named the sheet, and the first message lists that sheet's columns. `pcr_workbook_read()`'s own message names the sheet.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Also checked

- **The comparison log** was made before the last round's fixes, which touch the readers. The comparison was run again on the branch's tip with both published files: the output differs from the log in its time and commit alone.
- **Row numbers:** 300 random CSVs with empty lines before and after the header, lines of commas and quoted cells of several lines: the row named is right in 300.
- **Help files:** `roxygenise()` in a copy gives the two `man/` pages byte for byte. Both pages' examples run and print what their comments say.
- **Tests:** the files of the two readers pass, 24 tests, none skipped.
- **Private text:** the added lines outside `planning/` were searched for home and temporary paths, ssh and addresses; none found.

## The set

Taken by script: (a) from the parse tree, (b) to (d) by cutting the help pages, the added lines and the added comments into sentences. Size: 277: (a) 48 calls, (b) 94 sentences of help, (c) 97 of the documents, log READMEs and script headers, (d) 38 of the comments (those of `R/pk_history_build.R` left to its own enumeration). "Run" means measured on the code of this branch; "read" means held against the code or file it is about.

### (a) Every call that stops, warns or says

1. a01 `pcr_abort()` itself, chk's abort — every route — wrapper, no words of its own
2. a02 `path` not a string — long, wide — run, true (a folder as `path` stops on R's own connection error, no message of peek's)
3. a03 no such file — long CSV, wide workbook — run, true
4. a04 `sheet` not a string — 4 routes — run, true
5. a05 `sheet` with a CSV — long, wide, and an `.xlsm` — run, true
6. a06 readxl missing — long, wide — run with the package mocked away, true, remedy works
7. a07 workbook unreadable — long (.xlsx), wide (.xls) — run, true
8. a08 several sheets and no `sheet` — long, wide — run, true
9. a09 no such sheet — long, wide — run, true
10. a10 sheet repeats a column — long, wide — run, true
11. a11 `survey` not a string — long, wide — run, true
12. a12 `na` not text — long, wide — run, true
13. a13 `na` holds a missing value — long, wide — run, true
14. a14 neither or both of `taxon` and `species` — long, wide — run, true
15. a15 a column argument not a string — long, wide — run for `replicate`, `site`, `taxon`, `date`, true
16. a16 `species` not a string — long, wide — run, true
17. a17 `species` of spaces — wide; same line for long — run, true
18. a18 an argument is "" — long true; wide FALSE for one of several `result` (finding 5)
19. a19 a result column that is also an id — long, wide — run, true
20. a20 column absent — 4 routes true; a workbook of several sheets FALSE, "the file" (finding 6)
21. a21 no rows — 4 routes, and with rows of nothing: true; a workbook of several sheets FALSE (finding 6)
22. a22 a row with no site, visit, replicate or species — 4 routes, with empty lines, a row of commas and a cell of four lines above: count and row right; last sentence FALSE on both wide routes (finding 4)
23. a23 not a date — 4 routes, with gaps above, a date cell with a time, a serial number: true, row right
24. a24 not a result — 4 routes, with gaps above: true, count is the named column's, row right
25. a25 repeated PCR or sample — 4 routes, with gaps above, and with `species`: true, row right, each route's own remedy
26. a26 nothing run — 4 routes — run, true of one sheet; "the file" as finding 6
27. a27 a site left with no PCR — 4 routes, one site and two — run, true
28. a28 a PCR on two dates, or on one and none — 4 routes — run, true, count is of PCRs
29. a29 no replicate label shared — 4 routes: true for species in their own wells; FALSE on all 4 where a result is blank (finding 1)
30. a30 labels shared in part — 4 routes — run, true, and the history agrees
31. a31 long `result` not one string — run, true
32. a32 wide `result` not text — run, true
33. a33 wide `result` holds a missing value — run, true
34. a34 wide `result` empty — run, true
35. a35 wide `result` names a column twice — run, true
36. a36 "The bundle has no" — bundle: run, true; PCR: not reached, `pcr_file_read()` has asked first
37. a37 `bad()` itself — "The bundle's", "The file" — both read right in every message below
38. a38 carriage returns alone — long, wide — run, true
39. a39 NUL byte — long, wide — run, true
40. a40 empty file — long, wide — run, true
41. a41 not UTF-8 — long, wide — run, true
42. a42 only empty lines — long, wide — run, true; bundle: not reached, a46 speaks there
43. a43 stray quote — long, wide — run, true
44. a44 a row of another length (title row, short row, line of spaces, extra comma; an empty line in a bundle) — long, wide, bundle — run, true
45. a45 a warning of `read.csv()` — not reached by any file tried, as its comment says
46. a46 an error of `read.csv()` — bundle of one newline: run, true; PCR: not reached by any file tried
47. a47 header repeats a column — long, wide CSV: run, true; bundle with unnamed columns: names nothing, as before the branch
48. a48 rows against records — not reached by any file tried, as its comment says

### (b) The two help pages

49. b01 long:1, "Read PCR results, one row per PCR, into detection records" — heading, tag or pointer; the topics exist
50. b02 long:3, "Reads a file of environmental DNA (eDNA) results that has a row for each PCR, and returns th..." — true, run
51. b03 long:3, "The columns are named by argument, so any such file can be read, whatever it calls them." — true, run
52. b04 long:3, "For a file with a row for each water sample and a column for each PCR, see [pk_records_pcr_w..." — heading, tag or pointer; the topics exist
53. b05 long:8, "@section What a row is:" — heading, tag or pointer; the topics exist
54. b06 long:8, "`site` is the place whose state is asked about, a pond or a sampling station; `visit` is the..." — a definition, as the plan has it
55. b07 long:8, "Each is kept as the file writes it, trimmed of surrounding spaces, so `007` stays `007`." — true, run (`007`, a no-break space)
56. b08 long:8, "Each PCR has a row for every species in the file, with `detected` 1 or 0." — FALSE where a species was not assayed: 1, 0 or `NA` (finding 2)
57. b09 long:8, "`count`, `effort` and `time` are missing: a PCR result has none." — true, run
58. b10 long:15, "Two columns of the table can come from one of the file's: where a station was sampled once a..." — true, run (visit and date from one column)
59. b11 long:18, "The file's other columns (habitat, water temperature, volume filtered) are not carried." — true, run
60. b12 long:18, "Join them to the table by `site` and `visit`, or by `site`, `visit`, `replicate` and `taxon`..." — true, read
61. b13 long:18, "To change a site's name, change `x$site` after the read: see the examples." — true, example run
62. b14 long:22, "@section A PCR not run, and a species not assayed:" — heading, tag or pointer; the topics exist
63. b15 long:22, "These are different, and the table keeps them apart." — FALSE for a blank result beside another species' (finding 2)
64. b16 long:25, "**A PCR that was not run has no row,** whether the file lists it with an empty result or lea..." — true for one species; FALSE where another species has a result at that label (finding 2)
65. b17 long:25, "A sample of two negatives and a PCR that was not run is a sample of two negatives." — true for one species; FALSE where another species has a result at that label (finding 2)
66. b18 long:25, "A site left with no PCR is not in the table, and a warning names it." — true, run
67. b19 long:29, "**A species that was not assayed in a PCR has a row with `detected` `NA`,** since without on..." — true, run
68. b20 long:29, "It gets one for every PCR in the file that was run for another species and not for it." — true, run
69. b21 long:33, "So `replicate` must name a sample's PCRs the same way for each species." — true, run
70. b22 long:33, "Where a sample's two species were each run in wells of their own (1 to 3 for one, 4 to 6 for..." — true, run
71. b23 long:33, "The reader refuses such a file, and says to number the wells within each sample and species." — true, run; the message's words differ and ask the same
72. b24 long:33, "Where the labels are shared in part, as when one species had two PCRs run and another three,..." — true, run
73. b25 long:39, "@section What is refused:" — heading, tag or pointer; the topics exist
74. b26 long:39, "The read stops, naming the first case, on: a result that is not 0, 1 or a code of `na`; a ro..." — each item run and refused; a CSV that loses rows is counted, its first row not named; harmless
75. b27 long:39, ""Undetermined" is refused too: in qPCR it can mean a negative or a PCR that failed, and the..." — true, run
76. b28 long:46, "A row with nothing in it is left out." — true, run (empty line, line of commas, empty sheet row)
77. b29 long:46, "In a workbook each cell is read as what it holds, so a date cell is a date whatever its disp..." — true, run on .xlsx and .xls
78. b30 long:46, "Two kinds of cell read as empty, so a result in one is a PCR that was not run: an Excel erro..." — true: `#N/A` and `#DIV/0!` in .xlsx and .xls, and a formula with no stored value in .xlsx, read as empty; TRUE, 1 and dates do not
79. b31 long:51, "@section Before a multi-scale fit:" — heading, tag or pointer; the topics exist
80. b32 long:51, "`pk_history_build(x, taxon, replicate = TRUE)` gives the sites by samples by replicates arra..." — true; the array run, the model read in `?pk_fit_multiscale`
81. b33 long:51, "That model asks whether the species was at a site, and takes the site's samples as repeat lo..." — true; the array run, the model read in `?pk_fit_multiscale`
82. b34 long:51, "**A station's dates are often not that.**" — true; the array run, the model read in `?pk_fit_multiscale`
83. b35 long:51, "Samples taken over months, or before and after a treatment meant to remove the species, are..." — true; the array run, the model read in `?pk_fit_multiscale`
84. b36 long:51, "The table keeps the structure the file has, and whether its visits are repeats of one state..." — true; the array run, the model read in `?pk_fit_multiscale`
85. b37 long:59, "@param path Path to the file: a CSV, or a workbook (`.xls` or `.xlsx`), which needs the read..." — true, run
86. b38 long:61, "@param survey The name of the dataset, written in `survey`." — true, run
87. b39 long:61, "One string." — true, run
88. b40 long:62, "@param site,visit,replicate The names of the columns that hold the site, the water sample an..." — true, run
89. b41 long:64, "@param result The name of the column that holds the result:" — true, run
90. b42 long:64, "1 for a positive, 0 for a negative." — true, run
91. b43 long:65, "@param taxon The name of the column that holds the species." — true, run
92. b44 long:65, "Give this or `species`." — true, run
93. b45 long:66, "@param species The name of the species, one for every row, for a file with no such column." — true, run
94. b46 long:67, "@param date The name of the column that holds the date the sample was taken, as `YYYY-MM-DD`..." — true, run; a date cell that also holds a time is refused, and the message shows the time
95. b47 long:67, "It is written in both `start` and `end`, at midnight UTC." — true, run
96. b48 long:67, "Default `NULL`: the table has no dates." — true, run
97. b49 long:70, "@param na The codes that mean a value is missing, in the columns of results, species and dates." — true, run
98. b50 long:70, "An empty cell is missing whatever this says." — true, run
99. b51 long:70, "Default `c("", "NA")`." — true, run
100. b52 long:70, "A site, visit or replicate called `NA` is a name." — true, run
101. b53 long:73, "@param sheet The name of the workbook's sheet." — true, run
102. b54 long:73, "Needed where it has more than one." — true, run
103. b55 long:75, "@return A detection-record table (see [pk_records_check()], which it passes)." — true, run
104. b56 long:75, "The rows of one PCR are together; find a row by its `site`, `visit`, `replicate` and `taxon`..." — true, run
105. b57 long:78, "@seealso [pk_records_pcr_wide()], [pk_records_check()], [pk_history_build()], [pk_fit_multis..." — heading, tag or pointer; the topics exist
106. b58 long:80, "@export" — heading, tag or pointer; the topics exist
107. b59 wide:1, "Read PCR results, one column per PCR, into detection records" — heading, tag or pointer; the topics exist
108. b60 wide:3, "Reads a file of environmental DNA (eDNA) results that has a row for each water sample and a..." — true, run
109. b61 wide:3, "The columns are named by argument." — true, run
110. b62 wide:3, "For a file with a row for each PCR, see [pk_records_pcr_long()], which writes the same table..." — true, run: `identical()` with the blank PCRs listed and left out
111. b63 wide:9, "@section What a row is:" — heading, tag or pointer; the topics exist
112. b64 wide:9, "`site` is the place whose state is asked about, a pond or a sampling station, and `visit` is..." — a definition, as the plan has it
113. b65 wide:9, "Each is kept as the file writes it, trimmed of surrounding spaces." — true, run (`007`, a no-break space)
114. b66 wide:9, "`replicate` is the PCR, numbered by its column's place in `result`:" — true, run
115. b67 wide:9, "`"1"` for the first column named, `"2"` for the second." — true, run
116. b68 wide:9, "Give the columns in the order the PCRs were run, and the tenth stays the tenth, whatever the..." — true, run
117. b69 wide:9, "A sample of which only the last three of six were run keeps replicates 4, 5 and 6." — true, run
118. b70 wide:17, "Each PCR has a row for every species in the file, with `detected` 1 or 0." — FALSE where a species was not assayed: 1, 0 or `NA` (finding 2)
119. b71 wide:17, "`count`, `effort` and `time` are missing: a PCR result has none." — true, run
120. b72 wide:17, "The file's other columns are not carried: join them to the table by `site` and `visit`." — true, run
121. b73 wide:17, "To change a site's name, change `x$site` after the read." — true, example run
122. b74 wide:21, "@section A PCR not run, and a species not assayed:" — heading, tag or pointer; the topics exist
123. b75 wide:21, "These are different, and the table keeps them apart." — FALSE for a blank result beside another species' (finding 2)
124. b76 wide:24, "**A PCR that was not run has no row:** an empty cell among a sample's results is no result,..." — true for one species; FALSE where another species has a result at that label (finding 2)
125. b77 wide:24, "A row of the file with no result at all is a sample that was not taken, and is not in the ta..." — FALSE where another species of the sample was run (finding 3)
126. b78 wide:24, "A site left with no PCR is not in it either, and a warning names it." — true, run
127. b79 wide:28, "**A species that was not assayed in a PCR has a row with `detected` `NA`,** since without on..." — true, run
128. b80 wide:28, "It gets one for every PCR in the file that was run for another species and not for it." — true, run
129. b81 wide:28, "Where a sample's species had different PCRs run, the reader warns, and where two of them had..." — true of PCRs with results, run
130. b82 wide:33, "@section What is refused:" — heading, tag or pointer; the topics exist
131. b83 wide:33, "The read stops, naming the first case, on: a result that is not 0, 1 or a code of `na` ("Und..." — each item run and refused; a CSV that loses rows is counted, its first row not named; harmless
132. b84 wide:33, "A row with nothing in it is left out." — true, run (empty line, line of commas, empty sheet row)
133. b85 wide:33, "In a workbook each cell is read as what it holds: see [pk_records_pcr_long()]." — true, run on .xlsx and .xls
134. b86 wide:41, "@inheritSection pk_records_pcr_long Before a multi-scale fit" — heading, tag or pointer; the topics exist
135. b87 wide:43, "@inheritParams pk_records_pcr_long" — heading, tag or pointer; the topics exist
136. b88 wide:44, "@param site,visit The names of the columns that hold the site and the water sample." — true, run
137. b89 wide:45, "@param result The names of the columns that hold the results, one for each PCR, in order:" — true, run
138. b90 wide:45, "1 for a positive, 0 for a negative." — true, run
139. b91 wide:48, "@return A detection-record table (see [pk_records_check()], which it passes)." — true, run
140. b92 wide:48, "The rows of one PCR are together; find a row by its `site`, `visit`, `replicate` and `taxon`..." — true, run
141. b93 wide:51, "@seealso [pk_records_pcr_long()], [pk_records_check()], [pk_history_build()], [pk_fit_multis..." — heading, tag or pointer; the topics exist
142. b94 wide:53, "@export" — heading, tag or pointer; the topics exist

### (c) The documents, log READMEs and script headers

143. c01 CLAUDE.md, "with its checks as an attribute." — true, against `NAMESPACE` and `R/`
144. c02 CLAUDE.md, "`pk_records_pcr_long()` and `pk_records_pcr_wide()` (peek#27) read eDNA PCR results, a row o..." — true, against `NAMESPACE` and `R/`
145. c03 CLAUDE.md, "The rest is in this repo's open issues: the other readers, report" — true, against `NAMESPACE` and `R/`
146. c04 CLAUDE.md, "files knowledge writes; the second is `pk_records_wi()` (peek#25), a Wildlife Insights bundl..." — true, against `NAMESPACE` and `R/`
147. c05 CLAUDE.md, "`pk_history_build(replicate = TRUE)` numbers a site's visits and a visit's replicates by pos..." — true, run; the decision is in the plan
148. c06 NEWS.md, "# peek (development version)" — heading, bullet or fragment
149. c07 NEWS.md, "*" — heading, bullet or fragment
150. c08 NEWS.md, "`pk_history_build(replicate = TRUE)` numbers a site's visits and a visit's replicates by pos..." — left: the history's own enumeration
151. c09 NEWS.md, "30 sites of 4 samples and 3 PCRs, each with an id of its own, give 30 x 4 x 3 where they gav..." — new size run, 30 x 4 x 3; the old one from `findings.md`
152. c10 NEWS.md, "**This changes what a script gets back:** the array's columns and slices are named `"1"`, `"..." — left: the history's own enumeration
153. c11 NEWS.md, "Find a sample by its label there, and rebuild from them any `sample` or `replicate` covariat..." — left: the history's own enumeration
154. c12 NEWS.md, "*" — heading, bullet or fragment
155. c13 NEWS.md, "New `pk_records_pcr_long()` and `pk_records_pcr_wide()` read eDNA results into detection rec..." — true, run
156. c14 NEWS.md, "Both read a CSV or an Excel workbook (with readxl installed), with the columns named by argu..." — true, run
157. c15 NEWS.md, "A PCR that was not run has no row, and a species that was not assayed is unknown there, neve..." — as b16 (finding 2)
158. c16 NEWS.md, "*" — heading, bullet or fragment
159. c17 NEWS.md, "`pk_records_wi()` reads a bundle whose files open with a byte-order mark before a quoted hea..." — true, run on the example bundle with a mark and quoted headers: same table
160. c18 logs/dependencies_measure/README.md, "That survey measures readxl (peek#27) with the rest: add its verdict, "wrap", to `VERDICT` i..." — true, read in `dependencies_tables.py`
161. c19 logs/records_pcr_compare/README.md, "# records_pcr_compare logs" — heading, bullet or fragment
162. c20 logs/records_pcr_compare/README.md, "Written by `data-raw/records_pcr_compare.R` (peek#27), which reads two published eDNA survey..." — true, script read and run
163. c21 logs/records_pcr_compare/README.md, "The run ends with an error on any difference." — true, script read and run
164. c22 logs/records_pcr_compare/README.md, "Each log records the sha256 of both inputs, the commit of peek and the version of readxl it..." — true, log read
165. c23 logs/records_pcr_compare/README.md, "They are kept as the record of each comparison, not accumulated by accident." — no claim to test
166. c24 logs/records_pcr_compare/README.md, "Naming:" — heading, bullet or fragment
167. c25 logs/records_pcr_compare/README.md, "`yyyymmdd_i<N>_records_pcr_compare_<surveys>.txt` (`i<N>` on a feature branch), from 2027-01..." — true of the one log
168. c26 research/boundary.md, "built, against `NAMESPACE`, 2026-12-30 (#137), and the PCR readers 2026-12-31 (#27) · **Issu..." — true
169. c27 research/boundary.md, "/ `goby_occupancy.R`, `pike_occupancy.R` (the reading) / read PCR results, a column or a row..." — true
170. c28 research/boundary.md, "`pk_records_pcr_wide()`, `pk_records_pcr_long()` (#27) /" — true
171. c29 research/dependencies.md, "the conventions repo); verdicts settled at #3, #11 to #14, #26 and #27 · **Produced by:**" — true, the log exists
172. c30 research/dependencies.md, "`data-raw/dependencies_measure.R` over" — true, the log exists
173. c31 research/dependencies.md, "`20261115_dependencies_fail_check_*`; readxl alone, `20261231_i27_*` · **Status:** settled b..." — true, the log exists
174. c32 research/dependencies.md, "**readxl** is in Suggests for the two readers of PCR results (#27), which take a workbook as..." — true
175. c33 research/dependencies.md, "Measured alone on 2026-12-31, it passes every clause of the rule with none untested, and it..." — true, log read: no clause failed or untested, 18 packages
176. c34 research/dependencies.md, "It is suggested rather than imported since a survey in a CSV never calls it." — true, run
177. c35 research/dependencies.md, "Its row joins the tables at the next full survey." — intention, agrees with c18
178. c36 research/lessons.md, "**Verified:**" — heading, bullet or fragment
179. c37 research/lessons.md, "2026-12-29 against the old text and the tree (nothing re-run) · **Issues:** #8, #11, #13, #1..." — no new claim, or an issue added to a list
180. c38 research/lessons.md, "equal records." — no new claim, or an issue added to a list
181. c39 research/lessons.md, "(#25, 2026-11-25)" — no new claim, or an issue added to a list
182. c40 research/lessons.md, "- **Measure the source before the gate's questions:** counts make vague ones numbered." — no new claim, or an issue added to a list
183. c41 research/lessons.md, "(#25, 2026-11-25)" — no new claim, or an issue added to a list
184. c42 research/lessons.md, "- **Test a reader's `NA` rows in both histories:** one for a failed PCR turns negatives unkn..." — true, run
185. c43 research/lessons.md, "(#27, 2026-12-31)" — no new claim, or an issue added to a list
186. c44 research/public.md, "/ Each reader that ships checked against the real tables / every reader the release carries:..." — true: the comparison run again, no difference
187. c45 research/public.md, "/ Every dependency public / each package in `Imports` and `Suggests` is on CRAN or in a publ..." — true, against `DESCRIPTION`
188. c46 research/public.md, "`chk`, `activity`, `bookdown`, `FSA`, `ggplot2`, `iNEXT`, `knitr`, `overlap`, `readxl`, `rma..." — true, against `DESCRIPTION`
189. c47 research/public.md, "Checked against CRAN's package index and `gh repo view` on 2026-12-01, and `readxl`, suggest..." — readxl's part agrees with its log
190. c48 research/public.md, "The row read "no `Remotes:` field" from 2026-11-23 until then, a week after #26 had added on..." — unchanged by the branch
191. c49 research/records.md, "**Verified:**" — true; the paths exist
192. c50 research/records.md, "2026-11-16; electrofishing and Wildlife Insights 2026-11-25 (#26, #25); identifications by t..." — true; the paths exist
193. c51 research/records.md, "`data-raw/logs/records_wi_compare/20261125_i25_*`); for eDNA, the readers `pk_records_pcr_wi..." — true; the paths exist
194. c52 research/records.md, "Electrofishing is read by `pk_records_fdis()`, Wildlife Insights bundles by `pk_records_wi()..." — true; the paths exist
195. c53 research/records.md, "### eDNA:" — heading, bullet or fragment
196. c54 research/records.md, "PCR results" — heading, bullet or fragment
197. c55 research/records.md, "Read by `pk_records_pcr_wide()` from a file with a row for each water sample and a column fo..." — true
198. c56 research/records.md, "Both take a CSV or a workbook, name the file's columns by argument, and share every rule (`R..." — true, run, as b62
199. c57 research/records.md, "The two published surveys below are one of each." — true
200. c58 research/records.md, "- **A PCR not run has no row,** listed with an empty result or not listed." — true for one species; FALSE where another has a result at that label (finding 2)
201. c59 research/records.md, "As an `NA` row it would turn a sample of two negatives and a failed PCR from a 0 into an `NA..." — true for one species; FALSE where another has a result at that label (finding 2)
202. c60 research/records.md, "- **A species not assayed has an `NA` row** on every PCR run for another species and not for..." — true, run
203. c61 research/records.md, "So two species run in wells of their own, numbered 1 to 3 and 4 to 6, would leave every nega..." — true, run
204. c62 research/records.md, "Labels shared in part are read, with a warning that counts the samples." — true, run
205. c63 research/records.md, "- **A result is 0, 1 or a code the caller names as missing.**" — true, run
206. c64 research/records.md, ""Undetermined" is refused, since in qPCR it can mean a negative." — true, run
207. c65 research/records.md, "- **A PCR listed twice is refused,** and a rerun needs a label of its own." — true, run
208. c66 research/records.md, "What a rerun was (a retest, a rerun after cleaning), blanks and droplet counts are a laborat..." — scope, as the plan has it
209. c67 research/records.md, "- **Other columns are not carried.**" — true, run
210. c68 research/records.md, "The caller joins them by site and visit, or by PCR." — true, run
211. c69 research/records.md, "Against the arrays the first-user repo's scripts build from the same files, both agree cell..." — true: every figure comes out of the run made for this review
212. c70 research/records.md, "Goby:" — heading, bullet or fragment
213. c71 research/records.md, "39 sites, 358 samples (356 of 6 PCRs, 2 of 3), 2,142 PCRs, 740 positive, and a multi-scale f..." — true: every figure comes out of the run made for this review
214. c72 research/records.md, "Pike:" — heading, bullet or fragment
215. c73 research/records.md, "2,103 PCRs, 958 positive, at 179 station-dates, with 45 `NA` rows where a species was not as..." — true: every figure comes out of the run made for this review
216. c74 research/records.md, "/ `visit` / the date, which is the water sample; a treatment meant to remove the pike falls..." — true, as the published survey's script describes it
217. c75 vignettes/peek.Rmd, "Each site's visits are numbered from 1 there, and each visit's replicates, with their own na..." — true, run
218. c76 vignettes/peek.Rmd, "- **It reads three sources so far.**" — true
219. c77 vignettes/peek.Rmd, "`pk_records_fdis()` reads electrofishing passes from the files the knowledge package writes..." — true
220. c78 vignettes/peek.Rmd, "`pk_records_wi()` reads a camera-trap project's Wildlife Insights download." — true
221. c79 vignettes/peek.Rmd, "And eDNA results, as a CSV or a workbook, are read by `pk_records_pcr_long()` where the file..." — true
222. c80 vignettes/peek.Rmd, "For anything else the table is the starting point." — true
223. c81 vignettes/peek.Rmd, "- **It does not know whether a site's visits are repeats of one state.**" — true
224. c82 vignettes/peek.Rmd, "A multi-scale or an occupancy fit takes them to be." — true
225. c83 vignettes/peek.Rmd, "A station sampled for eDNA on dates months apart, or before and after a treatment meant to r..." — true
226. c84 vignettes/peek.Rmd, "`NA`." — heading, bullet or fragment
227. c85 vignettes/peek.Rmd, "The readers write it; whoever builds the table by hand has to." — true of the electrofishing and PCR readers; a camera bundle has no such case
228. c86 data-raw/records_pcr_compare.R header, "The two PCR readers on two published eDNA surveys, against the arrays the scripts that fit t..." — true but for the two Zenodo numbers, which agree with the scripts' headers and were not looked up
229. c87 data-raw/records_pcr_compare.R header, "Usage, from the package root, with the code committed:" — true, run with both files
230. c88 data-raw/records_pcr_compare.R header, "GOBY=<Hierarchical Occupancy Model Input Data.xls> PIKE=<pcr_data.csv> \ Rscript data-raw/re..." — true, run with both files
231. c89 data-raw/records_pcr_compare.R header, "The counts those scripts assert are asked of the readers' tables too." — true, against the two scripts' assertions
232. c90 data-raw/records_pcr_compare.R header, "It stops on an input it cannot read, and ends with an error on any difference: none has a ca..." — true, read
233. c91 data-raw/fixtures_pcr.R header, "The workbook the tests of the PCR readers read (peek#27): tests/testthat/fixtures/pcr.xlsx." — true, every sheet read cell by cell
234. c92 data-raw/fixtures_pcr.R header, "Usage, from the package root:" — true, every sheet read cell by cell
235. c93 data-raw/fixtures_pcr.R header, "Rscript data-raw/fixtures_pcr.R Made up." — true, every sheet read cell by cell
236. c94 data-raw/fixtures_pcr.R header, "Its first two sheets, "long" and "wide", hold what a typed sheet holds and a CSV does not: n..." — true, every sheet read cell by cell
237. c95 data-raw/fixtures_pcr.R header, "The third, "twice", names a column twice, and the fourth, "title", has a title above its hea..." — true, every sheet read cell by cell
238. c96 data-raw/fixtures_pcr.R header, "Needs openxlsx, which the package does not." — true
239. c97 data-raw/fixtures_pcr.R header, "A workbook carries the time it was written, so a rebuild changes its bytes." — not run; a claim about openxlsx

### (d) The comments in `R/`

240. d01 pk_records_pcr_wide.R:85, "a row for each PCR, a sample's together and in the order of their columns" — true, read or run
241. d02 records-pcr.R:1, "What the two readers of PCR results share (peek#27): a file read to text, whether a CSV or a..." — true, read or run
242. d03 records-pcr.R:1, "`pk_records_pcr_long()` reads a file with a row for each PCR and `pk_records_pcr_wide()` one..." — true, read or run
243. d04 records-pcr.R:7, "Stop with one message, its line breaks and spaces as given." — true, read or run
244. d05 records-pcr.R:10, ""1 row", "2 rows": a count with its noun." — true, read or run
245. d06 records-pcr.R:13, "A row of the file, as its reader would find it: the first under the header is row 1." — true: 300 random CSVs with empty lines, lines of commas and multi-line cells, row right in 300; workbooks with empty rows too
246. d07 records-pcr.R:16, "Whether readxl can be called: a function of its own, so a test can say it cannot." — true, read or run
247. d08 records-pcr.R:19, "The file as a data frame of text, an empty cell missing." — true, read or run
248. d09 records-pcr.R:19, "A workbook is told by its extension." — true, read or run
249. d10 records-pcr.R:31, "One sheet of a workbook." — true, read or run
250. d11 records-pcr.R:31, "Each cell is read as its own type, not its column's: a column's type is guessed from its fir..." — true, run
251. d12 records-pcr.R:61, "a column with no name is given one made of its cells here, so the header's own are put back" — true, run
252. d13 records-pcr.R:67, "A cell as a person reads it: a date as its date, with the time only where it has one, and a..." — true, run
253. d14 records-pcr.R:75, "the decimal mark is given, or it would be the session's (`options(OutDec = )`)" — true, run
254. d15 records-pcr.R:80, "A PCR file's columns, checked and read: a list of id a data frame of `row` (the file's), `su..." — true, run
255. d16 records-pcr.R:125, "an empty cell is missing whatever `na` says, and a code is trimmed as the cells are" — true, run
256. d17 records-pcr.R:145, "A date as its midnight in UTC." — true, run
257. d18 records-pcr.R:158, "A PCR's result:" — true, run
258. d19 records-pcr.R:158, "1, 0, or missing where it was not run." — true, run
259. d20 records-pcr.R:172, "Stop where two rows of the file say they are one PCR, or one sample:" — true, run
260. d21 records-pcr.R:172, "`cols` is what tells a row from another." — true, run
261. d22 records-pcr.R:172, "Asked before the rows with no result are left out, so a PCR listed as not run and again with..." — true, run
262. d23 records-pcr.R:187, "The table from a data frame with a row for each PCR of each species, in the file's order:" — true
263. d24 records-pcr.R:187, "`survey`, `site`, `visit`, `replicate`, `start`, `taxon` and `detected`, which is missing wh..." — true
264. d25 records-pcr.R:187, "Those rows are left out, as a PCR not run has no row in the table, and a site left with none..." — FALSE beside another species' result at that label (finding 2)
265. d26 records-pcr.R:194, "a species with no PCR run anywhere is still one the file names" — true, run
266. d27 records-pcr.R:207, "The detection-record table from a row for each PCR run of each species it was run for." — true
267. d28 records-pcr.R:207, "Each PCR gets a row for each of `taxa` it has none for, `detected` missing: the species was..." — "the species was not assayed there" FALSE for a blank result (finding 2)
268. d29 records-pcr.R:207, "Columns beyond the table's are kept, and are missing on the rows added." — true
269. d30 records-pcr.R:207, "Rows are by PCR, in the order each first stands in `d`." — true
270. d31 records-pcr.R:242, "A sample's replicates hold for every species it was assayed for: replicate 2 is one well rea..." — true
271. d32 records-pcr.R:242, "Where two species share no label, each was run in wells of its own, and the rows `pcr_record..." — "each was run in wells of its own" FALSE for blank results (finding 1)
272. d33 records-pcr.R:242, "Where they share some, the same happens in those samples alone: read, and said." — true, run
273. d34 records-pcr.R:254, "a pair of species of one sample with no well between them, or nothing" — true
274. d35 records-wi.R:120, "A byte-order mark is dropped: before a quoted header it is a stray character beside a quote,..." — true, run
275. d36 records-wi.R:120, "The PCR readers read their CSVs here too (peek#27), and say in `whose` what a message is to..." — true, run
276. d37 records-wi.R:120, "Theirs are kept `by_hand`, where an empty line, and several columns with no name (what a spr..." — true, run on both routes; an unnamed column that does hold something is passed over
277. d38 records-wi.R:120, "Such a file comes back with an attribute `row`: the place of each row under the header, the..." — true, run
