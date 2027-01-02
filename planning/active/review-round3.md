## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other 23 H3s not read.
- code-check-r.md, by heading: "Read-back shape must match write-back shape", "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone", "`paste()` with a zero-length argument returns length ONE, not zero", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "Cross-function consistency for label/string normalization", "`data.frame()` recycles a scalar against a zero-length column", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; and the first 3,500 characters of "A `data-raw/` script must load the source tree, not the installed package", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "A library call that dispatches on a global option is not a pure function" and "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent". The rest by their index lines only.
- code-check-shell.md, by heading: "Paths" and the first 3,000 characters of "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE". The rest by their index lines only (the diff adds no shell script).
- code-check-spatial.md: no section read, only its index lines; the diff reads no spatial data.

index, diff and changed files read from file (for data-raw/recovery_mutate.R, the rows and header lines the diff touches; for the research files, CLAUDE.md, NEWS.md and the article, the passages the diff touches and a search of the repository for other copies).

## The mechanism

Prose written from the intended case, as the candidate has it, with one narrower form: **a sentence states a set or a source by its usual member, and is not run on the case just outside it.** Round 1's three were a day with no hour, a season that starts late, and a date only likely wrong. What the sentences still missed are the rows left out for their date (they are in the file, and the sentences about "the file" forget them), a source that says half of what is credited to it, and two comments that say what code was meant to do.

## Findings

- **[severity: fragile]** R/pk_records_weir.R:65 and :260 (help, and the check's own text), with research/records.md:249, "There are 116 among 5,784 hours" — `effort_no_count` is said to count "the hours the file lists with no species counted". It counts only hours on dates that were kept: `counted` is built from `kept`, after the seven dates are dropped. On the published file the check reads "116 of 5,784 hours", and the file lists 5,952. The count is right there only because none of the 168 hours left out is an outage. Run on a file with an all-`NA` hour on 2021-02-21, one counted hour that day and one counted hour on 2021-07-20: the check says "0 of 1 hours" with `n` 0, where the file lists 3 hours, 1 of them with nothing counted. The help adds that an hour the file does not list "is not in this count", which reads as the only exclusion. The text needs "on the dates that were kept" in each place.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_weir.R:160, the refusal "has no hour with a count" (and, at :97, "no hour with a count" under "What is refused") — false when the only counts are on the seven dates. `2021-02-21,0100-0159,Pink_Count,5` alone stops with "The file ... has no hour with a count.", though its one hour has a count of 5. The read stops, so there is no checks table to say that the rows were left out for their date: someone who cuts out the February rows to look at them is told that they hold nothing. The test "no other date is left out, ..." asserts this message on just that file, so it holds the false sentence in place. The message should say that rows were left out for their date where `any(off)`.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_weir.R:44-46 — the two odd labels "are read as the data dictionary explains them: `2400-0059` is 00:00 to 00:59, of the date it stands beside". The dictionary's whole entry is "video recording from 00:00 through 00:59"; it says nothing of the date. Which date it is decides the day of every midnight hour (the other reading of 2400 is the end of the day, which is the next date). The reading itself is supported, by the label being the first on each of the file's 248 dates, and research/records.md says it that way. The help credits the source with our inference, in the section that is careful to say which of its other facts are not stated.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/records_weir_compare.R:64 — the comment "the file read without peek: its dates, its hours and its fish" is false of the fish. The block under it holds only the hours (5,784) and the days (241); no count is summed from `raw`. The fish are checked as the reader's own sum against a constant, and through the converted images. A reader of the script or its log takes 674,623 to have been summed independently there. (It is right: I summed it from the file with base R.) Drop "and its fish", or sum them.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** data-raw/recovery_mutate.R:9810 — the row `weir-no-hour` says "a file with no hour counted left to an unclear error". With the guard off there is no error: I planted the edit on a copy, and a file whose one hour is `NA` comes back as a table of 0 rows, with no warning. The defect the row restores is a file read as an empty survey in silence, which is worse than the row says. The row still works, since the test wants the message.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

## The sentences checked

About 230 statements, 7 of them false, in the five findings above (the first is in three places). Counted as one statement for each thing that could be false on its own:

- **Help page, about 75** (4 false). Against the code: what a row is; each column; the rows for `NA`, empty and absent; order; the clock; the labels; each check; the day rule; `from`; the later steps; each refusal; the arguments; the return value; what drops the attribute. Against the data and its description: rows, dates, seasons (every other date 14 June to 31 July), the seven dates, the two kinds of `NA`, all 15 codes, no clock stated. The example was run and prints what its comments say. Days at six offsets from -12 to 14 are the same in a history, a tally and a cut. That the weir "was run" in June and July is known only as the months the file covers; not reported.
- **NEWS, 6; CLAUDE.md, 3; the article, 3; research/boundary.md, 6; research/public.md, 4:** none false. Sources read: four. Not built: two readers and the Bayesian checks.
- **research/records.md, about 24** (1 false). All counts re-derived from the file, but the converted images were not read this round.
- **The log README and the comparison script, 15** (1 false).
- **Code comments (the reader, `R/records-pcr.R`, `R/records-wi.R`, the test helper), 17:** none false.
- **Test names and comments, about 30:** none false as descriptions of what each test does; the message one of them asserts is the second finding.
- **Mutation rows, 46 `what` lines** (1 false; the header line is right too). 20 were planted on a copy and run on an input of my own, the others read against their edit. Where a row says a value is "let through", it means past that check: for a bad offset, survey, site, date, label or empty species, a later step still stops, often unclearly. I did not count those as false.

## Checked, no finding

- On a copy: the test file passes (13 tests, 0 failed, 0 skipped), roxygen writes the same help page and `NAMESPACE`, and the 46 rows and `records-readers-missing` each find their source exactly once.
- The merge: against `origin/main`, `NEWS.md` only gains this branch's bullet, under the development heading, and `DESCRIPTION` is the same.
- Private text: looked in the added lines for home paths, host and tunnel details, addresses and credentials while reading them; none seen.
