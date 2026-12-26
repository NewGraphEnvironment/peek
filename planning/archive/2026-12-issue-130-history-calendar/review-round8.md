# Code-check round 8: round 7's fixes (#159)

## Checklist read
- code-check-python.md: in full.
- code-check-r.md: 7 headings read ("Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "Base name shadowing in formal args"); 131 not read.
- code-check.md: the prose of all 14 headings under "Mechanisms", and "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it"; 22 not read.
- code-check-shell.md: none of 77 read; the diff has no shell.
- code-check-spatial.md: none of 103 read; the diff has no spatial code.

index, diff and changed files read from file

## Clean
No issues found.

The `taxon != "DV"` filters do let some wrong DV rows through (plants 6, 9 and 10 below). None is reported as a finding, because no code path in peek reaches one: see "What the filters hide".

## Enumeration

### Comments and titles 685e7a4 wrote or changed, outside planning/ (8, from the diff's added lines)

| # | where | statement | checked against | verdict |
|---|---|---|---|---|
| 1 | helper-fdis.R:96 | char_caught(): the rows of a pass that caught 2 of one char code and nothing else | the fixture: pass 1_1_1_1_3 has one catch row, a count of 2, and the helper replaces its code; the tests that pass on it require count 2 | true |
| 2 | test file:25-26 | a fish and "no fish caught" on one pass: the fish; SLV hides BT, and DV from 0.22.0, held below | the reader run on 0.19.0 and 0.22.1; "below" is the test at line 103, which has SLV in its loop | true |
| 3 | test file:88, title | a char that could be bull trout hides it | all four codes, on both versions; each code's plant turns it red | true |
| 4 | test file:100-101 | 0.22.0 changed its rule on purpose; before it, no char code hid Dolly Varden and no code hid every fish | knowledge's NEWS for 0.22.0; every fish code run alone through 0.19.0's rule with the 0.21.6 table: DV is hidden by AF, SP and TR only, none in the char group, and no code hides every other fish | true |
| 5 | test file:101 | the two tests below hold those two changes and skip on an older knowledge | plants 4 and 13 below; 2 skipped on 0.19.0, 0 on 0.22.1 | true |
| 6 | test file:102 | recovery_mutate.R stops at the skip there: update knowledge | read, not run: a skip outside `expected_skips` reaches `stop()` in the run with no mutation, whenever that run includes this file; on 0.22.1 nothing is skipped, so the remedy works | true |
| 7 | records_fdis_compare.R:14-16 | read with knowledge's table as it is, and with the owner's overlay for the two species that table did not hide | no code of the 0.21.6 table hides EB or MW; the overlay adds only those two | true |
| 8 | records_fdis_compare.R:16-17 | the table holds the overlay from 0.22.0, so on it the two runs should agree | the script's own overlay on the 0.22.1 table under 0.22.1's rule, every fish code alone: 261 pairs hidden with it and without it, the same set | true |

8 statements: 8 true, 0 false, 0 misleading.

### Assertions, with the defect each is for

Each defect was planted in the reader, in a copy, and tests/testthat/test-pk_records_fdis.R run on it. Failures and errors both count as red. With no plant: 0.19.0, 12 tests ran, 2 skipped, none red; 0.22.1, 14 ran, 0 skipped, none red.

P = "each pass says what it caught..."; A = "a char that could be bull trout hides it"; B = "...hides both, and neither hides the other"; F = "a fish nobody identified...".

| # | planted defect | 0.19.0 | 0.22.1 |
|---|---|---|---|
| 1 | BT not hidden by SLV | red: P, A | red: P, A, B |
| 2 | BT not hidden by BT/DV, by DV/BT, by DVxBT (three plants) | red: A, each | red: A, B, each |
| 3 | BT not hidden on pass 7 alone | red: P | red: P |
| 4 | DV not hidden by SLV, by BT/DV, by DV/BT, by DVxBT (four plants) | green: the old rule, so nothing is changed | red: B, each |
| 5 | a hidden DV written as 0, on every pass | green: no char code hides DV there | red: B |
| 6 | a hidden DV written as 0 on pass 7 alone | green: no such row | **green** (red at bc9e029) |
| 7 | a hidden BT written as 0 | red: P, A | red: P, A, B, F |
| 8 | a wrong count on the char caught | red: P, A | red: P, A, B |
| 9 | DV not hidden on pass 7 alone | green: no such row | **green** (green at bc9e029 too) |
| 10 | DV hidden by a char code on the old rule | **green** (red at 2ffd330) | not a defect |
| 11 | BT caught alone hides DV; DV caught alone hides BT (two plants) | red: P, each | red: P, B, each |
| 12 | a char code hides SLV; a char code hides WCT (two plants) | red: A; red: P, A and the `taxa` test | red: A, B; red: P, A, B and the `taxa` test |
| 13 | `any` in a code's list not read | green: the test skips | red: F |
| 14 | BT given a hidden row on a pass that caught BT | red: P, A and six others | red: P, A, B, F and six others |

Every new or changed assertion was turned red by a defect it is for.

### Coverage against 2ffd330
- Every defect that was red at 2ffd330 on 0.19.0 is still red there, but plant 10. DV/BT and DVxBT are held now and were not then.
- Plant 10 is the old rule's "hides no Dolly Varden", which 0.22.0 reversed on purpose.

### What the filters hide
The mechanism is a filter on the taxon alone, so a DV row is dropped whatever it says. It reaches two places: the pass 7 comparison (test file:28) and test A (test file:93).
- Test A: on 0.22.0 and later, test B compares the same four codes' rows whole, DV included, so nothing is lost there.
- Pass 7: its DV row is held nowhere on 0.22.1. The pass differs from the one B reads by its `flag_nfc_conflict`, which the reader does not read, and the reader names no species. A defect in peek that spoils DV on pass 7 therefore spoils it on B's pass too, which is red (plants 4 and 5).
- On an older knowledge an extra DV row can come only from knowledge's own rule.

### The helper on a code already caught
`char_caught("BT")` replaces BT with BT, so the pass keeps one catch row. No code the tests pass to it can meet a second catch row on that pass.

### Private text
The lines 685e7a4 adds, planning/ included, were searched for home paths, scratch paths, host names and ports: none found.
