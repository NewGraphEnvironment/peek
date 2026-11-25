# Code-check round 3: peek#25, `pk_records_wi()`

Branch `25-read-wildlife-insights-bundles-into-dete` at 5f136d4, against origin/main d13a138.
Probes were run from scratch scripts under the session scratchpad with `pkgload::load_all()` of the
checkout; nothing in the repo was edited except this file.

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check-r.md, by heading, 13 read: "A `data-raw/` script must load the source tree, not the
  installed package"; "`$` on a list partial-matches..."; "`nzchar(NA)` is TRUE..."; "`paste()` with a
  zero-length argument..."; "`identical()` on two reader results..."; "CSV whitespace: `trim_ws` and
  `strip.white`..."; "`sort()` and `order()` collate by `LC_COLLATE`..." (including its `enc2utf8()`
  under C paragraph); "`tryCatch(warning = )` DISCARDS the value..."; "Do not abort inside a handler for a
  warning raised from C++..."; "`match()` treats NA as a matchable VALUE..."; "`read.delim()` quotes by
  default, so a `"` in a field silently swallows rows"; "`tryCatch()` nests its handlers...";
  "`ifelse()` with an all-NA test..." (matched by the extractor's pattern list, read). The rest of the
  file's headings (about 130) were not read: none names a tool or shape this diff uses beyond these.
- code-check-shell.md and code-check-spatial.md: 0 headings read; the diff has no shell or spatial code.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen), table rows and evidence
  blocks skipped; no heading under the other sections read.

## Mechanism

Every round so far has found one assumption: **that a CSV value, or a CSV read, has one
representation of "missing" or "malformed", so a guard can test for that representation instead of
the property.** Round 1: "missing" was only the empty field (a field of spaces, an empty `fuzzed`, a
padded line). Round 2: "malformed" was only an *error* from read.csv, then only the warnings other than
one whose *text* was taken as harmless; `as.integer()` stood for "is 0 or 1".

What is still open is the same assumption in three places:

1. **`wi_csv_read()` still decides "the file read cleanly" from what read.csv *said*:** whether it
   raised a condition, and the English words of the one warning it lets through. Both stand in for the
   property (every line of the file is accounted for as a record). The words change with R's language,
   the warning is the *same* one a stray quote raises, and a balanced pair of stray quotes raises
   nothing at all.
2. **The fixes are read by a second reader without that guard** (`wi_fixes_read()`, and again in the
   comparison script): round 2's fix was made in one of two callers.
3. **"Missing" is still written two ways after the reading:** a fix's empty `to` is `""` where the
   bundle's empty field is `NA`, and the image key accepts a non-empty text that means nothing (spaces).

## Enumeration (place, handled? by what)

Every value read from text and then coerced, trimmed, compared or used as a key, and every guard that
decides on a representation.

| # | place | handled? | by what / why not |
|---|---|---|---|
| 1 | `wi_csv_read()` R/records-wi.R:118-123, the muffle keyed on the text "incomplete final line" | **no** | the text is translated: under `LANGUAGE=de` an unended file stops (F1) |
| 2 | same muffle, an unended file with a stray quote in its first lines | **no** | the stray quote's only warning is the muffled one; rows lost silently (F2) |
| 3 | `wi_csv_read()` R/records-wi.R:112-126, "read cleanly" = no condition raised | **no** | a balanced pair of stray quotes raises nothing; rows between lost (F3) |
| 4 | `wi_csv_read()` `na.strings = ""` | yes | empty is `NA`; literal "NA" kept as text on purpose (mutation row `wi-csv-literal-na`) |
| 5 | `wi_csv_read()` last-byte test (`size > 1` seek) | yes | a property of the bytes; empty file stops in read.csv |
| 6 | `wi_images_files()` `as.integer(sub(...))` of the split number | yes | `images_01` beside `images_1`, overflow to `NA`: all stop on the sequence test |
| 7 | `wi_images_read()` header lines compared as text | yes | conservative: a quoting-only difference stops, never passes |
| 8 | `deployment_id` as key (deployments, images, fixes), untrimmed | yes | two `NA` ids stop as repeated; one `NA` id stops in `pk_records_check()` (no `visit`), so `match(NA, NA)` joining images to it never reaches a table; a padded id in images is an orphan, counted |
| 9 | `placename` trimmed, padded count R/records-wi.R:243-244 | yes | `wi_trim()` (round 1) |
| 10 | `fuzzed` R/records-wi.R:245, `wi_flag()` `tolower` | yes | anything but true/false (spaces, "NA", 0/1) stops |
| 11 | label columns trimmed R/records-wi.R:246-249 | yes | `wi_trim()`; padded counted |
| 12 | genus initial strip R/records-wi.R:252-253 | yes | on trimmed text |
| 13 | `timestamp` `wi_time()` | yes | whole-field regex; spaces / "NA" stop; empty dropped and counted |
| 14 | `number_of_objects` `wi_num()` (`as.numeric`) | yes | non-finite and unparsable stop; `as.numeric` accepts surrounding spaces, which gives the right value; negative stops in `pk_records_check()` |
| 15 | `class` check R/records-wi.R:256-260 | yes | after trim; regex plus the blank codes |
| 16 | `wi_taxon_id` untrimmed, `labels_new` R/records-wi.R:263-265 | yes | unknown is reported, not read differently; radix sort on text read as UTF-8 |
| 17 | `is_blank` R/records-wi.R:207-221 | yes | exact "0"/"1" before `as.integer()` (round 2) |
| 18 | blank rule, `common_name %in% wi_blank_labels` | yes | trimmed first; Wildlife Insights' fixed vocabulary; cross-checked where `is_blank` is filled |
| 19 | image key `image_id` / `filename` R/pk_records_wi.R:444-445 | **no** | an id or file of spaces is not `NA`, so every such picture in one second is one image: counts summed, not maxed (F4) |
| 20 | taxon `paste(genus, species)` R/pk_records_wi.R:388 | yes | both trimmed, `NA` from empty or spaces |
| 21 | `wi_fixes_read()` CSV read R/records-wi.R:285-286 | **no** | base `read.csv()` with no warning guard: a stray quote in `reason` loses fixes silently or with a warning only (F5) |
| 22 | `wi_fixes_read()` `NA` to `""`, `enc2utf8()` | yes | one representation inside the fixes; UTF-8 for the radix sort (round 2) |
| 23 | `reason` `nzchar(trimws())` | yes | after `NA` was folded to `""`, so `nzchar(NA)` cannot pass |
| 24 | `field` exact set, duplicate key `paste(id, field)` | yes | a field never holds a space, so the paste is unambiguous |
| 25 | `wi_fixes_apply()` `from` against `now` with `NA` as `""` | yes | both sides one representation |
| 26 | `drop` with `nzchar(from/to)` | yes | spaces count as filled, so stop |
| 27 | `wi_fixes_apply()` `to` written as given R/records-wi.R:331-332 | **no** | `""` is written where the bundle writes `NA`: a coordinate cannot be cleared (refused as not parsing), and `feature_type` comes back `""` (F6). `placename` is handled (re-trimmed at :335); start/end stop, rightly, though as "does not parse" |
| 28 | `wi_deployments_type()` lon/lat, start/end, midnight | yes | `wi_num`, `wi_time`, missing start/end stop; midnight read from the parsed time |
| 29 | checks: `fuzzed %in% TRUE/FALSE`, coordinate key `format(digits = 15)` | yes | on parsed values |
| 30 | checks: `dec()` and `wi_dms_res()` on the coordinate text | partly | text as written, so a trailing space counts as a decimal; only `coord_decimals` / `coord_dms` (info and found rows) move. Not reported |
| 31 | checks: `table()` / `tapply()` results indexed by place name | yes | exact names; `NA` places excluded |
| 32 | checks: `camera_id`, `model` untrimmed | partly | a value of spaces counts as a camera or a model, in checks rows only. Not reported |
| 33 | checks: `identified_by %in% ...`, `species %in% "sapiens"` | yes | trimmed first |
| 34 | `pk_records_wi()` site and clash R/pk_records_wi.R:369-376 | yes | |
| 35 | second key `format(t, scientific = FALSE)` | yes | whole seconds print in full (measured: "1600000001") |
| 36 | `per_second[second[first]]` | yes | `[` by name on an atomic vector is exact |
| 37 | compare script: fixes CSV read data-raw/records_wi_compare.R:50-51 | **no** | default `fill = TRUE`, no warning guard, and `fixes$dataset` absent gives zero fixes with no word (F7) |
| 38 | compare script: report tables through `wi_csv_read()` :60-61 | inherits 1-3 | accepted: reading is not the logic compared |
| 39 | compare script: trim and blank labels written independently :112-116 | yes | round 2 |
| 40 | compare script: `ci$is_blank == "1"` with an empty `is_blank` | yes | `NA` reaches `miss()`'s `if`, which errors: loud |
| 41 | compare script: dates `tapply(min/max)` on text | yes | a format difference is counted unexplained and the script errors |

Observed and not reported: under `LC_ALL=C`, `read.csv(encoding = "UTF-8")` itself returns a
non-ASCII name as the text `Caf<c3><a9>`, for the bundle and the fixes alike, so names are escaped but
stay distinct and fixes still match.

## Findings

- **[severity: bug]** R/records-wi.R:118-123 — The muffle matches the warning's English text, and R
  translates it. Under a German or French R session (`LANGUAGE=de`), a bundle table with no final
  newline stops the read: measured, the example bundle with `projects.csv`'s last byte removed reads 531
  rows in English and stops with "The bundle's projects.csv could not be read: unvollständige letzte
  Zeile von readTableHeader ... gefunden" in German. The code's own comment says the bundles' small
  tables end without a newline, so every real bundle fails to read for a user whose R speaks another
  language. The fixture's files all end in a newline, so no test sees it.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: bug]** R/records-wi.R:118-123 — Where the file *is* unended, the muffle also swallows the
  stray-quote case round 2 meant to stop: a stray quote in one of the first few data rows raises only
  "incomplete final line", which is muffled because the last byte is not a newline. Measured with
  `wi_csv_read()`: a 41-line unended file with `5" lens` in data row 1 returns 38 of 40 rows, in row 3
  returns 36 of 40, with no warning or error. A 4-line unended file with the quote in row 1 returns 1 of
  3. Round 2's test (test-pk_records_wi.R:574-588) uses a file that ends in a newline, so it cannot
  reach this. `deployments.csv` is one of the tables the comment says ends unended: a lost deployment
  takes its effort out of the table and its pictures into `rec_orphan`. One remedy closes this and the
  finding above: when the last byte is not a newline, append one to the bytes before parsing
  (`read.csv(text = ...)` or a `rawConnection()`), so no warning is ever expected and every warning
  stops, with no message matched.
  - **Rule:** code-check-r.md "`tryCatch(warning = )` DISCARDS the value the expression produced"
- **[severity: bug]** R/records-wi.R:112-126 — "No condition was raised" is not "every line was read":
  two stray quotes on different lines pair into one quoted field and swallow every row between them
  with no warning, in quoted and unquoted files alike. Measured: a 5-row file with `5" lens` in row 2 and
  `10" lens` in row 4 reads as 3 rows, row 2's `b` holding `5 lens,q\n3,y,r\n4,10 lens`. In images.csv
  those pictures vanish uncounted; in deployments.csv the deployments between vanish. The check that
  would catch it is on the text, not on read.csv's messages: the bundles quote every non-empty field (see
  inst/extdata/wi_example), so a `"` that is neither at a field's edge nor doubled is a malformed file.
  - **Rule:** code-check-r.md "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"
- **[severity: bug]** R/records-wi.R:285-286 — `wi_fixes_read()` reads a fixes CSV with base
  `read.csv()` and none of `wi_csv_read()`'s guard, so round 2's fix landed in one of the two readers. A
  `reason` holding an inch mark is the likely case in a hand-written fixes file. Measured: with `moved 5"
  north` in the first fix's reason, `wi_fixes_read()` returns **0** fixes and only a warning; with a second
  stray quote three lines down it returns 1 of 3 fixes, the other two folded into the first one's
  reason, and no warning. A lost `drop` or date fix gives a wrong table, which is the one thing the read
  stops for.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"
- **[severity: fragile]** R/pk_records_wi.R:444-445 — The image key treats only `NA` as "no id", but
  `wi_csv_read()` turns only the empty field into `NA`: an `image_id` (or `filename`) of spaces, or the
  literal text "NA" the reader keeps on purpose, is one id shared by every such picture. Measured through
  `wi_second_merge()`: three pictures in one second with counts 2, 3 and 1 give 3 (the max, as the owner
  decided) with empty ids, and 5 when two ids are `" "` (summed as one image). This is round 1's "spaces
  are a name" one column over; `image_id` and `filename` are not among `wi_label_columns`, so they are not
  trimmed.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"
- **[severity: fragile]** R/records-wi.R:331-332 — A fix's empty `to` is written into the deployment as
  `""`, where the bundle's empty field is `NA` (the fixes fold `NA` to `""` at :295-299). Measured on the
  example bundle: a fix setting `P01_a`'s longitude to `""` (a wrong coordinate, the right one unknown)
  stops with "`fixes` longitude: 1 values do not parse, for example ''", although the reader takes a
  bundle's missing coordinate and reports it (`coord_missing`); a fix setting `feature_type` to `""`
  returns `""` in `attr(x, "deployments")$feature_type`, a level distinct from `NA` for anyone grouping
  by it. `placename` alone is folded back (:335). Folding `""` to `NA` at :332 for every field, as :335
  does for one, closes it.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** data-raw/records_wi_compare.R:50-51 — The comparison reads the fixes with
  `read.csv()`'s default `fill = TRUE` and no warning guard, then hands `pk_records_wi()` a data frame, which
  bypasses `wi_fixes_read()`'s `fill = FALSE`. A line cut short is padded, and if `dataset` is the column
  lost, that fix is filtered out at :51 without a word. A stray quote loses fixes as in the finding above.
  And a fixes CSV with no `dataset` column gives `NULL == dataset`, `logical(0)`, so zero fixes with only
  "fixes given: 0" to show it. The script's header says it "stops ... on an input it cannot read". These
  are the inputs to the logged evidence that will be rerun after this round.
  - **Rule:** code-check-r.md "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"
