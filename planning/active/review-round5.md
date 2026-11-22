# Code-check round 5 (#12): the whole branch at 418e957, on round 4's two mechanisms

## Checklist read

- code-check-python.md, read in full. The diff's only Python is one string in
  `data-raw/dependencies_tables.py`; no heading's trap applies.
- code-check.md: the prose of every H3 under `## Mechanisms`, rows skipped. Applied closely: "A guard
  that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the
  property", "A guard's scope, escape hatches, and remedies" (a remedy repeated across sibling
  messages; a present-tense justification must track), "Restore the bug and prove the guard fires"
  (a mutation that changed no behaviour; a crash scored as a catch), "One fact derived twice" (a
  published number's printed form), "Written data outlives the fix"; also "Documentation Staleness".
- code-check-r.md, full sections: "`sub()` takes one replacement, not one per element",
  "testthat counts an uncaught error under `error`, not `failed`", "Rscript reads a script as it
  runs...", "`tolerance` in testthat is RELATIVE...", "Under `R CMD check`, tests run from a temp dir
  against the INSTALLED package".
- code-check-shell.md and code-check-spatial.md: no heading's tool, shape or pattern is used by this
  diff (no shell scripts, no spatial code); index only.

How checked. Everything ran in two detached worktrees of `418e957` under the session scratchpad,
with the branch installed into a scratch library; the checkout was not edited except this file.

- `vignettes/removal.Rmd` rendered from the install: every `stopifnot()` held. Read against
  `inst/vignette-data/recovery_removal.rds` and `research/recovery*.csv`.
- Every mutation row parsed out of `data-raw/recovery_mutate.R` (the `mutations <- list(...)`
  expression evaluated alone) at HEAD, at 9973bd6 (before the rewrap) and at `main`. For each of
  the 388 rows at HEAD: each edit two non-NA strings; source found exactly once in its file;
  source differs from replacement; `sub(fixed = TRUE)` result identical to a literal splice (no
  escape in a replacement is read); the mutated file parses; its parse tree differs from the
  original's (no comment-only row); every top-level expression of the mutated file evaluates in
  an environment under the installed namespace (no load-time error); the `tests` filter matches a
  test file. HEAD against 9973bd6: 388 rows each, none added, removed or changed (418e957 restored
  `boundary-interval-kept` exactly). HEAD against `main`: 50 added, 4 changed (read below).
- `data-raw/bayesian_alignment_check.R` at HEAD: PASS (27 quotes, 53 rows for 53, 24 settings).
- `data-raw/recovery_tables.R` and `data-raw/dependencies_tables.py` re-run in a copy: both files
  unchanged, so the committed tables are what their scripts write.
- Flagged fits run by hand (a two-pass survey with a flat catch; a three-pass survey at p near 1):
  every estimate, p and every N, comes back with no standard error and no interval.

## Findings

- **[severity: bug]** data-raw/recovery_mutate.R:2231-2235 (`id = "rem-rule-one-p"` at line 2232) — row `rem-rule-one-p` ("a p that falls
  by pass read as one p") replaces `p = length(facts$p) == 1 && facts$p >= rule` with
  `p = all(facts$p >= rule`, which opens a parenthesis it never closes. The mutated
  `R/recovery-removal.R` does not parse (`29:1: unexpected '}'`; reproduced, and `load_all()` then
  fails with "Failed to load 'R/recovery-removal.R'"), so the test run crashes and the script scores
  the row NOTICED whatever the tests do. It has been so since the row was written (1687518), so the
  by-id run's "44 of 46" and the full table now running at 418e957 both carry it, and 418e957's new
  refusal (an edit that is not two strings) does not reach it: it has two strings and its source is
  found once. Worse, a well-formed version of the defect is not noticed: with the line written as
  `p = all(facts$p >= rule[["p_low"]] & facts$p <= rule[["p_high"]])`, `recovery_in_rule_removal()`
  returns the same verdicts on all five designs (measured), because `falling_p`'s last pass, 0.3, is
  below `p_low` and breaks the rule either way; a falling p inside 0.4 to 0.7 (0.6, 0.5, 0.45) reads
  as meeting it under the defect, and no test has one. So the row's verdict is false twice over:
  the defect it names is untested, and the table will say it is. Fix: a whole-line replacement that
  parses, a rule test with a falling p inside the range, and in the pre-check `parse(text = )` the
  mutated file and refuse a row whose result does not parse (the failure that reads as success
  here, and the general form of round 4's).
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A guard that
    fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** NEWS.md:14 — the removal entry ends "a capture probability that falls from pass
  to pass puts abundance low, and no check sees it (#12)". This is the sentence round 4 corrected in
  the article and the research file, left in its third copy. Goodness of fit fails 0.115 of those
  surveys against 0.045 where the model holds (`recovery_gof.csv`, the article's Table 4). NEWS is
  published on the pkgdown site, and nothing guards it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a claim repeated across
    sibling texts is fixed per instance and the unfixed copy keeps it) ; code-check.md "A proxy is
    not the property"

- **[severity: minor]** vignettes/removal.Rmd:128 — the answer says abundance "comes within 0.1% of
  the truth on average". The farthest standard design, `floor`, averages 40.058 where the truth is
  40: 0.145%, printed by `pct(..., 1)` as "0.1%", so "within" states a bound the bundle exceeds. The
  table a screen below shows the same row as 40.1 against 40.0, 0.25% as printed. The guard holds
  the value to `< 0.01`, not the printed figure. "about 0.1%", or a figure rounded up, says what the
  bundle supports.
  - **Rule:** code-check.md "One fact derived twice" (a published number has two derivations, the
    value and its printed form: guard on the printed value)

- **[severity: minor]** tests/testthat/test-recovery-removal.R:124 — the comment over the `falling_p`
  test reads "measured: abundance 12.5% below the truth, with intervals covering 0.848". It was
  measured at 73125b0, before 595bd25 moved abundance's interval to Chao's form; at HEAD the same
  design covers 0.594 (300 surveys, measured here) and the bundle 0.586. The assertion
  (`coverage < 0.9`) still holds, with far more room than the comment says, but the stated
  measurement is of code that no longer exists, and the mutation table's reader takes these
  comments as the margins.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a present-tense
    justification for a live guard must track)

- **[severity: minor]** research/recovery.md:1247 — "What this does not show", untouched by the
  branch: "**Depletion.** `falling_p` is detection that differs by pass. It has no abundance...". The
  file now has two designs named `falling_p`, and the removal one, added under `## Removal` a few
  lines up, has abundance (40 at each site) and is depletion with a falling p. The bullet means
  occupancy's design; read after the removal section it is false of the nearer one.
  - **Rule:** code-check.md "Documentation Staleness"

## Mechanism and enumeration

### Round 4, finding 1: the mutation row the rewrap broke

**Mechanism.** A mutation row is held to one property of its *source* half (found once in its
file), and to nothing about its *result*. Nothing compares what the mutated file means with what
the row says it means, and the harness scores any failure to run (a parse error, a load error, a
file written as `NA`) as NOTICED. So any edit of a row (a rewrap, a re-point after a rename or a
refactor, or a row written fresh) that breaks the mutated file passes as a working guard: the
assumption was that a change of form keeps the meaning, checked by reading rather than by parsing
the result. 418e957 refuses the one shape round 4 met (an edit that is not two strings); the
general form is a mutated file that does not parse or load, or that is unchanged in its parse tree.

Every place it reaches in this branch, each checked by the mechanical pass above (388 rows):

| place | what | verdict | checked |
|---|---|---|---|
| 524ae86 rewrap, all 388 rows | rows wrapped to the line length | sound at HEAD | every row identical() to 9973bd6's; `boundary-interval-kept` restored in 418e957 |
| 1687518, `rem-rule-one-p` | a new row | **broken** (Finding 1) | the mutated file does not parse; a well-formed defect is unnoticed |
| 1687518, the other 49 new removal and history rows | new rows | sound as edits | each parses, evaluates, changes the parse tree, source once |
| 1687518, `bar-reversed` re-pointed | `abs(summary$bias) <= bar` to `ok <- off <= limit & ...` | sound | the new line is the one comparison for both scales (`recovery_meets_bar()`, R/recovery.R:45) |
| 1687518, `harness-mcse` re-pointed | `sd(err) / sqrt(nrow(x))` to `sd(by_survey) / sqrt(length(by_survey))` | sound | R/recovery.R:148 is the one MC error, per survey for both scales |
| 1687518, `boundary-interval-kept` re-pointed | to the line that blanks flagged and derived rows | sound | deleting it keeps every flagged interval; its tests filter (occupancy) still reaches it |
| 1687518, `history-no-unit-zero` re-pointed | made unique by its `cell <-` continuation after `history_fill_count()` added an identical first line | sound, keeps its meaning (`history_fill()`, the detection path) | the count path's own `NA_integer_` base has no row; a gap, not a broken row |
| 251e999 rename `N` to `n_fish`, four rows re-pointed (`rem-sim-one-n`, `rem-gof-sim-p`, `rem-design-poisson`, `rem-gof-groups`) | source text renamed | sound | each source once, each replacement the named defect, each parses |
| 251e999, `pk_sim_removal()` body and callers | argument renamed; `truth` keeps `N` | sound | no caller in R/, tests, vignettes, README or examples passes `N =`; `attr(, "truth")$N` read by every consumer |
| 251e999, `plain()` description | `paste0(if (...) paste0(a, n) else paste0(b, n), " at each site", ...)` refactored | sound | equal strings: the designs table reads "N 40 at each site" and "Poisson of mean 40 at each site" |
| 251e999, wrapped lines (`targets`' `data.frame`, `recovery_gof_sim_removal()`'s `lapply`) | wrapping | sound | same arguments; the re-pointed `rem-gof-groups` source still a substring |
| 251e999, renamed test titles | two `test_that()` descriptions | sound | `expected_skips` names only a multi-scale test; no row or file keys on these titles |
| 251e999, roxygen rewrap in R/fit-object.R and man/ | prose | sound | text only |
| 595bd25, f383183, ed7cd33 re-points (`rem-interval-*`, `rem-zero-interval`, `rem-level-fixed`, `rem-se-without-missed`, `rem-gof-never-skipped`) | rows re-pointed after the interval and missed-fish rewrites | sound as edits | each parses and changes the tree; `rem-gof-never-skipped`'s `if (FALSE) {` keeps the block's brace |
| `sub(fixed = TRUE)` on replacements | could a backslash in a replacement be read | sound | every row's result identical() to a literal splice |
| 595bd25 interval change, `test-recovery-removal.R:124` comment | a measurement typed before the change | **stale** (Finding 4) | 0.848 stated, 0.594 measured at HEAD |
| `research/bayesian_alignment.md` line citations into R/ files the branch changed | re-pointed line numbers | sound | the alignment check passes at HEAD |
| `research/recovery*.csv` merge and `research/recovery.md` tables | data rewritten by script | sound | `recovery_tables.R` re-run: no change (round 4 compared the other models' rows) |
| `dependencies_tables.py` verdict string | re-pointed at the source | sound | script re-run: `research/dependencies.md` unchanged |

### Round 4, finding 2: "no check flags it"

**Mechanism.** A sentence quantifies over a population ("no check", "every survey") while its
guard reads a narrower one: `flag("falling_p") == 0` reads the six checks the recovery fits run,
on one design, and the sentence named all the checks. The same narrowing has two other forms here:
a sentence with no guard at all (a copy of the claim elsewhere, which a fix to the guarded copy
does not reach), and a guard on a value whose printed form says something else.

Every sentence in vignettes/removal.Rmd and research/recovery.md `## Removal` that says what the
checks do or do not flag, or quantifies over every, no, none, only or all, plus the copies outside:

| place | sentence | verdict | checked |
|---|---|---|---|
| Rmd:82 | checks are "tests the package runs on every fit" | sound | every fit carries every row; one not run says so |
| Rmd:126 | "one capture probability ... for every pass" (the rule) | sound | `recovery_in_rule_removal()` `p` needs `length(p) == 1` |
| Rmd:128 | "abundance comes within 0.1% of the truth on average" | **not sound** (Finding 3) | 0.145% in the bundle |
| Rmd:129 | intervals "hold it in 95% to 100%" | sound as whole percents | 0.946 to 0.9999 |
| Rmd:133 | the catch "does not fall at all in 13% of surveys" | sound | `catch_declines` share 0.1295; at two passes it is exactly y2 >= y1 summed |
| Rmd:137 | "Every survey whose catch did not fall is flagged" | sound | the flag is the definition of not falling; `any` = `catch_declines` = 0.1295 |
| Rmd:138-140 | "no check flags a survey but goodness of fit, which fails 12% ... against 4%" | sound, scoped to the simulated survey as the bullet's lead-in names it | `falling_p` `any` 0; gof 0.115 and 0.045 (printed 12% and 4% by whole-percent rounding of 11.5 and 4.5); gap 2.6 Monte Carlo errors at 200 surveys, so not "narrowly" |
| Rmd:141 | "A fit can pass every check and still be off" | sound | an existence claim; 88.5% of p-falls surveys pass gof too |
| Rmd:229-239 | assumptions: "every fish", "every pass", "every site"; "shared by every site" | sound | the model as written in `pk_fit_removal()` |
| Rmd:360 | "All seven pass here" | sound | the rendered table: seven rows, all yes |
| Rmd:364-368 | not below the middle pass, so the likelihood is highest at 0; "flagged, with no interval for any estimate" | sound | flat-catch fit by hand: p 2e-9, p and every N with no se or interval |
| Rmd:371-373 | gof "is not run" at two passes, "its row says so" | sound | `gof_skip.pk_removal()` |
| Rmd:388 | coverage of abundance "the share of sites, over every survey" | sound | `n` 60000 = 30 sites x 2000 |
| Rmd:466 | "Every row meets both bars, and none of the fits behind the table came back with a failed check" | sound | `meets_bar` all TRUE; `any` 0 for the three standard designs (the `any` rows exist, so `flag()`'s default 0 is not what answers) |
| Rmd:495, 512 | "the average over the fits with no failed check" | sound | `bias_rest` over `n_rest` |
| Rmd:529 caption | "A failed check is any of the checks these fits run, which is every one but goodness of fit" | sound | flags table: gof `NA` for every design, the other six run on 2000 |
| Rmd:539-541 | "Each of those fits is flagged by `catch_declines` and by the `boundary` check" | sound | `any` = `catch_declines` = `boundary: p` = 0.1295, so the sets are equal, not only their shares |
| Rmd:548-549 | "No check but goodness of fit flags it, and that one seldom" | sound | as Rmd:138 |
| Rmd:553-556 | gof "fails about 5%" where the model holds; "seldom sees" p falling or differing | sound | 0.045; 0.115 and 0.180 |
| Rmd "What was not tried?" | "No survey here has ..." three things | sound | no design or scenario moves fish, stops passes, or holds site-varying p to the bar |
| Rmd:587 | "Every survey in this article is simulated by `pk_sim_removal()`" | sound | the gof scenarios bind `pk_sim_removal()` draws |
| recovery.md:1106-1108 | p has an interior maximum "only where the observed mean pass is below the middle pass": `catch_declines` "reads exactly that" | sound | truncated geometric's mean runs from (K+1)/2 at p 0 down to 1 |
| recovery.md:1128-1131 | all sound "where p is between 0.01 and 0.99"; "Outside it the boundary check flags p and every abundance loses its interval" | sound | p near 1 by hand: boundary fails, every N with no interval; `boundary_distance` 0.01 |
| recovery.md:1189-1192 | "Every standard verdict is at least 9 Monte Carlo errors inside its line: the nearest is `four_pass`'s coverage of p ... 9.1" | sound | recomputed from `recovery.csv`: 9.10 the minimum over the twelve margins |
| recovery.md:1195-1199 | `two_pass_low_p`: "each is flagged by `catch_declines`, `boundary: p` and `hessian`, and has no interval" | sound | all four shares 0.1295 = `any`, so the same fits |
| recovery.md:1203-1205 | "None of the six checks the recovery fits run flags it; goodness of fit, not run there, fails 0.115 ... against 0.045" | sound | flags and gof CSVs |
| recovery.md:1222-1225 | gof "not run either where the catch did not fall" | sound | `gof_skip.pk_removal()` |
| recovery.md:1235-1236 | "holds its level ... and seldom sees" | sound | as Rmd:554 |
| NEWS.md:14 | "no check sees it" | **not sound** (Finding 2) | gof 0.115 against 0.045 |
| NEWS.md:14 | "Its checks flag a catch that did not fall" | sound | as Rmd:137 |
| tests/testthat/test-recovery-removal.R:120 | test title "no check flags it" | sound in its scope | the test fits with `nsim = 0` and reads `any` over the six checks; not published |
| research/recovery.md:1247 (outside the section) | "`falling_p` ... has no abundance" | **stale** (Finding 5) | removal's `falling_p` has abundance |
| README.md, CLAUDE.md lines the branch added | no claim about what the checks flag | n/a | read |
