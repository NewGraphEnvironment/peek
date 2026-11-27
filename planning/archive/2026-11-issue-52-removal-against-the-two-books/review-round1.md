## Checklist read

- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms", table rows skipped; of the
  24 headings after them, "An assertion that matches an interpolated value cannot see the claim
  around it" and "Documentation Staleness" in full; 22 not read beyond their index lines.
- `code-check-r.md`: 8 of 132 headings in full ("A `data-raw/` script must load the source tree,
  not the installed package"; "Rscript reads a script as it runs, so never edit a script while a
  run of it is in flight"; "`deparse(body(f))` excludes formal defaults, so a body scan cannot
  see a default"; "`$` on a list partial-matches, so a longer sibling key answers for a missing
  one"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`[[` on a named
  ATOMIC vector with an absent key is an error, not `NULL`"; "Numeric routines that err at their
  edge, and `round()`"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so
  a `tryCatch(error =)` around it never fires"); 124 not read beyond their index lines.
- `code-check-shell.md`: 1 of 75 headings in full ("A verification command can be shadowed by a
  shell function or alias"); 74 not read beyond their index lines.
- `code-check-spatial.md`: none of 98 (the diff has no spatial code); index lines only.
- Index, diff and changed files read from file (the diff at `/tmp/codecheck.YzNWu9/diff` is
  byte-identical to `git diff origin/main...HEAD`; the changed files were read in the repo at the
  same commit, the tree clean).

## What this round read

Code-check round 1 of #52: the two scripts, and the rows against the code. Reviewer's focus this round: `data-raw/bayesian_alignment_check.R` (the entry `reviews$removal`),
`data-raw/bayesian_alignment_mutate.py`, every row of `research/bayesian_alignment_removal.md` and
the two new rows of `research/bayesian_alignment.md` against the code, the ten `pattern:` owners,
and the counts in `research/README.md` and `CLAUDE.md`. Pages of the books and CSV cells were left
to the other reviewer, apart from the cells a statement about the code turned on. Read at
`8265083`, base `origin/main` at `2858c0e`. Everything run was run in a clone named `peek` under the
session's scratch directory; nothing in the repo was touched but this file.

## Findings

- **[bug]** `research/bayesian_alignment_removal.md:232` (row `catch_did_not_fall`: "`catch_declines`,
  the boundary check and `hessian` each fail"), `:157` ("and three checks fail") and `:38-39`
  ("with no interval and three failed checks") — this is said of what the code does wherever the
  catch did not fall, and it is what one design showed. `hessian` fails only while the curvature
  at the edge is at or below the check's fixed `1e-6` (`R/pk_diag_convergence.R:39`, `:62`), and
  that curvature grows with the fish: at the lower edge it is about p × (S − T(K − 1)/2), with p
  near 2.06e-9, T the total catch and S the catch weighted by the passes before each fish's own
  (at three passes S − T is the last pass's catch less the first's, summed over sites). So
  `hessian` passes once the last pass outruns the first by about 485 fish over all sites at three
  passes (about 970 at two). Reproduced with `pk_fit_removal(y, nsim = 0)`:

  | survey | `hessian` value | checks that fail |
  |---|---|---|
  | 48 sites of (20, 25, 30) | 9.9e-07 | `hessian`, `boundary`, `catch_declines` |
  | 50 sites of (20, 25, 30) | 1.03e-06 | `boundary`, `catch_declines` |
  | 10 sites of (100, 200, 300) | 4.12e-06 | `boundary`, `catch_declines` |
  | 30 sites of (40, 80) | 1.24e-06 | `boundary`, `catch_declines` |
  | 60 sites of (10, 12, 14, 16) | 1.24e-06 | `boundary`, `catch_declines` |

  In those fits `standard_errors` passes too (the coefficient's standard error is finite, in the
  hundreds), and `optimiser` passes as on every fit, so two rows flag the fit, not three. The count is
  off the other way on the design it was read from: `research/recovery_flags.csv` has
  `standard_errors` failing on 0.0115 of `two_pass_low_p`'s fits beside the 0.1295 for each of the
  three named, so some of those fits fail four (a seeded sample of 600 surveys of that design: 78
  whose catch did not fall, 72 with three failed checks and 6 with four). The two-pass design has
  10 fish a site, so no fit of it can reach the size at which `hessian` passes. What does hold for
  every such fit: `catch_declines` fails and `boundary` fails (p is within 0.01 of 0), so p and
  every abundance keep their value and lose their interval; the rest of the row stands. It bears
  on #95: on a large survey whose catch did not fall, the three convergence rows all pass. One
  clause more of the same sentence, smaller: "the search ends at the lower edge of its interval"
  is not what happens where the mean pass equals the middle pass exactly (10 sites of (5, 5, 5)
  ended at a logit of −16.3, p 8e-08, where the likelihood is flat to the machine); it is flagged
  all the same. A fix that keeps the row true: name the two checks that always fail, and say
  `hessian` failed as well on every such fit of the two-pass design.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `research/bayesian_alignment_removal.md:233` (row `sample_checks`) — "its note counts
  the sites whose own catch did not fall". The note counts the sites with a catch that "caught as
  many on the last pass as on the first" (`flat <- sum(total > 0 & y[, k] >= y[, 1])`,
  `R/pk_fit_removal.R:254`), and the sites that caught none. This file's own meaning of a catch
  that did not fall (the row above it, and the check this row describes) is a mean pass of capture
  not below the middle pass. The two are the same at two and three passes and differ at four,
  which the rule allows and `four_pass` has, in both directions: a site of (5, 0, 9, 4) has a mean
  pass of 2.67, not below 2.5, and is not counted; a site of (5, 9, 0, 5) has 2.26, below it, and
  is counted (reproduced on those two sites beside two whose catch falls: the note reads "1 of 4
  sites with a catch caught as many on the last pass as on the first", and the one is the second).
  The plan review named the difference (Gap 4, "L254 against L263"); the row took the help page's
  words for it. Say what the note counts.
  - **Rule:** none (the repo's writing rule "State each claim by the code's definition" is the one
    it breaks; no heading of the code-check index covers a sentence that names a set by a
    neighbouring definition)

- **[fragile]** `research/bayesian_alignment.md:365` (new row `interval_follows_parameter`) — "An
  estimate whose parameter has no design, such as the abundance a removal fit computes at each
  site (#12), is computed from the parameters that have one". Of the estimates that sentence
  names, only removal's abundance is: an overlap fit and a richness fit have `designs = list()`
  (`R/pk_fit_overlap.R:130`, `R/pk_fit_richness.R:142`), so `overlap`, `richness` and `coverage`
  are each an estimate whose parameter has no design, computed from the data, in a fit where no
  parameter has one. The code does nothing to them (`pk_diag_boundary()` returns no row, so
  nothing is flagged), so the row's second clause is true of them only because it never applies.
  The wording is the code comment's (`R/fit-object.R:76-77`), and the row beside it, `bar_count`,
  names richness, so these rows are read across the models. Scope the sentence to a fit that has a
  parameter with a design, or to removal's abundance, the one case there is.
  - **Rule:** none

## Checked and found sound

What was run, so that a clean line here is a measurement:

- `Rscript data-raw/bayesian_alignment_check.R <model>` for each of `removal`, `occupancy`,
  `multiscale`, in the clone at `8265083`, tree as committed: PASS each; 34 rows for 34 and
  `settings: 20` (removal), 55 rows for 55 and 120 citations (pattern), 37 for 37 (multi-scale).
- `python3 data-raw/bayesian_alignment_mutate.py` in the clone, tree as committed, 23:07:43Z to
  23:11:48Z (4 minutes 5 seconds), its own exit 0: 123 `as expected` lines and no `NOT AS
  EXPECTED`; "118 defects, 118 failed as expected; ALL AS EXPECTED"; 68 failures the check can
  report, 66 seen red, the two unseen the two excused. `removal's own file` passes and each of its
  two pins goes red alone. These are `findings.md`'s counts for Phase 4.
- **The runner's new code.** `models_line` is there once and in no entry (`setting(...,
  entry=None)` asserts both); the case that leaves `models` at the pattern alone now prints one
  FAIL line for each of the two entries left out, each holding the expected text; `theirs()` reads
  `second` only when no model is passed, so the loop's calls before `second` is bound do not
  reach it; `entry_of()` cuts at the entry's end marker, so `pinned()` cannot read the next
  entry's pin; both `n_quotes <- 4L` (multi-scale's and removal's) are changed only inside the
  entry named. No guard found that fails toward pass and no assertion that cannot fire. Not
  findings: `its` (line 368) is no longer read by anything, and `run()`'s docstring still says "a
  case of the second model".
- **The entry.** `pattern` has 17 names, each a choice of both files; `choices` has 34; `mentions`
  counts 4 lines for `aic` (two in `R/pk_fit_removal.R`, two in `R/fit-object.R`) and none for a
  prior; `every` matches the one line of `R/recovery-removal.R` that calls `pk_fit_removal(`;
  `tiny_fit` returns the seven checks the owners name; `n_quotes` 4 and `n_pages` 67 are the
  file's.
- **The ten `pattern:` owners.** `pk_diag_gof(nsim)`, `pk_diag_gof(alpha)` (`R/pk_diag_gof.R`),
  `pk_diag_boundary(distance)` (`R/pk_diag_boundary.R`), `recovery_bar[bias]`,
  `recovery_bar[coverage]` (`R/recovery.R`), and the checks `optimiser`, `hessian`,
  `standard_errors` (`R/pk_diag_convergence.R`), `boundary` (`R/pk_diag_boundary.R`) and `gof`
  (`R/pk_diag_gof.R`): each is made in a file that is in every model's `recovery_sources`, and the
  pattern row named holds its value (the check's own pass). No setting of removal's own files is
  handed to the pattern, and no row of removal's file is anchored in a shared file.
- **The other 32 rows of removal's table, and `bar_count`,** read against the function around
  each cited line and found true of it: among them what `removal_core()` does where the Hessian is
  not finite or not positive (no `vcov`, no standard error, every abundance without an interval:
  a survey with no catch at all shows it), a site with no catch (0, no interval, among sites that
  have one), what `gof_skip.pk_removal()` skips (two passes; no catch or a mean pass not below the
  middle; a fitted abundance past the integer range), the literal `code = 0L` that
  `pk_diag_convergence()` reads with the warnings in the row's note, what `fit_checked()` blanks
  (`se`, `lower`, `upper` of a flagged parameter and of every row with no design once any is
  flagged), how `recovery_meets_bar()` holds a count (`abs(bias) / truth`, the mean error over
  the mean truth, at 0.05, with the same coverage floor; richness's `richness` row is on the
  count scale too), six of seven checks run with the goodness-of-fit check off, 200 surveys with
  99 simulated a scenario and the seed 20261115 (`data-raw/recovery_run.R`), the one-pass survey
  the simulator draws and the fit refuses, the FSA and `multinomPois()` tests, and
  `research/recovery.md`'s line on a search by gradient on the floor design. Both lines the
  pattern's two new rows anchor were put there by #12's commits (`6b46efc`, `990da12`).
- **Counts.** `research/README.md`: 55 choices (pattern), 34 with 17 and 17 (removal), one row
  that should change and two questions (#95; #96, #97, each open and about what the file says),
  "third model". The pattern file: "Fifty-five", four differences by design and nine that differ
  unchanged by two `aligned` rows, 120 citations, the two new rows' pages already listed.
  `CLAUDE.md`: the check covers three models. The planning notes' statements of what was run
  (27 problems on the stub; 123, 118, 68, 66) agree with the runs repeated here.
