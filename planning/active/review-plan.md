# Plan review of #52's plan (a Plan agent, spawned 2026-11-26T22:35:32Z, read-only at `8720cc9`)

The agent's report as it returned, taken from its transcript by script. What was done with each finding is in `findings.md`, "The Plan review, folded".

## The report

Read-only review at `8720cc9` on m1. No blocker. Three things need fixing before the phase they affect:

- **Phase 4's count is wrong.** The runner will print 118 defects from 123 runs, not 119.
- **Decision 5's example is wrong.** 0.447 passes the number check, on an occupancy cell.
- **A `should change` row cannot pass in Phase 3.** Its issue number is not filed until Phase 5.

## What I ran

All of it wrote nothing; `git status --porcelain` was empty afterwards.

- `Rscript data-raw/bayesian_alignment_check.R occupancy` and `... multiscale`: both PASS (53 rows and 24 settings; 37 rows and 29 settings). I did not time them.
- The check's denominator section (`data-raw/bayesian_alignment_check-model.R` L439-487), replicated in memory for `removal`.
- The check's number pool (L249-255), replicated in memory.
- Greps for the three tripwires over removal's ten files under `R/`.
- `pdftotext` to stdout on two BDA3 pages.

I did not open the books beyond those two pages, did not read the issue on GitHub (so "no comments" is unchecked), and did not run the stub or the runner.

## The six questions, in brief

1. **20 settings: right, 10 and 10.** Confirmed by execution.
2. **Nothing in the body fails unexpectedly for removal.** Three behaviours pass silently and the plan misses them (Acceptance 2, Gap 6, Acceptance 3).
3. **The runner needs more than the two strings (Gap 1).** 68, 66 and 2 are derivable; 119 is not. The fixture needs no change.
4. **One holder of "53" is not in the plan**, and several sentences move with the new row's verdict (Gap 2).
5. **Rows the list misses:** Gap 4.
6. **Ordering and Validation:** Ordering 1-2, Acceptance 1-5.

## Acceptance

1. **119 is not what the runner prints.**
   - `data-raw/bayesian_alignment_mutate.py` L501 and L512 count defects as runs less clean cases.
   - The last log (`data-raw/logs/bayesian_alignment/20261126_i69_bayesian_alignment_check_planted-defects.txt`) has 120 `as expected |` lines, 4 of them clean, and ends "116 defects, 116 failed as expected".
   - Decision 6 adds one clean case and two pin cases. The last line will read "118 defects, 118 failed as expected", from 123 runs.
   - "68 (64 `bad()` calls and 4 reasons); 66 seen red" holds, provided the body is unchanged and the new entry's comments never contain the text `bad(`. The scan at L479 reads comments too.

2. **0.447 passes the number check by coincidence.**
   - `research/recovery_states.csv` has occupancy's `falling_p` mean at 0.44699, and the pool takes the pattern's rows of all five CSVs (body L252).
   - So Decision 5's example never fails, and nothing forces the prototype's number to be left out or named with its producer.
   - "1.000" matches any cell equal to 1.
   - Unread by the check: a number in a code span, and one of fewer than three decimals. `research/recovery.md` "Removal" has several of the second kind (0.33, 14.5, 12.6%, 34.98, 86.29, 4,260).
   - A computed number such as the −0.126 at L1346 fails loudly, which is right.
   - Validation's "Each number ... by the check" therefore proves pool membership only. Phase 6's sentence list is the real hold, and should name these classes.

3. **"20 settings owned" does not prove the split.** The body's comment at L489-491 says a `pattern:` owner is not checked to be a shared-file setting. `pk_fit_removal(nsim)` handed to `pattern:gof_p_value` would pass.

4. **The "nothing moved" diff leaves out a source file.** `git diff --stat origin/main...HEAD -- R tests` omits `data-raw/recovery_run.R`, which `recovery_sources$removal` lists (`R/recovery.R` L283-287) and the digest reads (L310-323). Add it to the pathspec.

5. **Phase 1's red test should predict its FAIL lines.** By reading (not run), a bare stub gives 26:
   - 20 "no row owns it";
   - 2 "no page of <book> is cited";
   - 2 "The pages read: 0 lines for <book>";
   - 1 "no number to three or more decimals";
   - 1 "the pattern's choice aic: 2 lines of this model's own files match /aic/" (body L411-417; `R/pk_fit_removal.R` L109 and L232).

   The plan also says "four headings" and names three; the body reads three.

## Ordering

1. **A `should change` row cannot pass Phase 3's last box.** Body L535-545 requires "Issue #N" in the row and in its item. The issue is filed in Phase 5. File it at the end of Phase 3, before the PASS box.

2. **The plan review is folded in Phase 6**, after Phase 3's rows are written and Phase 4's counts are "written before the run". #69 folded its review during Phase 1. Fold this one before Phase 3.

3. **Between Phase 1 and Phase 4 the runner dies part-way.** The `AssertionError` fires at L322, about 80 cases in, not at the start. The full check also fails until Phase 3. Harmless if neither is run or logged in between; say so in the plan.

## Gap

1. **The runner, beyond the two strings.**
   - `second` and `its` (L339) are closed over by `theirs()` and `pinned()`, and `second` is read again at L444 beside a hard-coded multi-scale path. A loop that rebinds `second` for removal breaks the structural cases at L352-370 and the code case at L441-444. Both fail loudly. Pass the model as a parameter.
   - The three case names say "the second model's"; give each the model's name.
   - With `models <- "occupancy"`, the case at L327 now prints two FAIL lines. It is still as expected, but it changes the log.
   - `pinned()` searches from the entry's marker to the end of the file, not to the entry's end. That is sound only while every entry has both pins.
   - The docstring (L31-36) and the comments at L319-321 and L335-338 name one second model.
   - The fixture needs nothing. It writes a row for every pattern choice, `recovery_bar_count <- 0.05` is a whole line once (`R/recovery.R` L34), and no setting is owned by the new row.

2. **What holds the pattern's count, by grep for 53 and fifty-three.**
   - `research/bayesian_alignment.md` L28, "Fifty-three choices": not in the plan, and nothing checks it.
   - `research/README.md` L18: in the plan.
   - Not in the plan: the pattern file's header line (L3-13), and L471-472 ("It covers occupancy").
   - Verdict-dependent: L39 "Four differences", L44 "Nine more rows differ", and `research/references.md` L132 "Six of its rows ... `outside the books`". Decide the row's verdict, then read these.
   - `n_pages` (118) rises by every citation in the new row, and the row must cite a page unless it is `no bearing` or `outside the books`.
   - The logs README's "all 53" is historical; leave it.

3. **What the `bar_count` row must get right.**
   - The bar is richness's too (`R/recovery-richness.R` L89 and L103), so it is not removal's alone.
   - The share is mean error over mean truth (`R/recovery.R` L56 with L170), not a mean of relative errors. The two differ on `varied_n`.
   - The coverage floor is the same (L60).
   - L56 and L57 are each a whole line once, so they can be second anchors, where the 5% is applied.
   - By Decision 2's own reason, `R/fit-object.R` L81-82 is also anchored by no row: abundance loses its interval when p is flagged. `boundary_reads_headline` states that fact but is anchored in another file. Take it as a second anchor on `diag_with_every_fit`, or say why not.

4. **Choices the Phase 3 list would not cover.**

   `R/pk_fit_removal.R`:
   - L123-124: one site is accepted and one pass refused. The plan's "two-pass design" is the hard design, not this.
   - L128 and L133: whole numbers within `1e-8`, then rounded. This is in Phase 2 but has no row.
   - L178-184: the optimiser's warnings are muffled and kept.
   - L191-192: a variance only from a finite, positive Hessian. Otherwise every N loses its interval through L221, whose comment names only the no-catch site.
   - L200, L214-215 and L303: N is not rounded, its interval's ends are, and the simulation rounds it.
   - L254 against L263: the note's per-site criterion differs from the check's pooled one.
   - L293-295: a third reason the check is not run (integer range).
   - L303: the simulation draws new totals, where the likelihood conditions on them.

   `R/pk_sim_removal.R`:
   - L49: one pass is allowed, where the fit refuses it.
   - L58-63: p by pass, never by site.

   `R/recovery-removal.R`:
   - L57: N's truth is the realised N, on the count scale. `estimand_parameter` should anchor it beside L54.

   `tests/testthat/test-recovery-removal.R`:
   - L93 is the pattern's `recovery_false_alarm` made again. Multi-scale's test has the line too (L174) and its file left the row out. Take it or say why not.
   - L104-131 are `hard_case_measured`.

5. **The word family for "a population size as a parameter" misses a passage.** BDA3 p. 80, ch. 3, exercise 6 is "Binomial with unknown probability and sample size", with N and the probability both unknown and Raftery's Poisson prior on N. I found it by `pdftotext`. None of "population size", capture, recapture, removal or "unknown N" hits it, and ch. 3 is not a starting chapter. Add "sample size", binomial and Raftery. I also confirmed BDA3 p. 89, "Number of parameters increasing with sample size".

6. **"p 0.447" is read as a page.** The wide pattern at body L161 fails it, loudly. The plan and `recovery.md` write it that way throughout. The escapes are `p = 0.4` or backticks, and backticks hide the number from the number check.

7. **The stub entry omits `numbers_other`.** The loop removes every entry variable before each model (`data-raw/bayesian_alignment_check.R` L389), so a number outside the pool would stop R with an error, not a FAIL.

8. **Lines that cannot be anchors** because they repeat in `R/pk_fit_removal.R`:
   - `k <- ncol(y)` (4 times);
   - `log_q <- stats::plogis(-b, log.p = TRUE)` (3);
   - `y <- fit$data$y` (3);
   - `p <- stats::plogis(b)` (2);
   - `total <- rowSums(y)` (2).

## Assumption

1. **`missing_visit` under the pattern's name.** The pattern leaves a missing visit out; removal refuses a missing catch (L125-127). The row should say it differs from the pattern's.
2. **`falling_p_case` is in two places**, the hard design (L70) and the scenario (L83). Both can be anchors, since they are in one file.
3. **The other chapters Phase 2 names are unverified by me.**

## Scope

Decision 6 leaves removal's `every`, `mentions` and `tiny_fit` never shown red on removal. That is acceptable, since the body is the same code, but the pull request should say it.

## Checked and sound

- **Settings.** 5 defaults (`pk_fit_removal` level and nsim, `pk_diag_gof` nsim and alpha, `pk_diag_boundary` distance), 2 of the bar, 6 of the rule and 7 check names. There is no `boundary_fitted`.
- **Tripwires.** `aic` 4 (two in `R/fit-object.R`, two in `R/pk_fit_removal.R`), prior 0, c-hat only in `R/pk_diag_gof.R`.
- **`every`.** One line holds `pk_fit_removal(` in `R/recovery-removal.R` (L49).
- **CSVs.** `recovery_starts.csv` and `recovery_states.csv` have a `model` column and no removal rows, which is harmless.
- **The issue's numbers.** 0.966, 1.000, 0.973, 0.115, 0.180 and 0.130 are all in removal's rows.
- **Pattern names.** All 15 the plan lists exist in the pattern's `choices`.
- **Other readers.** No file under `tests/`, `R/`, `.github/` or `_pkgdown.yml` names the alignment files.
- **Tools.** cred 0.8.0 exports both functions, and both PDFs are present.

### Critical Files for Implementation

- /Users/airvine/Projects/repo/peek/data-raw/bayesian_alignment_check.R
- /Users/airvine/Projects/repo/peek/data-raw/bayesian_alignment_check-model.R
- /Users/airvine/Projects/repo/peek/data-raw/bayesian_alignment_mutate.py
- /Users/airvine/Projects/repo/peek/research/bayesian_alignment.md
- /Users/airvine/Projects/repo/peek/R/pk_fit_removal.R
