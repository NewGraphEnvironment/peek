## Checklist read

- code-check-python.md: in full.
- code-check-shell.md: read by heading, 5 sections (`a && b || c` runs `c` when any step before the `||` fails; macOS `/bin/bash` 3.2 quote-matches a heredoc inside `$( )`; `grep -c` prints the count AND exits 1 when it is zero; BSD vs GNU sed/grep portability; `wait` with no argument waits for every background job in the shell). Not read: the rest (about 95).
- code-check-r.md: read by heading, 5 sections (`read.delim()` quotes by default; `Rscript -e` supplies `--args` itself; `system2(stdout = TRUE)` warns on a non-zero exit; Rscript reads a script as it runs; `paste()` with a zero-length argument returns length ONE). Not read: the rest (about 125).
- code-check-spatial.md: no heading read; the diff uses no spatial tool (about 110 not read).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped. No heading under the other sections read.

index, diff and changed files read from file

## What was run (in a clone at b866b53, /tmp/rv2/peek, never in peek-23)

- `/bin/bash data-raw/runs_collect-check.sh` under macOS bash 3.2: rc 0, `9 of 9 refusals shown`, and the
  new `--logs-only` cases pass: a stopped run (rc 1, no `finished` line) has its log copied and is named
  `extra stopped (rc 1, finished line: 0)`; with no rc file the collect still refuses.
- `test-recovery-multiscale-designs.R` under `load_all()`: 95 passed, 0 failed, 0 errors.
- Every source string of the new and re-anchored mutation rows on `R/recovery-multiscale.R` is found
  exactly once in the file.
- `Rscript data-raw/runs_compare.R origin/main`: runs. Against bundles changed by hand (columns `psi`/`p`
  added to the samples kinds, and `design`/`samples`/`theta` to the shared kinds with the facts'
  `samples`/`theta` removed), the key columns the older bundle lacks are filled from its `facts`, and all
  rows match.

Read and found sound: the `--logs-only` branch of `runs_collect.sh` (a run with no rc file is refused
in every mode; the other refusals still apply to a stopped run, since that branch does not skip
them), the `_i<N>` segment taken from `log_path()`, `recovery_form_cells()` / `_choose()`,
`recovery_psi_range_choose()`, the form and range lines of `multiscale_samples.R` (the range's three
cells at 0.5 with three samples taken from the grid line, and the duplicate guard now keyed on
`psi` and `p`), and the per-design guards of `multiscale_shared.R`.

## Findings

- **[severity: fragile]** data-raw/logs/recovery_run/20261126_i92_runs_collect-check.txt:1-63. The log of
  the check kept in the tree was made at `9a3ddfa` (its line 2), before b866b53 changed
  `runs_collect.sh` and `runs_collect-check.sh`. Its refusal texts are the old ones (`1.` shows
  "REFUSE: extra did not end with status 0" and `4.` shows "REFUSE: extra's log has no finished line",
  and neither message is in the script now). Its `--logs-only` section has no stopped-run case and no
  no-rc case. The README entry added in b866b53 says that `--logs-only` "takes the log of a run that
  stopped". The fix's commit message says "The check shows both", but the committed evidence shows
  neither case, and it does not record the script as it stands. Run at HEAD (above), the check gives
  the new texts and both cases. The fix: run `data-raw/runs_collect-check.sh` again at the commit that
  holds the final collect and check, and replace the log with that output.
  - **Rule:** code-check.md "Written data outlives the fix"

/Users/airvine/Projects/repo/peek-23/planning/active/review-round2.md
