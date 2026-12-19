# Code-check round 4 (#142): terminal enumeration

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (all 14), table rows skipped. No
  heading under "Rules that stand alone", "Security" or "Spreadsheets and PDFs" names a tool or
  shape this diff uses (it is Markdown prose and one issue body).
- `code-check-shell.md`: two headings read, "`git diff a..b` compares TIPS; a change on `a` shows
  up as the branch's" and "A failed `git fetch` leaves the comparison you make next reading stale
  refs" (the review's own probes use both); the rest not read, since the diff holds no shell.
- `code-check-r.md`: none read; the diff holds no R. The one R script run (the simulation in
  `findings.md`) was re-run as written, not reviewed as code.
- `code-check-spatial.md`: none read; nothing spatial.

Index, diff and changed files read from file.

## Round 3's fixes against the code

- `R/pk_fit_occupancy.R` is in `recovery_sources$occupancy` only (`R/recovery.R:274-278`), so a
  term or coded refusal there costs at least occupancy's logged run: holds.
- The files every model's list shares are `R/utils.R`, `R/fit-object.R`, the four `R/pk_diag_*.R`,
  `R/recovery.R` and `data-raw/recovery_run.R` (`R/recovery.R:273-298`); "every model's run if a
  step the models share must change for it, which was not measured" is a condition, and holds as
  one.
- `check_terms()` is at `R/utils.R:60` and refuses `|` at `:64`; `R/utils.R` is in all five lists:
  "a change to the refusal of `|` in `R/utils.R` costs every model's" holds.
- `records_steps` is `R/records-columns.R:75`; `R/records-columns.R` is in `recovery_sources_none`
  (`R/recovery.R:300-303`), which no digest reads, and `tests/testthat/test-recovery-bundle.R:19-22`
  accepts a file listed in `records_steps`. A file listed in `recovery_sources_none` instead would
  edit `R/recovery.R`, which is in every digest (`R/records-columns.R:62-66`), so the condition
  "listed in `records_steps`" is the one that makes "costs none" true: holds.
- Help text: `recovery_code_digest()` digests `deparse(parse(..., keep.source = FALSE))`, which
  drops comments, and `tests/testthat/test-recovery-bundle.R` asserts "a comment and a blank line
  do not move it": "help text alone costs none" holds.

## Clean

No issues found.

## Enumeration

`planning/backlog.md`, the `**Verified:**` paragraph:

1. "2026-12-18 against 33 open issues": `gh api issues?state=open` less pull requests = 33, #142 included; the frozen set in `findings.md` lists 33. Holds.
2. "moves 13 to 15 open": `backlog_moves.sh list` gives 13 waiting, 14 open, 15 open, none ticked; the 2026-12-17 paragraph used the same form for unticked moves. Holds.
3. "a read of the two open issue bodies this file placed nowhere (#137, #139)": `backlog_moves.sh unplaced` on `9b3d87d`'s backlog prints #137 and #139; every other open issue but #142 is named there. Holds.
4. "and their comments (neither had any)": `comments` is 0 on both. Holds.
5. "and of every placed issue changed since the last pass": placed issues updated after 2026-12-17 are #130 and #140; `task_plan.md:48,65` record them read. A process claim, not re-executable. Holds as recorded.
6. "probed against `origin/main` `9b3d87d`": `git rev-parse origin/main` after a fetch that exited 0 = `9b3d87d2`. Holds.
7. "nothing under `R/`, `tests/`, `vignettes/` or `data-raw/` changed since the last pass's `711c941`": `git diff --name-only 711c941 9b3d87d -- R tests vignettes data-raw` is empty; `711c941` is the commit the 2026-12-17 paragraph names. Holds.
8. "so the placed issues' premises stand": the only other changes in that range are `planning/` and one lesson in `research/lessons.md`, which strengthens #132's premise. Holds.
9. "#137's three claims are still in `research/boundary.md`, `CLAUDE.md` and `research/dependencies.md`": at `9b3d87d`, `research/boundary.md:75-76,80`, `CLAUDE.md:309`, `research/dependencies.md:16,310`; `DESCRIPTION` imports chk, stats and utils. Holds.
10. "and on pull request #136's branch too": branch head `7519a47` (= the PR's head sha) has `research/boundary.md:76-77,81`, `CLAUDE.md:309`, `research/dependencies.md:13,290-291`. Holds.
11. "which edits the same three files": `pulls/136/files` lists all three. Holds.
12. "and corrects none of them": items 9 and 10. Holds.
13. "so #137 follows it": an ordering, agreeing with the #137 bullet. Holds.
14. "#139's premise holds: `check_terms()` (`R/utils.R`) refuses a `|` in either formula": `R/utils.R:60,64`; called on `psi` and `p` at `R/pk_fit_occupancy.R:197-198`. Holds.
15. "on 40 simulated surveys of 59 places over six years (a place standard deviation of 1.2 on the logit scale, a true slope of 0.8 for a place covariate)": the `findings.md` script, `n_place <- 59; yrs <- 6`, `one(1.2)`, `0.8 * x`, 40 reps. Holds.
16. "the slope averaged 0.60 with the place left out": script re-run now, `est_plain` 0.598. Holds.
17. "its standard error about a fifth under the spread of its estimates": re-run, `se_plain` 0.116 against an empirical sd of 0.144, ratio 0.81. Holds.
18. "and 0.74 with the place as a random intercept": re-run, `est_re` 0.741. Holds.
19. "whose 95% interval covered 0.8 in 95% of fits": re-run, 0.95 of 40. Holds.
20. "the second fits were `unmarked::occu()`'s own, `(1 | place)` in its formula": script line `occu(~1 ~ x + (1 | place), umf)`. Holds.
21. "so the package peek already wraps is an option that #139's body did not list": `R/pk_fit_occupancy.R:341` fits with `unmarked::occu()`; the body before this branch's edit had options 1 to 3 (anchor accepted at round 3). Holds.
22. "both are singles": both are under `## Singles`; `backlog_moves.sh unplaced` on the branch prints neither. Holds.
23. "#139's gate is whether the term is fitted in peek, handed on or refused": maps onto the body's options 1 and 4, 2, and 3. Holds.
24. "fitting or refusing it in `pk_fit_occupancy()` costs at least occupancy's logged run": see round 3's fixes, first bullet. Holds.
25. "which no open move pays for": batches 17 to 19's Touches lines name no file in `recovery_sources$occupancy` (their `R/` files are in `recovery_sources_none`, `records_steps`, `records_readers` or new); move 14's bundle is richness's. Holds.
26. "and #137 is prose": #137's body names `research/*.md` and `CLAUDE.md` only, none in any recovery list. Holds.
27. "move 15 is planned and parked on its branch (#140)": `140-backlog-move-15-latin-1-names-in-the-his` on origin at `7ce13ed`, "Initialize PWF baseline for #140 (parked)". Holds.
28. "pull requests #128 and #136 are open": `pulls/128` and `pulls/136` state open. Holds.
29. "and each conflicts with `main`, #128 in `NEWS.md` and `research/lessons.md`, #136 in `research/lessons.md`": `git merge-tree --write-tree --name-only origin/main <head>` lists exactly those; `mergeable_state` dirty on both. Holds.
30. "unmarked 1.5.2 is still CRAN's latest (#51)": `available.packages()` from the CRAN cloud mirror gives 1.5.2. Holds.
31. "`research_check.sh` flagged `research/recovery.md` (24,071 words, #65), `research/lessons.md` (6,869, #132), `research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221) and `research/dependencies.md` (3,080 on `main`": run now on `research/`, which the branch leaves as `9b3d87d` has it: those five counts exactly, each `FLAG words`; #65 and #132 are the consolidation issues. Holds.
32. "which pull request #136 revises": `research/dependencies.md` is in `pulls/136/files`. Holds.
33. "no new issue · no closure proposed": a decision record; the highest open issue is #142. Holds.
34. "this pass is #142": #142 is "Backlog sweep 2026-12-18". Holds.

`planning/backlog.md`, the #137 bullet:

35. "three stale claims, in `research/boundary.md`, `research/dependencies.md` and `CLAUDE.md`": #137's body. Holds.
36. "prose only, with no logged run": no file #137 names is in any recovery list. Holds.
37. "after pull request #136, which edits the same three files": item 11. Holds.
38. "and rewrites the paragraph around its claim in `research/dependencies.md`": the PR rewrites the paragraph holding the CRAN sentence (`9b3d87d` `:309-311`, branch `:289-291`); the claim's other sentence, "two dependencies now" (`:16`, branch `:13`), keeps its paragraph. True of one of the claim's two sentences; the instruction it supports, read each again on `main`, covers both. Holds.
39. "so each is read again on `main` first": an instruction. Holds.
40. "(model: sonnet)": a decision. Holds.

`planning/backlog.md`, the #139 bullet:

41. "a survey that visits the same place in several years, fitted with covariates": #139's title and Problem. Holds.
42. "its gate is the owner's: a random intercept through `unmarked::occu()`, which peek already wraps": option 4; item 21. Holds.
43. "one through another package": option 1. Holds.
44. "a helper that hands the history to spOccupancy": option 2. Holds.
45. "or the limit documented and refused": option 3. Holds.
46. "A term or a coded refusal in `pk_fit_occupancy()` costs at least occupancy's logged run": item 24. Holds.
47. "and a term also a recovery design of its own": `CLAUDE.md`, "Recovery is tested live" (a model's designs in `R/recovery-<model>.R`, in its sources). Holds.
48. "and every model's run if a step the models share must change for it, which was not measured": round 3's fixes, second bullet. Holds as a condition.
49. "a change to the refusal of `|` in `R/utils.R` costs every model's": round 3's fixes, third bullet. Holds.
50. "a helper in a file of its own listed in `records_steps` (`R/records-columns.R`) ... costs none": round 3's fixes, fourth bullet. Holds.
51. "or help text alone, costs none": round 3's fixes, fifth bullet. Holds.
52. "If it is built in the fit, plan it beside #107 and #38 where those are also a yes, since each edits the same fit": #107's body refits inside `pk_fit_occupancy()` with `occuPEN()`; #38's is a fit told its stopping rule, on occupancy's check (#21). Holds.
53. "a helper comes after move 13, which settles what a history's column is": batch 17's gate is "#123's columns", and batch 18 reads "move 13's answer on what a column is". Holds.
54. "(model: fable then opus)": a decision. Holds.

#139's live body (read now; `updated_at` 2026-12-18T18:30:46Z, author association OWNER):

55. "The same random intercept through `unmarked::occu()`, which `pk_fit_occupancy()` already wraps": item 21. Holds.
56. "and which takes `(1 | place)` in its formulas": the script's `psi` term; a probe `occu(~1 + (1 | g) ~ 1, ...)` returned a `p` group sigma. Holds.
57. "so no new dependency": unmarked is in `Suggests` (`DESCRIPTION:40`), and its own Imports already hold reformulas and TMB. Holds.
58. "On 40 simulated surveys of 59 places over six years (eight visits, detection 0.4, a place standard deviation of 1.2 on the logit scale, a true slope of 0.8 for a covariate measured at the place, unmarked 1.5.2)": script `J <- 8`, `0.4 * z`, `x <- xp[place]`; installed unmarked 1.5.2. Holds.
59. "the slope averaged 0.60 with the place left out": item 16. Holds.
60. "its standard error about a fifth under the spread of its estimates": item 17. Holds.
61. "and 0.74 with it in": item 18. Holds.
62. "whose 95% interval covered 0.8 in 95% of fits": item 19. Holds.
63. "That is one setting and forty surveys, so it shows the direction and is no coverage to quote": a scope statement matching the run. Holds.
64. "Not measured: whether peek's own steps hold for such a fit (the search on an orthogonal form, the boundary check, the goodness-of-fit bootstrap, `predict()`)": `findings.md`, "#139 measured", holds only the two unmarked fits. Holds.
65. "Of the packages option 1 names, `research/dependencies.md` records ubms as not taken, since it needs Stan": `research/dependencies.md:184` ("needs Stan | not taken"). Holds.
66. "What each costs: a term or a coded refusal in `pk_fit_occupancy()` costs at least occupancy's logged recovery run": item 24. Holds.
67. "and a term a recovery design of its own": item 47. Holds.
68. "and every model's run if a step the models share must change for it, which was not measured": item 48. Holds.
69. "a change to the refusal of `|` in `R/utils.R` costs every model's run": item 49. Holds.
70. "a helper in a file of its own listed in `records_steps` (`R/records-columns.R`), or help text alone, costs none": items 50 and 51. Holds.

70 lines; 70 hold, 0 false, 0 wider than their evidence.

## Other checks

- Machine-local paths: `git diff 9b3d87d...HEAD` added lines grepped for home, temp and volume
  prefixes, a tilde path, `$HOME` and host labels: one hit, the bare prefix inside the
  `git grep` command in `review-round2.md` (accepted). #139's live body has none. No added line
  names a private repo or a `name#N` other than `peek#`.
- Parser: `backlog_moves.sh list`, `next`, `free`, `lanes`, `prwaits` and `unplaced` read the
  branch's `planning/backlog.md` with no `REFUSE` or `WARN`; `next` gives `/planning-init #140`.
  The only added lines that open with a block marker are the two intended `## Singles` bullets.
