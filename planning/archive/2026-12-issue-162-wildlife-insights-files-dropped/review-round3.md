# Review round 3: the branch's diff (#162)

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 32 of 142 headings read, 110 not read. Read: "Moving prose into a code chunk hides it from
  tools that scan the document"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`,
  not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "pak Behavior"; "A duplicate knitr chunk
  label fails the build, and reading the diff will not find it"; "Base name shadowing in formal args";
  "Cross-function consistency for label/string normalization"; "`$` on a list partial-matches, so a longer sibling key
  answers for a missing one"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone";
  "as.POSIXct on character infers ONE format for the whole vector"; "`nzchar(NA)` is TRUE — non-empty checks silently
  pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`identical()` on two reader results
  tests the reader, not the file"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package";
  "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by
  `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()` treats NA as a matchable VALUE, so two unknowns
  join to each other"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`data.frame()`
  recycles a scalar against a zero-length column"; "`\<` and `\>` are word boundaries in R's default regex, not escaped
  `<` and `>`"; "Long non-ASCII text makes base R extraction crawl"; "`tempfile()` lives in the session tempdir, so a
  path printed in an error names a file R is about to delete"; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as
  bare words, which Postgres reads as column names"; "Verify a float-formatting fix in its consumer, not through
  `as.numeric()`"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared";
  "`c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number"; "`bind_rows()` of all-`NULL` is a
  0 x 0 tibble, and a typed template must take its types from the rows' source"; "`read.delim()` quotes by default, so a
  `"` in a field silently swallows rows"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and
  `no` are"; "`sub()` takes one replacement, not one per element"; "Numeric routines that err at their edge, and
  `round()`".
- `code-check-shell.md`: none of 79 headings read; the diff holds no shell.
- `code-check-spatial.md`: none of 103 headings read; the diff holds no spatial code.
- `code-check.md`: 18 of 39 headings read, 21 not read. Read: the prose of the 14 under "Mechanisms"; "Documentation
  Staleness"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; "An assertion that
  matches an interpolated value cannot see the claim around it"; "A pluralisation marker takes the quantity of whatever
  was substituted last".

index, diff and changed files read from file

## Findings

- **[severity: bug]** R/records-wi.R:372 — a file name of 17 digits that reaches `wi_fixes_read()` as a number is
  written as another name, and where the deployment has a picture of that name the wrong pictures are left out with no
  message. A double holds whole numbers only to 2^53 (16 digits), and `read.csv()` reads a column of such names as
  doubles without a warning. This hits the lines round 2 changed (`sprintf("%.0f", v[whole])`), though the rounding is
  in the double and `as.character()` gave the same wrong name, so it is not new with them. The comment there says a file
  name of digits alone may come as a number, and `wi_files_order()` is written for names of 17 digits. Probe: d1 holds
  nine names, `20200105100000120` to `...128`, and one fixes CSV names `...123` to `...125`.
  - by its path: three pictures left out, 123, 124 and 125, as asked;
  - through `read.csv()`: both ends become `...124`, one picture is left out, 123 and 125 stay as detections at a place
    they were not taken at, and `read_fixes_files` reads "1 pictures, 1 rows".
  - With `from` and `to` both `...123`, the fix leaves out 124 and keeps 123.

  Refuse a number above 2^53 in `from` or `to`, saying to give the name as text. The real surveys' names of digits alone
  have at most 8 digits (`findings.md`), so neither of them is affected.
  - **Rule:** none
- **[severity: bug]** R/records-wi.R:372 — a column of class `integer64` is now read as `0`. This one is new with round
  2's fix. `data.table::fread()` gives that class to any whole number of 2^31 or more; `is.numeric()` is TRUE for it, and
  `sprintf("%.0f", )` prints the bits as a double. Before the fix `as.character()` wrote the number correctly
  (`4123456789`). Probe: a fixes CSV read with `fread()`, one picture named `4123456789`, stops with "d1 has no picture
  with the file name '0'"; the same file by its path or by `read.csv()` is read. It reaches fields older than the branch:
  a `feature_type` fix whose `deployment_id` is `4123456789` stops with "names a deployment the bundle lacks: 0". It
  stops the read, so no wrong table comes of it, but the message names a value the caller never wrote. Limit the
  rewriting to base numbers (`is.numeric(v) && !is.object(v)`).
  - **Rule:** none
- **[severity: fragile]** R/records-wi.R:371 — a zero-padded name of digits alone cannot survive as a number, and the
  help does not say to keep the column as text. Probe: `00000412` to `00000413` in a fixes CSV is read by its path, and
  stops through `read.csv()` or `fread()` with "d1 has no picture with the file name '412'". Where the deployment holds
  both `0009` and `9`, a fix for `0009` through `read.csv()` leaves out `9` with no message; that pair is unlikely in one
  folder. The code cannot get the zeros back, so this needs a sentence, in the help or in the refusal: give file names
  as text (`colClasses = "character"`) or give the CSV's path.
  - **Rule:** none
- **[severity: fragile]** vignettes/wildlife-insights.Rmd:289 — "The check is `found` where two deployments hold a
  picture of one file name at one second, and it names the two." It names the first five pairs only
  (`utils::head(pairs$first, 5)`, R/records-wi-checks.R:177), so with more pairs than five the later ones are counted and
  not named. This is the claim round 1 corrected in `NEWS.md`, left in the article. True of the article's own example,
  which has one pair. A wrong sentence only.
  - **Rule:** code-check.md "Documentation Staleness"

No defect was found in `wi_files_drop()`, `wi_files_order()`, `wi_shared_pairs()`, the checks, the help's other
sentences, `NEWS.md` or `research/records.md`. The mutation rows and the tests were read, not run.

## The mechanisms behind the earlier findings

1. **A name taken through a number.** A file name is text, and a data frame can hand it over as a number; round 2 fixed
   one symptom (powers of ten) in the step that turns it back. The number has already lost the zeros and the digits past
   2^53, so no way of printing it is right for every name. Where it reaches:
   - `from` and `to` of a `drop_files` fix: the first three findings;
   - `deployment_id` of any fix, by the same `lapply()`: an id with leading zeros, past 2^53, or as `integer64`;
   - `from` and `to` of `longitude` and `latitude`: `-84.010` in the bundle against `-84.01` from a number stops the
     read. Older than the branch, and it stops rather than misreads;
   - `from` of `placename`, for a place named by digits with leading zeros: the same stop;
   - not the path to a CSV, which `wi_csv_read()` reads as text, nor the names of `utc_offset`, which are text;
   - the test "a file name of digits alone may be given as a number" uses 99999 and 100000 only, so it cannot reach any
     of the three.
2. **One claim written in several places and corrected in one.** What `time_shared_pictures` names is stated in
   `NEWS.md` (corrected), the help (right), the article (the last finding) and the check's own label (which makes no such
   claim). What it cannot see is stated in the help, the article and the label, and those three agree.
3. **A comment that restates which rows a helper changes.** `named()`'s comment now agrees with its code, and so do the
   comments of `filed()`, `wi_runs()`, `but_run()` and `files_left()`.

## What was run

- Fixes given by path, by `read.csv()`, by `data.table::fread()` and as text, on made-up bundles, for names of 8 digits
  with leading zeros, 10 digits and 17 digits: the results are in the findings. R 4.5.2.
- The test files and the suite were not run, the article was not rendered, and the two surveys were not read.
- The counts for #162 in `research/records.md` that `findings.md` also holds were compared: they agree.
- The lines the diff adds were searched for home paths, host names and remote-access words: none found. Private
  repository names were not searched for.
