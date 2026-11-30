# Code-check round 5: data-raw/recovery_run-penalised.R at 8c0b0c1

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (fourteen), table rows and evidence blocks skipped. No `## Rules that stand alone` or Security heading names a tool or shape this diff uses; not read.
- code-check-r.md, by heading: "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`tryCatch(warning = )` DISCARDS the value the expression produced". The rest (about 155 headings) not read: none names a tool, shape or pattern this round's code uses.
- code-check-shell.md, code-check-spatial.md: no heading names a tool or shape in round 4's fix; none read.

index, diff and changed files read from file

## How it was checked

In a clone at 8c0b0c1 (`<scratchpad>/r5/peek`):

- `part_arrived()`, `assemble_design()` and `flush_designs()` were taken from the script by R's parser and driven over 2,000 random arrival orders of 4 designs x 4 parts, with `check_ml()` and `check_pair()` replaced by recorders. Every order: `check_ml` ran once per design, on that design's "ml" part; every pair ran exactly once, on that design's "ml" and that penalty's own part; no design was assembled before all its checks had run; every design was assembled; `printed` reached 4; the printed lines came out in design order, part order. A penalty part that arrives before its "ml" is checked when "ml" arrives.
- `paired[q] <<- TRUE` sits in the expression of a `tryCatch()` called in `part_arrived()`'s frame, so it reaches the global `paired`; `done[[got$tag]] <- ...` and `send()` sit in a top-level `tryCatch()`, so they reach the globals too. `assembled` is read by `flush_designs()` and by `results <- assembled` from the same global.
- The final `printed != length(designs)` guard is reachable only when some design was never assembled; with distinct design names that cannot happen (each design's last arrival assembles it, and `flush_designs()` runs after every arrival).

## Enumeration check

The `stop()`/`quit()` set is complete: `getParseData()` at 8c0b0c1 gives 24 calls, at lines 50, 51, 52, 53, 93, 96, 128, 136, 189, 242, 243, 389, 399, 419, 441, 444, 454, 462, 470, 504, 584, 629 (quit), 632, 650, exactly the rows' lines. Every row's verdict holds of the code. Row 189 was read against `occupancy_core()` in `R/pk_fit_occupancy.R` (lines 370-391): each start's `occu()` call is in its own `tryCatch()`, so the re-raised error drops that start, and only both failing aborts that survey's fit.

Not a wrong row, but the paragraph on errors with no literal `stop()` does not name two sources: an error inside `assemble_design()`, which sits outside `part_arrived()`'s `tryCatch()` (so it stops the run without printing that design's lines, and on workers through the `finally` that kills them), and an error in the post-loop computations (lines 586-624), which run after every design. Both fire when everything they read is in, so the mechanism's verdict holds for them. The finding below is the one case where `assemble_design()` errors.

## Findings

- **[severity: fragile]** data-raw/recovery_run-penalised.R:127-129 and 485-506 — a design named twice in the `designs` argument (`small,small`) is not refused: `setdiff(only, names(designs))` is empty and `designs[only]` returns two entries both named `small`. `part_arrived()` groups a design's parts by name (`k <- which(task_design == name)`, `m <- k[1]`), so the two copies become one group of 8 parts. Measured with the script's own functions: the second copy's "ml" part never reaches `check_ml()`; it goes through `check_pair()` against the first copy's "ml", where `res$value$pen` is `NULL`, so `all.equal(NULL, ...)` is not TRUE and the "moved no estimate" check passes on data that holds no penalty; and when the eighth part arrives, `assemble_design()` fails with `replacement has length zero` (from `drops[[res$part]] <- NULL`), outside the `tryCatch()`, so the run stops with no lines of that design printed, after both copies' work. Nothing is written (a run with `designs` is never full), so it costs the run's time and gives an error that names neither the input nor the design. It is a check run on the wrong part's data, the question this round was asked; the grouping by name predates round 4 (round 3's `design_done()` had it too). Refusing `anyDuplicated(only)` beside the `setdiff()` at line 128 closes it.
  - **Rule:** code-check.md, "A proxy is not the property"
