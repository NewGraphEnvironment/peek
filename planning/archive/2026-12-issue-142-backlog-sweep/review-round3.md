# Code-check round 3, branch `142-backlog-sweep-2026-12-18` against `origin/main` (9b3d87d)

## Checklist read

- code-check-python.md: read in full.
- code-check.md: read the prose of all 14 H3s under `## Mechanisms`, with table rows and evidence blocks skipped. The other 25 headings were not read, because none names a shape this diff uses.
- code-check-r.md, code-check-shell.md and code-check-spatial.md: no heading read (136, 77 and 101 unread). The diff is Markdown prose plus one R snippet in `findings.md`, which rounds 1 and 2 re-ran. No heading in these three files names a tool or pattern the diff uses.

## What was verified (read-only, 2026-12-18)

- **Branch and origin:** HEAD is `0e4dfc0`. origin's branch is still `5644726`, and `origin/main` is still `9b3d87d`.
- **Open issues:** 33, with pull requests excluded. #137 and #139 each have 0 comments.
- **Since `711c941`:** outside `planning/archive/`, only `planning/backlog.md` and `research/lessons.md` changed. "The placed issues' premises stand" holds on the whole tree, not only on the four directories named.
- **#137's three claims:**
  - On `main` they sit at `research/boundary.md:75-76` and `:80`, `CLAUDE.md:309`, and `research/dependencies.md:16` and `:310`.
  - Every one is still present on #136's head `7519a47`.
  - #136 edits all three files. Its `CLAUDE.md` hunk is at line 317 onward, in the Boundary section. In `research/dependencies.md` it rewrites both the "What was decided" paragraph and the crate paragraph around the claims.
- **PRs #128 and #136:**
  - Both are open and `dirty`, with heads `5216b45` and `7519a47`.
  - `git merge-tree` conflicts in `NEWS.md` and `research/lessons.md` for #128, and in `research/lessons.md` only for #136.
- **Move 15:** its branch is on origin.
- **unmarked:** 1.5.2 locally and on CRAN. #51 is the issue about a newer unmarked.
- **"No new dependency":** unmarked 1.5.2 already imports reformulas and TMB, which its random effects use, so the claim holds.
- **`research/dependencies.md`:** it records ubms as "needs Stan … not taken", as #139's body says.
- **`check_terms()`:** at `R/utils.R:60`, it refuses `|` and `||`. It is called at `R/pk_fit_occupancy.R:197-198` and `R/pk_fit_multiscale.R:235`.
- **#38 and #107:** both would change the occupancy fit. #38 adds an argument on the fit, and #107 adds an `occuPEN()` refit inside it. "Each edits the same fit" holds.
- **#139's live body:** its three added paragraphs match `findings.md`'s draft exactly, compared by script after unwrapping.
- **Local paths:** `git grep` for absolute home, temp or host patterns over `planning/active` and `planning/backlog.md` at HEAD finds only review-round2.md:42. That line is the accepted bare prefix inside a `git grep` command. No commit in `origin/main..HEAD` adds an account path. Round 2's file loss is confirmed.

## Findings

- **[severity: fragile]** planning/backlog.md:457 (the `- #139:` bullet), #139's live body (the "What each costs" paragraph) and its drafted copies at planning/active/findings.md:133-135 and :173. All three say "a helper in a file of its own … costs none". That holds only when the new file is listed in `records_steps` or `records_readers`, both in `R/records-columns.R`, which no digest reads.
  - `tests/testthat/test-recovery-bundle.R` forces every new file under `R/` into one of four lists. The fourth, `recovery_sources_none`, is a vector in `R/recovery.R`, and that file is in all five models' `recovery_sources`.
  - `recovery_code_digest()` deparses the parsed code, so adding a name to that vector moves every model's digest. A helper placed there costs all five logged runs.
  - `findings.md`'s own probe stated the condition: "a helper in a file of its own listed in `records_steps` … moves none". The bullet and the body dropped it.
  - The owner weighs these costs at #139's gate. The session that builds the helper reads "costs none" and may list the file in the first list the test names.
  - Fix: "a helper in a file of its own, listed in `records_steps` (`R/records-columns.R`), … costs none".
  - The wording came in with the plan review's fold (review-plan.md finding 1), not with round 1's or round 2's changes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:457 and :111-112 (the `**Verified:**` paragraph's "fitting or refusing it in `pk_fit_occupancy()` costs a logged run"), #139's live body (the "What each costs" paragraph) and findings.md:133-135. Each states a term's cost flatly as occupancy's logged run (singular). The option 4 paragraph just above it in #139's body says the opposite is open: "Not measured: whether peek's own steps hold for such a fit (the search on an orthogonal form, the boundary check, the goodness-of-fit bootstrap, `predict()`)."
  - Those steps live in `R/utils.R` (`design_build()`, `design_search()`), `R/fit-object.R` (`fit_checked()`, `predict.pk_fit()`), `R/pk_diag_boundary.R` and `R/pk_diag_gof.R`. All of these are in every model's `recovery_sources`.
  - Admitting the term without touching `R/utils.R` also needs the fit to strip the bar before its `check_terms()` calls (`R/pk_fit_occupancy.R:197-198`) and before `design_build()`'s `model.frame()`.
  - So occupancy's run is a floor, and every model's run is the cost wherever any of those shared steps must change, which is unmeasured.
  - Stated flatly, the sentence ranks "a term in the fit" as cheaper than "a change to the refusal of `|` in `R/utils.R`". The owner would act on that ranking at #139's gate.
  - Fix: "costs at least occupancy's logged run, and every model's if a shared step (`R/utils.R`, `R/fit-object.R`, the diagnostics) must change, which was not measured". In the `**Verified:**` paragraph, say "at least one logged run".
  - Same origin as the finding above: the plan review's fold, untouched by rounds 1 and 2.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Mechanism and enumeration

**The mechanism.** A sentence is compressed or carried over from a source written for another context. It keeps that context's condition or anchor implicitly, and loses it on the page. Each earlier check compared the sentence with its own source, never with the property the sentence now asserts or the reader who now meets it. The source and the copy agree by construction, so the check could not fire. Three cases:

- **Round 1, the coverage pair.** It was carried from the simulation table as proof of "too narrow". Its condition, that the two fits estimate different slopes, stayed in the table.
- **Round 1, "the third claim".** It took its order from #137's list, not from the bullet it sat in.
- **Round 2, the path.** A reply pointer meant for a chat landed in a committed file.

This round's two findings are the same mechanism, applied to the cost sentences compressed from the plan review's finding 1 and from `findings.md`'s probe. One dropped the `records_steps` condition. The other stated a floor as the cost, beside a paragraph saying the excess was not measured.

**Every place it reaches:**

`planning/backlog.md`, the `**Verified:**` paragraph:

| clause | verdict |
|---|---|
| "33 open issues, moves 13 to 15 open" | holds (live count 33; the Moves table shows 13 to 15 unticked) |
| "two open issue bodies this file placed nowhere (#137, #139) and their comments (neither had any)" | holds (0 and 0) |
| "every placed issue changed since the last pass" | not re-derivable here; no contrary evidence |
| "nothing under `R/`, `tests/`, `vignettes/` or `data-raw/` changed since … `711c941`, so the placed issues' premises stand" | holds (whole-tree diff outside the archive: `planning/backlog.md` and `research/lessons.md` only) |
| "#137's three claims are still in …, and on pull request #136's branch too, which edits the same three files and corrects none of them" | holds (round 1's anchor fix not involved) |
| "#139's premise holds: `check_terms()` … refuses a `|` in either formula" | holds |
| the simulation sentence (round 1's change (1)): 0.60, "about a fifth under" (0.116/0.144 = 0.81), 0.74, 95% coverage | holds against the table. Note: with 40 surveys the spread 0.144 has a 95% range of about 0.118 to 0.185, so "a fifth under" is a point estimate. The paragraph names the 40 surveys, and the body hedges. |
| "the second fits were `unmarked::occu()`'s own … an option that #139's body did not list" | holds as of the read. Its anchor is the body before this branch edited it, and a reader after the merge finds option 4 there; harmless |
| "#139's gate is whether the term is fitted in peek, handed on or refused" | holds |
| "fitting or refusing it in `pk_fit_occupancy()` costs a logged run that no open move pays for" | **finding 2**: a floor stated as the cost |
| "#137 is prose" | holds |
| "move 15 is planned and parked on its branch (#140)" | holds (branch on origin) |
| "pull requests #128 and #136 are open and each conflicts with `main`, #128 in `NEWS.md` and `research/lessons.md`, #136 in `research/lessons.md`" | holds (merge-tree, today) |
| "unmarked 1.5.2 is still CRAN's latest (#51)" | holds |
| the `research_check.sh` word counts | accepted at round 1; not re-run |
| "no new issue · no closure proposed · this pass is #142" | holds |

`planning/backlog.md`, the `- #137:` bullet (round 1's change (2)):

| clause | verdict |
|---|---|
| "three stale claims, in `research/boundary.md`, `research/dependencies.md` and `CLAUDE.md`" | holds (the issue's three bullets) |
| "prose only, with no logged run" | holds |
| "after pull request #136, which edits the same three files" | holds |
| "rewrites the paragraph around its claim in `research/dependencies.md`" | holds. #136 rewrites both paragraphs that hold #137's `research/dependencies.md` statements. The sentence names one, and "each is read again on `main` first" covers the other. Not over-wide |

`planning/backlog.md`, the `- #139:` bullet:

| clause | verdict |
|---|---|
| the four options | holds (they map to the body's options 4, 1, 2 and 3) |
| "A term or a coded refusal in `pk_fit_occupancy()` costs occupancy's logged run" | **finding 2** |
| "a term also a recovery design of its own" | holds |
| "a change to the refusal of `|` in `R/utils.R` costs every model's" | holds (`R/utils.R` in all five lists) |
| "a helper in a file of its own … costs none" | **finding 1** |
| "or help text alone, costs none" | holds (`keep.source = FALSE`) |
| "plan it beside #107 and #38 … since each edits the same fit" | holds |
| "a helper comes after move 13, which settles what a history's column is" | holds (per the plan review; not re-read) |

#139's live body:

| place | verdict |
|---|---|
| option 4, "which `pk_fit_occupancy()` already wraps and which takes `(1 | place)` in its formulas, so no new dependency" | holds (reformulas and TMB already in unmarked's Imports) |
| option 4, the setting and numbers (round 1's change (1)) | holds against the table |
| option 4, "one setting and forty surveys … no coverage to quote", "Not measured: …" | holds |
| "Of the packages option 1 names, `research/dependencies.md` records ubms as not taken, since it needs Stan" | holds |
| "What each costs", the term or coded refusal | **finding 2** |
| "What each costs", `R/utils.R` costs every model's run | holds |
| "What each costs", the helper | **finding 1** |
| "What each costs", help text | holds |

Machine-local paths, every line of every added file:

| file | verdict |
|---|---|
| planning/active/findings.md | clean |
| planning/active/progress.md | clean (the resume block uses `git rev-parse --show-toplevel` and a relative `../peek-142`) |
| planning/active/task_plan.md | clean |
| planning/active/review-plan.md | clean |
| planning/active/review-round1.md | clean (round 2's change (3) confirmed: the last line is the Rule line) |
| planning/active/review-round2.md | line 42 holds only the accepted bare prefix |
| planning/backlog.md (added lines) | clean |
| branch history | no commit in `origin/main..HEAD` adds an account path |

The index, the diff and the changed files were read from file.
