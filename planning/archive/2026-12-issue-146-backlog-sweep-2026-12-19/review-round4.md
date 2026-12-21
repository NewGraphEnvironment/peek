# Code-check round 4, branch `146-backlog-sweep-2026-12-19` at `85b187e` against `origin/main` (f3aef49)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other 23 H3s were not read.
- code-check-r.md: "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`data.frame()` recycles a scalar against a zero-length column", "Tests that silently do not run", and the first 3,500 bytes of "testthat counts an uncaught error under `error`, not `failed`", "A `data-raw/` script must load the source tree, not the installed package" and "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file". The others were not read.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A failed `cd` lets every later command run in the directory you were already in", and the first 3,500 bytes of "A verification command can be shadowed by a shell function or alias". The others were not read.
- code-check-spatial.md: no heading read; the diff uses none of its tools.
- index, diff and changed files read from file

## Clean

No issues found.

One bound on scope, noted and not a finding: a join or an index by row number puts values on the wrong sites only where a site left out comes before a kept one. With the last two of 60 sites left out, both gave 58 right and none wrong (members 9 and 14). It changes no remedy, cost or order of work, and member 14 is the issue's opening line, which the branch did not write.

## What was run

In detached worktrees, since removed. The binds, on real fits (values wrong, of those placed):

| bind | 60 sites, 3 left out (3, 17, 40) | 60 sites, 30 left out | 60 sites, the last 2 left out |
|---|---|---|---|
| `$<-`, `[[<-`, `[,"psi"]<-`, `cbind()`, `data.frame()`, `transform()` on a data frame | stop | recycle, 58 of 60 wrong | stop |
| tibble `$<-`, `dplyr::mutate()`, `dplyr::bind_cols()`, `data.table::set()` | stop | stop | stop |
| `merge()`, `dplyr::left_join()` by row number, index `psi[i]` | no error, 55 of 57 wrong | no error, 29 of 30 wrong | no error, none wrong |

With one site kept of 60, every column form recycles. `pk_fit_multiscale()`, 40 sites with 5 and 9 never sampled: `$<-` and `mutate()` stop, the join by row number has 34 wrong with no error.

The costs, by `recovery_code_digest()` for all five models:

| change | digests changed |
|---|---|
| a help line in either fit, or in both with an example line | none |
| `rows` added to occupancy's `data` | occupancy |
| the rows returned a second time by multi-scale | multi-scale |
| the rows named in a fit's warning, each fit in turn | that model's |
| `fitted` replaced by a value for every site, each fit in turn | that model's |

The tests, changed only where a site is left out: occupancy as it is, 51 tests, 0 failed; `fitted$psi` reversed, 1 failed; `fitted$p`'s rows reversed, 0 failed. Multi-scale as it is, 55 tests, 0 failed (1 skipped); `fitted$psi` reversed, 1 failed.

Not run: `data-raw/bayesian_alignment_check.R`, which needs the two books' PDFs; `data-raw/bayesian_alignment_check-model.R:331-352` was read.

## Enumeration

40 members: 29 built by script, and 11 copies elsewhere. The 29 are every sentence on an added line of `git show -U0 85b187e` for `planning/backlog.md`, `findings.md` and `task_plan.md`, and every sentence of #145's live body, split at sentence ends, `;` and ` · `, with repeats merged. The copies are from a `grep` of `planning/` for `fitted`, `states$site`, `data$rows`, `alignment` and `logged run`, archive and review files left out. None is false; one is not checkable (17).

Members 1 to 7 are the #145 bullet, at `planning/backlog.md:478` and in its draft at `findings.md:159`:

1. "#145: which sites `fitted$psi` holds, where a site with no visit was left out": holds (a heading).
2. "`states$site$site` already gives each one's row of `y`, so the smallest remedy is help text ...": holds: in both fits it equals the rows kept, and `fitted$psi` equals the coefficients' prediction at those rows.
3. "That costs no logged run, but it moves lines that the two alignment files cite ...": holds: no digest changes; 17 rows of the pattern file cite `R/pk_fit_occupancy.R:<line>`, 24 of the multi-scale file cite `R/pk_fit_multiscale.R:<line>`, no other file in `research/` cites either by line, and the check fails a moved one.
4. "Its gate is whether that is enough: the rows beside `fitted`, a warning ..., or a value for every site ... is a code change, and costs the logged run of each model changed (multi-scale already returns the rows, in `fit$data$rows`)": holds (NEW in round 3's fix): each remedy, in each fit, changed that model's digest and no other; `names(fit$data)` has `rows` in multi-scale, identical to `states$site$site`, and not in occupancy.
5. "if one is chosen, plan it beside #81, #107, #139 and #38 where those are also a yes.": holds: all open; #81 is multi-scale's check, #107 and #139 occupancy's fit, #38 both.
6. "#83 edits rows of the same two alignment files.": holds: its body names `no_false_positive` and `standard_rule` in both.
7. "It waits on nothing (model: sonnet).": holds: neither open pull request's files hold a fit file, an alignment file or `planning/backlog.md`.

Members 8 to 11 are in #145's `## Problem` and its draft at `findings.md:99`:

8. "The fit does say which rows were kept: ...": holds: as 2; `rownames(fit$data$y)` is the caller's names at those rows, in both fits.
9. "But neither `fitted$psi` nor the help says the two are in the same order, so code that matches ... by row number, as a join or an index does, puts values on the wrong sites, with only the warning to show for it.": holds (NEW): `names(fitted$psi)` is NULL; no line of the three help pages that has `fitted` states an order; join and index give wrong values and no error. Exception: where only the last sites are left out (above).
10. "Adding it to the table as a column usually stops with an error, since the lengths differ.": holds (NEW), "usually" included: base forms stop unless the number kept divides the number of sites, the tibble, dplyr and data.table forms unless one site is kept.
11. "`pk_fit_multiscale()` is the same for a site with no sample.": holds: 38 values, no names, the warning, the join and the column as in occupancy.

Member 12 is `task_plan.md:27-30`:

12. "No new research issue: each file ... or was settled at an earlier pass (the removal alignment file by the owner's word, the pattern's by the floor recorded when #64 closed).": holds (NEW): `planning/backlog.md:19-20`, `:35-39` and `:48-50`.

Members 13 to 29 are the rest of #145's live body:

13. "If we do it: a caller can line `fitted$psi` up ...": holds.
14. "If we never do: a caller that maps or joins ψ by row position gets values on the wrong sites whenever any site has no visit left ...": holds, with the exception of 9; not the branch's sentence.
15. "## Problem": a heading.
16. "`pk_fit_occupancy()` drops a site whose visits are all missing ...": holds: `R/pk_fit_occupancy.R:245-255`; 57 values for 60 rows.
17. "Seen on a 4-species electrofishing fit where 31, 5, 4 and 6 sites ...": not checkable here (the reporter's data).
18. "## Proposed solution Options, smallest first:": holds: no logged run, then an element or a message, then a changed shape.
19. "Help text: `?pk_fit_occupancy` and `?pk_fit_multiscale` say that `fitted` is in the order ...": holds as the order the help would state.
20. "The tests already hold `fitted$psi` to that order in both fits.": holds: reversed, one test fails in each file.
21. "They do not hold the rows of occupancy's `fitted$p` ... (reversed, they fail no test in ...)": holds: 0 of 51.
22. "No logged recovery run, since the digest reads code and not comments.": holds, the example line included.
23. "The lines that [the two files] cite move, so those rows are updated and the alignment check is run.": holds, as 3.
24. "The kept rows' indices returned beside `fitted$psi` (multi-scale already has them in `fit$data$rows`, occupancy does not), or named in the warning.": holds, as 4; each warning gives a count only.
25. "A row per input site, `NA` for a dropped one.": holds (an option).
26. "The goodness-of-fit check simulates from `fitted$psi` beside the kept rows, so it changes too.": holds in both fits: with a value for every site in place, `gof_simulate()` stops, "`psi` must not have any missing values."
27. "Options 2 and 3 change code, and cost the logged recovery run of each model changed.": holds, as 4.
28. "Until then a caller can write `psi <- rep(NA_real_, nrow(y))": holds, run as written.
29. "psi[fit$states$site$site] <- fit$fitted$psi`, with no need to drop rows before the call.": holds, run as written, in both fits: `NA` at the sites left out alone.

The copies:

30. `planning/backlog.md:130-133` and its draft, "help text that says so changes no model's recovery digest ..., and a change to what a fit returns or warns costs that model's logged run": holds, and agrees with 3 and 4.
31. `planning/backlog.md:126-130` and its draft, the premise measured on both fits: holds, as 2 and 11.
32. `planning/backlog.md:477`, #139's bullet, "or help text alone, costs none" and "costs at least occupancy's logged run": holds, and agrees with 3 and 4.
33. `planning/backlog.md:19-20`, `:35-39` and `:48-50`, whose word settled the two files: dated records, and agree with 12.
34. `task_plan.md:18-21`, "Its smallest remedy is help text, with no logged run; a code change costs the logged run of each model changed": holds, as 3 and 4.
35. `task_plan.md:24-26`, "its two proposed remedies stay, with a smaller one before them and what each costs": holds of the live body.
36. `findings.md:73-75`, "Multi-scale also carries `fit$data$rows`; occupancy has no such element": holds, as 4.
37. `findings.md:76-83`, what the help says and what is tested: holds, as 9, 20 and 21.
38. `findings.md:84-88`, what an edit costs: holds, as 3 and 4.
39. `findings.md:89-90`, what reads `fitted$psi`, "so a value for every site passed in changes that too": holds, as 26.
40. `findings.md:94-95`, the old sentence with "by position silently misaligns": a quotation of what was replaced, marked so.

Agreement between copies: by script, the drafts of #145's two sections are in its live body word for word, #130's paragraph is in #130's, and the paragraph, the bullet and the closing line are in `planning/backlog.md`. The whole backlog diff removes no line; `backlog_moves.sh` gives `next` and `free` as NONE, 13 on #128 and 14 on 13, as its text says; #135 and #140 closed with #144 on 2026-12-19. No line of the file contradicts another on #145.
