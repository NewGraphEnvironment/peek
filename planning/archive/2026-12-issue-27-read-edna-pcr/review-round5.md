## Checklist read

- code-check-python.md: in full; no Python is changed in this diff.
- code-check.md: the prose of the 14 headings under "Mechanisms", without the table rows, plus "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; the other 23 headings from the index only.
- code-check-r.md: "testthat counts an uncaught error under `error`, not `failed`", "as.POSIXct on character infers ONE format for the whole vector", "`paste()` with a zero-length argument returns length ONE, not zero", "`tryCatch(warning = )` DISCARDS the value the expression produced", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; the other 137 not read beyond the index.
- code-check-shell.md (81 headings), code-check-spatial.md (103): none by heading, no shell or spatial code in the diff.

index, diff and changed files read from file (of `changed` and `diff`, the parts that concern the PCR readers)

## Findings

No bug in the code. Both findings are sentences for developers, and both hit a sentence an earlier round changed or was about.

- **[severity: fragile]** research/records.md:183-184 (changed in rounds 2 and 4): "one survey reads to one table in both shapes, where the long file numbers each sample's PCRs from 1 and is not refused" is false where the sheet lists a species that has no result anywhere and the long file leaves out the PCRs with none. Run: a sheet with pike `0,0` and char `,`; the long file holds pike's two rows only, numbered 1 and 2, and is not refused. The sheet's table has 4 rows, 2 of them char `NA`, and the long one has 2 rows and no char. `pk_history_build(taxon = "char")` then reads `NA` from the first and 0 from the second, with a warning that no row names char. In the random surveys written long this way and not refused, 26 of 233 differ, every one for this reason. The help page of `pk_records_pcr_wide()` says it rightly since round 4 ("labels each sample's PCRs 1, 2, 3 and lists the ones with no result"), and this copy was given other words. With that condition the two tables were `identical()` in all 1,315 random surveys the sheet was read from, and a long file that meets it is never refused, so "and lists the ones with no result" can take the place of "and is not refused".
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/records-pcr.R:261-263, the comment above `pcr_apart()` (the refusal on species run apart: rounds 1, 2, 3, 4): "Where the file gives two species of a sample no label in common, each was run in PCRs of its own" states as fact the one cause that round 4 found is not the only one. Run: one PCR 1 and one PCR 2 for both species, pike's second and char's first failed, the two failed rows left out (`pike` 1 = 0, `char` 2 = 0). The file gives them no label in common, and they were run in the same PCRs. The message below the comment now offers both causes, and the comment still gives the reason for the message's first half only, so a developer who reads it has cause to cut the second remedy. Following the first in that case reads 0 and 0 where the truth is `NA` and `NA`. Say that the file cannot tell species run in PCRs of their own from species that share them and had the failed ones left out, and that it is refused for both. Nothing the code does changes.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Also checked

- **Random surveys:** 1,491 of 1 to 4 species, 1 to 6 PCRs, 1 to 3 sites of 1 to 3 samples, about 60% with dates (some missing, some that disagree), each written as a sheet, as a long file with every PCR listed, and as a long file with some or all of the blanks left out, some with labels of each species' own, some with their rows shuffled. All were CSVs. Refused or read, the counts and names in each refusal and warning, every cell and every date agree with a brute-force version written from the help pages, which shares no code with the package. No disagreement.
- **Histories:** 5,332 built from those tables: a species is unknown in a sample exactly where it has no positive there and another species was run in a PCR it was not.
- **Help files:** roxygen in a copy gives both `man/` pages and `NAMESPACE` byte for byte. Both pages' examples run.
- **Size:** 240,000 rows, 20,000 samples of two species, go through `pcr_table()` in 3 seconds.
- **Private text:** the fixes' added lines were searched for home and temporary paths, ssh, addresses, ports and e-mail; none found.
- **Not run:** the comparison with the two published surveys, whose figures were read against its committed log, and the whole suite.

## The set

Cut by script: the sentences from the files, the mutation rows from the parsed script; the branches and messages by hand from the functions. Size: 222: 13 branches, 10 message routes, 151 sentences, 48 mutation rows. 220 hold and 2 are false. "Random surveys" are those above.

### (a) Branches

1. `pcr_table()`, no result anywhere: 51 sheets and 18 long files; stops, as brute force says
2. `pcr_table()`, a site lost, none, one or several: count and names equal to brute force on both shapes
3. `pcr_table()`, a species with no result anywhere kept in the table: both shapes, equal
4. `pcr_records()`, a PCR on two dates, or on one and none: 125 sheets, 85 long files; the count equal
5. `pcr_records()`, rows added, none to add: every cell and date equal
6. `pcr_records()`, a column beyond the table's: by hand through `pcr_table()`; kept, `NA` on the added row
7. `pcr_partial()`, from `pcr_apart()` with the blanks and from `pcr_records()` without them: equal in both
8. `pcr_partial_said()`, nothing to say, one sample, several: 613 sheets and 325 long files warned, each count equal; no warning where brute force has none
9. `pcr_apart()`, species with no result in the sample left out: equal; listed blank on other labels, by hand, reads with no warning
10. `pcr_apart()`, no pair apart: 1,315 sheets and 987 long files read
11. `pcr_apart()`, a pair apart, in one sample or several, among 2 to 4 species: 368 long files; the count equal, and the pair and sample named are one brute force finds
12. `pcr_apart()` on a sheet: none of 1,491 refused
13. `pcr_sample_label()`: the sample named is a true one in all 368

### (b) Messages, each on its routes

14. "holds no PCR with a result": both shapes; true, no remedy given
15. "no PCR with a result, so ... not in the table": both shapes; true
16. "on more than one `date`, or on one and on none": both shapes; true, no remedy given
17. the refusal, species in PCRs of their own: remedy 1 followed on all 368 refused files; none is refused for this again, and each table equals brute force on the relabelled file
18. the refusal, the same PCRs with the failed ones left out: remedy 2 followed on 114 files; none is refused for this again, and where the sheet itself reads the table equals it for the species the file names
19. the refusal, remedy 1 with unequal numbers of PCRs (239 of 368 then warn): the extra PCR leaves the other species unknown, as decided at the gate; the warning says so
20. the warning, long, labels shared in part: remedy followed by hand, both species 0
21. the warning, sheet, columns of their own: remedy followed by hand, both species 0
22. the warning, a PCR that failed for one species: its remedy is for the other case and says so; the table is right as it is
23. the warning, "With `replicate = TRUE` each PCR is kept apart": true, history tests

### (c) Sentences

24. help-long, "Read PCR results, one row per PCR, into detection": true: both readers run on files of any column names
25. help-long, "Reads a file of environmental DNA (eDNA) results that": true: both readers run on files of any column names
26. help-long, "The columns are named by argument, so any such": true: both readers run on files of any column names
27. help-long, "For a file with a row for each water": true: both readers run on files of any column names
28. help-long, "`site` is the place whose state is asked about,": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
29. help-long, "`visit` is the water sample; and `replicate` is the": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
30. help-long, "Each is kept as the file writes it, trimmed": true: the readers' test files
31. help-long, "Each PCR has a row for every species in": true: random surveys against brute force
32. help-long, "`count`, `effort` and `time` are missing: a PCR result": true: the readers' test files
33. help-long, "Two columns of the table can come from one": true: the readers' test files
34. help-long, "The file's other columns (habitat, water temperature, volume filtered)": true: tests, and the examples run
35. help-long, "Join them to the table by `site` and `visit`,": true: tests, and the examples run
36. help-long, "To change a site's name, change `x$site` after the": true: tests, and the examples run
37. help-long, "A PCR that was run for no species has": true: random surveys against brute force
38. help-long, "So in a file of one species, two negatives": true: random surveys against brute force
39. help-long, "A site left with no PCR is not in": true: random surveys against brute force
40. help-long, "A species that was not run in a PCR": true: random surveys against brute force, and 5,332 histories
41. help-long, "That holds for a species not assayed in the": true: random surveys against brute force, and 5,332 histories
42. help-long, "So where a species has two negatives and a": true: random surveys against brute force, and 5,332 histories
43. help-long, "For that, `replicate` must name a sample's PCRs the": true: read with the two sentences after it
44. help-long, "Where two species were both run in a sample": true: random surveys against brute force; the refusal is asked of species with a result in the sample
45. help-long, "The reader refuses such a file: label each species'": true: both remedies followed, 368 and 114 refused files
46. help-long, "The read stops, naming the first case, on: a": true: tests, and the two refusals the random files reach
47. help-long, ""Undetermined" is refused too: in qPCR it can mean": true: the readers' test files
48. help-long, "A row with nothing in it is left out.": true: the readers' test files
49. help-long, "In a workbook each cell is read as what": true: a workbook with an error cell, a formula with no stored value and two date displays, read by hand
50. help-long, "Two kinds of cell read as empty, so a": true: a workbook with an error cell, a formula with no stored value and two date displays, read by hand
51. help-long, "`pk_history_build(x, taxon, replicate = TRUE)` gives the sites by": true: test
52. help-long, "That model asks whether the species was at a": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
53. help-long, "A station's dates are often not that.": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
54. help-long, "Samples taken over months, or before and after a": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
55. help-long, "The table keeps the structure the file has, and": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
56. help-long, "path Path to the file: a CSV, or a": true: tests
57. help-long, "survey The name of the dataset, written in `survey`.": true: tests; NA as a site, visit and replicate run by hand
58. help-long, "One string.": true: tests; NA as a site, visit and replicate run by hand
59. help-long, "site,visit,replicate The names of the columns that hold the": true: tests; NA as a site, visit and replicate run by hand
60. help-long, "result The name of the column that holds the": true: tests; NA as a site, visit and replicate run by hand
61. help-long, "taxon The name of the column that holds the": true: tests; NA as a site, visit and replicate run by hand
62. help-long, "Give this or `species`.": true: tests; NA as a site, visit and replicate run by hand
63. help-long, "species The name of the species, one for every": true: tests; NA as a site, visit and replicate run by hand
64. help-long, "date The name of the column that holds the": true: tests; NA as a site, visit and replicate run by hand
65. help-long, "It is written in both `start` and `end`, at": true: tests; NA as a site, visit and replicate run by hand
66. help-long, "Default `NULL`: the table has no dates.": true: tests; NA as a site, visit and replicate run by hand
67. help-long, "na The codes that mean a value is missing,": true: tests; NA as a site, visit and replicate run by hand
68. help-long, "An empty cell is missing whatever this says.": true: tests; NA as a site, visit and replicate run by hand
69. help-long, "Default `c("", "NA")`.": true: tests; NA as a site, visit and replicate run by hand
70. help-long, "A site, visit or replicate called `NA` is a": true: tests; NA as a site, visit and replicate run by hand
71. help-long, "sheet The name of the workbook's sheet.": true: tests
72. help-long, "Needed where it has more than one.": true: tests
73. help-long, "A detection-record table (see [pk_records_check()], which it passes).": true: every random table passes the check, its PCRs together
74. help-long, "The rows of one PCR are together; find a": true: every random table passes the check, its PCRs together
75. help-wide, "Read PCR results, one column per PCR, into detection": true: both readers run on files of any column names
76. help-wide, "Reads a file of environmental DNA (eDNA) results that": true: both readers run on files of any column names
77. help-wide, "The columns are named by argument.": true: both readers run on files of any column names
78. help-wide, "For a file with a row for each PCR,": true: 1,315 surveys, every PCR listed, `identical()` to the sheet, warnings too
79. help-wide, "`site` is the place whose state is asked about,": read: definitions and advice, no claim on the code but that the structure is kept, which the cells confirm
80. help-wide, "Each is kept as the file writes it, trimmed": true: the readers' test files
81. help-wide, "`replicate` is the PCR, numbered by its column's place": true: tests and random surveys against brute force
82. help-wide, "`"1"` for the first column named, `"2"` for the": true: tests and random surveys against brute force
83. help-wide, "Give the columns in the order the PCRs were": true: tests and random surveys against brute force
84. help-wide, "A sample of which only the last three of": true: tests and random surveys against brute force
85. help-wide, "Each PCR has a row for every species in": true: random surveys against brute force
86. help-wide, "`count`, `effort` and `time` are missing: a PCR result": true: the readers' test files
87. help-wide, "The file's other columns are not carried: join them": true: tests, and the examples run
88. help-wide, "To change a site's name, change `x$site` after the": true: tests, and the examples run
89. help-wide, "A PCR that was run for no species has": true: random surveys against brute force
90. help-wide, "A sample with no result for any species was": true of the table; "was not taken" also covers a sample whose every PCR failed, which changes no row
91. help-wide, "A site left with no PCR is not in": true: random surveys against brute force
92. help-wide, "A species that was not run in a PCR": true: random surveys against brute force, and 5,332 histories
93. help-wide, "That holds for a species not assayed in the": true: random surveys against brute force, and 5,332 histories
94. help-wide, "Where a sample's species had different PCRs run, the": true: 5,332 histories, and the count of samples
95. help-wide, "So if each species was run in columns of": true: remedy followed by hand, both species 0
96. help-wide, "The read stops, naming the first case, on: a": true: the readers' test files
97. help-wide, "A row with nothing in it is left out.": true: the readers' test files
98. help-wide, "In a workbook each cell is read as what": true: a workbook with an error cell, a formula with no stored value and two date displays, read by hand
99. help-wide, "site,visit The names of the columns that hold the": true: tests
100. help-wide, "result The names of the columns that hold the": true: tests
101. help-wide, "A detection-record table (see [pk_records_check()], which it passes).": true: every random table passes the check, its PCRs together
102. help-wide, "The rows of one PCR are together; find a": true: every random table passes the check, its PCRs together
103. records.md, "Read by `pk_records_pcr_wide()` from a file with a row": true
104. records.md, "Both take a CSV or a workbook, name the": true: the long reader alone refuses
105. records.md, "So one survey reads to one table in both": **false where a species has no result anywhere: finding 1**
106. records.md, "The two published surveys below are one of each.": true
107. records.md, "- A PCR run for no species has no": true
108. records.md, "As an `NA` row it would turn a sample": true: mutation row `pcr-blank-row`
109. records.md, "- A species not run in a PCR that": true
110. records.md, "So two species run in a sample that a": true: random surveys against brute force
111. records.md, "Other species run in different PCRs of a sample": true: random surveys against brute force; no sheet of 1,491 refused
112. records.md, "- A result is 0, 1 or a code": true: tests, or the scope of another issue
113. records.md, ""Undetermined" is refused, since in qPCR it can mean": true: tests, or the scope of another issue
114. records.md, "- A PCR listed twice is refused, and a": true: tests, or the scope of another issue
115. records.md, "What a rerun was (a retest, a rerun after": true: tests, or the scope of another issue
116. records.md, "- Other columns are not carried.": true: tests, or the scope of another issue
117. records.md, "The caller joins them by site and visit, or": true: tests, or the scope of another issue
118. records.md, "Against the arrays the first-user repo's scripts build from": true: the committed log's figures; not run again
119. records.md, "Goby: 39 sites, 358 samples (356 of 6 PCRs,": true: the committed log's figures; not run again
120. records.md, "Pike: 2,103 PCRs, 958 positive, at 179 station-dates, with": true: the committed log's figures; not run again
121. records.md, "`site`  the water body": true: read against the log and the code
122. records.md, "`visit`  the water sample": true: read against the log and the code
123. records.md, "`replicate`  the PCR replicate, 1 to 6": true: read against the log and the code
124. records.md, "`start`, `end`, `time`, `effort`  `NA`: the sheet": true: read against the log and the code
125. records.md, "`taxon`  the one species": true: read against the log and the code
126. records.md, "`detected`  the PCR result, 0 or 1;": true: read against the log and the code
127. records.md, "`site`  the station": true: read against the log and the code
128. records.md, "`visit`  the date, which is the water": true: read against the log and the code
129. records.md, "`replicate`  the PCR, A to C": true: read against the log and the code
130. records.md, "`start`, `end`  the date, both": true: read against the log and the code
131. records.md, "`taxon`  the species": true: read against the log and the code
132. records.md, "`detected`  the PCR result; a species not": true: read against the log and the code
133. NEWS, "* New `pk_records_pcr_long()` and `pk_records_pcr_wide()` read eDNA results into": true: random surveys against brute force and tests
134. NEWS, "Both read a CSV or an Excel workbook (with": true: random surveys against brute force and tests
135. NEWS, "A PCR run for no species has no row,": true: random surveys against brute force and tests
136. vignette, "Other surveys come with their visits made.": true: read, and the history tests
137. vignette, "An electrofishing visit's passes, or the PCR replicates run": true: read, and the history tests
138. vignette, "`visit = "replicate"` puts them in the columns, with": true: read, and the history tests
139. vignette, "A survey with both levels of repeats, several water": true: read, and the history tests
140. vignette, "Each site's visits are numbered from 1 there, and": true: read, and the history tests
141. vignette, "- It reads three sources so far.": true: read against the exports; the readers write the `NA` rows for the species a file names
142. vignette, "`pk_records_fdis()` reads electrofishing passes from the files the knowledge": true: read against the exports; the readers write the `NA` rows for the species a file names
143. vignette, "`pk_records_wi()` reads a camera-trap project's Wildlife Insights download.": true: read against the exports; the readers write the `NA` rows for the species a file names
144. vignette, "And eDNA results, as a CSV or a workbook,": true: read against the exports; the readers write the `NA` rows for the species a file names
145. vignette, "For anything else the table is the starting point.": true: read against the exports; the readers write the `NA` rows for the species a file names
146. vignette, "- It does not know whether a site's visits": true: read against the exports; the readers write the `NA` rows for the species a file names
147. vignette, "A multi-scale or an occupancy fit takes them to": true: read against the exports; the readers write the `NA` rows for the species a file names
148. vignette, "A station sampled for eDNA on dates months apart,": true: read against the exports; the readers write the `NA` rows for the species a file names
149. vignette, "- It does not guess a zero.": true: read against the exports; the readers write the `NA` rows for the species a file names
150. vignette, "A unit in the table was surveyed, and a": true: read against the exports; the readers write the `NA` rows for the species a file names
151. vignette, "Where a survey could not have recorded a species": true: read against the exports; the readers write the `NA` rows for the species a file names
152. vignette, "The readers write it; whoever builds the table by": true: read against the exports; the readers write the `NA` rows for the species a file names
153. CLAUDE, "`pk_records_pcr_long()` and `pk_records_pcr_wide()` (peek#27) read PCR results, one reader": true: `pcr_table()` run as a later reader would, with a column of its own and no `row`
154. comment, "The table from a data frame with a row": true: read, and the same run
155. comment, "`survey`, `site`, `visit`, `replicate`, `start`, `taxon` and `detected`, which": true: read, and the same run
156. comment, "Any reader of PCR results ends here.": true: read, and the same run
157. comment, "Those rows are left out, so a PCR run": true: read, and the same run
158. comment, "A site left with no PCR is said.": true: read, and the same run
159. comment, "`what` is the file, or the sheet, as a": true: read, and the same run
160. comment, "a species with no PCR run anywhere is still": true: mutation row `pcr-dead-species`
161. comment, "The detection-record table from a row for each PCR": true: random surveys against brute force, and the extra column kept, missing on the row added
162. comment, "Each PCR gets a row for each of `taxa`": true: random surveys against brute force, and the extra column kept, missing on the row added
163. comment, "Columns beyond the table's are kept, and are missing": true: random surveys against brute force, and the extra column kept, missing on the row added
164. comment, "Rows are by PCR, in the order each first": true: random surveys against brute force, and the extra column kept, missing on the row added
165. comment, "The samples in which a species has a row": true
166. comment, "`unit` and `taxon` are each row's.": true
167. comment, "A sample as a message names it.": true
168. comment, "A replicate's label stands for one PCR, or each": true
169. comment, "Where the file gives two species of a sample": **its second clause is false: finding 2**
170. comment, "Asked of the species that have a result in": true: random surveys against brute force
171. comment, "And asked of every row the file lists for": true: random surveys against brute force
172. comment, "A sheet with a column for each PCR lists": true: random surveys against brute force
173. comment, "a pair of species of one sample with no": true
174. comment, "Say how many samples a species was run in": true

### (d) Mutation rows

The unmutated copy: 24 tests, none red, none skipped. Each row was planted in a fresh copy, its edit found exactly once, the file parsed, and its tests run.

175. `pcr-sheet-unsaid`: red, 1 named test
176. `pcr-long-result-many`: red, 1 named test
177. `pcr-species-name`: red, 4 named tests
178. `pcr-not-assayed`: red, 7 named tests
179. `pcr-wells-apart-all`: red, 1 named test
180. `pcr-none-run`: red, 2 named tests
181. `pcr-dead-species`: red, 1 named test
182. `pcr-na-untrimmed`: red, 1 named test
183. `pcr-date-loose`: red, 1 named test
184. `pcr-species-both`: red, 2 named tests
185. `pcr-column-absent`: red, 3 named tests
186. `pcr-sheet-absent`: red, 1 named test
187. `pcr-cell-number`: red, 3 named tests
188. `pcr-workbook-error`: red, 1 named test
189. `pcr-csv-whose`: red, 1 named test
190. `pcr-wide-label`: red, 5 named tests
191. `pcr-apart-not-run`: red, 1 named test
192. `pcr-column-empty`: red, 2 named tests
193. `pcr-cell-decimal`: red, 1 named test
194. `pcr-unit-pasted`: red, 1 named test
195. `pcr-not-assayed-copied`: red, 7 named tests
196. `pcr-wells-part-silent`: red, 3 named tests
197. `pcr-no-rows`: red, 1 named test
198. `pcr-result-any`: red, 4 named tests
199. `pcr-untrimmed`: red, 3 named tests
200. `pcr-two-dates`: red, 1 named test
201. `pcr-species-empty`: red, 1 named test
202. `pcr-sheet-csv`: red, 1 named test
203. `pcr-sheet-repeats`: red, 1 named test
204. `pcr-cell-date`: red, 3 named tests
205. `pcr-extension-case`: red, 1 named test
206. `pcr-wide-flatten`: red, 5 named tests
207. `pcr-apart-run`: red, 1 named test
208. `pcr-row-place`: red, 1 named test
209. `pcr-header-blank`: red, 1 named test
210. `pcr-blank-row`: red, 10 named tests
211. `pcr-wells-apart`: red, 1 named test
212. `pcr-site-lost-silent`: red, 2 named tests
213. `pcr-empty-row`: red, 3 named tests
214. `pcr-na-codes`: red, 9 named tests
215. `pcr-id-missing`: red, 2 named tests
216. `pcr-once`: red, 3 named tests
217. `pcr-result-as-id`: red, 2 named tests
218. `pcr-sheet-first`: red, 1 named test
219. `pcr-cell-column-type`: red, 3 named tests
220. `pcr-readxl`: red, 1 named test
221. `pcr-row-order`: red, 4 named tests
222. `pcr-wide-twice`: red, 1 named test
