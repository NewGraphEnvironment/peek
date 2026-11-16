# Code-check round 2: branch 23-measure-a-penalised-fit-on-the-hard-desi (vs 603aeb5, HEAD ae9344b)

## Checklist read

- code-check-python.md: in full. Nothing in it applies, because the diff has no Python.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, without the evidence blocks or table rows. I did not read the 31 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs".
- code-check-r.md, by heading, 13 read:
  - A `function(...)` mock hides arguments the real callee no longer accepts
  - A `data-raw/` script must load the source tree, not the installed package
  - `system2(stdout = TRUE)` warns on a non-zero exit instead of raising...
  - Rscript reads a script as it runs...
  - `identical()` on two reader results tests the reader, not the file
  - `tolerance` in testthat is RELATIVE...
  - `data.frame()` recycles a scalar against a zero-length column
  - `$` on a list partial-matches...
  - A library call that dispatches on a global option is not a pure function
  - `identical(-0, 0)` is TRUE in R...
  - CSV whitespace...
  - `tryCatch()` nests its handlers...
  - Under `R CMD check`, tests run from a temp dir...

  About 135 were not read.
- code-check-shell.md: 0 read. The script's only shell use is `git status --porcelain` and `git rev-parse`, which round 1 checked under "Git plumbing calls whose default answers a different question". About 90 were not read.
- code-check-spatial.md: 0 read, because nothing in the diff is spatial. About 95 were not read.

## Round 1's fixes, re-checked

1. **Bootstrap restart claim.** Fixed. `planning/active/task_plan.md` (Phase 1, fourth bullet) and the body of issue 31 now say each resample is refit from the start its fit was given, either the default or the data's, and never by the two-start rule.
2. **Boundary claim in the alignment paragraph.** Fixed. `research/bayesian_alignment.md` now reads "at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it flags at most 0.002 of fits)". This matches the CSV, where the maximum is 0.0015, on `falling_p` and `low_p_psi_0.8`.
3. **falling_p.** Fixed. The text now reads "falls by a third, from +0.057 to +0.039, and stays outside the bar". The drop is 0.018 / 0.057 = 0.32.
4. **"Reproduced".** Fixed. It is now scoped to "the eleven package designs", and the two added designs' rows are called new.
5. **Dirty-tree refusal.** Fixed. `depends` now includes `research/recovery.csv` and `research/recovery_flags.csv`. I showed it fire in a detached worktree: after appending a line to `research/recovery_flags.csv`, the run stops with "commit the changes to R, DESCRIPTION, data-raw/recovery_run-penalised.R, research/recovery.csv, research/recovery_flags.csv first". With the file restored, a short run (`3 hessian 100 low_p_psi_0.2`) runs every penalty and writes nothing. I then removed the worktree.

The fix commit 9956a1d changes the script only in `depends`. The committed CSV and the `_02` log come from b7a1372, so the numbers were produced by the same code apart from that refusal.

## What else I verified (no finding)

- **Prose against the tables.** Every number in "A penalised fit" matches the tables as printed: -0.011, 0.943, 0.002, +0.410 to +0.041, +0.122/-0.025/-0.095, -0.014/-0.145/-0.222/0.739, +0.042, 0.722 to 0.962, +0.241/0.030, +0.057 to +0.039, +0.039 to +0.009, +0.030 to +0.024, and 0.281. "Every standard design meets the bar at every penalty" holds: the largest |bias| is 0.011 and the lowest coverage is 0.943.
- **Issue 31's cost figures.** 36 s / 50 surveys is about 0.7 s per survey for each penalty. 13 designs × 2,000 surveys × 3 penalties × 0.7 s is about 15 h, and 7 hard designs × 1,000 × 3 × 0.7 s is about 4 h. That is consistent with the bootstrap log, as an extrapolation from `low_p` alone.
- **`recovery_tables.R`.** `penalised_fits()` orders the sds 10, 2.5, 1.5 and refuses fits whose design and quantity keys differ. `penalised_boundary` indexes every fit by the ML fit's `first`, which is sound because the keys are identical. The marker regex now admits `penalised_boundary`.
- **Guards in the script.**
  - The lambda-0 guard compares targets (estimate, lower, upper) and `diagnostics` survey by survey, including whether either fit is NULL.
  - The `calls == 2 * reps` guard counts only the mocked fits; `f0` is the real `occu()`.
  - The "moved no estimate" guard uses exact equality (`tolerance = 0`), so any movement passes it and only no movement stops it.
  - Guard (c) compares only `recorded_designs`, as the prose now says.
  - A short run quits before guard (c) and before any write.
- **Rows and the CSV.** The `rows` key `match(sub("^sd_", "", k), as.character(penalties$prior_sd))` round-trips "10", "2.5" and "1.5". `write.csv(na = "")` leaves `prior_sd` blank for ML rows, and the tables script filters on `fit`, not on `prior_sd`.

## Findings

- **[severity: fragile, low]** research/recovery.md, the bullet "On the other two hard designs it helps a little" — `small` falls from +0.039 to +0.009 at sd 1.5, with coverage 0.981 for psi and p bias +0.010. That moves it from outside the bar (0.02) to inside it: it is the one hard design a penalty brings within the bar. "Helps a little" puts it alongside `rare` (+0.030 to +0.024), which stays outside the bar. The bullet just above uses "does not fix it" for `closure`, and `closure`'s psi moved by about the same amount (0.032). So the reading the owner decides from is graded by the words, not by the bar. The figures are right; the characterisation is not. Say that `small` comes inside the bar at sd 1.5 (it is just outside at sd 2.5, +0.021) and that `rare` barely moves. The alignment paragraph's summary ("no scale brings the three low-detection designs within the bar") is unaffected.
  - **Rule:** code-check.md "A proxy is not the property"

No bug-severity findings. Round 1's five fixes hold, and the measurement code does what `research/recovery.md` says it does.

Not raised as a finding: in `interval = "bootstrap"` mode, a `solve(m@covMatBS)` error inside the stand-in would be caught by `occupancy_core()`'s per-start `tryCatch`. The other start's fit would then be kept, and the error message would be dropped with the discarded start's messages, so a bootstrap run could mix fits without saying so. Nothing observed reaches it: there were 0 errors in 50 `low_p` surveys at 3 penalties, and the path never writes. Issue 31 is where it would matter: it is worth a count of stand-in errors when that run is scaled up.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round2.md
