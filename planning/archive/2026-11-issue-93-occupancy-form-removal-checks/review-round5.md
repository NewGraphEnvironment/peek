# Review round 5: the write-up at 59dcad9

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped); none of the stand-alone rules in full.
- code-check-r.md: read in full "`ifelse()` with an all-NA test returns a logical vector", "`sub()` takes one replacement, not one per element", "ggplot2 legends and labels", "`nzchar(NA)` is TRUE", "knitr and pandoc rewrite a caption", "Rscript reads a script as it runs" (6); the other headings not read.
- code-check-shell.md, code-check-spatial.md: no headings read in full. The diff under review is prose, two R Markdown chunks, one test assertion and one script's anchor table, and nothing in it uses a shell or spatial tool.
- Index, diff and changed files read from file.

## Mechanism

The logged run regenerated every `<!-- table: ... -->` block and CSV. The write-up then added new sentences that compare old values with new. But nothing enumerated the hand-typed sentences elsewhere in the same files that already quoted a cell the run moved, or that carried a scope the change narrowed. Two lists were taken to agree: "the numbers the run moved" and "the sentences this branch wrote or touched". Every earlier round's finding lies where the second list missed the first: a count, a scope or a value written before #93 and left standing beside a table that changed under it. The places it reaches, checked one by one:

- research/recovery.md, occupancy, hand-written prose quoting `split`, `covariates` and `falling_p_by_pass` cells: **two stale values** (findings 1 and 2).
- research/recovery.md, the `boundary_fitted` rule's measurements (#19), which were fitted before the form. The new qualifier was put on one bullet only (finding 3).
- research/bayesian_alignment_multiscale.md, prose around the `search_form` row that moved to the pattern file: **two** (findings 4 and 5).
- tests/testthat/test-recovery-occupancy.R, `split`'s measurement comments (finding 6).
- Checked and found to hold:
  - removal's "5 of 7", "five checks" and "three hard designs".
  - Counts against the check's output:
    - removal: 35 rows, 17 pattern and 18 own;
    - multi-scale: 36 rows, 24 and 12;
    - pattern: 56 rows, outside the books 6, against `research/references.md`'s "Six of its rows".
  - `Rscript data-raw/bayesian_alignment_check.R <model>` PASS for all three at 59dcad9.
  - Occupancy "Inside the range" (+0.007, 0.942, 0.001), still true of the new summary.
  - NEWS (#85 and #95/#96/#98 bullets).
  - CLAUDE.md above the marker: eleven rows in `runs_list.tsv`, twenty tolerances in progress.md, 78 minutes at #92, `convergence$not_run` read by `pk_diag_convergence()`, `cited_keys()` reading strings.
  - `?pk_fit_occupancy` and `?pk_fit_multiscale` "Four kinds", against research/recovery.md's two lists.
  - `?pk_diag_convergence`'s paragraph on `not_run`.
  - The removal article's answer, figure, checks table and "What was not tried?".
  - The removal file's `heterogeneity_case`: `differs()` reads `recovery_gof_removal()$p_differs`, R/recovery-removal.R:77.

## Findings

- **[false]** research/recovery.md:185-188 (Outside it, `split`): "the headline row alone flags 0.658, and the optimiser's code 0.949. Detection is recovered: bias 0.000, coverage 0.948."
  - These are the previous run's values. The bundle at HEAD (`inst/vignette-data/recovery_occupancy.rds`) and this file's own tables now give:
    - headline `boundary: psi` 0.766 (flags table :240);
    - `optimiser` 0.9915, printed 0.992 (:238);
    - p's coverage 0.951 (`research/recovery.csv` split row; summary table :127).
  - The branch's new paragraph (:505-506) itself says "where it failed in 0.949 ... where it failed in 0.658".
  - **Rule:** code-check.md "Written data outlives the fix" ("When a derived value changes, enumerate every artifact quoting it").

- **[false]** research/recovery.md:363 (states, `split`): "0.986 of those sites have no interval".
  - The states table at :343 now reads 0.995 (`research/recovery_states.csv` `blank` 0.99505).
  - The new paragraph at :507-508 says "0.995 of sites where it had none at 0.986".
  - **Rule:** code-check.md "Written data outlives the fix".

- **[fragile]** research/recovery.md:268-300, the `boundary_fitted` rule's table and the bullets under it. Every row was fitted for #19 on the old search, and every covariate row has a design of two or more columns, which is now searched on the form at `reltol = 1e-12`.
  - The branch put "Measured for #19, before the fit searched a design of two or more columns on its form (#85)" on the third bullet only. The table and the present-tense lines beside it now read as current:
    - "So the rule kept flags 649 of 660 fits ... and 3 of the 520 in the rows marked sound";
    - "It misses a runaway level in a large survey about one time in three: 9 of 30 at 2,000 sites. There the search stops at a detection of 0.9999 or so";
    - "It flags a steep real slope in a small survey".
  - At least two rows are measured to have moved:
    - progress.md Phase 1: the uncentred quadratic's tail flag "seed 45 no longer flags the tail, which it did only because the search stopped short". This is the table row "sound, quadratic in a covariate far from zero | 100 | 7 | 0 | 1".
    - progress.md Phase 1, `test-pk_diag_boundary.R`: "on a separation ... the tighter search runs farther, and the headline `boundary` row for p lands 0.012 from 1 with an intercept and 0.0097 without, either side of its limit". This is the kind of runaway level the `psi ~ hab` and `p ~ pass` rows count.
  - Either date the whole table as #19's (the qualifier on the paragraph before the table, :262-267) or restate the lines that speak in the present.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a present-tense justification must track; a time qualifier means do not re-point).

- **[false]** research/bayesian_alignment_multiscale.md:62-65: "This model changes one thing in them: the Hessian its fit hands the convergence check is the search's, of the columns searched. Since #85 that search is in code occupancy shares, so it is the pattern file's row `search_form`."
  - Since #85, occupancy's Hessian is also the search's. The pattern's `search_form` row (research/bayesian_alignment.md:375) says "The Hessian the fit keeps is the search's, so the `hessian` check reads the columns searched", so this model now changes nothing in the pattern's rows.
  - The second sentence, which this branch added, contradicts the first, which it left.
  - **Rule:** none.

- **[fragile]** research/bayesian_alignment_multiscale.md:119-121: "Since #40 a design of two or more columns is searched on columns built from it that are orthogonal and on one scale".
  - The code returns a design whose columns are linearly dependent as written: `design_search()`, R/utils.R:157, `if (q$rank < ncol(x)) return(as_is)`.
  - Until this branch, this file's own `search_form` row carried that exception ("or one whose columns are dependent, is searched as it is"). The branch moved the row to the pattern file and edited this paragraph's first lines, which leaves the sentence with no exception in this file.
  - Round 4 fixed the same sentence in the pattern file (:204-206) and not this copy.
  - **Rule:** none (writing.md "State each claim by the code's definition").

- **[fragile]** tests/testthat/test-recovery-occupancy.R:262 and :268-269: comments "measured +0.001, covered in 0.953" and "nearly every one has no interval (0.985)".
  - These are the 2026-11-16 measurements, before the form and the tighter search. The 2,000-survey run at 1592ad3 gives p's coverage 0.951 and `blank` 0.995.
  - The assertions (`abs(bias) <= 0.02`, `coverage >= 0.90`, `blank >= 0.95`) still hold. Only the numbers the comments quote are stale, and :255-258 was updated right above them.
  - **Rule:** code-check.md "Written data outlives the fix".

index, diff and changed files read from file
