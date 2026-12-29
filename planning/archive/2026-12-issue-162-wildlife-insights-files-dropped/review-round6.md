# Review round 6: the log and its account, `a9a58a3..14cdd8b` (#162)

## Checklist read

none: a round on a log and its account; `code-check.md` headings named only where a finding falls under one.

Covered: `f30a83a` (the log, its README entry, three lessons, the ticks and the account), `5e89845` (round 5's own report,
read as a source and not reviewed again) and `14cdd8b` (one paragraph of the help rewrapped).

## Findings

- **[severity: fragile]** planning/active/progress.md:116 — "21 skipped (they need the source tree)" is true of 20. The
  check's own output lists the 21st apart: `test-pk_fit_multiscale.R:752` skips since `goccu()` of the installed unmarked
  (1.5.2) enumerates 2^23 sample patterns, which a source tree does not change. Say 20 of them need the source tree and one
  a later unmarked.
  - **Rule:** none
- **[severity: fragile]** research/lessons.md:413 — "The plan's review found all three by probing the bundles". It found two
  of the three: that every time ends `:00` (its finding 2) and that the example's names follow the order it was simulated in
  (3). That the made-up bundle's file names are all empty is in none of its 23 findings; it is a note of the planning, in
  `findings.md` under "What the code holds now". What the review found beside those two is that d1's last row is its earliest
  picture (4). The three facts are right; who found one of them is not.
  - **Rule:** none

## Enumeration

51 claims: 47 hold, 2 do not (above), 2 not checked.

### The log and its README entry (9: 9 hold)

| # | claim | verdict |
|---:|---|---|
| 1 | every row of the reader, `wi-*` | holds: the log's 161 ids are exactly the script's `wi-` ids, each with the script's `what`; no other row edits a file of the reader |
| 2 | 45 added by #162, `wi-files-*` and `wi-shared-*` | holds: 34 and 11, none of them on `origin/main` |
| 3 | run by id | holds: 161 of the script's 995 rows |
| 4 | at `5e89845` | holds: the log's commit line |
| 5 | 8 workers, Apple M4 Max | holds: 8 of 16 cores in the log; this machine is that chip with 16. The log itself does not name the chip |
| 6 | 161 of 161 noticed | holds: 161 `done` lines, all NOTICED, and the closing line |
| 7 | 4 minutes 17 seconds | holds: 17:53:20Z to 17:57:37Z |
| 8 | every test of the reader red under at least one | holds: 102 of 102 in `test-pk_records_wi.R` |
| 9 | the 26 left green are of the times of day, whose file one row names | holds: all 26 in `test-pk_history_times.R`, named by `wi-offset-unmarked` alone |

### `research/lessons.md` (15: 14 hold, 1 does not)

| # | claim | verdict |
|---:|---|---|
| 10 | header: date, and #162 added | holds |
| 11 | writing the number in digits cured the `1e+05` a review had found | holds: round 2 found it, round 3 describes the cure |
| 12 | it left the silent case | holds: round 3 |
| 13 | `read.csv()` makes `...123` and `...125` both `...124` | holds: probe, R 4.5.2 |
| 14 | a fix took out the wrong picture with no message | holds: round 3, both ends `...123` leaves out 124 |
| 15 | leading zeros are gone too | holds: probe, `00000412` is read as 412 |
| 16 | an empty column comes as logical `NA` | holds: probe |
| 17 | and is an empty value, not a number | holds: the guard lets it through to the check of an empty end |
| 18 | every time in the made-up bundle ended `:00` | holds: its 14 images rows |
| 19 | the check leaves those out, so a planted case could not have been found | holds: `wi_shared_pairs()`, and review finding 2 |
| 20 | its file names were empty | holds: all `NA` in the helper |
| 21 | the example's follow the order it was simulated in, not time | holds: in name order the times go back in 7 of its 8 deployments, up to 69 times; the 8th never goes back |
| 22 | the plan's review found all three | **does not hold**: the second finding |
| 23 | 17-digit numbers as doubles left the order right, by the tie-break | holds: probe of `...123` and `...124` with the row's replacement |
| 24 | the test needed `...123-2`, `...124-1` | holds: probe, the doubles give the wrong order there and the padded text the right one; the test holds that pair, and `wi-files-double` turns that test red |

### `planning/active/progress.md` (18: 15 hold, 1 does not, 2 not checked)

| # | claim | verdict |
|---:|---|---|
| 25 | phases 1, 2 and 3 at `f935d21`, `ab765bf`, `cb233b0` | holds: subjects and files |
| 26 | `research/records.md`, no net words | holds: 4,530 on `origin/main`, 4,529 here |
| 27 | every guard of the article's new section shown red by hand | not checked |
| 28 | 45 rows new, 4 edited with their source | holds: `wi-image-key-id`, `wi-key-usable`, `wi-shift-fix-counted`, `wi-shift-twice`; none removed |
| 29 | rounds 1 to 5 | holds |
| 30 | NEWS and the article said the check names every pair; it names five | holds: rounds 1 and 3 |
| 31 | a file name of digits given as a number became `1e+05` | holds: round 2 |
| 32 | round 2's repair left 17-digit names wrong and broke `integer64`, so a number is refused | holds: round 3, and the guard |
| 33 | an empty column met the wrong message | holds: round 4 |
| 34 | two mutation rows were misdescribed | holds: round 4. The list leaves out two small findings, a test comment (round 2) and whole minutes in NEWS (round 4); it does not say it is complete |
| 35 | round 5 closed it by enumeration | holds |
| 36 | against `main`, records, deployments, dropped rows and the 47 older checks `identical()` | holds, from the two reads' saved results, compared again; the reads were not repeated |
| 37 | the season survey read in 78.9 s, about 105 s each side by side | not checked: a run that cannot be repeated here |
| 38 | no pair in the first survey, one in the second | holds, from the saved results |
| 39 | on the cut: 520 pictures in 544 rows, 2,244 detections to 1,944, the check passes | holds: the cut read again at `14cdd8b` |
| 40 | 439 of the shared pictures are off the whole minute | holds on the cut: 439 of 519. That the cut is all of the two deployments' rows was not checked against the bundle |
| 41 | `R CMD check` at `a9a58a3`: Status OK, 5,727 passed, 21 skipped (they need the source tree) | **does not hold** in its bracket: the first finding. The rest holds, from the check's saved log and commit |
| 42 | every `wi-` row at `5e89845`, 161 of 161 | holds: as 1, 4 and 6 |

### `planning/active/task_plan.md`, the ticks (6), and the added help commit (3): 9 hold

| # | claim | verdict |
|---:|---|---|
| 43 | the two surveys, and the real case on a cut | holds: as 36, 38, 39; the times are not checked |
| 44 | `main` merged before the rows and the last round | holds: `origin/main` is in the branch |
| 45 | the mutation rows listed are there | holds: each item of the list has a row |
| 46 | the current knowledge installed | holds in two scratch libraries (0.23.7); which library the mutation run used is not in its log. The shared library still has 0.19.0, below the 0.22.0 the fish reader's tests need; the `wi-` rows do not run those tests |
| 47 | every `wi-` row run at 8 workers, logged, every new test red | holds: the branch's 17 new tests are each red under at least one row |
| 48 | the lessons are under "Readers" | holds |
| 49 | `14cdd8b` changes no word of `R/pk_records_wi.R` | holds: the same words in the same order |
| 50 | nor of `man/pk_records_wi.Rd` | holds: the same |
| 51 | the Rd is what the source gives | holds: roxygen2 7.3.3 writes it byte for byte |

### Search of the added lines

No home path, no host name and none of the organisation's 77 private repository names, matched as whole words in any case.
The chip's name is there, as in the README's earlier entries. `14cdd8b` changes comments and help only, so the log at
`5e89845` still describes the code.

## What was run

- Scripts in the scratch folder: the mutation tables of `origin/main` and the branch compared with the log; R 4.5.2 probes
  of `read.csv()` and the tie-break; the saved reads compared; the cut read with and without the fix; the help regenerated
  from a copy. The suite, the mutation run, `R CMD check` and the two whole surveys were not run.
