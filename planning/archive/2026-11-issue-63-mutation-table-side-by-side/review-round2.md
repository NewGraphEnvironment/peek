# Code-check round 2 for #63 (branch diff against main, at 3337bb3)

## Checklist read

- `code-check-python.md`: in full (nothing in this diff is Python).
- `code-check-r.md`: read 6 headings: "`on.exit()` at a script's top level never fires"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS". The rest not read (about 126).
- `code-check-shell.md`: read 6 headings: "Quoting"; "`wait` with no argument waits for every background job in the shell"; "Put cleanup on the EXIT trap, not RETURN: a shell killed by a signal never runs RETURN"; "`git worktree prune` deregisters every missing worktree in the repo, not only yours"; "A `pgrep -f` waiter matches a waiter's command line, so it never exits" (for its note that Rscript execs R, so `$!` is the R process); "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned". The rest not read (about 69).
- `code-check-spatial.md`: no heading applies (no spatial code); none read.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); the other headings not read.

## Round 1's fixes, reviewed

- `data-raw/recovery_mutate-compare.R` `mutate_log_read()`: each of `^no mutation: `, `mutations noticed$`, `tests turned red under at least one mutation` and `^finished ` must match exactly one line, in that order, else `stop()`. Checked against what both drivers print: the new driver and `main`'s print each once, in that order; the `done` lines, the `skipped, as expected` block, the never-red lines (3-space indent) and a trailing `UNNOTICED:` line match neither these nor the row regex `^[^ ]+ +(NOTICED|UNNOTICED) ` (its first token must be the id). A log cut before its end, or one ending on `stop("the copy ... was left changed")`, now stops with exit 1 rather than reading SAME. Holds.
- `data-raw/recovery_mutate.R` kill handler: now ends any run whose `.pid` exists and whose `.rc` does not, so the run with no mutation in `outs[1]` is covered; it is registered `after = FALSE`, so it runs before the worktree removal; `.pid` from a finished run is harmless because `.rc` exists, and `tests_start()` unlinks both before each start. Holds.

## Probes

- The window between `system2(wait = FALSE)` returning and the wrapper's `.pid` existing, measured with the same wrapper shape on this machine (load average 17): median 15 ms, max 120 ms over 20 starts. See the note below.

## Findings

## Clean

No issues found.

Considered and not raised as findings:

- During that 15 to 120 ms window after each start (and the microseconds while `echo $!` has created `.pid` but not written it, where `as.integer(character(0))` is skipped), an interrupt would leave that one test Rscript running after its worktree is removed. The handler's comment ("A run is going while its pid is written ...") is literally true of it, the run being stopped anyway, and the orphan only runs against a deleted tree and writes into a deleted tempdir; no result or file is affected. About 536 windows of ~15 ms over a ~75 min run. Not worth code; noted so the next reviewer does not re-derive it.
- SIGTERM/SIGHUP to the main R skips `on.exit()` and leaves the children and worktrees, but that was equally true of the serial script's one child, and the long runs are driven as `long-runs-on-the-other-mac` describes.
- The kill handler does not wait for a killed Rscript before `git worktree remove --force`; R dies on SIGTERM at once (no handler), and the Phase 2 interrupt showed every worktree deregistered.
- Concurrent test runs share no state: no `R_user_dir`, home-directory or fixed-path writes in `R/` or `tests/`, no compiled code, each Rscript its own `tempdir()`.
- `cost`: `base$seconds` is a named 1-d array from `tapply()`, indexed by `intersect()` of the same basenames `list.files()` gives; an empty intersect sums to 0 and an `NA` time orders last. `sprintf("%d", round(x))` on a whole double is accepted by R.
