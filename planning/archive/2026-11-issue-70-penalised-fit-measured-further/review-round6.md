## Checklist read

- code-check.md: "Zero-length, empty, and unset are three different things"
- code-check-r.md: "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"

diff and changed file read from file (/tmp/codecheck.jfQGzW/round5-fixes.diff; data-raw/recovery_run-penalised.R at 6b510a5, read in full around make_designs(), the worker setup and the write path).

## Clean

No issues found.

What was checked, in a clone at 6b510a5 (scratchpad, not the repo):

1. Scope: `git diff 8c0b0c1..6b510a5 -- . ':(exclude)planning'` is byte-identical to round5-fixes.diff (piped through `diff`, no output): two added lines in make_designs(), one file.
2. The guard, run (`Rscript data-raw/recovery_run-penalised.R 1 hessian 100 <designs>`):
   - `small,small` -> `a design named twice: small`, halted.
   - `small,rare,small,rare` -> `a design named twice: small, rare` (unique() keeps each name once).
   - `small,,rare` and `,small` -> the empty element is not a design name, so the setdiff() check above it refuses (`no design ` with a blank name) before the duplicate check is reached.
   - `small, rare` -> `no design  rare` (whitespace is not trimmed, so it is refused, not silently matched).
   - `zz,zz` -> `no design zz`: the absent check runs first, so an unknown name given twice gets the more useful message.
3. Workers: `only` is exported with every global (clusterExport of ls(globalenv())), and each worker calls the same make_designs(); the main process has already passed both checks on the same `only`, so a worker cannot reach either stop() differently.
4. Other ways `designs` could carry a repeated or empty name: with `only` NULL the list is recovery_designs("occupancy") plus the two low_p designs; at 6b510a5 its 14 names are unique and none is empty (checked under load_all). No other code builds `designs`.

Observations, not findings (pre-existing, not from this diff, and neither writes anything):
- A trailing comma (`small,`) is dropped by strsplit() and runs `small` alone, the trap in code-check-r.md's strsplit heading; the result is the design the user named, and a short run writes nothing.
- An empty designs argument (`""`) splits to character(0), not NULL, so it runs no design and ends "a short run ... nothing is written / finished" with status 0. Nothing is written, since `full` needs `only` NULL.
