# Progress — Occupancy that shows it recovers the truth, and the pattern every model follows (#3)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user. The first plan (five models, one PR) was
  rejected as too large; the approved plan narrows #3 to occupancy and the pattern, and files
  four issues for the other models.
- Created branch `3-models-that-show-they-recover-the-truth` off origin/main (`ffdc876`)
- Scaffolded PWF baseline from issue #3 with approved phases
- Next: start Phase 0
- Plan review spawned in the background at 23:03 UTC (Plan agent, findings to
  `planning/active/review-plan.md` when it reports).
- Phase 0 done: knowledge#216's body gained 13 sources, each resolved against Crossref; #3
  retitled and narrowed; #11 to #14 filed and attached to #9; #9's table reordered (#3, #11 to
  #14, #2, #5, #4, #8: the order of #11 to #14 against #2 is mine, not the owner's); #8's bar
  names the five issues, and its flip step 3 is now "remove `noindex`".
- Phase 1 done: `pk_sim_occupancy()`, the fit object (`R/fit-object.R`: constructor, `print()`,
  `predict()`), `pk_fit_occupancy()`. Tests written first and seen red ("could not find
  function"), then 126 passing; lintr 0; `check_pkgdown()` clean with a "The fit object" section.
  Two departures from the plan's wording, both small: the diagnostics table has a `parameter`
  column (a boundary check is per parameter), and a site with no visit at all is left out of a
  fit with a warning (unmarked drops it silently).
- Phase 2 done: `pk_diag_convergence()`, `pk_diag_boundary()`, `pk_diag_sample()`,
  `pk_diag_gof()`; every fit carries all nine rows. Tests first and seen red; 278 passing,
  lintr 0, `check_pkgdown()` clean.
- Plan review reported (4 blockers, 9 gaps, 5 ordering, 5 assumption, 2 scope, 5 acceptance):
  `review-plan.md`, with each finding's check and outcome in `findings.md`. B2 reproduced and
  fixed (two starting points). Phase 3 rewritten with fixed design numbers before any recovery
  result; live replicates raised from the gate's 300 to 1,000, the bar unchanged (to report).
- Next: Phase 3.
- Phase 3 done: the harness (`R/recovery.R`), eleven occupancy designs
  (`R/recovery-occupancy.R`), `test-recovery.R` (the harness on a stub with known bias and
  coverage) and `test-recovery-occupancy.R` (live, 1,000 replicates a design). 399 tests pass
  in 3 min 32 s. Every standard design meets the bar.
- Phase 4 done. `data-raw/recovery_mutate.R`: 32 of 32 planted defects noticed, 40 min 15 s, at
  commit `87a0502` (to repeat at the last code commit). `data-raw/recovery_run.R`: 2,000
  replicates of eleven designs plus the goodness-of-fit and starting-value measurements, 23 min
  50 s at `ba8b9e1`; every standard design meets the bar. `research/recovery.md` written, its
  tables by `data-raw/recovery_tables.R`.
- `falling_p_by_pass` reclassified hard to standard (it meets the rule; found when the article's
  figure coloured it as outside the range).
- Phase 5: `vignettes/occupancy.Rmd` and its `.bib` (`data-raw/vignette_bib.R`, literature from
  Crossref because the Zotero library does not hold it yet); `_pkgdown.yml` with `noindex` and
  `llm-docs: false`; the workflow deploys behind a guard job, tested four ways. A local site
  build: 21 pages, all with the no-index tag; no Markdown twins or `llms.txt`; `sitemap.xml` and
  `search.json` are written and the tag does not cover them. A local build also writes
  `CLAUDE.html`, which the shared workflow prevents in CI by deleting `CLAUDE.md` first.
- A blind reader (Plan agent) was given the rendered article: the first pass saw only the
  figures because the text file had been deleted by a re-render (mine); its figure notes were
  applied and the full read was sent back to it.
- Phase 6 done except peek#3's body: CLAUDE.md, research, README, NEWS, and the bodies of #2, #8
  and #11 to #14.
- The blind reader's full read came back with thirty places it slowed: "we" and "the range we
  run" undefined, a diagnostics printout it could not parse, "p-value" beside p, jargon (Wald,
  optimiser, likelihood), captions carrying the survey definitions. The article was rewritten
  against the list: four terms defined first (site, visit, occupancy, detection), the three
  assumptions as a list, a table of what each check asks, the range stated as a rule with its
  arithmetic, survey definitions in the tables' first column. Its closing questions that ask
  for advice (what to do about an unflagged failure) are left unanswered on purpose: an article
  states what the product does.
- `devtools::check()` at `2971455`: 0 errors, 0 warnings, 1 note ("No news entries found"),
  4 min 3 s, tests 219 s. The note is the one `25b36a9` on main fixes (another session, a
  one-line NEWS heading); main was merged in (`6767696`), not rebased.
- `/code-check branch` round 1 spawned 2026-11-16 00:52 UTC, findings to `review-round1.md`.

## Session 2026-11-16 (UTC; the same sitting)
- `/code-check branch` round 1 (`review-round1.md`): 1 bug, 9 fragile, all fixed (`2a02b1f`). The
  bug: a site covariate named `row` shadowed by a helper column.
- Round 2 (`review-round2.md`): 2 bugs, 5 fragile, five inside round 1's fixes, all fixed
  (`479fc9b`). From here the mutation table ends the review, not a quiet round.
- The logged run repeated at `479fc9b`: 24 min 59 s, every number as before, committed
  (`86e1713`). The article renders from the designs' `facts`.
- Round 3 spawned 01:40 UTC (the mechanism, and two enumerations: guards against mutation rows,
  prose against its source). The full mutation run (42 rows) started at `86e1713`.
- Reviewer spawns so far: 5 (plan review, blind reader, three code-check rounds).
- Round 3 (`review-round3.md`): 3 inside round 2's fixes; fixed in `8de4384`. Round 4
  (`review-round4.md`): all inside round 3's; fixed in `7e26076`, and from here each new guard's
  defect is restored by hand before its commit (`78fe491` is two that this caught).
- Round 5 (`review-round5.md`): 1 bug, 4 fragile, all inside round 4's. The bug was the fifth in
  one lineage (peek's design matrix beside unmarked's), so the second design was removed:
  `356415a` builds each design once, from the sites with a visit and the visits made, and hands
  unmarked plain numeric columns. `6d6b200` and `b9d0ddf` tighten refusal tests that matched
  another error's message.
- Round 6 (`review-round6.md`), on the redesign alone: its core held (14 formula pairs equal
  `unmarked::occu()` to the last digit); 2 bugs and 3 fragile at its edges, fixed in `35252e8`
  (an `offset()` and `(1 | g)` are refused; a site covariate may be missing at a site with no
  visit; the documentation says which functions `predict()` carries).
- **Round 6 was the last reviewer round**, and the owner was told so before it ran. The review
  ends on the mutation run. Reviewer spawns: 8 (plan review, blind reader, six code-check
  rounds), three past the working bound of about five; reported to the owner as it happened.
- The logged run repeated at `356415a` (24 min 6 s) and at `35252e8` (23 min 6 s, code digest
  `fe527961d79a537fbd3222924c44bdfb`): no measured number moved either time. Bundle committed
  at `7175d6a`, which is the commit the evidence describes.
- `devtools::check()` at `7175d6a`: 0 errors, 0 warnings, 0 notes, 4 min 12 s, tests 229 s.
- Restored by hand in a copy before the commits: 20 rows of the redesigned fit (19 noticed, the
  twentieth after `6d6b200`), then round 6's four plus three, 7 of 7.
- `/compact-prep` run at the owner's request, 2026-11-16 04:45 UTC, with the mutation run in
  flight.

### In flight when this was written

The full mutation run, 80 rows, at `7175d6a`, started 2026-11-16 04:38 UTC from a copy of the
script in the session scratchpad, about 80 minutes. It writes
`data-raw/logs/recovery_run/20261116_recovery_mutate_occupancy.txt` (untracked until it ends)
and works in the worktree `/private/tmp/Rtmp58VA0W/peek_mutate`. It is finished when the log
ends with `<n> of 80 mutations noticed` and the list of tests no row turned red. If the log
stops short and no `recovery_mutate` process is alive, the run died: remove that worktree
(`git worktree remove --force <path>`), delete the partial log, and run
`Rscript data-raw/recovery_mutate.R` again from a copy, with no edits to the checkout meanwhile.

### What is left, in order

1. Read the mutation log. Every row must say NOTICED; a row that does not gets its test fixed
   (chosen rows re-run with `Rscript <copy> <id> ...`). Read the list of tests no row turned
   red: each stays only for a reason `research/recovery.md` gives (printing, a seed giving the
   same result twice, the naming scheme, DESCRIPTION), or it needs a row.
2. Replace the placeholder `MUTATION_RESULT` in `research/recovery.md` with the result, from the
   log. `git rm data-raw/logs/recovery_run/20261115_recovery_mutate_occupancy.txt` (stale: 32
   rows at `87a0502`) and fix the log directory's README if it names it. Commit the log. A
   change under `research/` or `data-raw/logs/` does not move the code digest.
3. `lintr::lint_package()`, `pkgdown::check_pkgdown()`, and one local site build to confirm the
   no-index tag (delete any `pkgdown/favicon/` and `docs/` it writes before `git add`).
4. Re-read peek#3's body against what was built: the fit builds its own design, an offset and a
   random-effect term are refused, 1,000 live replicates, eleven designs.
5. Tick the Validation boxes; `git fetch` and merge `origin/main` if it moved (never rebase).
6. `/planning-archive`: README with Outcome, Measurement, Evidence (`data-raw/logs/recovery_run/20261116_*`), Owed.
7. `/gh-pr-push` for peek#3; publish the rendered article as a private page for the owner's
   phone; read the PR's CI (the first real x86-64 run: test count, the pkgdown guard job).
8. Report once. The merge is a separate instruction.

### What the final report must say (none of it is anywhere but here and the files it names)

- What was built, and that the pattern is in `CLAUDE.md` for peek#11 to #14.
- Mine, not asked: live replicates raised from the gate's 300 to 1,000; `falling_p_by_pass`
  reclassified from hard to standard (it meets the rule and is fitted with its own model); the
  order of #11 to #14 ahead of #2 in the umbrella's table.
- The redesign's one visible behaviour: a function of a covariate (`scale()`, a median split, a
  spline) is worked out from the visits made, so it can differ from `unmarked::occu()` called
  directly where a covariate holds values at visits not made. Documented.
- unmarked's default start stops at psi = 1 on about 1 survey in 20 of one design
  (`research/recovery.md`). Reported to the owner only; nothing posted or drafted upstream
  unless asked.
- What the public site exposes while the repo is private: the no-index tag covers HTML pages
  only; `sitemap.xml` and `search.json` are written; `authors.html` carries the owner's name,
  email and ORCID; NEWS links to private issues. A local build writes `CLAUDE.html`; the shared
  CI workflow removes `CLAUDE.md` first.
- The literature is cited from Crossref by DOI, pending the statistics store (knowledge#216).
- Review cost: 8 reviewer spawns, and what each round found (the table in `findings.md`).
- Reviewers pulled `rocker/r-ver:4.5.2` container images (amd64 about 1.35 GB, and arm64), not
  removed. To remove: `docker image rm --force --platform linux/amd64 rocker/r-ver:4.5.2`.
- Owed after the merge: turn Pages on for `gh-pages` and confirm the tag on the served page;
  check references against the statistics store once knowledge#216 lands; the four model issues.

### After the compact-prep (2026-11-16, 05:26 to 05:35 UTC)

- The mutation run finished: 80 of 80 defects noticed at `7175d6a`, 48 min 5 s; 94 of 102 tests
  red under at least one. Seven of the other eight are tests of printing, seeds, names and
  DESCRIPTION. The eighth (the bundle's record of meeting the bar) was shown red by pointing
  the reversed-bar row at the bundle's tests (`7e4d0d1`, its own log). Logged in `d8e0891`,
  with `research/recovery.md`'s placeholder filled and the stale 2026-11-15 log removed.
- lintr 0 lints; `pkgdown::check_pkgdown()` no problems; a local site build: 21 pages, all with
  the no-index tag, no Markdown twin, no `llms.txt`; `CLAUDE.html` is written locally only.
- peek#3's body re-read and edited for the redesign and the mutation count.
- `/code-check branch` ended by enumeration, not a quiet round: six rounds, the last five each
  finding something inside the previous fix, then the mutation table over the whole suite.
  Steps 1 to 5 of "What is left" are done; the archive and the PR follow.
