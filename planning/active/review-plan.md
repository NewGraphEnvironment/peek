# Plan review for #170, 2026-12-29

Blockers raised: 0
Owner forks: 0

One reader, before the baseline. Each finding was checked against the files or by a short run before it was folded.

1. **Ordering: the mutation script refuses uncommitted changes, and the plan ran it before a commit.** Confirmed
   in the script. Folded: the test and the row are committed first.
2. **Ordering: the alignment log came before the branch review, whose fixes move its lines.** Folded: Phase 3 is
   in order, and the mutation row is run again only if what it reads changed.
3. **Gap: Phase 3 had no commit and no pull request.** Folded.
4. **Gap: the mutation's condition, as worded, could be written so that it never fires.** Confirmed: `y` is
   already the kept rows there. Folded: the line is written out.
5. **Gap: the c-hat text left out sound surveys, where c-hat can be near 0, and the ordinary survey.** Confirmed:
   0.01 to 0.17 on 4 sound surveys of 27 visits; 0.99 to 1.19 at 5 visits with about half the histories seen
   once. Folded: the text is written out, but not the reader's "in the billions whether or not the model holds":
   with the model true the largest measured is 503 (#166).
6. **Gap: the sentence in `research/recovery.md` does not read once the clause is cut.** Folded: written out.
7. **Assumption: "from then peek could not go to CRAN" implies nothing stops it today.** Confirmed that
   knowledge is in Suggests and `Remotes`; that CRAN would refuse that is inference. Folded: reworded.
8. **Gap: the owner's questions did not all say what can be undone or what a choice costs.** Folded in each.
9. **Acceptance: the search for stale statements named no strings, and two of them wrap.** Confirmed: the six
   strings are each on one line today. Folded: listed, with `planning/` left out.
10. **Acceptance: the examples were said to run, and no box ran them.** Folded: `run_examples()`.
11. **Gap: three open pull requests share files, not two.** Confirmed. Folded.
12. **Scope: `?pk_fit_occupancy` never mentions c-hat, which #166 is about.** Confirmed. Folded: one sentence.

Checked by the reader and sound: help text changes no model's digest and no count the alignment check holds; the
rounding of abundance's ends holds at every number of passes; every member's ask is in the plan; #81 has no answer.

## Files the plan names

R/pk_diag_gof.R
R/pk_fit_occupancy.R
R/pk_fit_multiscale.R
R/pk_fit_removal.R
R/recovery.R
man/pk_diag_gof.Rd
man/pk_fit_occupancy.Rd
man/pk_fit_multiscale.Rd
tests/testthat/test-pk_fit_occupancy.R
tests/testthat/test-pk_fit_multiscale.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-references.R
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
data-raw/public_scan.py
data-raw/logs/recovery_run/README.md
data-raw/logs/bayesian_alignment/README.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/references.csv
research/references.md
research/recovery.md
research/boundary.md
research/dependencies.md
research/dependencies.csv
research/lessons.md
vignettes/removal.Rmd
CLAUDE.md
DESCRIPTION
NAMESPACE
NEWS.md
planning/backlog.md
