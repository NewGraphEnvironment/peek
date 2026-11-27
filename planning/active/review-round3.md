# Code-check round 3 (#92), branch at 5580fa1

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); not the
  stand-alone rules or Security sections (about 25 headings not read).
- code-check-shell.md, by heading: "Empty arrays under `set -u` on bash 3.2", "macOS
  `/bin/bash` 3.2 quote-matches a heredoc inside `$( )`...", "`grep -c` prints the count AND
  exits 1 when it is zero", "`a && b || c` runs `c` when any step before the `||` fails",
  "`wait` with no argument...", "A heredoc whose body contains its own delimiter...",
  "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE", "`&` binds to the whole `&&`
  list...", "Reading a file line-by-line drops the last line without a trailing newline".
  About 95 headings not read.
- code-check-r.md, by heading: "`Rscript -e` supplies `--args` itself...", "Rscript reads a
  script as it runs...", "`read.delim()` quotes by default...", "A `data-raw/` script must
  load the source tree...", "Forked `parallel::mclapply()` workers segfault...",
  "`identical(-0, 0)`...", "`tolerance` in testthat is RELATIVE...". About 120 headings not
  read.
- code-check-spatial.md: no heading names a tool this diff uses; none read.

index, diff and changed files read from file.

## The mechanism behind rounds 1 and 2

Both rounds found the same thing: **a consumer, and the check of it, were written from one
model of what a run leaves, and nothing derived that model from the real producers.**

- Round 1: `runs_collect.sh`'s acceptance test ("rc 0 and a `finished` line") and the stub in
  `runs_collect-check.sh` came from the same picture of a run that ends clean. The real
  samples script is built to stop after it prints what it measured. The check passed because
  the stub could not do that.
- Round 2: the committed check log was treated as evidence for scripts that had changed after
  it was made. Its `commit` line is the only thing that ties it to a version. Nothing holds
  that commit to the last change of what the log tests. And `runs_collect-check.sh` does not
  refuse a dirty tree: it copies the working tree's `runs_launch.sh` and `runs_collect.sh`
  into a clone of HEAD, and reads the working tree's `runs_list.tsv` and
  `recovery_run-merge.R`.

Where the mechanism reaches in this diff, and whether it holds now:

1. **The collect's three line predicates against the seven real producers' output.** Holds.
   `recovery_run.R`, `multiscale_samples.R`, `multiscale_shared.R`, `multiscale_starts.R`,
   `overlap_smoothing.R`, `overlap_interval.R` and `richness_range.R` each print `started
   <stamp> ` and `commit <sha> ` (with cat's trailing space, which `grep -qx "commit $C *"`
   and `cut -c9-18` allow) before any stop that can follow. Each prints a `finished ` line
   last.
2. **A stopped run under `--logs-only` against the producers that stop on what they
   measured.** Holds. The samples script's floor stop comes last, after every table is
   printed. The shared-water script's draw and control stops come after its table is
   printed. Each has an rc, and the collect keeps the log. A run with no rc (killed, or
   still running) is still refused, and the check shows that.
3. **The collect's two readings of the started line** (line 54 `^started
   [0-9]{4}-..-..T`, line 80 `^started `). Holds: no producer prints another line starting
   `started ` before its stamp. The two patterns agree only because of that.
4. **The list's `bundle` and `csv` columns against what each script writes.** Holds for
   every row: `recovery_<model>`, `samples_multiscale`, `shared_multiscale`,
   `smoothing_overlap`, `interval_overlap` and `range_richness` under `inst/vignette-data/`,
   and `recovery_smoothing.csv`, `recovery_interval.csv`, `recovery_range.csv` and
   `recovery_range_theirs.csv` under `research/`. `starts` writes neither. Only the merge
   names are checked mechanically.
5. **The list's merge names against `recovery_run-merge.R`.** Holds. The check holds them,
   and shows a changed name red.
6. **The committed check log against the scripts it tests.** Holds now. The log names
   4bf9eef, which comes after b866b53, the last change to `runs_collect.sh` and
   `runs_collect-check.sh`. I re-ran `runs_collect-check.sh` under `/bin/bash` in a scratch
   clone at 5580fa1 (`/tmp/r3review/peek`) and got rc 0 and "9 of 9 refusals shown". With
   times, SHAs and temp paths normalised, its output matches the committed log line for
   line. The one difference is the clone's branch name inside log_name's "is not <default>"
   message. The gap that let round 2 happen is still open (no dirty-tree refusal, and
   nothing holds the log's commit to the scripts' last change), but it is not wrong today.
7. **The by-id mutation log at ec9300d against later commits.** Holds. After ec9300d, the
   only change to `R/recovery-multiscale.R` wraps two `abort_chk()` lines, and no row
   anchors on them. `test-pk_fit_multiscale.R` changed in a comment only.
   `test-recovery-multiscale-designs.R` and `test-recovery-multiscale.R`, the files the 35
   rows name, did not change.
8. **`multiscale_starts.R`'s copy of the fit's two searches against `pk_fit_multiscale()`.**
   Holds, and is guarded. The optim call, controls, starts and `multiscale_keep()` match.
   `design_search()` returns a one-column design as written, so `searched` is `d`. The
   script stops on any survey where the two differ.
9. **The samples script's `in_rule` against its bundle test's**, both with `- 1e-9`, and
   the shared script's against its test, both without. Hold.
10. **`runs_compare.R`'s key against the old bundles' columns.** Holds: the `psi`, `p`,
    `samples` and `theta` columns missing from the current bundles are filled from their
    single-valued `facts`. But see the finding below: it is the same mechanism once more.

## Findings

- **[severity: fragile]** data-raw/runs_compare.R:79-87 (`compare_table`). For the keys in
  common it keeps one `largest` change over every numeric column, and does not say which
  column it came from. Phase 5 (task_plan.md:168) uses this script to show that "every
  number of every kind is the same, with `in_rule`, `resampled`, `rule`, `built` and
  `digest` the only things that differ". `resampled` is numeric, and it will move by up to
  1 when the rule's `samples` goes from 2 to 3: for the "2" and "3/2" kinds,
  `mean(samples >= 2)` is 1 and `mean(samples >= 3)` is 0 or 0.5. Any other numeric change
  then sits under that 1 and cannot be seen.
  - Reproduced in a scratch clone. I set the "2" kinds' `resampled` to 0 (the expected
    move) and added 0.003 to one kind's `coverage` (a move that should not happen). The
    script printed only `every number identical: FALSE; largest change 1`.
  - So the comparison the plan relies on to say nothing else moved is the comparator's own
    summary of what it expects, not of what is there. It does not affect the next step
    (the evidence run and `--logs-only`). It decides whether Phase 5's comparison can fail.
  - What fixes it: report the largest change for each numeric column, or name each column
    that moved.
  - **Rule:** code-check.md "A proxy is not the property"

The path the next step takes, `runs_launch.sh <commit> <dir> samples starts` and then
`runs_collect.sh --logs-only`, I traced line by line against both scripts' real output. I
also checked that `caffeinate -i` passes on the utility's exit status (3 in gives 3 out) and
its environment (`R_PARALLEL_PORT` reaches Rscript). I found nothing that breaks it.
