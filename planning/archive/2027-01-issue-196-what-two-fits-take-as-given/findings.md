# Findings — Backlog move 31: what two fits take as given, and what their checks cannot see (#196)

## Issue context

**If we do it:** a user of `pk_fit_overlap()` or `pk_fit_richness()` reads in its help everything the estimate takes as given, and what its two checks cannot see. **If we never do:** the help of both leaves out an assumption that one wrong record or one night-blind camera breaks, and a fit that passes every check is taken for a good one.

Move 31 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 31.

**Waits on:** move 29, ticked in `planning/backlog.md` first.

## Batch 36: What two fits take as given, and what their checks cannot see

**Why here:** one pass over the help of the same two fits; the lines the alignment files and the references record cite move once, and one run of the alignment check serves all four

**Touches:** `R/pk_fit_overlap.R`, `R/pk_fit_richness.R`, `R/pk_diag_sample.R`, `man/pk_fit_overlap.Rd`, `man/pk_fit_richness.Rd`, `man/pk_diag_sample.Rd`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`, `tests/testthat/test-pk_fit_richness.R`, `data-raw/richness_range.R`, `research/recovery.md`, `research/recovery_richness.md`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment_richness.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `CLAUDE.md`, `NEWS.md`

Activity overlap and richness are the two estimates with no model behind them, so their help and two checks each are all
a user has. #179: `?pk_fit_overlap` states nothing the estimate takes as given. The article states three things, and a
fourth is stated nowhere: that a species is as likely to be detected at one hour as at another while it is active. #187:
`?pk_fit_richness` states two of its article's three, and leaves out that the species are told apart correctly and the
community does not change. Its body also lists sentences about
iNEXT's interval and variance to set right, in the help and elsewhere, with where each copy stands. That list has grown since it was
filed, so it is read there and not repeated here. #181: with 100 and 200 detections of each species an overlap fit passes both checks while, on
the pair of patterns measured near the top of the range, its estimates average 75.1% and 77.0% where the truth is 79.4%.
#188: on the four richness designs in its table the fits that pass both checks average further from the truth than all fits do. Help text
moves no model's digest, so the suggested answers cost no logged run. It does move lines: the rows of the two alignment
files that cite them are renumbered. `research/references.csv` is anchored by text, so a row changes only where its line is
reworded, or where its note names a line number, as two notes do. The row `visits_independent` of each file, which
says the help should change, is read again and its anchor in the check's entry moves to the new sentence. So is every other row and
paragraph of the two files that names one of this batch's four issues. The richness
file is written by #80, which is why this waits on move 29. `research/README.md` says of each file that it
has a row that should change.

**Gate:** for #181, the two checks as now with a sentence in `?pk_fit_overlap` and `?pk_diag_sample` (suggested), a third
row between 50 and 400 detections, or a note on the two rows there. A third row cannot be one that fails, since every
survey with fewer than 400 detections of either species would then fail a check. For #188, the two checks as now with a sentence in
`?pk_fit_richness` of what was measured (suggested), or a measurement first of whether anything a fit holds marks a
survey whose estimate is far off. A row or a note changes what a fit returns, which costs that estimate's logged runs,
so it is split from this move as an issue of its own, and so is the measurement. An issue for a row or a note belongs
with batch 37 or 38, which pays for the same runs.

Members: #179, #187, #181, #188.

| issue | title |
|---|---|
| #179 | pk_fit_overlap()'s help does not say what the estimate takes as given |
| #187 | pk_fit_richness()'s help states two of the three things the estimate takes as given |
| #181 | Between 50 and 400 detections an overlap fit passes every check while it runs low at high overlap |
| #188 | A richness fit can pass both of its checks while its estimate is half the community |


## Measured while planning (2027-01-01, at cb34b47)

- **The digest leaves comments out.** `R/recovery.R` deparses each source file with `keep.source = FALSE`, and
  `data-raw/richness_range.R` is digested the same way, so roxygen and comment edits move no bundle.
- **iNEXT 3.0.2, little added:** `ChaoRichness(c(40, 1, rep(2, 25), 10, 12), "incidence_freq")` gives 28 observed,
  28.02 estimated and a lower end of 28.
- **iNEXT 3.0.2, nothing added:** `ChaoRichness(c(200, rep(2, 30), rep(20, 5)), "incidence_freq")` gives 35, with
  iNEXT's interval from 35.639 to 43.547.
- **One wrong record:** on the survey of #187 (seed 1) the estimate goes from 18.0 to 20.4 species and the
  interval's upper end from 33.9 to 40.3.
- **Overlap** (`research/recovery.csv`, truth 0.79411): mean 0.75124 and coverage 0.8645 at 100 detections of each;
  0.77049 and 0.8985 at 200.
- **Richness, all fits against those that pass both checks** (`bias` and `bias_rest` on the truth): `many_rare` 15.12
  and 14.25; `few_units` 15.69 and 12.07; `sixty` 24.47 and 23.89; `second_survey` 56.03 and 55.80.
  `four_hundred` goes the other way: 1.22 above the truth over all fits, 1.04 among those that pass.
- **Copies not in #187's list:** in `vignettes/richness.Rmd`, "Why is the interval not iNEXT's?" and "Data and
  software"; in `tests/testthat/test-pk_fit_richness.R`, a comment inside a test ("a little above").
- **Open pull requests on these files:** #192 (the recovery notes, `CLAUDE.md`) and #202 (the alignment check, the
  overlap file, `research/references.csv`, `NEWS.md`).
- `research/recovery_richness.md`, which the issue names, is on #192's branch and not on `main`.

## Found while building (2027-01-02)

- **How much rounding hides** (iNEXT 3.0.2): with one species detected in exactly one of 40 units, the lower end is at the
  species observed when the estimate adds 0.020 of a species at a level of 0.95, 0.008 at 0.8 and 0.098 at 0.999. The
  spread of the log-normal form rests on the amount added alone when that is small, so the limit moves with the level and
  hardly with the units. The help says "about 0.02 ... at the default level".
- **The coverage with none detected in exactly two units** is called another form that the paper's table does not give,
  and not iNEXT's own: the note to Chao et al. (2014)'s Table 2 gives one form with no condition on `Q2`, and two
  appendices of that paper were not read.
- **Old phrases still there, each on purpose:** "starts above the species observed" in `R/pk_fit_richness.R` and its help
  page is the sentence that now carries the rounding, and its references row is anchored on it; "wholly above" in the
  help, the article and the recovery notes is now "can" or "but for that rounding". `data-raw/recovery_mutate.R` names
  none of the reworded tests.
