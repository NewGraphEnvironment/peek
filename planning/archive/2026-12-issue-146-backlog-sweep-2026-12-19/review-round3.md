# Code-check round 3, branch `146-backlog-sweep-2026-12-19` against `origin/main` (f3aef49)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; and "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it". The other 22 H3s were not read.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs" and the first part of "`gh` CLI". The others were not read.
- code-check-r.md: "testthat counts an uncaught error under `error`, not `failed`" and "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script". The others were not read.
- code-check-spatial.md: no heading read; the diff uses none of its tools.
- index, diff and changed files read from file

## Mechanism

One member is measured and the sentence is written for the set. The text treats `fitted`, "the tests", "each fit" and "binding by position" as one uniform thing, but each has members that differ: `fitted$psi` and `fitted$p`; occupancy, which has no `data$rows`, and multi-scale, which has; a column assigned to a data frame and a join by row number. Round 1's error read the test of `states$site$site` in each fit and said of `fitted$psi`, which has tests of its own, that none held it. Round 2's took `fitted$psi`'s test for all of `fitted`. The three findings below are the same step taken on "binds by position", "each fit" and "the two alignment files".

## Findings

- **[severity: fragile]** #145's live body, `## Problem`, and its draft at planning/active/findings.md:99: "so code that binds `fitted$psi` back onto its own site table by position misaligns, with only the warning to show for it" is false for the ordinary ways to bind a column to a site table, which stop with an error.
  - Shown on the 60-site survey with 3 sites left out (57 values): `site$psi <- psi` and `site[["psi"]] <- psi` stop ("replacement has 57 rows, data has 60"); `cbind(site, psi)` and `data.frame(site, psi)` stop ("arguments imply differing number of rows: 60, 57"); `dplyr::mutate()` and `dplyr::bind_cols()` stop. What does misalign with no error: a merge by row number, indexing `psi[i]` by row, and `cbind()` of bare vectors. With 30 of 60 sites left out the four base forms recycle with no error, since 30 divides 60.
  - `site` must be a data frame (`occupancy_data()` refuses anything else), so "its own site table" is that case. The same holds for `pk_fit_multiscale()`, whose values are short by the same rule.
  - Why it matters: the sentence is the case for #145's options 2 and 3, each of which costs a logged run. The session that weighs them reads every bind as a silent error, where most stop.
  - Fix: name what misaligns: "code that matches `fitted$psi` to its own site table by row number, as a join or an index does, gets values on the wrong sites, with only the warning to show for it; adding it as a column stops with an error unless the number kept divides the number of sites". The body's opening line ("maps or joins by row position") is true of joins and was not changed by this branch.
  - The sentence was rewritten by this branch; rounds 1 and 2 did not change it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:478 (and its draft, planning/active/findings.md:159): "the rows beside `fitted`, a warning that names them, or a value for every site passed in ... is a code change in each fit, and costs occupancy's logged run and multi-scale's" is too wide for the first of the three. Multi-scale already returns the rows, in `fit$data$rows`, as option 2 of #145's body says; only occupancy has none.
  - Shown: in a copy, `rows = d$rows` added to the `data` that `pk_fit_occupancy()` returns changed occupancy's digest and none of the other four. A changed warning changed only its own model's digest, so each fit is needed for the second and third remedies, and not for the first.
  - Why it matters: #145's gate is a choice by cost. The cheapest code remedy, occupancy given what multi-scale has, is priced at two logged runs where it costs one, and the bullet disagrees with the body it points to ("cost the logged recovery run of each model changed"). The bullet is right only if the rows must be a new element of both fits.
  - Fix: "... is a code change and costs the logged run of each model changed: occupancy alone for the rows, which multi-scale already returns in `fit$data$rows`, and both for the other two".
  - Round 2 edited this bullet, in another sentence; this one is as first written.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/task_plan.md:27-30: "or was left by the owner's word at an earlier pass (the two alignment files)" holds for one of the two. The record (`planning/backlog.md`, the paragraphs of 2026-11-27 and 2026-11-29) gives the owner's word for `research/bayesian_alignment_removal.md`; for `research/bayesian_alignment.md` it gives "its floor recorded when #64 closed", and #64's body gives the length as a count reported, with no word of the owner's on it.
  - Why it matters: little. It is the plan's own reason for filing nothing, and `planning/backlog.md` does not repeat it, but a later pass that reads the archive would take a length as approved that was only recorded.
  - Fix: "or was settled at an earlier pass (the removal file by the owner's word, the pattern file by the floor recorded when #64 closed)".
  - No earlier round changed it.
  - **Rule:** none

## What was run

In detached worktrees, since removed, with `NOT_CRAN=true`; each change applies only where a site was left out:

| change | file | result |
|---|---|---|
| none | `test-pk_fit_occupancy.R`, `test-pk_fit_multiscale.R` | 51 tests and 55 tests, 0 failed |
| occupancy's `fitted$psi` reversed | `test-pk_fit_occupancy.R` | 1 failed: "a site with no visit is left out, ..." |
| occupancy's `fitted$p` rows reversed | `test-pk_fit_occupancy.R` | 0 of 51 failed |
| the same | `test-pk_diag_gof.R`, `-boundary`, `-convergence`, `-sample`, `test-penalty-units.R`, `test-fit-object.R`, `test-pk_history_build.R`, `test-recovery.R`, `test-recovery-occupancy.R` | 0 failed |
| the same | `test-recovery-bundle.R` | 1 failed: the digest of the code, which any code change fails |
| occupancy's `fitted$p` set to one constant | `test-pk_fit_occupancy.R` | 0 of 51 failed |
| multi-scale's `fitted$psi`, `theta` or `p` reversed, one at a time | `test-pk_fit_multiscale.R` | 1 failed each: "each state's probability is the model's, by hand, ..." |

Not run: `data-raw/bayesian_alignment_check.R`, which needs the two books' PDFs; that a moved line fails it was read in `data-raw/bayesian_alignment_check-model.R:331-352`.

## Enumeration

111 members: 104 sentences split by script from the added lines of `planning/backlog.md` (A, 21), the live bodies of #145 from `## Problem` on (B145, 17) and #130's "Waits on" paragraph (B130, 3), `task_plan.md`'s "Decided at the gate" and "The report" (T, 39) and `findings.md`'s "What was probed" and "#145 measured" (F, 24); and 7 copies of the changed facts, from a `grep` of `planning/` for `fitted`, `states$site`, `reversed` and `which rows`, archive and review files left out. Each is named by its first words. 3 are false in part (A17, B145-3, T13).

1. A1, "Verified: 2026-12-19 against 32 open issues, moves 13 and ...": holds: 32 open, the frozen set's numbers; 13 and 14 the only unticked rows.
2. A2, "Produced by: a read of the one open issue ...": holds for #145 (no comment; `unplaced` names only #146); that every changed placed issue was read is not checkable.
3. A3, "probed against `origin/main` `9a42227`, after move 15 merged in ...": holds: `git log 9b3d87d..9a42227 -- R tests data-raw` is #140's commits only; `R/pk_history_build.R:269`.
4. A4, "no move can start: move 13 waits on pull ...": holds: `next` and `free` print NONE, `prwaits` gives 13 on #128, `lanes` gives 14 on 13.
5. A5, "#145's premise holds in part, on a simulated survey ...": holds, re-run: 57 values, NULL names, 3/17/40 absent from `states$site$site`, values match the coefficients at those rows.
6. A6, "on 40 sites with two never sampled, `pk_fit_multiscale()` does ...": holds, re-run: 38 values, NULL names, 5 and 9 absent.
7. A7, "what is left of #145 is that `fitted` does ...": holds: no page relates `fitted` to the table.
8. A8, "help text that says so changes no model's recovery ...": holds: a help line in either fit file changes none of the five digests; a changed warning changes that model's alone.
9. A9, "pull requests #128 and #136 are open and each ...": holds: `git merge-tree` against `9a42227` and `origin/main`, exactly these files.
10. A10, "unmarked 1.5.2 is still CRAN's latest (#51)": holds: `available.packages()` gives 1.5.2.
11. A11, "`research_check.sh` flagged `research/recovery.md` (24,071 words, #65), `research/lessons.md` (7,211, #132), ...": holds: `research_check.sh`, the same five flags and counts; #136's diff has `research/dependencies.md`.
12. A12, "no closure proposed": holds.
13. A13, "this pass is #146.": holds.
14. A14, "#145: which sites `fitted$psi` holds, where a site with ...": holds (a heading).
15. A15, "`states$site$site` already gives each one's row of `y`, so ...": holds: values match by that row in both fits, `fitted$p` of occupancy included.
16. A16, "That costs no logged run, but it moves lines ...": holds: digests as A8; 17 and 24 rows cite the two files by line, and the check compares the line number.
17. A17, "Its gate is whether that is enough: the rows ...": FALSE for one of its three remedies: finding 2. The warning and the value per site hold.
18. A18, "if one is chosen, plan it beside #81, #107, ...": holds: #81 is multi-scale's check, #107 and #139 occupancy's fit, #38 both.
19. A19, "#83 edits rows of the same two alignment files.": holds: its body names `no_false_positive` and `standard_rule` in both files.
20. A20, "It waits on nothing (model: sonnet).": holds: #128 and #136 edit neither fit file nor an alignment file.
21. A21, "Closed since the report of 2026-12-18, by move 15's ...": holds: #144's closing references are 135 and 140, both closed 2026-12-19.
22. B145-1, "`pk_fit_occupancy()` drops a site whose visits are all missing ...": holds, re-run.
23. B145-2, "The fit does say which rows were kept: `fit$states$site$site` ...": holds, re-run with row names given.
24. B145-3, "But neither `fitted$psi` nor the help says the two ...": first half holds; second half FALSE: finding 1.
25. B145-4, "`pk_fit_multiscale()` is the same for a site with no ...": holds for what B145-1 to the first half of B145-3 say; its second half as finding 1.
26. B145-5, "Seen on a 4-species electrofishing fit where 31, 5, ...": not checkable here (the reporter's own data).
27. B145-6, "Options, smallest first:": holds.
28. B145-7, "1. Help text: `?pk_fit_occupancy` and `?pk_fit_multiscale` say that `fitted` ...": holds as the order the help would state: `psi` and `p` match by row in occupancy; `psi`, `theta` and `p` are held in multi-scale.
29. B145-8, "The tests already hold `fitted$psi` to that order in ...": holds: `psi` reversed where a site is left out fails `test-pk_fit_occupancy.R` (1 test) and `test-pk_fit_multiscale.R` (1 test).
30. B145-9, "They do not hold the rows of occupancy's `fitted$p` ...": holds: occupancy's `p` reversed fails none of 51 tests there, nor any in the other files run (below). That it names occupancy alone is right: multi-scale's `theta` and `p` reversed each fail.
31. B145-10, "No logged recovery run, since the digest reads code ...": holds, as A8.
32. B145-11, "The lines that `research/bayesian_alignment.md` and `research/bayesian_alignment_multiscale.md` cite move, so ...": holds, as A16.
33. B145-12, "2. The kept rows' indices returned beside `fitted$psi` (multi-scale ...": holds: `names(fit$data)` in each fit.
34. B145-13, "3. A row per input site, `NA` for a ...": holds (an option).
35. B145-14, "The goodness-of-fit check simulates from `fitted$psi` beside the kept ...": holds in both `gof_simulate` methods (`nrow(y)` of the kept data beside `fitted$psi`).
36. B145-15, "Options 2 and 3 change code, and cost the ...": holds: "of each model changed" is the right scope; `rows` added to occupancy's data changed occupancy's digest alone.
37. B145-16, "Until then a caller can write `psi <- rep(NA_real_, ...`": holds, run as written.
38. B145-17, "psi[fit$states$site$site] <- fit$fitted$psi`, with no need to drop rows ...`": holds, run as written: `NA` at 3, 17 and 40, the rest right.
39. B130-1, "Waits on pull request #128 (#121), which gives `pk_records_wi()` ...": holds: #128 is open and edits the reader.
40. B130-2, "Moves 12 and 15, which it also waited on, ...": holds: merged 2026-12-18 and 2026-12-19.
41. B130-3, "This move's new step keys names as #144 does, ...": holds: both functions at `R/records-columns.R:54` and `:86`.
42. T1, "Explored and drafted on 2026-12-19 in a session a ...": not checkable (a session's own record).
43. T2, "Mechanism decided in the draft:": holds.
44. T3, "#145 is a single.": holds.
45. T4, "No open batch edits `R/pk_fit_occupancy.R` or `R/pk_fit_multiscale.R`.": holds: the Touches lines of batches 17 and 18.
46. T5, "Its smallest remedy is help text, with no logged ...": holds, as A8.
47. T6, "a code change costs the logged run of each ...": holds: batch 17 says no logged run, batch 18 avoids one.
48. T7, "Which remedy is enough is settled at #145's own ...": holds.
49. T8, "#145 is not closed, though the fit already returns ...": holds: the original body asked that the docs say so.
50. T9, "The build corrects two issue bodies (`findings.md` has the ...": holds: both bodies edited 2026-12-20.
51. T10, "#145's says nothing in the returned object names the ...": holds of the body before the edit (its edit history).
52. T11, "its two proposed remedies stay, with a smaller one ...": holds: the two are options 2 and 3.
53. T12, "#130's still waits on move 15, which has merged.": holds of the body before the edit.
54. T13, "No new research issue: each file the research check ...": FALSE for one of "the two alignment files": finding 3. The rest holds.
55. T14, "The Plan review's corrections are folded (`review-plan.md`).": holds.
56. T15, "Pull request #144 merged while it ran, so the ...": holds: merged 20:11:28Z, the tick `9a42227` after it.
57. T16, "None. unmarked 1.5.2 is still CRAN's latest (#51), and ...": holds: closing references 121 and 15.
58. T17, "#135 and #140 closed with pull request #144.": holds.
59. T18, "No new move or batch, and no existing row ...": holds: the diff only adds lines.
60. T19, "No move can start now: move 13 (#130) waits ...": holds, as A4.
61. T20, "Finishing #128 is what frees one.": holds, as A4.
62. T21, "Single added:": holds.
63. T22, "#145, which sites `fitted$psi` holds where a site with ...": holds.
64. T23, "Model `sonnet`: a small, well-specified change with tests in ...": holds as the sweep's own wording for the model `sonnet`; it names no order as tested (occupancy's `fitted$p` is the one that is not).
65. T24, "It waits on nothing.": holds, as A20.
66. T25, "1. #121, by finishing pull request #128: built, and ...": holds, as A9.
67. T26, "It frees move 13, and #126.": holds: #126's bullet waits on #128.
68. T27, "2. #15, by finishing pull request #136: it conflicts ...": holds, as A9.
69. T28, "Its merge frees #137, and #132 once #128 has ...": holds: the bullets of #137 and #132.
70. T29, "3. #99, the one sentence in the removal article ...": holds: one line in each file.
71. T30, "#145 waits on nothing either.": holds.
72. T31, "No failure recurred since the last pass, so nothing ...": not checkable.
73. T32, "None.": holds.
74. T33, "`backlog_moves.sh lanes` prints the same line on the draft ...": holds: the same line from both files.
75. T34, "None to file.": holds.
76. T35, "Frozen set: 32 open issues, listed after pull request ...": holds.
77. T36, "Batched 4 (#59, #122, #123, #125), singles 24, umbrellas ...": holds: 4 + 24 + 2 + 1 + 1 = 32, the 24 counted by script.
78. T37, "None closed, none transferred, none left open in a ...": holds.
79. T38, "`backlog_moves.sh unplaced` on the draft names only #146.": holds, re-run.
80. T39, "public repo: the file and the umbrella bodies will ...": not checkable beforehand; the added lines of `planning/backlog.md` hold no private name.
81. F1, "Pull request #144 (move 15) merged at 20:11 UTC, ...": time holds; that the review was running is not checkable.
82. F2, "The set above was listed again after it, and ...": holds for the set.
83. F3, "`main` carries move 15's tick, so the branch starts ...": holds.
84. F4, "Changed since the last pass: under `R/`, `tests/` and ...": holds, as A3.
85. F5, "`pk_history_build()` still counts periods from midnight UTC (batch 17), ...": holds: line 269, and no such file.
86. F6, "No move is free: `backlog_moves.sh free` and `next` both ...": holds.
87. F7, "Move 13 waits on pull request #128, and move ...": holds.
88. F8, "Open pull requests (`git merge-tree` with `main`): #128 conflicts ...": holds, as A9.
89. F9, "#136 in `research/lessons.md`.": holds.
90. F10, "Neither touches `planning/backlog.md`, or the two fit files #145 ...": holds: both file lists.
91. F11, "Other repos: a code search of the organisation for ...": holds: 23 files outside this repository; none of the code reads `fitted$psi` (other models' `fitted` only).
92. F12, "#99: its sentence is still at `vignettes/removal.Rmd:527` and `research/recovery.md:1682`.": holds at both lines.
93. F13, "unmarked: 1.5.2 on CRAN.": holds.
94. F14, "A simulated survey of 60 sites and four visits, ...": holds, re-run.
95. F15, "`pk_fit_multiscale()` on 40 sites with sites 5 and 9 ...": holds, re-run.
96. F16, "Where else the kept sites are named: `fit$data$y` keeps ...": holds: re-run, and the row labels `pk_history_build()` gives its matrix.
97. F17, "Multi-scale also carries `fit$data$rows`": holds.
98. F18, "occupancy has no such element.": holds.
99. F19, "What the help says: both pages say of `states$site` ...": holds: both pages.
100. F20, "Neither says that `fitted` is in the same order, ...": holds: `man/pk_fit.Rd`'s list.
101. F21, "What is tested: `states$site$site` against the kept rows, in ...": holds: `test-pk_fit_occupancy.R:726` and `:261`, `test-pk_fit_multiscale.R:874` and `:875`.
102. F22, "Occupancy's `fitted$p` is held by its size alone where ...": holds: reversed, and every value set to one constant, all 51 pass.
103. F23, "What an edit costs: `recovery_code_digest("occupancy")` is unchanged by an ...": holds: a local variable renamed changed the digest; 17 and 24 rows.
104. F24, "What reads `fitted$psi`: the goodness-of-fit check simulates a survey ...": holds: `gof_simulate.pk_occupancy()`.
105. findings.md, the drafts of #145's two sections: word for word the live body, so finding 1's sentence is at line 99.
106. findings.md, the draft of #130's paragraph: word for word the live body; holds.
107. findings.md, the drafts of the paragraph, the bullet and the closing line: word for word `planning/backlog.md`; finding 2's sentence is at line 159.
108. review-plan.md item 6 (where the kept sites are named): holds, as F16 to F18.
109. review-plan.md item 12 (the help does not say the order is the same): holds, as F20.
110. review-plan.md item 14 and its note: holds: the note marks the claim wrong, and speaks of `fitted$psi` alone.
111. backlog.md, older paragraphs and bullets: no other line speaks of `fitted`'s order (`grep`).
