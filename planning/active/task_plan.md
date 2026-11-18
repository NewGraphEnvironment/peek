# Task: The goodness-of-fit check assumes the visits not made were fixed in advance (#21)

`gof_simulate.pk_occupancy()` gives each simulated survey the data's own missing visits (`sim[is.na(y)] <- NA`), not the rule that made them. For visits missing by design or at random that is right. Under a protocol that stops visiting a site after its first detection it is not: every simulated site keeps the visits the real site had, whatever it would have detected.

Measured for #18's review (code in its findings): with the model true and visits after a first detection not made, the fit is sound (200 surveys: mean occupancy 0.505 against 0.5, coverage 0.945), because visits skipped for what earlier visits showed are ignorable for the likelihood (BDA3 ch. 18, p. 450). The goodness-of-fit check rejected 12 of 12 such surveys. Nothing in `?pk_fit_occupancy` or `?pk_diag_gof` says the check assumes the visits not made were fixed in advance (`research/bayesian_alignment.md`, row `gof_keeps_missing`).

## Context

`gof_simulate.pk_occupancy()` (`R/pk_fit_occupancy.R:496`) gives every simulated survey the
data's own missing visits (`sim[is.na(y)] <- NA_integer_`). Under a protocol that stops
visiting a site at its first detection that is wrong: each simulated site keeps the visits the
real site had, whatever it would have detected, so the check rejects sound surveys. Nothing in
`?pk_diag_gof` or `?pk_fit_occupancy` says the check takes the visits not made as fixed. The
owner's order (2026-11-16) is that this lands before removal (#12), which copies the pattern.

After this change: such a survey is told plainly that the check does not apply to it, the
documentation and the article say what the check assumes, and the measurement is in the logged
run beside the four scenarios it has.

## What the exploration found

- **Reproduced at `9d854e8`** (seed 12, 100 sites, 5 visits, psi 0.5, p = 0.4, 39 simulated
  surveys): the check rejected 12 of 12 sound surveys.
- **A probe of step two** (in memory, nothing written; its code goes in `findings.md`):
  with the stopping rule applied to each simulated survey the check rejected 2 of 60 sound
  surveys (seed 21), so it holds its level. It then rejected 1 of 60 surveys whose detection
  was 0.6 at half the sites and 0.1 at the rest (seed 22), with the present statistic and with
  a chi-square on the visit of first detection alike. Small probes, to show a behaviour.
- **Step two reaches the design code.** `occupancy_data()` builds detection's design from the
  visits made and fills the rest with zero rows (`x_all`, `R/pk_fit_occupancy.R:277`), so a
  simulated survey with other visits made has no design for them. That is the code where five
  review rounds found a bug each (CLAUDE.md, "One design").
- **The check is generic** (`pk_diag_gof()`, `R/pk_diag_gof.R:42`) and a model supplies three
  methods. Whether the check applies to a fit is the model's to say, so it is a fourth method
  with a default, which #12 copies.
- **Guards this trips, all known chores:** the code digest of `recovery_sources`
  (`R/recovery.R:219`), so the logged run is re-run (16 minutes on 2026-11-17);
  `research/bayesian_alignment.md` cites 55 `file:line` anchors in the three files edited, which
  `data-raw/bayesian_alignment_check.R` holds; the scenario names and fields are pinned in
  `tests/testthat/test-recovery-occupancy.R:279` and `test-recovery-bundle.R:75`.
- No comments on the issue. No stale first-party package this work uses.

## Decided at the gate (owner, 2026-11-18)

1. **Step one here; the argument is its own issue.** This pull request carries the scenario,
   the documentation, the article and the check's row. The argument that names the rule, so
   the simulation applies it, is filed under `track:detection` with the probe's numbers (draft
   below), and its worth is decided at that issue's gate.
2. **The row is not run, with the reason.** When no site was visited again after its first
   detection, and at least one site had an occasion left after it, the `gof` row has `pass`
   `NA`, no p-value, and a note that says the check takes the visits not made as fixed in
   advance. No simulation is run for it.
3. **No warning.** The row and its note carry it; `print()` already shows a note and counts a
   check not run.

Mine, as mechanism (said here, not asked): the pattern is read from `fit$data$y` alone, with no
override; a fourth method `gof_skip(fit)` returns the reason the check does not apply or
`NULL`, with a default of `NULL`; the scenario's sizes are the probe's (100 sites, 5 visits,
psi 0.5, p 0.4); no new exported function or argument, and no recovery design for the fit
under the rule (it goes to the new issue, with the question of how the "standard" rule reads
visits a protocol skipped).

The issue body's `## Plan` has four boxes. Three are this plan's Phases 1 to 5; "the rule as an
argument" moves to the new issue.

## Phase 1: Tests, shown red

- [x] `tests/testthat/test-pk_diag_gof.R`: `occupancy_stopped()` against small histories written
      out by hand: the stopping pattern (true); the pattern with other visits missing too
      (true); one site visited after its first detection (false); nothing missing (false);
      visits missing only where nothing was detected (false); no detection (false); every first
      detection on the last occasion (false)
- [x] the row for a stopped survey: `check` `gof`, `value` and `pass` `NA`, `limit` kept, a
      note that starts `not run` and says the visits not made are taken as fixed in advance;
      `.Random.seed` unchanged by the call, so no survey was simulated; `nsim = 0` keeps its
      own note; `print()` shows the note and "1 check not run"
- [x] the existing test with a quarter of visits missing at random also asserts the check ran
      on every one of its 20 surveys (no `NA` p-value)
- [x] `tests/testthat/test-recovery-occupancy.R`: the scenarios are five, `stops` among them
      with `stop = TRUE` and the other four `FALSE`; of 40 surveys of `stops` none is rejected
      and none is run; the other three counts unchanged (0, 15 and 4 of 40); and over 200
      surveys drawn from each of the twelve recovery designs the pattern never shows
- [x] `tests/testthat/test-recovery-bundle.R`: `stop` joins the fields held to the scenarios,
      and `bundle$gof$ran` is 0 for `stops` and the number of surveys for the rest
- [x] run them and record the red: today the `stops` surveys are run and rejected

## Phase 2: The check says when it does not apply

The plan review moved the scenario here from Phase 3 (finding 2: the row's test draws its
survey from it) and added two hand cases (finding 7).

- [x] `R/recovery-occupancy.R`: `stop` on every scenario of `recovery_gof_occupancy()`, the
      fifth scenario `stops`, last, and `recovery_gof_simulate()` applying the rule (no visit to
      a site after its first detection) when `stop` is true. `stop = FALSE` goes on the
      continuation line of `differs`: its first line is an anchor of the alignment check and
      the source of a mutation row (finding 9)
- [x] `R/pk_diag_gof.R`: generic `gof_skip(fit)` with `gof_skip.default` returning `NULL`;
      `pk_diag_gof()` returns `diagnostics_row("gof", NA_real_, alpha, NA, paste0("not run: ", why))`
      after the `nsim == 0` branch and before any statistic
- [x] `R/pk_fit_occupancy.R`: `occupancy_stopped(y)` (the visit of each site's first detection;
      true when some cell lies after one and none of those cells is a visit made) and
      `gof_skip.pk_occupancy()` beside the other three methods
- [x] two more hand cases: the smallest history that shows the pattern, and a row with every
      visit missing
- [x] roxygen, `?pk_diag_gof`: what the check assumes of the visits not made (fixed before the
      survey, or lost for reasons that have nothing to do with what was seen), what a
      stop-after-detection protocol does to it, that the row is then not run, and the two edges
      the review measured (findings 5 and 6): the pattern is read from the history, so a survey
      that plans fewer visits at some sites and has few detections can show it, and one site
      visited again after a detection is enough for the check to run; `@return` names the
      not-run note. No line of code uses the word the alignment check counts (finding 10)
- [x] roxygen, `?pk_fit_occupancy`, under Diagnostics: the same in two sentences, and that the
      estimates are fitted from the same likelihood whichever way a visit came to be skipped,
      cited to MacKenzie and Royle (2005), DOI resolved and the paper read before it is written
- [x] `devtools::document()`; `CLAUDE.md`, "The pattern every model follows": the fourth method
- [x] Phase 1's tests pass, apart from the bundle's, which wait on the logged run

## Phase 3: The scenario, and the evidence logged

Reordered by the plan review (findings 1 and 3): the code is finished and reviewed before the
long runs, the logged run is committed before the mutation run, which stops unless the suite
passes clean at its commit.

- [x] `data-raw/recovery_run.R`: per scenario, `stop` and `ran` (surveys whose check ran);
      `rejected` and `median_p` are over those, and `NA` where none ran, as #22 set for a check
      no fit ran; the log line says so. Shown red by hand, since no mutation row reaches a
      script (finding 8)
- [x] `data-raw/recovery_tables.R`: the `gof` table shows `not run` for such a row
- [x] `data-raw/recovery_mutate.R`, four rows (finding 8): the skip never fires
      (`gof_skip.pk_occupancy` returns `NULL`); the pattern read as any missing visit, planted
      inside `occupancy_stopped()`; `gof_skip.default` gives a reason for every fit;
      `recovery_gof_simulate()` ignores `stop`. Each names the tests that must notice it
      (six rows landed: two more plant the two other readings of the rule, a stopping rule
      only where no other visit is missing, and one read where no occasion was left)
- [x] `NEWS.md`: one line for #21 (moved from Phase 4, so the code review reads it)
- [x] file the new issue (draft below, with the two edges measured for findings 5 and 6), and
      attach it to the `track:detection` umbrella (moved from Phase 5: nothing cites its number
      before it exists)
- [ ] `lintr::lint_package()` adds no lint against `origin/main`; `pkgdown::check_pkgdown()`;
      `/code-check branch` over the code so far, its fixes landed
- [ ] `Rscript data-raw/recovery_run.R occupancy` logged to
      `data-raw/logs/recovery_run/20261118_recovery_run_occupancy.txt`: the CSVs and the
      bundle; the four earlier scenarios' numbers are compared with the last log and any that
      moved is explained before it is committed. Committed, and `devtools::test()` then passes
      whole
- [ ] `Rscript data-raw/recovery_mutate.R`, in the background at that commit (about 90 minutes
      for #20), logged to `data-raw/logs/recovery_run/20261118_recovery_mutate_occupancy.txt`;
      read its list of tests no row turned red

## Phase 4: The article

- [ ] `vignettes/occupancy.Rmd`, "Where does it break?": the goodness-of-fit bullet says what
      the check assumes and what it does for a survey that stops at a detection; the table
      gains the row, reading "not run", and its caption is true of that row too; each new
      number or word read from the bundle is held by a `stopifnot()` (`stop`, `ran`, the `NA`
      rate), and each guard is shown red by hand
- [ ] install the branch, render the article, read the page at its published width
- [ ] the rendered article offered for review on a phone when the PR opens

## Phase 5: Research, and the issues that read it

- [ ] `research/bayesian_alignment.md`: the `gof_keeps_missing` row (what changed in #21, its
      new anchor, verdict `differs`, the new issue named for what is still open), "In brief",
      "What should change", the goodness-of-fit section's own paragraphs and the
      `heterogeneity_case` row's "four scenarios" (finding 9), the #11 and #12 paragraphs (a
      model says where its check does not apply with `gof_skip`), the header's Verified date
      and Status; every `file:line` that moved renumbered; no page citation added or removed
- [ ] `data-raw/bayesian_alignment_check.R`: the row's anchor; run it, logged to
      `data-raw/logs/bayesian_alignment/20261118_bayesian_alignment_check.txt`, and its planted
      defects with `data-raw/bayesian_alignment_mutate.py`, logged beside it (finding 9)
- [ ] `research/recovery.md`, "Goodness of fit": tables re-rendered by
      `data-raw/recovery_tables.R`; the fifth scenario in the prose, with the rate when the
      check is run (40 of 40, and its producer) and the two edges of the rule with their
      numbers; and the list of tests no mutation row turned red, with a reason for any new one
- [ ] edit the bodies of #21 (`## Decisions`, its third box moved to the new issue), #11 and
      #12 (the paragraph each quotes from the research file)
- [ ] `/code-check branch` over what landed after Phase 3's review

## Owed at the end (reported, done after merge)

- [ ] `/gh-pr-merge` is the owner's to invoke; after it, confirm the published article carries
      the new row

## Validation

- [ ] `devtools::test()` passes; `devtools::check()`
- [ ] `/code-check branch` clean: the code in Phase 3, the rest in Phase 5
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive`, then `/gh-pr-push`

How each change is proved:

- **The check's row:** Phase 1's tests, red before Phase 2 and green after; the first two
  mutation rows turn them red again.
- **The scenario:** 40 surveys live in the tests and 200 in the logged run, none rejected and
  none run; the third mutation row turns the test red.
- **Nothing else moved:** the other four scenarios' rejection rates and every design's bias and
  coverage are compared with `20261117_02_recovery_run_occupancy.txt`; the bundle's digest and
  fingerprint tests pass on the rebuilt bundle.
- **The article:** rendered against the installed branch, each `stopifnot()` shown red by hand.
- **The research file:** `data-raw/bayesian_alignment_check.R` exits clean.

The Plan review (`planning.md`, item 3) ran beside Phase 1 and its ten findings, each probed, are
in `review-plan.md`; the phases above say what each changed. Two of them (5 and 6) measure the
edges of the rule the owner approved and change no decision: they go to the owner in the final
report and into the new issue.

## The new issue, as it will be filed

**Title:** Name a stopping rule, so the goodness-of-fit check can simulate it

> **If we do it:** a survey that stops visiting a site at its first detection gets a
> goodness-of-fit check that holds its level, where today it gets a row that says the check was
> not run. **If we never do:** such a survey has no goodness-of-fit check, and its fit says so;
> the estimates are unaffected.
>
> ## Problem
>
> #21 made the check say when it does not apply: with no site visited after its first
> detection, the `gof` row is not run. The check could instead simulate the rule, if the fit
> were told the rule.
>
> Measured for #21's plan (code in its findings; small probes, to show a behaviour): on surveys
> of 100 sites and 5 visits at psi 0.5 and a detection of 0.4, with the rule applied to each
> simulated survey, the check rejected 2 of 60 sound surveys, where it had rejected 12 of 12.
> With detection of 0.6 at half the sites and 0.1 at the rest it rejected 1 of 60, with the
> present statistic and with a chi-square on the visit of first detection alike. So the rule
> restores the check's level, and what the check can then see is not yet shown.
>
> The pattern is also a guess from the history, in both directions. A survey that plans fewer
> visits at some sites and has few detections can show it with no stopping rule: with half the
> sites visited once and half twice, at psi 0.3 and a detection of 0.3, it showed in 374 of
> 2,000 surveys of 30 sites, 107 of 60 sites and 7 of 120. And one site visited again after a
> detection hides it: 12 of 12 such surveys, otherwise stopped, were run and rejected. A fit
> told the rule would not have to guess.
>
> ## To settle at this issue's gate
>
> - **Whether to build it**, on a measurement of its power at the sizes we run.
> - **The argument's name and where it lives** (on the fit, since the checks run there).
> - **The statistic:** sites grouped by the visits planned, not the visits made.
> - **Covariates on detection at visits never made:** refused, or required.
> - **A recovery design for the fit under the rule**, and how the rule that makes a design
>   standard reads visits a protocol skipped.
>
> ## Plan
>
> - [ ] Power under the rule, for both statistics, at each goodness-of-fit scenario's size.
> - [ ] If chosen: the argument, the plan of visits, the designs for visits not made.
> - [ ] The `stops` scenario held to the check's level, and its mutation rows.
> - [ ] `research/bayesian_alignment.md`: the `gof_keeps_missing` row's verdict.
>
> Relates to #21, #12

