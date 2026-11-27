# Code check, round 1: branch 92 (Phases 1-3), `git diff 2858c0e...HEAD`

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks
  skipped): a guard that fails toward pass; a fixture that cannot reach the failure mode; a
  proxy is not the property; verification that reads its own output; a guard's scope, escape
  hatches, and remedies; a fix lands in one of two callers; restore the bug and prove the guard
  fires; a shared working tree; a wrapper's exit is not the work; zero-length, empty and unset;
  the probe is broken before the world is; written data outlives the fix; serialization loses
  meaning silently; one fact derived twice. No heading under "Rules that stand alone" read.
- code-check-shell.md: read 6 headings ("macOS `/bin/bash` 3.2 quote-matches a heredoc inside
  `$( )`…", "`a && b || c` runs `c`…", "`wait` with no argument…", "Parallel writers sharing one
  output file…", "BSD vs GNU sed/grep portability", "A failed `cd` lets every later command
  run…"); the others not read.
- code-check-r.md: none read in full; checked against the index lines for `read.delim()`
  quoting, `system2(stdout = TRUE)` status, forked `mclapply`, "Rscript reads a script as it
  runs", `data.frame()` recycling. The others not read.
- code-check-spatial.md: none read (nothing spatial in the diff).

What I ran, in a clone at /tmp/rv92a/peek (branch at 3545120), not in peek-23:
- `/bin/bash data-raw/runs_collect-check.sh` (bash 3.2.57 is `bash` on PATH here, so the
  launch and collect it calls ran under 3.2 too): `9 of 9 refusals shown`, exit 0.
- `data-raw/multiscale_starts.R` from a copy with `each <- 2L`: 48 surveys, the self-check
  that the copied search matches `pk_fit_multiscale()` held on every one; `diagnostics$pass`
  exists, so the "no check failed" count is real.
- `tests/testthat/test-recovery-multiscale-designs.R` under `NOT_CRAN=true`: all pass.
- Every mutation row whose file is `R/recovery-multiscale.R` (53): each anchor occurs exactly
  once in the file.
- Checked by hand: the log lines `started`/`commit`/`finished` of all eleven run scripts
  match what the collect greps (`commit <sha> ` with cat's trailing space matches
  `^commit $C *$`); `log_path()` creates no directory; the merge script reads only its six
  named CSVs, so the extra `recovery*.csv` the collect copies (range, smoothing, interval) are
  inert; the runs_compare keys are unique in both old and new bundles and the old bundles'
  facts hold one value for each filled key.

## Findings

- **[severity: fragile]** data-raw/runs_collect.sh:42-48 with data-raw/multiscale_samples.R:365-368 (the last `stop()`) — the evidence run cannot be collected in the one outcome the samples script is written to keep a record of. The script's header says that when the floor read is not the 0.93 the form and the range were built at, "a run that stops there has still printed what it measured, and writes no bundle", and the plan (Phase 4) brings the evidence run's logs back with `runs_collect.sh --logs-only` and says a floor that is not the one expected "is followed as written and told to the owner". But that `stop()` gives the run `rc` 1 and no `finished` line, and the collect's refusal loop runs before `--logs-only` is consulted, so it refuses with "samples did not end with status 0" and, since the loop exits on the first refusal, refuses the `starts` log launched beside it too. The log the plan needs in that branch has to be copied and named by hand, which is the work the driver replaces. Either let `--logs-only` accept a run whose log ends in the script's own stop message (and still refuse a crash), or have the samples script end with status 0 and a `finished` line after printing that it wrote no bundle.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other issues found. index, diff and changed files read from file
