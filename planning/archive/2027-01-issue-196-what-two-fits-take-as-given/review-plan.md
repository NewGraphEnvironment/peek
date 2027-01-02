# Plan review of #196, 2027-01-01

Blockers raised: 0
Owner forks: 0

One fresh reader, before the baseline commit, against the issue, its four members and the code at
cb34b47. Each measured claim was run again here before it was folded in.

## Findings

- **G1, the check refuses a backticked row name under "What should change".** Right, by the check's last
  block. Folded: Phase 3 names the row in words.
- **G2, the overlap sentence is too narrow.** Right: at 100 detections 6 of 25 pairs in range run more than 2
  points low, from a true overlap of 0.654 up; at 200, 1; at 400, none (`research/recovery_smoothing.csv`).
  Folded in Phase 1 and in the first decision's wording.
- **G3, "two or three" overstates.** Right: 35 to 43.547 with 30 species in exactly two units, 35 to 38.911 in
  exactly three. Folded.
- **G4, the rounding depends on the level, and iNEXT's interval can start above with nothing added.** Right
  (35.639 on 35; 28 on 28.02 at both 95% and 99.9%). Folded.
- **G5, half of what #187 asks of the recovery notes was missing.** Right. Folded.
- **G6, a test's name is a copy.** Right. Folded; no row of the mutation table names it.
- **G7, a references anchor beside the coverage edit.** Right. Folded.
- **G8, a guard above line 251 of the overlap article moves lines a note names.** Right. Folded.
- **G9, one overlap passage was not listed.** Right. Folded.
- **G10, keep the old anchor beside the new.** Folded for richness, with the new one first.
- **O1, the logged check ran before the review.** Right. Folded: it runs last.
- **O2, `main` was merged once.** Right; #192 and #202 are both open and conflicting. Folded.
- **O3, the answers are not in the body yet.** Declined: the park writes the open decisions there, and the
  answers land beside them.
- **A1, two of overlap's four assumptions differ elsewhere in the file.** Right. Folded: the row covers the
  other two and points to those rows.
- **A2, richness's verdict rested on an unmerged pull request.** Folded: it rests on its own two pages.
- **A3, sunrise and sunset are only the default.** Right. Folded.
- **Acceptance, the two decisions.** Folded: each option says whether it can be undone, and (b) shares move
  32's runs. No fork was added.
- **Scope, #188 holds on 7 of 13 designs.** Right. Nothing to change: the plan says it of one design.

## Files the plan names

R/pk_fit_overlap.R
R/pk_fit_richness.R
R/pk_diag_sample.R
man/pk_fit_overlap.Rd
man/pk_fit_richness.Rd
man/pk_diag_sample.Rd
vignettes/overlap.Rmd
vignettes/richness.Rmd
tests/testthat/test-pk_fit_richness.R
tests/testthat/test-references.R
data-raw/richness_range.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_mutate.py
data-raw/logs/bayesian_alignment
research/recovery.md
research/recovery_richness.md
research/bayesian_alignment_overlap.md
research/bayesian_alignment_richness.md
research/references.csv
research/README.md
CLAUDE.md
NEWS.md
