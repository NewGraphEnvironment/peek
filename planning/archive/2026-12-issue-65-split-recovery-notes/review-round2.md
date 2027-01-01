## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), and "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing", "A link to a repo-hosted artifact must be tracked", "An assertion that matches an interpolated value cannot see the claim around it". 21 of 39 H3 not read.
- `code-check-r.md`: "Read-back shape must match write-back shape", "Moving prose into a code chunk", "A data-raw script must load the source tree", "R CMD build ships every top-level directory", "on.exit() at a script's top level never fires", "Rscript reads a script as it runs", "word boundaries", "Regenerated binaries churn git". 134 of 142 not read.
- `code-check-shell.md`: "Reading a file line-by-line drops the last line". 80 of 81 not read.
- `code-check-spatial.md`: none (no spatial code or data in the diff); 103 not read.

index, diff and changed files read from file

## Findings

All three are in paragraphs round 1 edited.

- **[severity: fragile]** research/recovery_occupancy.md:121-123 - "Two machines ... and the same code and seed, give the same numbers on every other design" has lost its date. The old text headed the whole paragraph "(#35, measured before #85)". The new text keeps "before #85" only for the fit-by-fit `split` comparison further down, so this sentence reads as true of the code now. Every occupancy recovery-run log under `data-raw/logs/recovery_run/` that names a CPU names the M4 Max, and the M1 Max per-fit outputs there are all from 2026-11-18. Since then #85 and #93 have changed how `covariates` and `falling_p_by_pass` are searched (on a form, tolerance 1e-12, 1,000 steps), two of the "other designs". A reader would trust that a rebuild on the other machine gives the same rows for them, which no logged run shows. The condition needs to be back on this sentence.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/recovery_occupancy.md:129-131 - "The comparison was made before #85 searched `split`'s design on its form (`research/recovery_search.md`), to a limit of 1,000 steps, and was not made again." The sentence now reads as saying the comparison was made to a limit of 1,000 steps. It was made at 100 steps: 1,000 is the limit #85 introduced. The old text said both ("limit of 100 steps" for the comparison, then "Since #85 ... to a limit of 1,000 steps"). The 100 is now gone from the note, so nothing corrects the misreading. The 579 fits and "the search climbs until its limit of steps" belong to the 100-step search.
  - **Rule:** none

- **[severity: fragile]** research/recovery_penalised.md:44-46 - "Against the run before it, on the columns as written, 34 of these three designs' 40 rows moved" has nothing for "it" or "the run before" to point at. The old file named the run in this note's introduction (`20261116_04_recovery_run-penalised_occupancy.txt`, "the run before it"). That sentence was cut, and the introduction now names only the `20261128_i70_...` run. The header's `*_recovery_run-penalised_*` matches several earlier logs, so a reader cannot tell which run the 34-of-40 and 84-row counts are against. Naming the 20261116_04 log here fixes it.
  - **Rule:** code-check.md, "Documentation Staleness"

## Checked and holding

- All 35 marked tables are identical to the base. `data-raw/recovery_tables.R`, run on a scratch copy of HEAD, rewrote 35 tables in 7 files and changed no byte.
- No typed table row from the old file is missing.
- The mutation run table in `data-raw/logs/recovery_run/README.md` matches its logs (commit, rows, tests).
- The 16 tests no row turns red match the last whole run's log.
- The index's design counts match the model notes.
- The repointed citations I followed hold what they promise.
- Added lines were searched for home paths, host names, local env files, tunnel or port references, private-repo issue references and GitHub links: none found.
