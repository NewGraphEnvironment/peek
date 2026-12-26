# Plan review for #131 (2026-12-25 UTC)

Blockers raised: 1
Owner forks: 0

A reviewer that had not written the plan read it against #131, #59 and the code. All thirteen
findings are folded in. Each says how it was checked before that.

1. **Blocker: a name the table never holds is not harmless.** Reproduced: with a no-taxon `NA` unit,
   `pk_history_build()` gives `NA` for a name in no row, so a misspelt name would refuse the table or
   drop a site. Folded: such a name gets zeros, a warning, and no part in the unknown count, with a
   test and a mutation row.
2. **Gap: pooling is closer on average only.** Reproduced at another seed: root mean square error
   10.6 pooled against 8.9 at 15 sites, 5.8 against 4.9 at 60, and wider intervals. Folded into the
   decision, the script's columns and the article. The choice of columns stands on the estimator's
   assumption and how often the interval holds the truth.
3. **Gap: eleven mutation rows quote the lifted lines, not ten.** Reproduced;
   `history-own-row-ignored` was the one missed, and it would be noticed for the wrong reason. Folded.
4. **Gap: the before-and-after proof misses most of the lifted code.** Reproduced: neither shipped
   table has an unknown row, a named row at 0 or a replicate. Folded: three drawn tables.
5. **Ordering: the stop against the recovery bundle can fire on a correct run.** Agreed by reading:
   the driver starts every run at one commit, side by side. Folded: printed by the script, held by
   the test.
6. **Gap: how the script pools.** Agreed by reading the digest's file list. Folded: matrix arithmetic.
7. **Acceptance: the test against `pk_history_build()` was not defined.** Agreed: `NA` there is also
   "no such visit". Folded: a copy of the table with one visit label, run on two tables.
8. **Acceptance: the simulated survey needs a helper, zeros for species never detected, and names.**
   Agreed by reading the helpers. Folded.
9. **Acceptance: inputs with no expected result.** Folded: refuse or return, for each.
10. **Gap: unequal visits make unequal units.** Agreed by reading. Folded into the help and the article.
11. **Gap: stale text not named.** Confirmed in `CLAUDE.md`; the article's lines and the mutation
    script's header agreed by reading. Folded.
12. **Assumption: the public effect of the choice of a unit.** Folded: one line at the head of the
    decisions. The section keeps its heading, which later steps read by name, and says no gate was
    held in this pane.
13. **Assumption: `by = "visit"` has a limit.** Reproduced: refused after `cuts`. Folded into the help.

Checked by the reviewer and right: nothing contradicts #59's seven decisions; the pooled coverage
formula; no model's digest moves; `runs_collect-check.sh` ignores the new row; one pull request.

## Files the plan names

R/pk_history_build.R
R/pk_history_units.R
R/records-columns.R
R/pk_fit_richness.R
R/pk_sim_richness.R
R/recovery-richness.R
R/recovery.R
tests/testthat/helper-records.R
tests/testthat/test-pk_history_build.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-references.R
data-raw/richness_range.R
data-raw/runs_list.tsv
data-raw/runs_compare.R
data-raw/runs_collect-check.sh
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
inst/vignette-data/recovery_richness.rds
vignettes/richness.Rmd
research/records.md
research/recovery.md
research/lessons.md
NEWS.md
CLAUDE.md
