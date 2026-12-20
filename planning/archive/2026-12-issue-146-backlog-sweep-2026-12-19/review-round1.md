# Code-check round 1, branch `146-backlog-sweep-2026-12-19` against `origin/main` (f3aef49)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; and "Documentation Staleness" and the start of "A link to a repo-hosted artifact must be *tracked*, not merely present". The other headings were not read (no shape this diff uses).
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs", and the first part of "`gh` CLI". The others were not read.
- code-check-r.md, code-check-spatial.md: no heading read in full; the diff is prose and names no tool or pattern of theirs.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/findings.md:79 (and planning/active/review-plan.md:34, planning/backlog.md:478, and option 1 of #145's body) — `findings.md` says the tests do not hold that `fitted$psi` is in the order of the kept rows, and `review-plan.md` item 14 says "neither holds `fitted$psi` to that order". Both are false: each fit already has a test that does, on a survey with a site left out.
  - Occupancy: `tests/testthat/test-pk_fit_occupancy.R:261` compares `fit$fitted$psi` with `unmarked::predict()` on `y[-gone, ]`, 57 kept sites of 60 in order. Line 726 holds `states$site$site` to `which(kept)`.
  - Multi-scale: `tests/testthat/test-pk_fit_multiscale.R:871-875` computes each site's state by hand from `fit$fitted$psi`, by position, and compares it with `fit$states$site$estimate`, with site 11 left out. Line 874 holds `states$site$site` to the gap.
  - Shown red: in a detached worktree, `fitted = core$fitted` in each fit was changed to return `psi` reversed, and the two `test_that()` blocks were run with `testthat::test_file(desc = )`. Occupancy failed at line 261, multi-scale at lines 875 and 879. Unchanged, both blocks pass.
  - Why it matters: the `#145` bullet ("help text ... with a test that holds it") and #145's option 1 ("a test of each fit holds that order") give the test as part of the remedy, so the session that takes #145 writes two tests that exist. The smallest remedy is the help text and its example alone.
  - Fix: say in the bullet and in option 1 that the existing tests already hold the order, and correct the two planning sentences.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

No other claim was found false.

## Claims checked

`planning/backlog.md`, the `**Verified:**` paragraph:

1. "32 open issues": `gh issue list --state open` gives 32, the same numbers as the frozen set. Holds.
2. "moves 13 and 14 open": the only two unticked rows. Holds.
3. "the one open issue body this file placed nowhere, #145 (no comment)": `backlog_moves.sh unplaced` now names only #146; #145 has 0 comments. Holds. That every changed placed issue was read is the author's own record and was not checkable.
4. "`9a42227`, after move 15 merged in pull request #144": #144 merged 2026-12-19T20:11:28Z, and `9a42227` is the tick after it. Holds.
5. "what changed under `R/`, `tests/` and `data-raw/` since the last pass is that move's": `git log 9b3d87d..9a42227 -- R tests data-raw` lists only #140's commits and #144's merge. Holds.
6. "the periods counted from one UTC midnight ... are still in `pk_history_build()`": `origin <- floor(min(begin) / 86400) * 86400` in `history_by_days()`. Holds.
7. "no move can start", with the waits: `free` and `next` both print `NONE`; `prwaits` gives move 13 on #128; move 14 waits on 13. Holds.
8. "#145 ... 60 sites with three never visited: `fitted$psi` has 57 values and no names": re-run. Holds, and `states$site$site` lacks 3, 17 and 40.
9. "the help does not say what order they are in": both fit pages and `?pk_fit` read. Holds.
10. "`states$site$site`, each one's row of `y`": `fitted$psi` placed by it equals `plogis()` of the coefficients on the caller's own `elev`. Holds.
11. "on 40 sites with two never sampled, `pk_fit_multiscale()` does the same": re-run, 38 values, no names, gaps at 5 and 9. Holds.
12. "help text that says so changes no model's recovery digest": a help line added to each of the two files in turn changed none of the five digests. Holds.
13. "a change to what a fit returns or warns costs that model's logged run": a changed warning string changed occupancy's digest alone, and multi-scale's alone. Holds.
14. "#128 and #136 are open and each conflicts with `main`", with the files: `git merge-tree` against `9a42227` and `origin/main` lists exactly those. Holds.
15. "unmarked 1.5.2 is still CRAN's latest": `available.packages()`. Holds.
16. The five `research_check.sh` counts: re-run, the same five flags and counts. Holds.
17. "which pull request #136 revises": the file is in its diff. Holds.
18. "this pass is #146": its title. Holds.

The `#145` bullet:

19. "costs no logged run": item 12, and no test file is in `recovery_sources`. Holds.
20. "moves lines that the two alignment files cite": `research/bayesian_alignment.md` cites `R/pk_fit_occupancy.R` by line in 17 rows and `research/bayesian_alignment_multiscale.md` cites `R/pk_fit_multiscale.R` in 24; no other file under `research/` cites either by line. Holds.
21. The three other remedies cost both models' logged runs: each is code in both fits. Holds.
22. "plan it beside #81, #107, #139 and #38": #81 is the multi-scale fit's check, #107 and #139 are occupancy's fit, #38 is both. Holds.
23. "#83 edits rows of the same two alignment files": its body names rows in both. Holds.
24. "with a test that holds it": see the finding.

The closing line:

25. #135 and #140 closed by #144: its closing references are 135 and 140, and both are closed. Holds.

The issue bodies:

26. All six drafted blocks are in the live #145, #130 and `planning/backlog.md` word for word.
27. #145, "`fit$data$y` keeps the row names": re-run (`S1`, `S2`, `S4`, `S5`). Holds.
28. #145, option 2, `fit$data$rows` in multi-scale and not in occupancy: `names(fit$data)`. Holds.
29. #145, option 3, the goodness-of-fit check: `gof_simulate.pk_occupancy()` and `gof_simulate.pk_multiscale()` pass `fit$fitted$psi` with the kept `y`'s dimensions. Holds.
30. #145, the workaround: run as written, correct. Holds.
31. #145, option 1, "a test of each fit holds that order": see the finding.
32. #130: #138 and #144 are merged, its row waits on 12 and 15, and `records_key()` and `records_unit_label()` are in `R/records-columns.R`. Holds.

Other checks:

33. The parser reads the file: `next`, `free`, `lanes`, `prwaits` and `unplaced` print no `REFUSE` or `WARN`, and `lanes` is the same as on `9a42227`.
34. `findings.md`, no code outside this repository reads `fitted$psi`: the code search's five other hits hold no such line. Holds, within what the search indexes.
35. The placed counts (4, 24, 2, 1 and 1) add to 32, and `## Singles` names 24 open issues. Holds.
36. Added lines hold no private repository name or link, host or absolute home path.

Not run: `data-raw/bayesian_alignment_check.R`, which needs the two books' PDFs. That a moved line fails it was read in `data-raw/bayesian_alignment_check-model.R:331-348`.
