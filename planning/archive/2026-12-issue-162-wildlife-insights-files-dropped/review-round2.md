# Review round 2: the branch's diff (#162)

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 25 of 142 headings read, 117 not read; a few very long lines of the two `as.POSIXct` sections and
  of "`nzchar(NA)` is TRUE" were cut short in my print. Read: "Read-back shape must match write-back shape";
  "Moving prose into a code chunk hides it from tools that scan the document"; "Tests that silently do not run";
  "A `skip_if_not()` skips only its own `test_that()` block"; "A duplicate knitr chunk label fails the build, and
  reading the diff will not find it"; "Cross-function consistency for label/string normalization"; "`$` on a list
  partial-matches, so a longer sibling key answers for a missing one"; "as.POSIXct on a Date pins UTC midnight; on
  a character it uses the machine zone"; "as.POSIXct on character infers ONE format for the whole vector";
  "Inserting a helper between a roxygen block and its function rebinds `@export`"; "`nzchar(NA)` is TRUE — non-empty
  checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`strsplit()` drops
  a trailing empty field, so a trailing separator vanishes"; "`identical()` on two reader results tests the reader,
  not the file"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "CSV whitespace:
  `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by `LC_COLLATE`, so
  a canonical form is locale-dependent"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each
  other"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks"; "`data.frame()` recycles a scalar against a
  zero-length column"; "`c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number";
  "`expect_message(regexp = "...$")` never matches, because `message()` appends `"\n"`"; "`ifelse()` with an all-NA test
  returns a logical vector, whatever `yes` and `no` are"; "`sub()` takes one replacement, not one per element".
- `code-check-shell.md`: none of 79 headings read; the diff holds no shell.
- `code-check-spatial.md`: none of 103 headings read; the diff holds no spatial code.
- `code-check.md`: 18 of 39 headings read, 21 not read. Read: the prose of the 14 under "Mechanisms"; "Do not edit
  files a long test run is reading"; "Documentation Staleness"; "An ordered dispatch makes severity ordering
  load-bearing, and nothing enforces it"; "An assertion that matches an interpolated value cannot see the claim
  around it". Of "A pluralisation marker takes the quantity of whatever was substituted last", the opening only.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/records-wi.R:370 (the message at :470) — a run whose ends are names of digits alone,
  given as numbers in a data frame, is refused though both pictures are there, and the message names a file the
  caller never wrote. `wi_fixes_read()` turns `from` and `to` into text with `as.character()`, which writes a double
  such as 100000 as `1e+05` (also 200000, 1000000 and 12000000). Probe: d1 holds `99999` to `100003`;
  `from = 100000, to = 100002` stops with "d1 has no picture with the file name '1e+05'", while the same two as text,
  or as `100000L` and `100002L`, are read. The line is older than the branch, but until now a number there could only
  be a coordinate. `findings.md` counts 971,393 real names of digits alone. It is narrow, round numbers only, and it
  stops the read: no wrong table comes of it.
  - **Rule:** none
- **[severity: fragile]** tests/testthat/test-pk_records_wi.R:1361 — the comment above `named()` says that "d1's
  pictures up to the model failure" are seven seconds past the minute. In the order the same comment numbers them,
  0001 (the person, images row 8) comes before the model failure (0006), and it stays at `07:30:00`: the code moves
  images rows 1 to 6, which are 0002 to 0006. So 0001 is on a whole minute and the check of shared pictures does not
  see it, which someone who adds it to a filed run would not expect. Say 0002 to 0006. A wrong comment only: no
  test rests on it.
  - **Rule:** code-check.md "Documentation Staleness"

No defect was found in the help, the article, `NEWS.md`, `research/records.md` or the mutation rows. The `NEWS.md`
bullet on `time_shared_pictures`, which round 1 changed, now agrees with the code.

## What was run

- The 43 mutation rows for #162 and four older `wi-` rows that this branch changed or whose code it moved, each on
  a copy, against `test-pk_records_wi.R` alone: every source string stands once in its file, and every row turned at
  least one test red. This is not the script's own run, and the other `wi-` rows were not run.
  `wi-shared-before-fixes` puts the images as read back under every check, not the shared pictures' alone, so four
  of its nine red tests are the clock's; the test of shared pictures is among the nine.
- `test-pk_records_wi.R` unmutated: 101 tests, none failed, none skipped. The whole suite was not run.
- By hand, on made-up bundles: names that start again (`IMG_9998` to `IMG_0002` is refused as backwards, and the two
  runs either side of the step are read); a name with a timed row and an untimed one (one picture, two rows, both
  gone); names of one number and other zeros; a name with a space after it; fixes given as factors; a run and a clock's
  fix on one deployment (2 pictures left out, the 3 left moved, `read_fixes` 0).
- The article's section on pictures filed twice, its code run apart from the page: 58 pictures in 58 rows, 11 of
  them blank, none on a whole minute; the check names one pair with 58 pictures; `P02_a`'s detections go from 166 to
  134; the checks of the fixed read differ from the first read's only in `read_rows`, `read_is_blank_filled` and
  `read_fixes_files`. The page itself was not rendered.
- `man/pk_records_wi.Rd` is what roxygen2 writes from the source.
- The counts for #162 in `research/records.md` agree with `findings.md`; the two surveys were not read. The sentences
  cut or shortened there were read against the old ones, and none now says something the old one did not.
- The lines the diff adds were searched for home paths, and for a short list of host and remote-access words: none
  found. Private repository names were not searched for.
