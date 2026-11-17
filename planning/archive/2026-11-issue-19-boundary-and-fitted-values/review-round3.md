# Code-check round 3 for #19 (branch diff against `603aeb5`, reviewed at `267339b`)

## Checklist read

- `code-check-python.md`: in full (the diff has no Python; no rule applies).
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms`, tables skipped, plus
  "Documentation Staleness" in full. The other 23 headings ("Rules that stand alone",
  Security, Spreadsheets and PDFs): index line only.
- `code-check-r.md`: read in full: "`data.frame()` recycles a scalar against a zero-length
  column", "`tolerance` in testthat is RELATIVE", "`ifelse()` with an all-NA test returns a
  logical vector" (3). The other 119 headings: index line only.
- `code-check-shell.md` (72 headings), `code-check-spatial.md` (94 headings): index lines only;
  the diff has no shell and no spatial code.

## What was run (a detached worktree of HEAD, removed afterwards; nothing written in the repo but this file)

- `test-pk_diag_boundary.R`, `test-fit-object.R`, `test-pk_fit_occupancy.R` with
  `NOT_CRAN=true`: 13, 11 and 31 blocks, 0 failed, 0 errors, 0 skipped.
- All 93 rows of `data-raw/recovery_mutate.R`: no duplicate id, and every edit's source text
  occurs exactly once in its file at this commit. The table was not run.
- `roxygen2::roxygenise()` leaves `man/` unchanged. `data-raw/recovery_tables.R` leaves
  `research/recovery.md` unchanged, so every table between markers there equals the CSVs.
- Every `file:NNN` and short-form `:NNN` cite in `research/bayesian_alignment.md` printed beside
  the line it names (a script, 55 distinct lines): each names the line its sentence is about.
- The split construction, 200 seeded surveys (seed 21, the gate probe's): `boundary_fitted`
  failed in 199, the headline row in 119. In all 199, `predict()` at `elev` -1 and 1 had no
  interval; in the one fit not flagged both kept theirs. Over a survey's own sites the share
  with no interval had a median of 1.00 and a lower quartile of 0.96. The headline row kept an
  interval in 81 fits, of median width 0.98.
- Edge probes of `predict()`: an intercept-only flagged parameter with `newdata` of 2 and of 0
  rows; a fit with `vcov = NULL`; the quadratic fit at levels 0.95, 0.8 and 0.5 (a site has no
  interval from `predict(fit, sites)` exactly when the fit's `boundary_fitted` row fails, at
  each level); a sound steep slope whose headline row is within 0.01 of 1 (every `predict()`
  row blank, as the gate decided). No error, and nothing against the documented behaviour.
- Not run: `data-raw/recovery_run.R`, `data-raw/recovery_mutate.R`,
  `data-raw/bayesian_alignment_check.R`, `test-recovery-occupancy.R`, the full suite,
  `R CMD check`.

## The mechanism behind rounds 1 and 2

One fact is stated in several places by hand, and one of them is executed. The fact here is
"what loses its interval, and on which row's verdict". It changed three times in a day (a slope
rule, then a fitted-value rule that blanked the parameter, then per-value blanking), and each
change moved the code and the sentence beside it and left the copies written under the answer
before. The miscounted total, the stale line cite, "eight checks of nine", the blanking in one
model's function and the fixture that could not reach its rule are all that: a copy that
nothing holds to its source. The numbers typed into `research/` from `findings.md` are the
same shape, held by nobody after they are typed.

No instance of it is left in `R/`: the rule is one function (`fitted_ratio()`), read by the
check and by `predict()`; the blanking is one step (`fit_checked()`); `man/` is generated and
in step. Where it still reaches, by enumeration of every sentence that says what loses an
interval or counts something:

| place | says | against the code at `267339b` |
|---|---|---|
| `NEWS.md:6` | an estimate the check flags has `NA`; `predict()` returns a stuck value with no interval | holds |
| `R/fit-object.R:56-60`, `:98-103`; `R/pk_diag_boundary.R:35-44`; `R/pk_fit_occupancy.R:24`; `R/utils.R:18-34` | headline row blanks the parameter, a fitted value blanks itself | holds |
| `vignettes/occupancy.Rmd:305-308`, `:337-340`, `:513-522` | the same, and the split shares | holds; the numbers are computed and guarded |
| `research/recovery.md:163-177`, `:224-226` | the same | holds |
| `research/recovery.md:39` | "a parameter the boundary check flags has none" | finding 3 |
| `research/bayesian_alignment.md:548-553` (#11's paragraph) | "an estimate it flags reports no standard error and no interval" | finding 3 |
| `research/bayesian_alignment.md:54`, `:313`, `:462` | "a fit flagged at a boundary" has no interval | loose (detection keeps its interval in such a fit) and true of the row each sentence is about; not a finding |
| `research/bayesian_alignment.md:437` (`se_delta`) | names the stuck prediction too | holds |
| `research/bayesian_alignment.md:43` | "none of those eight rows names a decision" | finding 2 |
| `research/recovery.md:183` | "in the factor rows no other check failed in any fit" | finding 1 |
| `planning/active/task_plan.md:77`, `:78`, `:85`, `:86`, `:135` | ticked bullets that describe the build before the third answer | finding 4 |
| `data-raw/recovery_mutate.R:506` | section comment "and the slope rows" | finding 4 |
| `R/fit-object.R:67-69` (comment on `fit_checked()`) | "a parameter the boundary check flags loses..." | the function's one line reads `boundary_flagged()`, whose comment above says headline rows only; not a finding |

Searched for and absent from `R/`, `man/`, `vignettes/`, `NEWS.md`, `research/`, `README.md`,
`tests/` and `data-raw/`: `boundary_slope`, `x_sd`, "SE x SD", a whole parameter losing its
intervals on a fitted-value flag. (`research/recovery.md:179` names the first rule as the one
tried and dropped, which is history and right; `planning/active/findings.md` and
`progress.md` carry `boundary_slope` in dated sections that say which commit they describe.)

Numbers checked against their source: the table at `research/recovery.md:185-207` against
`findings.md`'s second probe, row by row (all three count columns, 21 rows); 649 of 660, 3 of
520, 2 headline, 9 of 30, 5 of 60; 29, 12, 1, 15 and 0 of 60 and "360 fits (slopes of 2.5 to
6, 150 to 1,000 sites)" against the third probe; `task_plan.md`'s superseded table against the
gate probe; 433 of 660 in `progress.md`; the coverages, biases and flag shares in the lines of
`research/recovery.md` and `research/bayesian_alignment.md` that this diff changed, read against
`research/recovery*.csv` by eye; the "In brief" counts of `research/bayesian_alignment.md` against the
table's verdicts (4 `should change` in 3 issues, 4 `differs by design`, 8 `differs`). All agree
except where a finding says otherwise.

## Findings

- **[severity: bug]** `research/recovery.md:183` (and `planning/active/findings.md:199`, which
  it was typed from) — "in the factor rows no other check failed in any fit". The table the
  sentence stands on says otherwise: `findings.md:185`, "`psi ~ hab` ... same, 5 of 1,000", has
  `other` = 1 of 60. The research table dropped the `other` column, so the page that is the
  durable verdict now has the claim and not the number that contradicts it. One fit in 300
  factor fits does not move the argument (the first rule still missed 59 of 60 in that row),
  but `findings.md:199` draws a universal from it ("so every fit A missed came back with every
  check passed"), which holds for at most 58 of the 59. Say "in one of the 300" or re-count.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment.md:43` against `:458` — "Eight more rows
  differ ... none of those eight rows names a decision." One of the eight is `diag_pass_fail`,
  and this diff wrote a decision into it: "the column keeps its name with that said where the
  fit is documented (owner, 2026-11-16, #19)". `estimate_at_mean`, given the same treatment by
  the same gate (decision 3), was moved to `differs by design` and counted among the "Four
  differences [that] are decisions on the record"; `diag_pass_fail` (decision 4) was left at
  `differs`, so the summary sentence and the row disagree. Either the row's verdict becomes
  `differs by design` (then five and seven, and the list at `:37-41` gains it), or the summary
  says seven of the eight name no decision. The check script holds a verdict to its page and
  its issue, not to this sentence, so it passes either way.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/recovery.md:39` and `research/bayesian_alignment.md:548-553`
  — two sentences still state the rule as it was before the last commit. `recovery.md:39`, in
  "Who is counted": "a parameter the boundary check flags has none [no interval]". The
  boundary check now has two kinds of row and only the headline kind does that; a parameter
  flagged by `boundary_fitted` alone keeps its `estimates` row and every prediction that is
  not itself stuck, and those are what recovery counts (`covariates` is held through
  `predict()`). #11's paragraph: "the boundary check reads every fitted value of each
  parameter, and an estimate it flags reports no standard error and no interval" reads, after
  "every fitted value", as the fitted-value flag blanking the estimate, and says nothing of
  `predict()` judging each value it returns. `CLAUDE.md` sends #11's plan to that paragraph
  first, and its copy is owed to #11's issue body, so the wording that lands there is this
  one. `research/recovery.md:163-177` has the rule right; these two were not carried.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "Written data outlives the fix"

- **[severity: fragile]** `planning/active/task_plan.md:77`, `:78`, `:85`, `:86`, `:135` and
  `data-raw/recovery_mutate.R:506` — ticked work that describes the build the third answer
  replaced. `:77` "that parameter's rows have no interval" (now only the level that ran away);
  `:78` "occupancy's `estimates` and `predict()` rows have no interval" and "a sound uncentred
  quadratic is not flagged" (the test now asserts the quadratic's tail is flagged and only the
  tail blanked); `:85` and `:86` "a parameter with a failed boundary row" (now a failed
  headline row, and per value in `predict()`); `:135` "a quadratic in the unit tests" as proof
  that a runaway is flagged. "Decided at the gate" above them is current, so the file
  contradicts itself, and its Validation line is "PWF checkboxes match landed work". The
  mutation script's section comment still reads "and the slope rows" over rows that are all
  fitted-value rows. Neither is public; both are what the archive and the next reader of the
  mutation table see.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `research/recovery.md:115` and
  `tests/testthat/test-recovery-occupancy.R:103` — "it was 0.917". The logged value was 0.9165,
  which the repo's own table writer prints as 0.916 (`sprintf("%.3f", 0.9165)`; it is what
  `research/recovery.md` showed on `main` and what `task_plan.md` says), and
  `research/bayesian_alignment.md` on `main` gave 0.9165. One old number now has three
  spellings, and the one in the research file is the one no generator produced. Also in the
  same file, `:216-217`: "5 of 60 at a slope of 3 on 60 sites, where some estimates of the
  slope reach 177". The 5 of 60 are the second probe (seed 125); the 177 is from the gate
  probe's 200 fits of the same construction (seed 28, `findings.md`, "estimates reach 177 with
  a standard error of 293"). The sentence reads as one run.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found sound

- The last commit's change in `R/`. `boundary_flagged()` reads the headline rows only;
  `fit_checked()` blanks after the checks have read the rows; `predict()` blanks every row of a
  headline-flagged parameter and otherwise the rows `fitted_ratio()` judges stuck at the level
  asked for; the check and `predict()` cannot disagree about a row, since both call the one
  function with the fit's distance. Zero rows of `newdata`, one row, `vcov = NULL`, a
  non-finite coefficient, a non-finite or negative variance: none raises, and each fails
  toward "no interval".
- The row for a visit not made is all zero and reads as one half, never near, for every
  `distance` the argument check allows (the comparison is strict, and 0.5 is the largest).
- The three new mutation rows of the last commit (`fitted-blanks-all`, `predict-stuck-kept`,
  `predict-stuck-level`) each have a test in the files they name that reads the difference:
  the factor-level test's `fit$estimates` assertion, the quadratic and factor tests'
  per-row assertions, and the level test in `test-fit-object.R`. Not run; read.
- `test-fit-object.R`, "predict() judges a prediction stuck at 0 or 1 at the level it is
  asked for": the premise in its comment (the value at 3 standard deviations is within 0.01
  of 1) is not asserted on its own, and does not need to be: the assertion that the wider
  level has no interval fails if it is false.
- The article: `split` is dropped from the figure and the hard table by guards that name it,
  its bullet's numbers are computed from the bundle under a `stopifnot()`, and "returns a
  site's occupancy on either side with no interval" held in 199 of 199 flagged fits measured
  here.
- Known and owed, not findings: the logged run and the bundle predate the last commit, the
  mutation table has not been run, the alignment check's log is not re-written.
