# Code-check round 2, branch `146-backlog-sweep-2026-12-19` against `origin/main` (f3aef49)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows and evidence blocks skipped; and "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it". The other headings were not read.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs", and the first part of "`gh` CLI". The others were not read.
- code-check-r.md, code-check-spatial.md: no heading read in full; the diff is prose and uses none of their tools.
- index, diff and changed files read from file: the diff in full; `planning/backlog.md` in full; the index as it stands in `CLAUDE.md`, whose lines are the same.

## Findings

- **[severity: fragile]** planning/backlog.md:478 (and the same words in planning/active/findings.md:105 and :157, and option 1 of #145's live body) — round 1's fix says too much for occupancy. The remedy is help text that says `fitted` (the whole list) follows the order of `states$site$site`, "which a test of each fit already holds"; #145's body adds "on surveys with a site left out". That is true of `fitted$psi` in both fits and of multi-scale's `fitted$p`. It is not true of occupancy's `fitted$p`, whose rows are sites too: with a site left out, `tests/testthat/test-pk_fit_occupancy.R:262` holds its size and nothing holds its order.
  - Shown: in a detached worktree, the fit was changed to return `fitted$p` with its rows reversed only where a site was left out. On a survey with site 3 never visited and a visit covariate, `fitted$p` no longer matched the rows `states$site$site` names (it does on the unchanged code). `test-pk_fit_occupancy.R` still passed (51 tests, 424 expectations, 0 failed), and so did `test-penalty-units.R`, `test-pk_diag_boundary.R`, `test-pk_diag_convergence.R`, `test-pk_diag_gof.R` and `test-recovery-occupancy.R`. The controls went red: the same change to occupancy's `fitted$psi` failed "a site with no visit is left out, ...", and to multi-scale's `fitted$p` failed "each state's probability is the model's, by hand, ...".
  - Why it matters: the session that takes #145 writes a sentence about all of `fitted` and, told that tests hold it, adds none, so half of what occupancy's help would promise is unguarded. The code is right today; only the claim about the tests is wrong.
  - Fix: narrow it to what was measured. In the bullet and option 1, say that a test of each fit already holds `fitted$psi`'s order, and that occupancy's `fitted$p` with a site left out is held by its size alone, so one expectation there goes with the help text. `findings.md`, "What is tested", already says `fitted$psi` and is right.
  - This line was already changed once, by round 1's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other claim was found false.

## Claims checked

The last fix:

1. `fitted$psi`'s order is held by a test of each fit, on a survey with a site left out: reversed, it fails `test-pk_fit_occupancy.R` ("a site with no visit is left out, ...") and `test-pk_fit_multiscale.R` ("each state's probability is the model's, by hand, ..."). Unchanged, both files pass. Holds.
2. The same of all of `fitted`: see the finding.
3. `findings.md`, "What is tested", and `review-plan.md` item 14's note: both speak of `fitted$psi`. Hold.
4. `task_plan.md`, the #145 decision, "help text, with no logged run": the digest is over `deparse(parse(keep.source = FALSE))`. Holds.
5. The drafted blocks against the live #145, #130 and `planning/backlog.md`: all six word for word.

Elsewhere in the file, and the live bodies, against the new text:

6. 32 open issues, the frozen set's numbers; `unplaced` names only #146. Holds.
7. `next` and `free` print `NONE`; `prwaits` gives move 13 on pull request #128; `lanes` gives 13 and 14, ordered. They agree with the paragraph, the Moves rows and #130's and #131's bodies.
8. #128 and #136 are open, and `git merge-tree` with `origin/main` lists the files the paragraph names. Neither edits the two fit files or `planning/backlog.md`. Holds.
9. #130's body and batch 17: same members, Touches and gate; `records_key()` and `records_unit_label()` are in `R/records-columns.R`. No contradiction.
10. #132's bullet (waits on #128 and #136): both edit `research/lessons.md`. Holds; the word count is 7,211.
11. #137's bullet: its three claims are still in `research/boundary.md`, `CLAUDE.md` and `research/dependencies.md`, and #136 edits all three. Holds.
12. #38, #81, #107 and #139 as neighbours of #145's code options: #38 changes both fits, #81 multi-scale's check, #107 and #139 occupancy's fit. No body contradicts the bullet.
13. #83: its body names `no_false_positive` in the pattern file and in multi-scale's, and `bar_refuses` and `standard_rule` beside it. "Edits rows of the same two alignment files" holds.
14. The lines an added help line moves: 17 rows of `research/bayesian_alignment.md` and 24 of `research/bayesian_alignment_multiscale.md` cite the two files by line, and `data-raw/bayesian_alignment_check-model.R` fails a row whose line has moved. No test or other record holds them by line. Holds.
15. Neither fit's help, nor `?pk_fit`, says what order `fitted` is in. Holds.
16. #145's options and costs: `rows` is in multi-scale's `data` and not in occupancy's; both simulators read `fitted$psi` beside the kept `y`. Holds.
17. No open batch's Touches line names `R/pk_fit_occupancy.R` or `R/pk_fit_multiscale.R`, so #145 waits on nothing. Holds.
18. The closing line: #144 merged and closes #135 and #140; both are closed. Holds.
19. The placed counts (4, 24, 2, 1 and 1) add to 32, and `## Singles` names 24 open issues. Holds.
20. #99's sentence is still in `vignettes/removal.Rmd` and `research/recovery.md`. Holds.
21. The added lines hold no absolute home path, host or address.

Not run: `data-raw/bayesian_alignment_check.R`, which needs the two books' PDFs; `research_check.sh` and CRAN's unmarked version, which round 1 checked.
