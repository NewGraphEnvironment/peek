# Code-check round 4: data-raw/recovery_run-penalised.R (branch 70, at 0a4f6a3)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading: "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`data.frame()` recycles a scalar against a zero-length column"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight" (from its index line). The other headings (about 125) were not read: none names a tool or shape this diff uses.
- code-check-shell.md: no heading read. The diff adds a TSV row of arguments and no shell code.
- code-check-spatial.md: no heading read. No spatial code.
- code-check.md: the prose of every H3 under `## Mechanisms` was skimmed, and these were read in full: "A guard that fails toward pass", "A proxy is not the property", "A guard's scope, escape hatches, and remedies", "A wrapper's exit is not the work". No heading under "Rules that stand alone" applies.

## Enumeration check

**The set is not complete, and one row's verdict is wrong.**

- **Count.** The enumeration was taken at dd1e69e, before the fix. At 0a4f6a3, R's parser finds
  23 `stop()` calls and 1 `quit()`, so 24 calls. The new `stop()` that the fix moved into
  `check_design()` (line 453) has no row of its own. The "fixed" row describes it only as moved.
- **The "fixed" row (the unpenalised run against recovery.csv) is wrong for a bootstrap run.**
  The row says `ml_reproduces()` now fires "as each design arrives", and the comment at
  lines 338-339 says it runs "as soon as its unpenalised part is in". Neither is true of the
  code. The check sits in `check_design()`, and `design_done()` calls that only once *every*
  part of the design is in. The check reads only the "ml" part. Finding 1 has the details.
- **The `check_design()` row ("at once (round 3's fix)") has the same problem, to a smaller
  degree.** "Moved no estimate" reads "ml" and one penalty part. The sd 2.5 refits check reads
  "ml" and `sd_2.5`. Both wait for the design's other parts too.
- **Errors raised by called functions, with no literal `stop()`.** These are outside the
  parser-built set, so I checked them by hand. A worker or socket that dies makes
  `recvOneResult()` error ("error reading from connection"). That error is raised in the main
  process inside the `tryCatch`, and `finally` runs `pskill`. `load_all`, `makeCluster`, and
  the `read.csv` of the two research files at lines 335-336 all run before any work. The only
  warning that could turn into an error is the `system2()` status, and the script reads it. For
  every one of these, the error fires at once against what it reads, so none of them would make
  a row wrong.
- **Not covered by any row: a part that never returns.** `recvOneResult()` then blocks forever.
  unmarked 1.5.2's `nonparboot_internal` loops `while (!finish)` on a refit that errors, and
  on the fit's convergence code. The script guards the convergence case (`unconverged`), and
  this behaviour predates the diff, so I report it only as a gap in the enumeration's scope,
  not as a finding.

## Findings

- **[severity: fragile]** data-raw/recovery_run-penalised.R:338-353, 450-456, 479-482: the
  per-design reproduction guard fires when the design's *last* part arrives, not when the
  "ml" part it reads arrives.
  - **What the code does.** `ml_reproduces()` is called only from `check_design()`. The guard
    at line 481 runs `check_design()` only once every part of the design is done.
  - **Hessian runs are not affected.** There the "ml" part is the slowest: it holds the
    lambda-0 loop and the refits, four stand-in calls a survey. So it usually arrives last.
  - **Bootstrap runs are.** The "ml" part is a plain `recovery_run()`, and each penalty part
    runs `nonparboot(B = resamples)`. With 100 resamples on the slow designs, each penalty part
    takes hours. So a run that cannot reproduce recovery.csv runs every bootstrap part of the
    design before it stops. That is exactly the case the fix was written to stop "then, not
    hours later": another machine, `split` (peek#35). `split` is handed out first on workers,
    and its bootstrap parts are the longest.
  - **Shown.** I ran a scratch clone with `logged_reps` set to 8 and committed, then ran
    `Rscript data-raw/recovery_run-penalised.R 8 bootstrap 20`. For `camera_weeks`, the "ml"
    part took 1 s. The run then ran all three bootstrap parts (2 s each), and only after them
    stopped at `design_done()` with "differs from research/recovery.csv". At the logged
    run's 100 resamples on 2,000 surveys, those parts take hours.
  - **The same axis, at smaller cost.** The other two cross-part checks in `check_design()`
    (lines 461-462 and 466-471) also wait for parts they do not read.
  - **Fix.** Run the reproduction check when a design's "ml" part is received (in both receive
    loops), and each penalty-pair check when "ml" and that part are both in.
  - **Rule:** code-check.md, "A proxy is not the property". The condition "the design's last
    part arrived" stands in for the property "the part this check reads arrived".

index, diff and changed files read from file
