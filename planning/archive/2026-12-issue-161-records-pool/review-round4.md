# Review round 4, an enumeration: `pk_records_pool()` (#161)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, tables skipped and very long lines cut at 900 characters; plus "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" and "An assertion that matches an interpolated value cannot see the claim around it" (this one in part). The other H3 were read in the index only.
- `code-check-r.md`: 16 of its 142 H3, long lines cut at 500 characters and two of them only in part: `match()` and `NA`, `ifelse()` with an all-NA test, `expect_false(identical())`, `identical()` on two reader results, `data.frame()` recycling, `tolerance`, numeric routines and `round()`, `nzchar(NA)`, `paste()` with a zero-length argument, `$` partial matching, POSIXct on character, formal-argument names, label consistency, tests that do not run, `error` against `failed`, a helper between a roxygen block and its function, plus the opening of "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" and of "`sort()` and `order()`". The rest were read in the index only.
- `code-check-shell.md`, `code-check-spatial.md`: 0 of their headings, the index only; the diff has no shell or spatial code.

index, diff and changed files read from file

## The set

531 rows, each with a verdict: 357 true, 8 false, 166 not a claim.

| file | true | false | not a claim |
|---|---|---|---|
| CLAUDE.md | 4 | 0 | 0 |
| NEWS.md | 1 | 1 | 2 |
| R/pk_history_build.R | 4 | 0 | 0 |
| R/pk_history_matrix.R | 3 | 0 | 1 |
| R/pk_records_fdis.R | 1 | 1 | 1 |
| R/pk_records_pool.R | 60 | 2 | 12 |
| R/records-columns.R | 2 | 0 | 0 |
| _pkgdown.yml | 1 | 0 | 1 |
| data-raw/logs/recovery_run/README.md | 5 | 0 | 0 |
| data-raw/recovery_mutate.R | 33 | 0 | 1 |
| planning/active/findings.md | 46 | 0 | 23 |
| planning/active/progress.md | 27 | 0 | 15 |
| planning/active/task_plan.md | 70 | 3 | 110 |
| research/lessons.md | 7 | 0 | 0 |
| research/records.md | 39 | 0 | 0 |
| tests/testthat/test-pk_records_pool.R | 54 | 1 | 0 |

The false rows are 8, 18, 79, 88, 301, 306, 366 and 513. Five are in the three findings; 88, 366 and 513 are under "False to the letter, not raised".

How the claims were checked:

- **The rows and the histories.** 900 one-unit tables drawn from every mix of nine states a name (no row; seen untimed, at one time, at two, or both; 0 with and without a count; `NA` with a count; seen and `NA`), a third name, a no-taxon row (none, 0, `NA`) and another taxon, each pooled with and without the third name: 1,800 pools. Histories by visit, by replicate and by 7 and 20 days, and every rule in "The rows that come back" on times, counts and the unknown row: no departure.
- **Run on their own:** the fish reader with knowledge 0.23.7's own code table, the help example, the 47 renamed tables, offsets, extra columns, events, attributes and two species of the example bundle by week.
- **Taken as records, not run again:** the whole suite, `R CMD check`, the timings, the prototype's 150 tables and the shifted times of day in `findings.md`.

## Findings

- **[severity: bug]** R/pk_records_fdis.R:46-48 (row 18; and man/pk_records_fdis.Rd) — "[pk_records_pool()] reads several codes as one species, such as bull trout, Dolly Varden and the codes that could be either; a joint code left out is one that hides the others." True of the char codes only. Outside the chars a code hides only what its list in the code table names, as this page says a few lines up. Someone pooling cutthroat who leaves out `CT/RB` ("either RB or CT") is told the pass will read as unknown, and it reads as a miss. With knowledge 0.23.7's code table, a pass that caught only the code left out gives:

  | pool | code left out | the pass reads |
  |---|---|---|
  | `BT`, `DV` | `BT/DV`, `DVxBT` or `SLV` | unknown |
  | `CT`, `RB` | `CT/RB` | unknown |
  | `CT`, `CCT` | `CT/RB` or `CRS` | **0** |
  | `LSU`, `CSU` | `SU` | **0** |
  | `BT`, `DV`, read with `taxa = "RB"` | `BT/DV` | **0** |

  ```r
  # in the source tree, with helper-records.R and helper-fdis.R sourced
  real <- read.csv(system.file("data/fdis_species_codes.csv", package = "knowledge"),
                   colClasses = "character", na.strings = "")
  t <- fdis_tables()
  t$codes <- real[c("code", "name", "catch_class", "species_group", "blocks_absence_of")]
  t$pass_catch$species_code[t$pass_catch$KEY == "1_1_1_1_1" & t$pass_catch$species_code == "BT"] <- "CCT"
  t$pass_catch$species_code[t$pass_catch$KEY == "1_1_1_1_2"] <- "CT/RB"
  p <- pk_records_pool(read_fdis(t), c("CT", "CCT"), "cutthroat")
  pk_history_build(p, "cutthroat", visit = "replicate")["11_600000_5500000 / 1_1_1", ]
  # 1 0 0: pass 2 caught only CT/RB, and reads as a miss
  ```
  No earlier round changed this sentence. The pool's own help has the condition ("unknown where the table says the code hides the others ... and a miss where it does not"), and so does `research/records.md` since round 3. The plan drops it too: planning/active/task_plan.md:67-68 (row 306) says the help tells the reader that a group leaving the joint code out reads the pass as unknown.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** NEWS.md:5 (row 8) — "A unit that detected any of the names is a detection, one that cannot say of any of them is unknown". "Cannot say of any of them" reads as "can say of none of them", so unknown only where every name is. The rule is unknown where at least one name is. That is the difference the mutation row `pool-unknown-all` plants as a defect.
  ```r
  x <- rec(taxon = c("BT", "DV"), detected = c(0L, NA))   # it can say of BT: not detected
  pk_history_build(pk_records_pool(x, c("BT", "DV"), "char"), "char")   # NA
  ```
  "otherwise it is unknown where any of them is unknown", as the help has it, has one reading. No earlier round changed this sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_pool.R:107-108 (row 79), and planning/active/task_plan.md:59-60 (row 301) — "a unit whose rows give two offsets is refused here, as a history refuses it". Only a history cut into days reads `utc_offset`. One by visit or by replicate takes the table, so the pool refuses a table those histories read, even where it holds none of `taxa`.
  ```r
  x <- rec(taxon = c("BT", "DV"), replicate = "1", detected = c(1L, 0L))
  x$utc_offset <- c(-7, -8)
  pk_history_build(x, "BT", visit = "visit")       # 1
  pk_history_build(x, "BT", visit = "replicate")   # 1
  pk_history_build(x, "BT", visit = 7)             # refused
  pk_records_pool(x, c("BT", "DV"), "char")        # refused
  ```
  The refusal is right, since the pooled table may go on to any history, and its message says what is wrong. Only the reason in the comment is too wide: "as a history of days refuses it" is true. No earlier round changed it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## False to the letter, not raised

- R/pk_records_pool.R:150 (row 88), "nothing above can make a table the check refuses", and task_plan.md:95 (row 366), "no valid input can fail it": two counts of 1e308 at one time add up to an infinite count, which the last check refuses. No real count reaches it, and the refusal is the right outcome.
- tests/testthat/test-pk_records_pool.R:250 (row 513), "is kept where the merged rows agree": the test's own body holds that a list column whose merged rows agree is `NA`, as the help says.
- Rows 9, 34 and 304, a name in no row gives a warning: a table with no rows gives none, by design, and has a test. Counted as true.

## Checked, with nothing found

- **The loop over extra columns, as code.** A list and a matrix column whose merged rows agree, and an array of one dimension, give what the help says. The branch on `wide` leaves the class of a factor or a date alone, and `units_agree()` is given one value a row wherever the column has one.
- **The mutation rows.** Each edit does what its `what` says. All 32 of the branch's rows read NOTICED in the log. A script counts 159 rows on the five files, 31 of them `pool-*`, all in the log. `pool-nothing-held`, which round 1 found planted nothing, now stops on the test's extra column.
- **The test names.** Each body shows its name, but for row 513. The file run alone: 16 of 16, no failure, error or skip.
- **`research/records.md`.** Each shortened sentence keeps main's facts and numbers; 4,529 words against 4,530.
- **Earlier rounds' fixes.** Every sentence they left holds over the set above; none of the three findings is inside one.
- **Private text.** The added lines were searched for home and temporary paths, network addresses, ports, remote-login commands, email addresses and credential words: nothing found.
- **Not run:** the whole suite, `devtools::check()`, `recovery_mutate.R` and `data-raw/bayesian_alignment_check.R`.
