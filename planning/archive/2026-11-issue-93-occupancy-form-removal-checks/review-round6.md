## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` that the diff's shapes touch, `|` table rows and evidence blocks skipped: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" (5 read, 9 not: the diff has no shell, writer, serializer or harness code for them to apply to).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: 0 headings read. The diff changes no R, shell or spatial code: one Python string literal, markdown, a csv and logs.
- Index, diff and changed files read from file.

## Findings

- **[severity: false]** research/recovery.md:2295-2301 — "#93 took the table to 693 rows, 27 of them its own:" is followed by a list that sums to 33, not 27: nine + "the six rows inside `design_search()` re-pointed to `R/utils.R`" + three + one + five + nine. `git diff origin/main...HEAD -- data-raw/recovery_mutate.R` adds 27 `id = ` lines (9 `occ-search-*`, 3 `keys-*`, `rem-gof-passes-first`, 5 optimiser rows, 9 `rem-differs`/rule/verdict rows; 666 + 27 = 693) and removes none. The six re-pointed rows are the existing `ms-search-*` rows whose `file` moved from `R/pk_fit_multiscale.R` to `R/utils.R`. They are not new, but the colon puts them in the 27's list.
  - **Rule:** none

- **[severity: fragile]** research/recovery.md:2305 — "its load up to 26" has no producer. The log the sentence cites (`data-raw/logs/recovery_run/20261128_i93_recovery_mutate_occupancy.txt`) records no load or `uptime` reading, only "4 workers side by side, of 16 cores". `progress.md` has no entry for this run, and the commit message (604efa0) gives no load. Every other number in the paragraph matches the log: 693 of 693; start 01:09:33Z, no-mutation run ended 01:32:13Z (23 min), finished 04:55:40Z (3 h 46 min overall, 3 h 23 min of rows); 529 of 544 tests red. `data-raw/logs/recovery_run/README.md` also has no entry for this log, nor for any `20261127_i93_*` log, where each earlier branch's logs have one.
  - **Rule:** none

- **[severity: false]** planning/active/findings.md:536-540 — the record says "every numeric cell of occupancy's and removal's bundles that the run moved so that its printed form changed, 15 cells". `moved_cells.R` (scratchpad) narrows that set in two places. Line 18 drops every old form that prints as zero ("0.000", "0%" and the like). Line 14 drops a cell whose new value is NA. Run against `origin/main`'s bundles, it does give exactly the 15 listed. But `split`'s `hessian` flag share moved 0 → 0.008 (`research/recovery_flags.csv`, old vs new), and removal's five `optimiser` shares moved 0 → blank. Both changed printed form and neither is among the 15. I grepped `research/`, `vignettes/` and `tests/` for a statement those six cells would make stale and found none, so the result stands. The enumeration's stated population is wider than the one it took.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:545-546 and planning/active/review-sentences.csv — the record says "every prose sentence the branch added or changed, 368, from the diff against `origin/main`" and names no commit. It was taken at a402171. 604efa0 then added the #93 paragraph to research/recovery.md:2295-2309, seven sentences with numbers, and none of them is in the csv (`grep -c '693\|fifteen kinds'` gives 0). At a0046a3, "every" is false of the branch, and the first finding above sits in that paragraph.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: false]** research/recovery.md:491/496 against :500, and NEWS.md:25. These are two sentences the csv marks "read by hand", holding (rows 12 and 265). They name two different `poly(x, 2)` fits by one name.
  - The "103 surveys where `poly(x, 2)`'s fit fails no check" are unmarked's fit on `poly`'s columns as written, which fails at 17 seeds (findings.md:64-65, :279).
  - ":500, "the same 16 as `poly(x, 2)`"", is the fit as shipped, which fails 16 (findings.md:492, "fails a check in 16 of 120 … the same surveys as its own poly fit: TRUE").
  - Read as written, 103 + 16 is 119 of 120.
  - NEWS.md:25 says the fit "now ends within 1e-6 of the best fit on every survey where the fit of `poly(x, 2)` fails no check". A reader of NEWS fits `poly(x, 2)` with `pk_fit_occupancy()`, which fails no check on 104 surveys. The measurement it rests on (findings.md:491, "short of the top where poly fails no check (103) … largest 1.98e-10") covers 103 of them, and the 104th is not shown.
  - **Rule:** none

Checked and clean:
- The planted case in data-raw/bayesian_alignment_mutate.py:464-468: its old text occurs once in R/pk_diag_convergence.R (:79-80), and the edit is valid R that adds a row inside `rbind()` between `hessian` and `standard_errors`. The log shows both expected failures (`se_finite` cites :84, its anchor is at :85; `separation` owned by no row). 118 of 118.
- The alignment check log's md5s at a0046a3: all three research files, the two check scripts and `pages_read.R` match. The planted log's HEAD, 604efa0, differs from a0046a3 only by the two logs and `task_plan.md`.
- The mutation paragraph's claim about the 15 tests no row turned red is "the fifteen kinds above". The 15 match the 14 of #14's paragraph (printing 2, names 2, tagline, eight same-seed tests, the `goccu()` comparison) plus the `.bib` literature-entry test.
- The csv's counts (368 = 237 + 121 + 10; 247 with a number) are right. The other eight hand-read rows hold:
  - the `estimate_at_mean` row is only renumbered;
  - the page lists give 16 and 25 pages, as the check reads;
  - `nsim = 199` is the default of both fits;
  - the `falling_p_by_pass` state coverage went 0.9575 → 0.957;
  - the removal table row matches `research/recovery.csv`;
  - 8.8e-4, 31 and 1.98e-10 are in findings;
  - 119, 5.96 and 89 are in #85's body.
- task_plan.md: each box ticked in this diff has its work in the branch.
