# Review round 3: the enumeration over the backlog pass, #155 and the comment on #151 (#154)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and "Do not
  edit files a long test run is reading", "Documentation Staleness" and "A link to a repo-hosted
  artifact must be *tracked*, not merely present"; the other headings not read.
- `code-check-r.md`: "Tests that silently do not run" and "Under `R CMD check`, tests run from a temp
  dir against the INSTALLED package"; the other headings not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's",
  "A failed `git fetch` leaves the comparison you make next reading stale refs", "A verification
  command can be shadowed by a shell function or alias" and "`gh` CLI"; the other headings not read
  (the diff holds no script).
- `code-check-spatial.md`: none read past the index; no heading names anything in this diff.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:177 and :524, planning/active/progress.md:17-18: move 13 is
  said to edit `tests/testthat/test-pk_records_wi.R` ("whose plan also edits `R/records-wi.R` and
  `tests/testthat/test-pk_records_wi.R`"; batch 20: "`R/records-wi.R` and the reader's tests among
  them"). Its plan edits `R/records-wi.R` but only runs that test file: Phase 1 has "The three test files and
  `test-pk_records_wi.R` (the reader's refusals read the shared range) run side by side, all green", and
  the file's one other mention is in the list of files the plan names. The branch as built so far
  (`424b320`, read locally, not yet pushed) changes `R/records-wi.R`, `R/pk_records_wi.R` and
  `man/pk_records_wi.Rd`, and neither that test file nor `helper-wi.R`. The harm is small: batch 20's
  conclusion (needs nothing of move 13, the second to merge brings `main` in) stands, but its plan is told to expect a
  clash in its main test file that is not there. #155 says
  only "some of the same files", which holds. Round 1 recorded the claim as
  held; round 2 wrote that the plan runs the tests, and raised nothing.
  Suggested: name `R/records-wi.R` and `R/pk_records_wi.R` (its help) in all three places.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** the body of #130, "Why here", last sentence: "`research/records.md` is near the
  research check's 3,000 words after #128". It is over (3,270 on `main`), as batch 17, batch 20, the
  paragraph and #155 now say. It is the copy round 1 named beside batch 17's, whose fix reached
  batch 17 only. #130 is the umbrella a plan starts from. The harm is small, since move 13's
  own plan already holds the file to 3,270. Suggested: the same words as batch 17, in the body.
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

Set: 86 claims. 82 hold and 4 do not: 30, 58 and 84 (the first finding, in part of 58 and 84) and 82 (the
second). Sources were read on 2026-12-24 (UTC), at `14b9dfc` on this branch and `2febeef` on `main`.

The `**Verified:**` paragraph:

1. 34 open issues at the report: the frozen set has 34 rows; 34 open now, #121 closed and #155 filed. Holds.
2. Moves 13 and 14 open: the Moves table. Holds.
3. #151 and #153 were the two placed nowhere: `main`'s backlog places neither. Holds.
4. Neither had a comment: the API; #151's one comment is this pass's. Holds.
5. Probed at `3835abb` and at `2febeef`: both are on `main`, and `2febeef` is its tip. Holds.
6. #128 merged, peek 0.6.0, closing #121: API, release v0.6.0, `DESCRIPTION`. Holds.
7. No issue filed since the report: the newest are #154, and #155 by this pass. Holds.
8. What changed under the four folders since `3fe2ba2` is #128's: `git diff`; to `3835abb` only `planning/`. Holds.
9. In `pk_records_wi()`, `pk_history_times()`, their tests, the mutation table, the article: the same diff. Holds.
10. `wi_fix_fields` has no field for a picture's time: `R/records-wi.R:95`. Holds.
11. The first-user repo has an open issue waiting: given as confirmed, not looked up. Holds.
12. #153 and #126 edit the same reader, help page, checks, article and tests: both bodies. Holds.
13. #126's table shows which deployments need a shift: its body keeps the side and the gap. Holds.
14. #126 leaves the singles for batch 20, move 16: the Singles list has no #126. Holds.
15. The check step, 38 to 67 minutes on thirteen passing runs: Actions API, 37.9 to 66.6. Holds.
16. 2026-12-19 to 2026-12-24: the same thirteen runs. Holds.
17. Nothing under `tests/` or in `DESCRIPTION` turns on parallel running: grep of both. Holds.
18. testthat 3.3.2 runs two workers by default: `default_num_cpus()` in the installed 3.3.2. Holds.
19. #151 is batch 21, a move with itself as umbrella: Moves, Order and carry line. Holds.
20. It shares no run or decision with another open issue: the open batches and Singles. Holds.
21. Every pull request waits on the check: the workflow runs on `pull_request`. Holds.
22. Moves 13, 14 and 16 edit the mutation table: three Touches lines and `lanes`. Holds.
23. #56, #80, #83 and #145 touch the alignment check or the files it reads: their bullets. Holds.
24. #65 and #99 edit `research/recovery.md`: their bullets. Holds.
25. Whichever merges second brings `main` in: follows from 22 to 24. Holds.
26. Moves 16 and 17 can start: the reader of the Moves table prints both, and 13. Holds.
27. Move 13 is claimed: comment on #130, 04:29 UTC. Holds.
28. It is being built on its own branch: the branch has code past its plan. Holds.
29. Its plan also edits `R/records-wi.R`: Phase 1, and the diff. Holds.
30. Its plan also edits `tests/testthat/test-pk_records_wi.R`: the plan runs it. Does not hold (first finding).
31. It builds nothing of #126, #151 or #153: none is named in its plan. Holds.
32. Move 14 waits on move 13: the Moves row, and `lanes` orders them. Holds.
33. #136 is open, holds `main`, no conflict: API `clean`, `git merge-tree`, ancestry of `2febeef`. Holds.
34. Its checks passed: two check runs, both success. Holds.
35. unmarked 1.5.2 is CRAN's latest: CRAN's package index. Holds.
36. The six word counts: the research check, 24,071, 7,435, 4,838, 3,221, 3,080 and 3,270. Holds.
37. #136 revises `research/dependencies.md`: its diff. Holds.
38. `research/records.md` flagged for the first time: no older paragraph lists it. Holds.
39. Moves 13 and 16 both edit it, neither to add length: both Touches, move 13's Phase 4, batch 20. Holds.
40. No new issue, no closure, this pass is #154: the API. Holds.

Moves, Order, Closed and Singles:

41. Move 13's row, open since #128 merged, waits on 12 and 15 (ticked): the table and API. Holds.
42. Move 16's row: #155, two issues, `open: PR #128 merged`: #155's table and API. Holds.
43. Move 17's row: #151, one issue, open: the API. Holds.
44. Rows 16 and 17 read and tick: `next`, `free`, `lanes`, and `tick` on a copy for 13, 14, 16 and 17. Holds.
45. Order row 20's gate and reasons: batch 20, and both issues' bodies. Holds.
46. Order row 21, 38 to 67 minutes on thirteen runs: as 15. Holds.
47. "Closed since": #121 by #128: the API. Holds.
48. #132's bullet waits on #136 alone, which adds to `research/lessons.md`: #136's diff. Holds.
49. Each open issue is placed: `unplaced` names only #154. Holds.

Batch 17:

50. #128 (#121), merged 2026-12-24, gave the reader `utc_offset`: API, `R/pk_records_wi.R`. Holds.
51. `research/records.md` is over 3,000 words (3,270): as 36. Holds.

Batch 20:

52. The carry line names #155: the API. Holds.
53. Its Touches paths exist: `git ls-files`, and `lanes` reads them. Holds.
54. #126 keeps the drops with the reason; #153 shifts one deployment by a constant: the bodies. Holds.
55. The move to UTC is the read's last step: `pk_records_wi()`, after `wi_checks()`. Holds.
56. The reader's three files are in `records_readers`: `R/records-columns.R:96`. Holds.
57. `research/records.md` says a camera whose clock was wrong is not corrected: line 286. Holds.
58. It edits files move 13 edits, the reader's tests among them. The tests do not hold (first finding).
59. `rec_orphan` counts blank images, and #126's reasons leave that drop out: the reader, #126. Holds.
60. The gate's two forms for a shift: #153's "To settle in the plan". Holds.
61. A fix may change each field of a deployment once: `R/records-wi.R:362`. Holds.
62. A shift outside the dates is refused, as #153's body has it: its tests list. Holds.

Batch 21:

63. Its Touches paths exist, bar the three marked new: `git ls-files`. Holds.
64. No test dropped or shortened: #151's body. Holds.
65. `recovery-overlap$` and `recovery-multiscale$` would miss a new file: 2 rows and 1 in the table. Holds.
66. The two alignment files and the check cite those test files: 3 rows and 1. Holds.
67. The mutation script runs several test runs at once: its `--workers`, 4 by default. Holds.
68. The shared workflow takes no worker count: its inputs at `v1`. Holds.
69. 100 minutes in 36, and 175 in 64: `[100m/36m]` and `[175m/64m]` in two check logs. Holds.
70. The runner installs a threaded OpenBLAS: both logs; the cause is marked not tested. Holds.
71. No file under `R/` changes, so no logged run: its Touches. Holds.

The other copies:

72. #155's body is the reviewed draft: compared, equal but for the final newline. Holds.
73. #155: the checks count the drops and name none: the `rec_*` rows of `R/records-wi-checks.R`. Holds.
74. #155: move 13 edits some of the same files, neither needs the other: `lanes`, the branch's diff. Holds.
75. #155: 3,270 words, the Touches, gate and suggestions: the same as batch 20 and 36. Holds.
76. The comment on #151 names batch 21's four things: patterns, cited lines, nested workers, busy cores. Holds.
77. The comment as posted is the text in `task_plan.md`: compared. Holds.
78. #151's body, 40 to 67 minutes over its last five runs: whole jobs, 40.9 to 67.2 minutes. Holds.
79. #126's body, its reasons and the `outside` step: the reader. Holds.
80. #153's body, the fields a fix may change: as 10. Holds.
81. #130's body: #128, #138 and #144 merged. Holds.
82. #130's body: `research/records.md` is near 3,000 words. Does not hold (second finding).

`progress.md`:

83. Resumed at `2febeef`, #128 merged after the park, no other issue closed: git and the API. Holds.
84. The corrections it lists: as 15, 27, 33, 36 and 50, but line 18's reader's test file does not hold (first finding).
85. 34 of 34 placed, six clashes, ticks clean: `unplaced`, `lanes` and `tick`, run again. Holds.
86. Rounds 1 and 2, six findings and one, and what was filed and posted: the two files, #155, #151. Holds.

Older dated paragraphs, ticked moves and closed batches were read as history and not judged. Batch
18 and the unchanged Singles were read for a fact this pass changed, and hold none that is stale.

Private text: searched the diff and the five issue bodies for home paths, addresses, ports and host
names: none found. The public scan itself was not run, nor the test suite.
