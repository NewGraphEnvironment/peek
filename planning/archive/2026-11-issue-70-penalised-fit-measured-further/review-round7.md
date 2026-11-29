## Checklist read

code-check.md (`## Mechanisms`): "A guard that fails toward pass", "One fact derived twice",
"Verification that reads its own output", "Restore the bug and prove the guard fires".
code-check-r.md: "`paste()` with a zero-length argument returns length ONE, not zero",
"`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are",
"`nzchar(NA)` is TRUE — non-empty checks silently pass NA". Diff read from file.

## What was run (clone /tmp/r7/peek at be4f741)

- `Rscript data-raw/recovery_tables.R`: "rewrote 35 tables", and `git status` is clean afterwards,
  so research/recovery.md at be4f741 is byte-identical to what the script writes, the two new
  tables included.
- The equal-means check, shown red and green: adding 1e-5 to one penalised `drops` mean in the
  bootstrap CSV stops the script ("does not hold the Hessian run's fits"); setting that row's
  `not_inverted` to 2 lets it through. The check passes on the real CSVs because the only rows
  whose means differ are the six of `low_p_psi_0.2`, all with `not_inverted` 6. The bootstrap
  run's ML rows equal the Hessian run's on every column.
- Since 6b510a5 no table but `penalised`, `penalised_boundary` and the two new ones changed
  (`git diff 6b510a5 be4f741 -- research/recovery.md` hunks are all in "A penalised fit").
- Every numbered claim in write-up-claims.md re-derived from the three CSVs, origin/main's
  recovery_penalised.csv and the two logs: 34 of 40 rows moved (19/20, 13/16, 2/4), 6 of them ML,
  0 of 84 elsewhere; largest penalised standard bias 0.0071 (`long_weak` sd 10), next -0.0067;
  lowest coverage 0.9420; sd-10 boundary max 0.0015 bar `split` 0.0285; bootstrap standard range
  0.934-0.9735, Hessian 0.942-0.966; the 11 Hessian rows below 0.90 (5 lower under the bootstrap,
  6 `closure` higher); `low_p_psi_0.2` not_inverted 6, errors 3, n 1997 at each penalty, 0
  elsewhere, not_converged 0 everywhere; per-penalty seconds 2328-9146 on twelve designs,
  14563-14652 and 16531-16623; sensitivity shares, margins and ratios as printed. All hold.
- A 400-survey probe of `low_p` (sd 2.5 refit) to test "there the penalty drags estimates toward
  one half": the flagged free surveys average ML psi 0.62 moved to 0.49, the unflagged 0.28,
  barely moved. The sentence is consistent with that; not a finding.

## Findings

- **[false-claim]** research/recovery.md:675 — "made on the Apple M4 Max (its header reads
  `Darwin 25.6.0`)". The log this sentence now names,
  `data-raw/logs/recovery_run/20261128_i70_recovery_run-penalised_occupancy.txt`, contains no
  `Darwin` string: its header reads `os macOS Tahoe 26.6.2` (line 15) and `cpu Apple M4 Max`
  (line 16). `Darwin 25.6.0` is line 13 of the old `20261116_04_…` log. The branch changed the
  log's name in this sentence and kept the header quote. Line 97-99 ("from another run, whose
  machine is said there") points readers here.
  - **Rule:** none (code-check.md, "One fact derived twice": a fact quoted from one artifact after
    the sentence moved to another)

- **[false-claim]** research/recovery.md:907-910 — "The Hessian run above also refits each survey
  at sd 2.5 and records, for each quantity a design is held to, the package's estimate, the
  refit's and the truth, and whether the package's fit failed a boundary row
  (`research/recovery_sensitivity.csv`)." That CSV holds no per-survey or per-quantity record: it
  has 14 rows, one per design, of summaries (move quantiles, shares, `mae_flagged`/`mae_rest`,
  ratio, margins). The per-survey rows `survey_moves()` builds are summarised in memory by
  `sensitivity_summary()` and written nowhere (`write_rows()` is called only for the three CSVs,
  data-raw/recovery_run-penalised.R:670-673). A reader following the pointer for survey-level
  estimates finds none.
  - **Rule:** none

- **[false-claim]** data-raw/logs/recovery_run/README.md:29-30 — "A further `_bootstrap` segment is
  the same script with unmarked's bootstrap interval, on a short run, kept for its time per
  survey." The branch adds a second `_bootstrap` file,
  `20261128_i70_recovery_run-penalised_occupancy_bootstrap.txt`, which is a full run (reps 2000,
  every design, 100 resamples, "wrote research/recovery_penalised_bootstrap.csv"). The line, not
  changed by the diff, is now untrue of that file; the new sentence below it ("the first full run")
  contradicts it without replacing it. The claims list left this line out (it is not an added
  sentence, but the added file makes it false).
  - **Rule:** none (code-check.md, "Documentation Staleness")

No code defect found in data-raw/recovery_tables.R's new code: both tables match the CSVs, the
equal-means check skips exactly the rows with `not_inverted` not 0 and fires on a planted
change, and no other table moved.
