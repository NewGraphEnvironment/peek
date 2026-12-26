# Code-check round 7: which species a code hides (#159)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped), and "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 22 of its 39 H3s not read: none names a shape in this diff.
- `code-check-r.md`: 12 headings, being "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_gt()` and friends take no `info` argument", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`identical()` on two reader results tests the reader, not the file", "testthat counts an uncaught error under `error`, not `failed`", "Base name shadowing in formal args", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". 126 of 138 not read.
- `code-check-shell.md`: none of 77 (the diff has no shell).
- `code-check-spatial.md`: none of 103 (the diff has no spatial code).

index, diff and changed files read from file

## Findings

No false statement of the rule was found: every claim about which code hides which species agrees with the function and table of 0.22.1, run code by code. Four smaller issues:

1. **[severity: fragile]** tests/testthat/test-pk_records_fdis.R:25-27 and 90: two things that do not depend on the new rule stopped being asserted.
   - Below knowledge 0.22.0, nothing checks that an `SLV` or a `BT/DV` hides bull trout, which is true on both sides of 0.22.0. Measured on 0.19.0 with the reader made to write no hidden row where one of those codes was caught: the parent commit goes red in 2 tests, this commit in none (2 skipped).
   - On every version, the hidden rows of pass `7_1_1_1_1` (a fish and "no fish caught" both) are no longer checked, because the assertion keeps only rows with a known `detected`. Measured with the reader made to write no hidden row on that pass: the parent goes red (0.19.0), this commit stays green on 0.19.0 and on 0.22.1. The test's title still says "and nothing more".
   - The commit means only the new rule's assertions to skip. Dropping just the `DV` row from the comparison would hold `BT` `NA` and `SLV` 1 on either version.

   **Rule:** `code-check-r.md`, "Tests that silently do not run"

2. **[severity: fragile]** data-raw/recovery_mutate.R:7554 (with tests/testthat/test-pk_records_fdis.R:90 and 111): the mutation script refuses any skip not in `expected_skips`, so with knowledge below 0.22.0 installed it now stops before any row that runs this test file, and so does a run of the whole table. Reproduced on a copy with 0.19.0, row `fdis-hidden-dropped`: "13 tests, 0 failed, 0 errors, 2 skipped", then "the tests do not pass clean with no mutation". With 0.22.1 the same row runs and is noticed. It fails loudly and nothing is wrong with the refusal, but on a library that holds 0.19.0 the parent commit's tests ran with no skip, so knowledge has to be updated there before the next run. Adding the two tests to `expected_skips` would be the wrong fix, since they can run.

   **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** tests/testthat/test-pk_records_fdis.R:87: "The two tests below hold what the help page says of knowledge's rule from 0.22.0" claims more than they hold. They hold the first and third bullets. The second (`WF` hides mountain whitefish and no other whitefish; `CC` and `SU` hide nothing) is held by no test: the fixture's code table has none of those codes. The bullet is true today, but a reader of the comment would think a change in it turns a test red.

   **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** data-raw/records_fdis_compare.R:14-16: a copy of the changed fact that the commit did not reach. The header calls the overlay one "for the two species that table does not model" and says the overlay "goes to knowledge's table", so that its effect "is counted". From 0.22.0 the table holds it: the overlay adds 0 hidden rows to the 0.22.1 table (measured over all 111 fish codes), so a new run would count no effect and the header would not say why. The matching notes in research/boundary.md and research/records.md were updated.

   **Rule:** `code-check.md`, "Documentation Staleness"

## Enumeration

### 1. Every statement the commit wrote or changed

Sources: **M** = measured by calling the function with each of the 115 codes as a unit's only catch, over all 111 fish codes, on the 0.22.1 pair and the 0.21.6 pair. **R** = the reader run on the fixture with the real 0.22.1 table. **G** = knowledge's git history. The function and table of 0.22.0 and 0.22.1 are the same files.

What M gave (only 8 codes changed, and for every code the old set is inside the new):

| code | hides from 0.22.0 | hid at 0.21.6 |
|---|---|---|
| SP, AF | all 110 other fish codes | 16: the 11 modelled species and the 6 char codes, BT in both |
| TR | RB, ST, WCT, the 6 char codes, EB | the same without EB |
| WF | MW | nothing |
| SLV | BT, DV, EB | BT |
| BT/DV, DV/BT, DVxBT | BT, DV | BT |

| # | where | statement | source | verdict |
|---|---|---|---|---|
| 1 | NEWS.md | The help page says which species a code hides as knowledge decides it from 0.22.0 | help page, M | true |
| 2 | NEWS.md | With that version and its code table the reader writes more rows with `detected` `NA` | M: old sets inside new, 8 codes larger | true |
| 3 | NEWS.md | a fish nobody identified hides every species | M: SP, AF hide 110 of 110 | true |
| 4 | NEWS.md | a char recorded as a hybrid, as either of two species or with no species hides Dolly Varden as well as bull trout | M: DVxBT, BT/DV, DV/BT, SLV | true |
| 5 | NEWS.md | The reader's own code is unchanged | diff of the reader from v0.6.0: roxygen lines only | true |
| 6 | NEWS.md | link to #159 | the issue's title is this work | true |
| 7 | R/pk_records_fdis.R | Three consequences of those rules are worth knowing | three bullets follow | true |
| 8 | R/pk_records_fdis.R | They hold from knowledge 0.22.0, with the code table of that version | M, and the new function on the old table: SP and AF then hide 16, so the table is needed | true |
| 9 | R/pk_records_fdis.R | before it, fewer species were hidden | M | true |
| 10 | R/pk_records_fdis.R | A fish nobody identified (`SP`, `AF`) hides every species | M | true |
| 11 | R/pk_records_fdis.R | with `taxa` at its default, its pass has a row for every fish code in the table | R: 111 rows of 111 codes, for each of the two | true |
| 12 | R/pk_records_fdis.R | Any other code outside the chars hides only what its list in the table names | M against each list, `char` read as the 6 char codes: no difference for any code | true |
| 13 | R/pk_records_fdis.R | `WF` hides mountain whitefish and no other whitefish | M: MW only | true |
| 14 | R/pk_records_fdis.R | `CC`, `SU` hide nothing | M, R: one row each | true |
| 15 | R/pk_records_fdis.R | so the species it may have been reads as absent there | R: no row, which the table reads as not detected | true |
| 16 | R/pk_records_fdis.R | `BT/DV`, `DV/BT`, `DVxBT`, `SLV` hide both bull trout and Dolly Varden | M | true; `SLV` hides brook trout too, which this page does not say and research/records.md does |
| 17 | R/pk_records_fdis.R | A bull trout caught alone counts as a Dolly Varden absence | M, R: no row | true |
| 18 | R/pk_records_fdis.R | as a Dolly Varden caught alone counts as a bull trout one | M, R: no row | true |
| 19 | man/pk_records_fdis.Rd | the same section | roxygen run on a copy: byte for byte the committed file | matches |
| 20 | research/boundary.md | (the overlay for brook trout and mountain whitefish is) out: knowledge's code table, which holds it from knowledge 0.22.0 | M, G: the five codes of the overlay hide EB and MW as it asked; it adds 0 rows | true |
| 21 | research/records.md, header | which species a fish code hides 2026-12-25 (#159); #159 in the issue list | M repeated the read the same day | true |
| 22 | research/records.md | Which species a code hides is knowledge's rule and its code table's | the function reads `blocks_absence_of` and adds the BT and DV clauses | true |
| 23 | research/records.md | Both changed in knowledge 0.22.0 | G: both files differ between v0.21.6 and v0.22.0 | true |
| 24 | research/records.md | `SP`, `AF` hides every fish code | M | true |
| 25 | research/records.md | where it hid only the species knowledge models and the chars | M: 16 codes, the 11 of `knw_species()` and the 6 chars | true |
| 26 | research/records.md | `TR` and `SLV` hide brook trout too | M | true |
| 27 | research/records.md | `WF` hides mountain whitefish | M | true |
| 28 | research/records.md | a char given as a hybrid, as either of two species or with no species hides Dolly Varden as well as bull trout | M | true; with 24 to 27 this covers all 8 codes that changed |
| 29 | research/records.md | that rule goes to knowledge's code table, which holds it from 0.22.0 | M, G | true |
| 30 | research/records.md | the comparison, of 2026-11-25, has not been run again on it | the one log is of 2026-11-25, on knowledge 0.4.50 | true |
| 31 | test file, comment | the fish (what an SLV hides is held below) | the fifth test in the file | true from 0.22.0 only; below it, held nowhere (finding 1) |
| 32 | test file, comment | The two tests below hold what the help page says of knowledge's rule from 0.22.0 | the fixture's code table | misleading: two of three bullets (finding 3) |
| 33 | test file, comment | which changed it on purpose | knowledge's NEWS for 0.22.0 states the change | true |
| 34 | test file, comment | before it, no char code hid Dolly Varden | M at 0.21.6: each char code that hid anything hid BT alone | true |
| 35 | test file, comment | and no code hid every fish | M at 0.21.6: 16 at most | true |
| 36 | test file, title | a char that could be bull trout or Dolly Varden hides both, and neither hides the other | M; the test runs all six char codes | true |
| 37 | test file, title | a fish nobody identified hides every fish code the pass did not catch | M; the test runs `AF`, not `SP` | true |

Total: 37 statements: 35 true (one of them, no. 31, from 0.22.0 only), 1 generated file that matches, 1 misleading, 0 false. The commit message was read too: "the rest of the reader's tests run on any version" holds on the two versions tried, 0.19.0 and 0.22.1 (11 of 13 run and pass on 0.19.0).

Private text in the added lines: searched for home paths, host names, ports, credentials, client names and private repositories; none found.

### 2. Other places that state a changed fact

Outside `planning/archive/` and `CLAUDE.md`, found by searching for the claim (codes, species, "hides", the overlay, the function, version numbers):

1. data-raw/records_fdis_compare.R:14-16, the overlay for species the table "does not model": out of date (finding 4).
2. data-raw/records_fdis_compare.R:78-86 and 199-202, the overlay and its counts: still runs, and would count 0 rows added.
3. research/records.md:163-166 and 170-171, agreement "once the overlay is applied" and the 15 rows without it: true of the 2026-11-25 run, and the clause after them now says so.
4. data-raw/logs/records_fdis_compare/, the 2026-11-25 log (209 rows with the table, 224 with the overlay, on knowledge 0.4.50): true, a dated record.
5. data-raw/logs/recovery_run/, the mutation logs that name the test by its old title, "a code that could be bull trout hides it, and hides no Dolly Varden": true, dated records. No row of data-raw/recovery_mutate.R names a test by title, so the rename breaks none.
6. tests/testthat/helper-fdis.R:65, the fixture's `AF` list without `any`: the table's form before 0.22.0. It is a fixture and still valid; the new test adds `any` itself.
7. tests/testthat/test-pk_records_fdis.R:17, "AF hides every species it names, and SLV through `char`": true of the fixture on both versions.
8. research/boundary.md:91, rows for a species a code hid are written by the reader: true.
9. research/dependencies.md:25-26, knowledge is called for the species a catch code hides: true.
10. research/public.md:26, the same: true.
11. research/records.md:35 and 147, a code on the pass hides a species, so `NA`: true.
12. R/pk_history_build.R:75-76 and its man page, a species a catch code hides needs an `NA` row: true.
13. vignettes/peek.Rmd, "What does it not do?", "a catch too mixed to tell" needs an `NA` row: true.
14. DESCRIPTION, `knowledge` suggested with no version: true, since the reader runs on either rule and the help page says which version its three points need.

Total: 14, of which 1 is out of date.

### 3. The new and changed assertions

| assertion | what turns it red | the skip |
|---|---|---|
| Pass `7_1_1_1_1`: its rows with a known `detected` are `SLV` 1 | the fish lost, a 0 row written for "no fish caught" beside a fish, a wrong count | none; but a missing or extra `NA` row on this pass is no longer seen, on any version (finding 1) |
| `BT/DV`, `DV/BT`, `DVxBT`, `SLV` each give exactly `BT` `NA`, `DV` `NA` and the code | knowledge's Dolly Varden clause removed; the bull trout clause lost; hidden rows dropped by the reader; any further row, such as one either-code hiding another | skips below 0.22.0, and takes with it the `BT` half, which held there before (finding 1) |
| `BT` alone and `DV` alone each give one row | "bull trout hides Dolly Varden" or the reverse in knowledge's rule | skips below 0.22.0; `BT` alone and `DV` alone are still checked there by the first test |
| `AF` with `any` in its list: the pass has every fish code | `any` not read by knowledge's rule; the default `taxa` narrowed to the codes caught; hidden rows dropped | right to skip: the old rule cannot pass it |
| the rows detected are `AF` and `DV` | a caught fish overwritten by, or repeated as, a hidden row | as above |
| `NA` rows number the fish codes less 2 | a caught code given an `NA` row as well, a hidden code repeated, or some written as 0 | as above |

Defects planted on copies with 0.22.1, and the tests that went red: `any` not read, 1; no Dolly Varden clause, 1; bull trout hiding Dolly Varden, 2; Dolly Varden hiding bull trout, 2; hidden rows dropped, 5; default `taxa` narrowed, 4. With none planted, all 13 tests pass on 0.22.1, and on 0.19.0 11 pass and 2 skip. The parent commit fails 2 tests on 0.22.1, the two the issue names.

Can the skip hide a failure? Not where the check installs a current knowledge, as the failing run in the issue did. It can on a machine with an older one: a suite run against 0.19.0 passes with the two new tests not run, so a green run there is no evidence for the new rule.
