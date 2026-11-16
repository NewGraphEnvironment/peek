# Plan review, peek#18

A Plan agent, spawned 2026-11-16T15:54Z after the baseline and not waited on; it reported at
about 16:04Z, after Phases 1 and 2 were committed and before any row of the research file was
written. It read every file the brief listed and ran two read-only probes. The agent cannot
write, so its findings are written here from its reply, each with what was done about it.

## What it checked and found right

The 0.001 margin; 0.8 as detect-at-least-once; psi on site covariates, offsets and random
effects refused; the delta method giving only `se`; closure's 0.1175 and 0.13; `nsim = 0` in
all six design fits; c-hat only in a note; the 0.95 default; a refit per simulated survey;
errored fits left out; the store's md5, both PDFs and their offsets; knowledge's coverage half
reading its own registers.

## Findings and dispositions

| # | kind | finding | disposition |
|---|---|---|---|
| 1 | Blocker | Issues are filed (Phase 5) before the meaning audits (Phase 6); knowledge's first audit retracted a `should change`. | **Taken.** A `should change` row carries no number until the review rounds are done; the check fails while one has none, so the file cannot pass with an unfiled change. Issues are filed after the last round, then the passing run. |
| 2 | Blocker | The planted defects ran on a fixture, before the real file exists, and "exits 1" proves little: any failure exits 1. | **Taken in part.** Reproduced as stated for the exit code: the runner asserted only the status. The clean fixture did run first and exit 0, and each defect's own FAIL line is in the log. The runner now asserts each defect's expected FAIL text and that no other failure appears, and is run again on the finished research file. |
| 3 | Blocker | One line occurring once cannot anchor a choice made on several lines (`nsim = 0` six times; two starts four lines; who is counted five), and a row about an absence has no line. | **Taken.** A choice may hold several anchors, each occurring once, and the check gains patterns that must match nothing (no fit is compared; c-hat is used nowhere) and counts that must agree (every design's fit passes `nsim = 0`). |
| 4 | Gap | "At the mean of the covariates" is the mean of the design's columns: for `~pass` a p at no pass. | **Taken.** `estimate_at_mean` is its own row and says so. |
| 5 | Gap | Closure: all 0.1175 flags are the boundary and the Hessian at psi near 1; among the rest bias is +0.243 and coverage 0.033; the 0.130 is a separate run and cannot be added to it. | **Taken.** The row gives both and combines neither. |
| 6 | Gap | `research/recovery_flags.csv` prints `gof, 0` for every design: a check not run reads as never failed (`R/recovery.R:69`). | **Taken; confirmed by probe** (rows 11, 21, 31, 41 of the CSV). It becomes a row, `recovery_gof_off`, and a candidate change to the harness. |
| 7 | Gap | Choices neither list names: a start that errors is dropped uncompared; the p-value's form and its smallest value at 39 and 99 simulations; power measured at 99, not the default 199, with no Monte Carlo error; `se` going to 0 at a boundary while the interval goes to (0, 1) and counts as covering; no ceiling on coverage and no width (`falling_p`: 0.995 with bias +0.057); Monte Carlo error for bias only; hard-case limits set after the first run; the live 1,000 surveys being the logged run's first 1,000 (one seed); the rule measured on one seeded survey; the Hessian flag at psi = 1 differing by platform. | **Taken**, each into the row it belongs to. The shared seed follows from the code (`set.seed(seed)` at the head of each design's run, the same seed in both) and is stated as that, not as measured. |
| 8 | Gap | None of Phase 3's eleven items takes in missing visits, or limits fixed before results. `R/pk_sim_occupancy.R` is not in Phase 1's list. | **Taken.** A twelfth reading item (missing data); the fixed limits join the bar's item. The simulator was read in Phase 1 and holds two anchors. |
| 9 | Gap | Outside the two books from the start: closure, the parametric bootstrap, the delta method and Wald by name, occupancy beyond a mention. | **Taken.** A row the books do not reach takes the verdict `outside the books` and is carried to peek#8's literature read; the reading still looks first. One correction: Rethinking does treat the Hessian (ch. 2, p. 44). |
| 10 | Gap | The coverage half has no denominator from outside the author: every id is one this session chose. | **Taken.** The check derives a list from the code (every numeric default of an exported function, every element of `recovery_bar` and `recovery_rule_occupancy`, every check name in `recovery_flags.csv`) and fails on one no row owns. |
| 11 | Gap | The planted defects omit the three that broke knowledge's check (a quote sharing a checked citation, a citation before its quote, a quote added against the pinned count), a twice-occurring anchor and a stale id. | **Taken.** All five added. |
| 12 | Ordering | The log is committed before later phases edit the file. | **Taken.** The last commit before the archive is a fresh passing run and its log. |
| 13 | Ordering | Fold the review in before Phase 3. | **Done:** it arrived while the reading had begun and before any row was written. |
| 14 | Assumption | `differs by design` asserts a decision; a limit nobody decided is plain `differs`. A row with no page cannot be `aligned`. | **Taken.** Six verdicts: `aligned`, `differs by design` (the row names where the decision is recorded), `differs`, `should change`, `no bearing`, `outside the books`. The check requires a page on the first three (`should change` was dropped from that list when the file was written: a change can come from the code alone). |
| 15 | Assumption | Quote marks around peek's own terms near a page fail the copied check. | Known from Phase 2; the file uses no quote mark outside a checked quote. |
| 16 | Assumption | The check is not rerun after the merge. | **Taken.** The header names the commit its lines hold at. |
| A1 | Acceptance | "Every number is in the CSVs" is held by nothing. | **Taken.** The check holds every number written to three or four decimals to the CSVs, and each code-derived value to its owner's row. |
| A2 | Acceptance | "Pages cited without a quote are listed" is held by nothing. | **Taken.** Every page citation names its book and chapter, its page must exist, and the file's list of pages read must equal the check's own enumeration. |
| A3 | Acceptance | "Meaning re-read by the review rounds" cannot fail. | **Taken.** Each round returns a verdict for every id. |
| A4 | Acceptance | "Test suite's count unchanged" has no baseline. | **Taken.** The diff's paths are the proof; the suite is run once as the Validation box asks. |
| 17 | Scope | Closing peek#17 is not this issue's work. | It was the owner's answer at the gate and is done; it sits under "Owed", apart from the boxes that prove this work. |
| 18 | Scope | The issue asks for chapter and page; the row format named only the page. | **Taken.** A citation reads `Rethinking ch. 2, p. 44`. |

Nothing was dismissed. Three corrections to the plan follow from it and are in `task_plan.md`:
issues are filed after the review rounds; the check grew (several anchors, absences, a
denominator from the code, numbers, pages); two verdicts were added.
