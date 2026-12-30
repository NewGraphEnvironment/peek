# Review round 5, closing enumeration: the branch's diff (#162)

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 16 of 142 headings read, 126 not read. Evidence blocks were left out of my print and lines over 700
  characters were cut there. Read: "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not
  `failed`"; "Cross-function consistency for label/string normalization"; "A database driver's value is not a base R type —
  and it fails twice"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`nzchar(NA)` is
  TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "CSV
  whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by
  `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()` treats NA as a matchable VALUE, so two unknowns join to
  each other"; "`as.integer("NaN")` is `0`, and `as.integer(NaN)` is `NA`"; "`expect_false(identical(x, y))` cannot fail
  when the two are different types"; "`data.frame()` recycles a scalar against a zero-length column"; "`c()` dispatches on
  its first argument, so `c(NULL, <Date>)` is a plain number"; "`read.delim()` quotes by default, so a `"` in a field
  silently swallows rows"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are".
- `code-check-shell.md`: none of 79 headings read; the diff holds no shell.
- `code-check-spatial.md`: none of 103 headings read; the diff holds no spatial code.
- `code-check.md`: 17 of 39 headings read, 22 not read. Read: the prose of the 14 under "Mechanisms" (lines cut at 500
  characters, evidence blocks left out); "Documentation Staleness"; "An ordered dispatch makes severity ordering
  load-bearing, and nothing enforces it"; "An assertion that matches an interpolated value cannot see the claim around it".

index, diff and changed files read from file (the index by its headings; the diff and the changed files from the working
copy at the branch's head, with no local change)

## Clean

No issues found. One member of Set A is not a finding but is not quite as the code's comment says, and is given below it.

## Enumeration

### Set A: a value of a fixes table reaching the code (16,240 members by script, and 96 whole reads)

4 containers (data frame, tibble, grouped tibble, data.table) x 7 columns x 10 fields x 29 values x 2 (the fix alone, and
beside an `accept` row). The values are of the 10 classes, each with its all-`NA` column; also `NaN`, `Inf`, an ordered
factor, an empty text, a list of `NA`, of `NULL` and of two. Each went through `wi_fixes_read()` on the branch and on `main`.

- The four containers gave one result for every member. The nine older fields: no member differs from `main`.
- `drop_files`, 203 members for one container and one form: 85 kept as given, 98 stopped, 20 changed.

| column | kept | stopped | changed | verdict |
|---|---:|---:|---:|---|
| `from`, `to` (each) | 15 | 12 | 2 | the 12 are a value in a column that is not text (integer, double 3, integer64, logical, Date, POSIXct, list 4), and "must give `from` and `to` as text" is true of each. An all-`NA` column of any class but a list is read as empty, and meets "needs both a from and a to". Changed: a factor made from a number, whose label is already `1e+05`; and a list of `NA`, below |
| `deployment_id` | 21 | 0 | 8 | a number, a logical or a list written another way, as on `main` (accepted) |
| `field` | 3 | 26 | 0 | true: the column names no field |
| `reason` | 11 | 10 | 8 | the 8 are not used by the read; the 10 have no reason |
| `window_from`, `window_to` (each) | 10 | 19 | 0 | true: only a `timestamp` fix takes a window |

The member that does not follow the comment above the guard: a column that is a **list** of logical `NA` passes the guard,
and `as.character()` makes it the text `NA`, so the read stops with "d1 has no picture with the file name 'NA'", not at the
check of an empty end. It is not a finding: the message is true, `NA` can never be a file name here, so nothing is left out,
and none of the readers tried returns such a column (`read.csv()`, `readr`, `fread()`, `readxl` with its three column types
tried, `jsonlite`). A column of `NaN` passes too, and is looked for as `NaN`, which is what was given.

Whole reads: 12 fixes files, each through 8 readers (by path; `read.csv()` plain, as text, with factors; `readr` and
`fread()`, plain and as text). Every read either left out the right pictures or stopped with a true message; by path and as
text, always as written. Round 4's case (`d1,drop_files,,10.JPG,r`, and the same for `to` and for both) now gets the message
on an empty end by every one of four readers. Where one end is empty and the other is digits read as a number, the refusal
of a number comes first; it is true, and its remedy leads to the message on the empty end.

### Set B: the sentences round 4's commit wrote or changed (14), and the copies of what they state (18)

| sentence | verdict |
|---|---|
| `NEWS.md`, "whole minutes left out" | holds: `filed()` put on `:00` reads `none`; at `:07`, one pair |
| comment in `wi_fixes_read()`, 1st: zeros lost, and "from 16 digits on it can be another file's name" | holds: 999999999999999 and 9007199254740991 come back whole, and 9007199254740993 (16 digits) comes back ...992 |
| the same comment, 2nd: a column with nothing in it is left to the check of an empty end | holds for every class but a list (Set A) |
| the refusal, 2 sentences | hold for each class that reaches them; "can lose its zeros and its last digits" is worded for a number and is true of one |
| `what` of `wi-files-number-empty`, `wi-files-lacks`, `wi-files-no-order` | hold (Set D) |
| test comments, 2 | hold: `read.csv()` gives ...124 for both ...123 and ...125, and a logical column for the empty end |
| the commit's subject and its 3 sentences | hold, with the order of the two refusals noted in Set A |

Copies of three facts were searched for in the whole tree. Whole minutes left out: the help, the article,
`research/records.md`, the check's label, the comment above `wi_shared_pairs()`, two test comments, the row
`wi-shared-minute`, two places in the plan and two in `findings.md` (12). A number does not keep a file name: the help (2
sentences), a second test comment, the row `wi-files-number` (4). A CSV given by its path is text: the help, a test's name
(2). All hold. The old wording, "names files by numbers", is left only in round 4's own report.

### Set C: the refusals a `drop_files` fix can meet (18, and the file reader's)

All 18 of round 4's were triggered again on this commit, and each remedy that a message states was followed.

- Number 5, the one that was wrong, is now true for all 12 values that reach it, and both remedies work.
- Number 11 (an empty end) is reached from an empty text, a space, and an all-`NA` column at either end or both.
- The other 16 are unchanged, and their messages are true. Remedies followed: an emptied window; the drop alone; one fix each side of a
  step, once, twice and across a picture with no time; the two sides of a restart.
- A fixes file that is not clean CSV is refused by the reader of the bundle's own files, whose message says "The bundle's
  <file>". That is `main`'s wording and its text is the same there, so it is not this branch's.

### Set D: mutation rows (49: 34 `wi-files-`, 11 `wi-shared-`, 4 older rows this branch edited)

Each edit was made on a copy, its probe run at the head and on the mutant, and the branch's 17 tests run on both.

- **What each `what` says, its mutant does: 49 of 49.** "Let through to an unclear stop" is right for its four rows:
  `wi-files-lacks` and `wi-files-no-order` stop with R's "missing value where TRUE/FALSE needed", `wi-files-empty` with "no
  picture with the file name ''", `wi-files-dropped` with a true but unhelpful "no picture". "Let through" is right for its
  five: `backwards`, `two-times`, `back`, `overlap` and `all` are read. `wi-files-number` leaves out `9` where `0009` was
  meant; `wi-files-number-empty` meets the refusal of a number.
- The 45 new rows are each noticed by at least one of the branch's 17 tests, and those tests pass at the head. Of the four older
  rows, `wi-key-usable` is noticed by them too; the other three are named for tests older than the branch, which were not run.
- The source of every edit in the 161 `wi-` rows stands once in its file, and no id is used twice.

## What was run

- The scripts above, on a copy made from the branch's head; R 4.5. Neither the whole test suite, nor the whole of
  `test-pk_records_wi.R`, nor the mutation table was run, and the article was not rendered.
- The lines the branch adds were searched for home paths: none found. Host names and private repository names were not
  searched for.
