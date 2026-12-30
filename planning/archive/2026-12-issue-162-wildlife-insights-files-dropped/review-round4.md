# Review round 4, enumeration: the branch's diff (#162)

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 24 of 142 headings read, 118 not read. Their evidence blocks were left out of my print, and lines
  over 700 characters were cut there. Read: "Read-back shape must match write-back shape"; "Moving prose into a code
  chunk hides it from tools that scan the document"; "Tests that silently do not run"; "A duplicate knitr chunk label
  fails the build, and reading the diff will not find it"; "Base name shadowing in formal args"; "Cross-function
  consistency for label/string normalization"; "`$` on a list partial-matches, so a longer sibling key answers for a
  missing one"; "A database driver's value is not a base R type — and it fails twice"; "as.POSIXct on a Date pins UTC
  midnight; on a character it uses the machine zone"; "as.POSIXct on character infers ONE format for the whole vector";
  "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE,
  not zero"; "`identical()` on two reader results tests the reader, not the file"; "Under `R CMD check`, tests run from a
  temp dir against the INSTALLED package"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name
  suggests"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()` treats
  NA as a matchable VALUE, so two unknowns join to each other"; "`expect_false(identical(x, y))` cannot fail when the two
  are different types"; "`data.frame()` recycles a scalar against a zero-length column"; "Long non-ASCII text makes base R
  extraction crawl"; "`c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number"; "`read.delim()`
  quotes by default, so a `"` in a field silently swallows rows"; "`ifelse()` with an all-NA test returns a logical
  vector, whatever `yes` and `no` are"; "`sub()` takes one replacement, not one per element".
- `code-check-shell.md`: none of 79 headings read; the diff holds no shell.
- `code-check-spatial.md`: none of 103 headings read; the diff holds no spatial code.
- `code-check.md`: 18 of 39 headings read, 21 not read. Read: the prose of the 14 under "Mechanisms"; "Documentation
  Staleness"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; "An assertion that
  matches an interpolated value cannot see the claim around it"; "A pluralisation marker takes the quantity of whatever
  was substituted last" (its opening part).

index, diff and changed files read from file (the index by its headings; the changed files from the working copy, at the
branch's head with no local change, the test file by its added lines and helpers)

## Findings

Three, all wrong sentences or messages. No wrong table, no lost picture and no silent change of a value was found.

- **[severity: fragile]** R/records-wi.R:368 (message at :370) — the refusal "`fixes` names files by numbers" fires on
  every column that is not text, so it is false where no number is there. The ordinary case is a forgotten end. A CSV
  whose one fix is `d1,drop_files,,10.JPG,r`, read by `read.csv()`, `readr::read_csv()` or `data.table::fread()`, has an
  empty `from` column, which each reader returns as logical `NA`. The read then says that files are named by numbers and
  to read the CSV as text. By its path, or with `colClasses = "character"`, the same file gets the true message, "d1
  drop_files needs both a from and a to". The same happens with `to` or both left empty, and with columns of class Date,
  POSIXct or list, or logical (a file called `T`). Following the remedy does reach the true message, so this costs one
  wrong turn and no data. This hits round 3's replacement in `wi_fixes_read()`. Either let a column that is all `NA`
  through to the refusal at :475, or word the message by what is tested (`from` and `to` must be text).
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** NEWS.md:10 — the bullet says the check "counts the pairs of deployments that hold a picture of
  one file name at one second". Pictures on a whole minute are not counted, and NEWS is the only place that defines the
  check without saying so: the help, the article, `research/records.md`, the check's label and the comment above
  `wi_shared_pairs()` all do. Probe: the test file's `filed()` bundle with its times put on `:00` holds five such pictures
  in two deployments, and the check reads `none`, `pass`, 0. By NEWS's definition the season survey has 457 pairs, and
  the check gives 1 (`findings.md`). This is the bullet round 1 changed. Add "off the whole minute", or words like it.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** data-raw/recovery_mutate.R:7481 and :7492 — the rows `wi-files-lacks` ("a run that ends at no
  picture of the deployment let through") and `wi-files-no-order` ("two names with no order between them let through")
  say what their mutants do not do. With either edit made, the read still stops, with R's own "missing value where
  TRUE/FALSE needed", since the end then has no place in the order. `wi-files-empty` and `wi-files-dropped` are worded
  for exactly this ("let through to an unclear stop"), and `research/lessons.md` records the same mistake from #121. The
  rows still test what they should. The text goes into the logged run, so correct it before that run.
  - **Rule:** none

## Enumeration

### Set A: a value of a fixes table reaching the code (6,160 members by script, and 96 whole reads)

4 containers (data frame, tibble, grouped tibble, data.table) x 7 columns (`deployment_id`, `field`, `from`, `to`,
`reason`, `window_from`, `window_to`) x 10 fields x 22 values of 10 classes (character, factor, integer, double, integer64,
logical, Date, POSIXct, list, each with its `NA` where it has one; names with zeros, of 17 digits, not ASCII, Latin-1).
Each went through `wi_fixes_read()` on the branch and through `main`'s.

- The four containers gave the same result for every member.
- The nine older fields: no member differs from `main`.
- `drop_files`, 154 members a container: 47 kept as given, 89 stopped, 18 changed.

| column | kept | stopped | changed | verdict |
|---|---:|---:|---:|---|
| `from`, `to` (each) | 5 | 16 | 1 | character, factor and `NA` text kept. 8 of the 16 stops are true (integer, double, integer64, a list of a number), and 8 are false (`NA` of 3 classes, `TRUE`, Date, 2 POSIXct, a list of text): the first finding. Changed: a factor the caller made from a number, whose label is already `1e+05`; the label is what was given, so no defect |
| `deployment_id` | 14 | 0 | 8 | a number, `TRUE`, a midnight, a list of a number, or a factor made from a number is written another way; the same on `main`, listed and not a finding |
| `field` | 3 | 18 | 0 | true: the column names no field |
| `reason` | 9 | 5 | 8 | the 8 are not used by the read; the 5 stops are true (empty) |
| `window_from`, `window_to` (each) | 5 | 17 | 0 | true: only a `timestamp` fix takes a window |

Whole reads: 12 fixes files, each through 8 readers (by path; `read.csv()` plain, as text and with
`stringsAsFactors = TRUE`; `readr` and `fread()`, plain and as text). By path the text always arrived as written. A column
of digits beside a text value of another fix is read as text and keeps its zeros. No reader gave the code another name
silently but one: `readr` and `fread()` trim a name that ends in a space, so `9.JPG ` arrives as `9.JPG`, and where a
deployment has both, the other is left out. The space is gone before peek sees the table, so it is not this branch's.

### Set B: the sentences the diff wrote or changed (194), and copies elsewhere

| place | count | verdict |
|---|---:|---|
| help, `R/pk_records_wi.R` (`man/` is what roxygen2 writes from it, byte for byte) | 20 | hold. "What is dropped" 1, the checks 4, the field list and `read_fixes` 2, a run and what stays 7, refusals and remedies 3, order and counts 3. The five checks named as counting the files as read are, with `read_fixes_files`, exactly those that differed on a bundle whose run holds a padded label, an epithet with its initial and a new label |
| `NEWS.md` | 4 | 3 hold; the whole minute is the second finding. "Names the first five" holds: 10 pairs counted, 5 named |
| article, prose, a chunk's comment and the fix's `reason` | 14 | hold; all the article's code was run and every `stopifnot()` passed (58 pictures, one pair) |
| `research/records.md` | 11 | hold, against `findings.md` or the code; the two surveys were not read |
| comments of `R/` | 22 | hold, one loosely: "past 16 digits it is another file's name" is so for most such names, not all (`...124` survives), and starts at 9007199254740992, which has 16 digits. Such a value is refused either way, so it is not a finding |
| check labels and values, `R/records-wi-checks.R` | 2 | hold |
| new error messages | 10 | 9 hold; the numbers message is the first finding (Set C) |
| test file: 17 names, 49 comments and headings | 66 | hold, against the made-up bundle printed out; `named()`'s comment is right. The test comment on 16 digits is loose in the same way as the code's |
| `data-raw/recovery_mutate.R`: 44 `what` texts, 1 header sentence | 45 | 43 hold; two are the third finding. The 10 refusal rows were run as mutants, the other 34 read |

Copies elsewhere: `README.md`, `CLAUDE.md`, `DESCRIPTION`, `_pkgdown.yml`, the other articles, `research/`, `data-raw/` and
`inst/` were searched for the fixes, the two checks and pictures filed twice. The only other mentions are
`research/records.md` on a reset clock and its "`attr(x, "dropped")` lists every row dropped", which is about pictures
outside their deployment and holds there.

### Set C: the refusals a `drop_files` fix can meet (18)

Each was triggered. "Followed" means the remedy was carried out and the read run again.

| # | refusal | message true | remedy |
|---:|---|---|---|
| 1 | `fixes` is not one string | yes | none given |
| 2 | names no file | yes | none given |
| 3 | not a data frame, a path or `NULL` | yes | stated by the message |
| 4 | a column missing | yes | stated by the message |
| 5 | names files by numbers | **no, where the column is empty or not a number** | followed: the path and `colClasses` both work |
| 6 | no reason | yes | stated by the message |
| 7 | a field the reader cannot fix (`drop_files ` with a space) | yes | none given |
| 8 | a window | yes | followed: an emptied window is read |
| 9 | a deployment the bundle lacks, one with pictures but no row included | yes | none given |
| 10 | the deployment is dropped too | yes | followed: the drop alone is read |
| 11 | an empty end | yes | stated by the message |
| 12 | no picture with that file name | yes; for the text `NA`, by the rule that it is no name | none given |
| 13 | no order between the names | yes | stated by the message |
| 14 | the run is backwards | yes, by the order of the numbers, for `IMG_9998` to `IMG_0002` too | none given; two runs, one each side of the restart, are read |
| 15 | a name at two times | yes, with 2 and with 3 times | none, and it says so |
| 16 | the times go back | yes; it names the right picture across one with no time | followed: works for a reset clock, for restarted names, and for two steps when followed twice |
| 17 | two runs share a picture | yes, for one fix given twice too | none given |
| 18 | every picture is left out | yes | followed: `drop` alone is read, and `drop` beside the run meets number 10 |

`wi_fixes_read()`'s "changes one field of one deployment twice" cannot be met by this field. A `timestamp` fix that names a
picture of the run is refused by `wi_shift_apply()` with "has no picture timed", which is true of what is left; the help
says so.

## What was run

- `test-pk_records_wi.R` on a copy: 102 tests, none failed, none skipped. The whole suite was not run.
- The article's code, on a copy; the page was not rendered.
- The lines the diff adds were searched for home paths and remote-access words: none found. Host names and private
  repository names were not searched for.
