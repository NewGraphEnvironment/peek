## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), "An assertion that matches an interpolated value cannot see the claim around it" and "Documentation Staleness". The other H3s by their index lines only.
- code-check-r.md, by heading, 20 read: "Read-back shape must match write-back shape", "Base name shadowing in formal args", "as.POSIXct on character infers ONE format for the whole vector", "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "`paste()` with a zero-length argument returns length ONE, not zero", "`identical()` on two reader results tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`data.frame()` recycles a scalar against a zero-length column", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`chk::chk_whole_number()` passes `Inf` and near-whole doubles", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included", "Numeric routines that err at their edge, and `round()`", "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`", "Cross-function consistency for label/string normalization"; and the first 4,200 characters of "A `data-raw/` script must load the source tree, not the installed package" and "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks". The rest by their index lines only.
- code-check-shell.md and code-check-spatial.md: no section read, only their index lines (the diff adds no shell script and reads no spatial data).

index, diff and changed files read from file (for data-raw/recovery_mutate.R, its header and the rows the diff touches; for CLAUDE.md, NEWS.md, NAMESPACE, the research files, the article and the shared R files, the passages the diff touches).

## The set

333 members: the 319 of sentences.tsv, and 14 added by hand (numbers 320 to 333), all strings a user or a log's reader sees: the parts of two messages, the forms of the checks' values, and the comparison script's headings and stops. Every added line of the diff outside planning/ and the generated help page was compared with the set by script; what was left was code, the values tests expect, and those 14.

- true: 313
- false: 2 (numbers 159 and 282)
- not a claim: 18 (headings, labels, tags, two instructions)

The verdict for each, with how it was checked, is in verdicts.tsv beside this file.

**Round 4's fix holds.** "A counted hour is one in which at least one species was counted, on any date but the seven that are left out" is what the code does, and each later use of the term is right. I wrote the table, the checks' counts and the day rule from the help's sentences alone, in base R, and compared them with the package on 250 random small files: 216 tables and 34 refusals, no difference. The files had hours and whole days down, a season left with no counted hour, the seven dates and the days each side of them, a species named only on those dates, rows left out, both spellings of the odd labels, and offsets from -12 to 14, in parts of an hour too.

## Findings

- **[severity: fragile]** tests/testthat/test-pk_records_weir.R:1-2 (number 282) — "every rule of the reader has a case whose answer is written here, not computed" is false. Three rules the help states have no case. I broke each one on a copy, and the file's 13 tests still passed each time:
  - "Other columns are ignored" (R/pk_records_weir.R:10): made to refuse a file with any fifth column.
  - "any name is read" (:17): made to refuse a species that is not one of the 15 published codes. Every name in the tests is a published one.
  - "In a counted hour each species the file names has a row" (:23), for a species named only on the seven dates: the codes taken from the rows kept (`unique(kept$species)`), so that species has no row and `id_not_counted` does not name it. This is one of the cases the earlier rounds turned on.

  The code is right in all three today, so nothing a user sees is wrong. What is wrong is that the comment tells the next person these rules are guarded, and planning/active/task_plan.md ticks "A mutation row ... for each rule of the reader" on the same footing. Better fixed by three short cases (a fifth column, a name of no published code, a species on 2021-02-21 alone), each with its mutation row, than by rewording. If reworded: "pk_records_weir() on small files written by hand, most answers written here and not computed." Not inside an earlier round's fix: the comment is from the commit that added the reader.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/records_weir_compare.R:10-11 (number 159) — "The tables are the camera-trap tables the first-user repo's `andreafsky_to_wi.R` writes: a row of `images.csv` for each hour and code with a count above zero" is false on the published file. It has 14,885 hours and codes with a count above zero, and `images.csv` has 14,716 rows. The 169 missing are the ones dated 2021-02-21 to 02-27: the converter leaves those dates out too, and the comment does not say so. It matters to someone reading the log: they would take the match of 14,716 as evidence about every count in the file, when the two sides drop the same dates, and nothing independent is compared for the 169 detections the correction puts back. True wording: "a row of `images.csv` for each hour and code with a count above zero, the seven dates left out there too". It is the mechanism rounds 3 and 4 named, a sentence about the file that forgets the rows left out. Not inside an earlier round's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

## Weighed, not counted as findings

- R/pk_records_weir.R:264 and :304 (numbers 130 and 139), the check's "rows left out, dated months before their season" and "is likely meant". On another weir's file with true counts through February 2021 both would be false: with a row on 2021-02-20 the check says the rows are months before their season, and in the same line that the file's other 2021 rows begin the day before. Dropping exactly these dates is the settled decision, the help says every row with one of them is left out, and the check is marked `found` and names them, so I did not count the words.
- :64 (number 62), "`n`, a count": it is missing for `time_utc_offset`, which has nothing to count.
- :30 (number 34), "one in nine counted hours of a single day": nine hours, not one in nine. It reads rightly with the "`NA` in" before it.
- :17 (number 22), "the species as the file writes it": spaces around the name are trimmed first.
- :4 (number 11), "one survey unit per hour counted": the opening summary, exact once "Only a counted hour has rows" is read.
- :119 (number 104), the example's comment "two hours of two seasons" does not mention its row in February; the next comment, "what was left out", does.
- R/pk_records_weir.R:42 (number 44), "the local time in Alaska": the western Aleutians keep another clock; the weir does not.

## Checked, no finding

- **The code of the checks.** `weir_checks()` with one species, one season, a species counted in no hour, a season wholly down and a species only on the seven dates; `n`, the verdict and the named species and seasons are right in each. `weir_dates_said()` with one of the dates, two, all seven, and with and without other rows in 2021.
- **The refusal for no counted hour.** Four files: an hour down; the seven dates alone, with a count and without; the seven dates with a count beside a season wholly down. Each message is true.
- **The published file, in base R:** 89,280 rows, 5,784 hours on 241 dates and 116 with nothing counted, 2,520 rows on the seven dates, 168 hours there and none down, 17 species and seasons, Chinook's 9 hours, `2400-0059` first on each of 248 dates, 674,623 fish.
- **The dataset's description and dictionary:** they say what the help says they say, define all 15 codes and both odd labels, and state no clock for the hours.
- **`data-raw/records_weir_compare.R`**, run on both inputs at 651e0a7: "differences: none", as published and corrected.
- **The 47 `weir-*` mutation rows** and `records-readers-missing`: each source is found exactly once, and each `weir-*` edit, planted in memory and run on inputs of my own, changes the result in the way its `what` says. The table itself was not run.
- **On a copy:** the test file passes (13 tests, 0 failed, 0 skipped), and roxygen writes the same help page and `NAMESPACE`. The example runs and prints what its comments say.
- **Private text:** searched the added lines for home paths, host names, addresses and ports, tunnels, credentials, e-mail addresses and private repository names; none found.
