# What each model is measured to do on simulated surveys

**Verified:** 2026-11-18; the logged run made again on 2026-11-20 for #21, on the machine the
table in the Occupancy section names, with every CSV but the goodness-of-fit one byte for byte
as it was; both models' made again on 2026-11-21, on #11's branch with #21 merged in, with one
group of cells changed (multi-scale occupancy's goodness of fit under a stopping rule); all three made on
2026-11-22 at #12's `524ae86`, on the same machine, occupancy's and multi-scale's rows identical in every
earlier column and removal's added; all four made the same day at #13's `413bfde`, on the same machine, the
three earlier models' rows identical in every column and activity overlap's added; all five made on 2026-11-23 at #14's `050c61d`, on the same machine, the four earlier models' rows identical in every column they had and richness's added; all five made on 2026-11-25 at #68's `867fa09`, on the same machine, with occupancy's, removal's, activity overlap's and richness's rows identical in every column and multi-scale's changed only for `long_weak`: its kind, in the three CSVs that carry one, and its row gone from the starts table, which lists standard designs; multi-scale's made on 2026-11-27 at #92's `962c446`, on the same machine, with the rule's floor, form and range applied, every number and CSV row as they were and only the bundle's rule changed; all ten bundles made on 2026-12-02 at #109's `e23e9dd`, on the same machine, every number as it was but removal's: its goodness-of-fit table has a row for each check and two scenarios at two passes, and its flags a `gof_sites` row a design; every model's goodness-of-fit table has a `check` column, and the samples run 24 kinds more (`data-raw/runs_compare.R` against `main`) · **Issues:** #3 (single-season occupancy, and the method); #19 (what a
fit reports at a boundary, and the boundary check with covariates); #2 (its mutation rows); #20 (the state of a site
with no detection); #21 (a goodness-of-fit check that says when it does not apply; #38 for what it left open);
#23 (a penalised fit); #11 (multi-scale occupancy); #12 (removal); #13 (activity overlap, an
estimate with no model behind it; #55 for the step from records to its times of day); #14 (richness and sample coverage, wrapping iNEXT; #59 for the step from records to its matrix, and what a unit is where sites are visited again); #63 (the mutation table's rows side by side, and the whole table run twice at `06c5ff5` on 2026-11-24); #31 the bootstrap interval; #35 (the machine a logged run records, and why `split` differs
between two); #40 (a search that stops short: fixed for multi-scale occupancy in #68, and #85 for occupancy); #68 (with #40: one check of a formula's terms, #44; the rule's floor on site detection, #49, and #86 for its range of psi; sites that share water, #50); #92 (the rule read on three samples a site, #88, its range of psi, #86, sites that share water on two more designs, #90, a seeded producer for the two starts' counts, #89, and the driver for the runs, #91); #109 (removal's goodness-of-fit statistic that keeps sites apart, #105, and multi-scale's floor on site detection above occupancy 0.5, #102) · **Produced by:** `data-raw/recovery_run.R <model>`, which writes
`recovery_designs.csv`, `recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv`,
`recovery_starts.csv` and `recovery_states.csv`, and `data-raw/recovery_run-penalised.R`, which writes
`recovery_penalised.csv`; the tables
below, bar the boundary rule's, which is typed from #19's probes, are written from those by
`data-raw/recovery_tables.R`, and one, of where the logged run was made, from the
run's bundle; `data-raw/recovery_run-fits.R` prints one design's fits a line each and compares two machines';
`data-raw/multiscale_time.R` for fit times; `data-raw/multiscale_samples.R` for surveys at the rule's floors and the grid its floor on site detection was chosen on; `data-raw/multiscale_shared.R` for sites that share water;
`data-raw/overlap_smoothing.R` and `data-raw/overlap_interval.R`, which write `recovery_smoothing.csv` and
`recovery_interval.csv`, for the smoothing, the detections floor and the interval of activity overlap;
`data-raw/richness_range.R`, which writes `recovery_range.csv` and `recovery_range_theirs.csv`, for the range of sizes richness is held to and for what iNEXT's own two intervals do; `data-raw/richness_units.R` for richness with a visit or a site as the unit;
`data-raw/removal_gof_choose.R` for removal's second goodness-of-fit statistic
· **Log:**
`data-raw/logs/recovery_run/*_occupancy*.txt`, `*_multiscale.txt`, `*_removal.txt`, `*_overlap.txt`, `*_richness.txt`,
`data-raw/logs/multiscale_time/`, `data-raw/logs/multiscale_samples/`, `data-raw/logs/multiscale_shared/`, `data-raw/logs/overlap_smoothing/`,
`data-raw/logs/overlap_interval/`, `data-raw/logs/richness_range/`, `data-raw/logs/richness_units/`, `data-raw/logs/removal_gof/` · **Status:** occupancy, multi-scale occupancy, removal, activity overlap
and richness measured and inside the bar on every standard design.

## What was decided

A model is in peek once it has been shown to recover the values a survey was simulated from,
and to say when it cannot. The bar was set at #3's plan gate (owner, 2026-11-15): on a design
inside the range we run, the mean estimate is within 0.02 of the truth on the probability scale
and the 95% interval holds the truth in at least 90% of fits. A design outside that range is
held to what it is measured to do, and a threshold is never loosened to pass.

Single-season occupancy, fitted by `unmarked::occu()` behind `pk_fit_occupancy()`, meets the
bar on all six standard designs, after one change to how it is fitted (below, "The default
start").

## How a model is measured

- **A design** is a kind of survey: its sites, visits and true values, a simulator, a fit, and
  the quantities held to account. A model's designs are in `R/recovery-<model>.R`.
- **Standard or hard is a rule about the design, written before its results exist.** For
  occupancy: at least 60 sites, psi between 0.3 and 0.7, and a probability of at least 0.8 that
  the visits made detect the species at a site that holds it. That describes the fits the first-user repo
  runs, which are of its most-detected species.
- **Live, on every check:** `tests/testthat/test-recovery-<model>.R` (and its `-hard` file,
  where there is one) runs 1,000 seeded surveys
  of each design and holds the standard ones to the bar. The gate said about 300. It became
  1,000 because a fit takes about 10 ms, and at 300 the seed decides a design near the margin:
  the plan review measured block means of +0.015 to +0.036 around a true bias of +0.025.
- **Logged:** `data-raw/recovery_run.R` runs 2,000 of each and refuses to write if a standard
  design misses the bar or has a fit that raised an error (`recovery_refused()`). The tables
  here are that run.
- **Who is counted.** Every fit returned counts toward bias and coverage. A fit with no
  interval counts as not covering, and an estimate the boundary check flags has none (#19,
  below). A fit that raised an error is counted apart and left out,
  which on a standard design stops the logged run. "Among the rest" is the fits with no failed
  check. A share of fits with a failed check is over the checks the fits ran: the
  goodness-of-fit check is not run in recovery, since its power is measured apart (below), so
  it has no share, and the flags table lists it as not run, not as a check that never failed.
- **A count, and an estimate with no interval.** A count (removal's abundance, #12; the
  species of a richness fit, #14) is held to its bias as a share of its truth, 5%, with the
  same coverage. An estimate a fit reports with no interval (a richness fit's sample coverage)
  is a `"point"` in `recovery_meets_bar()`: held to its bias alone, with "no interval" where a
  table would give its coverage.
- **What the tests cannot see.** At 1,000 surveys the Monte Carlo error of a coverage is
  0.007, so the tests tell a 95% interval from an 80% one and not from a 91% one. The bar's
  0.90 is a floor, not a claim that coverage is 95%.

## Occupancy

The logged run every table in this section is from, bar the penalised ones and the boundary
rule's (which is from #19's probes), as its bundle
records it:

<!-- table: occupancy built -->
| the logged run | value |
|---|---|
| commit | `e23e9dd` |
| date | 2026-12-02T18:30:14Z |
| surveys a design | 2000 |
| seed | 20261115 |
| R | R version 4.5.2 (2025-10-31) |
| unmarked | 1.5.2 |
| iNEXT | 3.0.2 |
| platform | aarch64-apple-darwin20 |
| os | macOS Tahoe 26.6.2 |
| cpu | Apple M4 Max |
| blas | /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib |
| lapack | /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib 3.12.1 |
<!-- end table -->

The machine is in it because one design's numbers are the machine's: `split`, to about the
third decimal ("Outside it"). The tables under "A penalised fit" are from another run, whose
machine is said there.

<!-- table: occupancy designs -->
| design | kind | quantity | truth | bias | MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | psi | 0.500 | +0.000 | 0.001 | 0.952 | yes | 0.000 | 8 of 9 | +0.000 | 0.952 |
| `camera_weeks` | standard | p | 0.300 | -0.000 | 0.001 | 0.944 | yes | 0.000 | 8 of 9 | -0.000 | 0.944 |
| `pcr_visits` | standard | psi | 0.400 | +0.000 | 0.001 | 0.951 | yes | 0.000 | 8 of 9 | +0.000 | 0.951 |
| `pcr_visits` | standard | p | 0.700 | -0.001 | 0.001 | 0.948 | yes | 0.000 | 8 of 9 | -0.001 | 0.948 |
| `drops` | standard | psi | 0.600 | +0.001 | 0.001 | 0.948 | yes | 0.000 | 8 of 9 | +0.001 | 0.948 |
| `drops` | standard | p | 0.400 | -0.001 | 0.001 | 0.945 | yes | 0.000 | 8 of 9 | -0.001 | 0.945 |
| `long_weak` | standard | psi | 0.500 | +0.007 | 0.002 | 0.966 | yes | 0.000 | 8 of 9 | +0.007 | 0.966 |
| `long_weak` | standard | p | 0.150 | -0.001 | 0.001 | 0.953 | yes | 0.000 | 8 of 9 | -0.001 | 0.953 |
| `covariates` | standard | psi at elev -1 | 0.269 | -0.002 | 0.001 | 0.960 | yes | 0.000 | 10 of 11 | -0.002 | 0.960 |
| `covariates` | standard | psi at elev 0 | 0.500 | +0.005 | 0.001 | 0.958 | yes | 0.000 | 10 of 11 | +0.005 | 0.958 |
| `covariates` | standard | psi at elev 1 | 0.731 | +0.007 | 0.002 | 0.956 | yes | 0.000 | 10 of 11 | +0.007 | 0.956 |
| `covariates` | standard | p at 2 days | 0.200 | -0.001 | 0.001 | 0.942 | yes | 0.000 | 10 of 11 | -0.001 | 0.942 |
| `covariates` | standard | p at 7 days | 0.347 | -0.001 | 0.001 | 0.955 | yes | 0.000 | 10 of 11 | -0.001 | 0.955 |
| `low_p` | hard | psi | 0.500 | +0.122 | 0.007 | 0.635 | no | 0.283 | 8 of 9 | -0.027 | 0.883 |
| `low_p` | hard | p | 0.100 | +0.007 | 0.001 | 0.722 | no | 0.283 | 8 of 9 | +0.032 | 0.947 |
| `small` | hard | psi | 0.500 | +0.039 | 0.004 | 0.969 | no | 0.018 | 8 of 9 | +0.031 | 0.986 |
| `small` | hard | p | 0.300 | -0.006 | 0.002 | 0.963 | yes | 0.018 | 8 of 9 | -0.003 | 0.979 |
| `rare` | hard | psi | 0.100 | +0.030 | 0.003 | 0.964 | no | 0.016 | 8 of 9 | +0.016 | 0.978 |
| `rare` | hard | p | 0.300 | -0.006 | 0.003 | 0.945 | yes | 0.016 | 8 of 9 | -0.001 | 0.960 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | +0.273 | 0.002 | 0.029 | no | 0.117 | 8 of 9 | +0.243 | 0.033 |
| `closure` | hard | psi, against sites ever used | 0.840 | -0.066 | 0.002 | 0.528 | no | 0.117 | 8 of 9 | -0.095 | 0.598 |
| `falling_p` | hard | psi | 0.700 | +0.057 | 0.002 | 0.991 | no | 0.004 | 8 of 9 | +0.056 | 0.995 |
| `split` | hard | p | 0.900 | +0.000 | 0.001 | 0.951 | yes | 1.000 | 9 of 10 |  |  |
| `falling_p_by_pass` | standard | psi | 0.700 | +0.002 | 0.001 | 0.954 | yes | 0.001 | 9 of 10 | +0.002 | 0.954 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | +0.002 | 0.001 | 0.950 | yes | 0.001 | 9 of 10 | +0.002 | 0.950 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | +0.001 | 0.001 | 0.950 | yes | 0.001 | 9 of 10 | +0.001 | 0.950 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | +0.000 | 0.001 | 0.956 | yes | 0.001 | 9 of 10 | +0.000 | 0.955 |
<!-- end table -->

What each design is, from the designs themselves (`R/recovery-occupancy.R`):

<!-- table: occupancy list -->
| design | kind | what survey it is |
|---|---|---|
| `camera_weeks` | standard | Camera weeks: 100 sites, 8 visits, psi 0.5, p 0.3 |
| `pcr_visits` | standard | PCR replicates as visits: 175 sites, 3 visits, psi 0.4, p 0.7 |
| `drops` | standard | Drops in groups: 138 sites with 4, 5, 6 visits (a third each), psi 0.6, p 0.4 |
| `long_weak` | standard | A long survey with weak detection: 60 sites, 12 visits, psi 0.5, p 0.15 |
| `covariates` | standard | Covariates: 150 sites, 8 visits, 0.1 of visits missing, logit psi = 1 * elev, logit p = -1.8 + 0.6 * log(days), days 1 to 7 |
| `low_p` | hard | Low detection, few visits: 100 sites, 3 visits, psi 0.5, p 0.1 |
| `small` | hard | A small survey: 20 sites, 5 visits, psi 0.5, p 0.3 |
| `rare` | hard | A rare species: 175 sites, 3 visits, psi 0.1, p 0.3 |
| `closure` | hard | Closure broken: 100 sites, 8 visits, psi 0.5, p 0.3, each site's state redrawn before a visit with probability 0.3 |
| `falling_p` | hard | Detection falling by pass, fitted with one p: 150 sites, psi 0.7, p 0.6, 0.4, 0.2 |
| `split` | hard | A covariate that splits the sites: 80 sites, 4 visits, p 0.9, the species at every site with elev above 0 and at no other, fitted with psi ~ elev |
| `falling_p_by_pass` | standard | Detection falling by pass, fitted with a p for each pass: 150 sites, psi 0.7, p 0.6, 0.4, 0.2 |
<!-- end table -->

A design is hard when it is outside the rule above or breaks an assumption of the model on
purpose. `falling_p` and `falling_p_by_pass` are the same surveys, fitted with one p and with a
p for each pass. `split` meets the rule and breaks the assumption that occupancy changes
smoothly with a covariate: the species is at every site above a value of the covariate and at
none below. It has no occupancy to hold against a truth, so its one quantity is detection, and
it is held to what the checks say of it.

### Inside the range

Every quantity on every standard design meets the bar. The largest bias is +0.007 and the
lowest coverage 0.942, and at most 0.001 of the fits on a standard design have a failed check
among the checks run (eight, and one more for each parameter with a covariate), so those checks
do not flag surveys the model fits well.

### Outside it

- **`low_p`.** Occupancy is biased +0.122 over all fits. In 0.281 of them the fit puts psi at 1
  and the boundary check flags it. Those fits return no interval, so coverage over all fits is
  0.635; it was 0.9165 while an interval from nearly 0 to 1 counted as holding the truth. Among
  the fits with no failed check the bias has the other sign, -0.027, and coverage is 0.883:
  with detection this low, the surveys that do not hit the boundary are the ones that happened
  to show few detections.
- **`small` and `rare`.** Occupancy is biased +0.039 and +0.030, outside the bar, and fewer than
  0.02 of fits have a failed check among the eight run. Coverage is 0.969 and 0.964: the
  intervals are wide enough to hold the truth. None of the checks run says the estimate runs high.
- **`closure`.** The estimate is neither of the two things it might be read as: it is 0.273
  above occupancy at a visit, with the interval holding that in 0.029 of fits, and 0.066 below
  the share of sites the species used at some point. The plan expected it to be close to the
  second; it is not. 0.117 of fits fail one of the checks run, all at the boundary.
- **`falling_p`.** One p fitted to passes whose detection falls from 0.6 to 0.2 biases
  occupancy +0.057. A p for each pass (`falling_p_by_pass`, a standard design: it meets the
  rule, and the model fitted is the one the surveys were drawn from) brings every quantity
  inside the bar.
- **`split`.** Occupancy fitted against a covariate that splits the sites has no finite best
  slope. The check on the fitted values flags every one of the 2,000 fits; the headline row
  alone flags 0.766, and the optimiser's code 0.992 (0.658 and 0.949 before #85 searched its
  design on a form, the figures the comparison below was made on). Detection is recovered: bias
  0.000, coverage 0.951 (0.948 before #85).

  **This is the one design whose numbers are the machine's** (#35, measured before #85). Two machines with the same
  R, unmarked and BLAS, an Apple M4 Max on macOS 26.6.2 and an Apple M1 Max on macOS 15.6.1,
  give 0.658, 0.949 and 0.948 on the first and 0.6585, 0.947 and 0.949 on the second, from the
  same code and seed. Every other design's numbers are the same on both.

  Fitted on both and compared fit by fit (`data-raw/recovery_run-fits.R`;
  `data-raw/logs/recovery_run/20261118_recovery_run-fits_occupancy_split*.txt`), 579 of the
  2,000 fits differ in something printed: 551 in the log-likelihood at five decimals, 148 of
  them by more than 0.001 and the largest by 0.5, and 248 in the estimate of p, the largest by
  0.006. Twenty-two differ in the start kept, the optimiser's code, a failed check or whether
  the interval holds p, and the three shares are what those come to. With no finite best
  slope the search climbs until its limit of 100 steps, where 0.947 and 0.949 of the fits
  end, and where it stands then carries every last-digit difference of the steps before. (Since
  #85 `split`'s design is searched on its form, to a limit of 1,000 steps, and on the M4 Max
  0.992 of its fits end there; the comparison of machines was not made again.) What
  differs in the last digits between the two machines was not isolated: the OS and the
  Accelerate it ships, or the CPU. On `camera_weeks`, and on `low_p`, whose flagged fits sit
  at psi = 1, the two machines print the same 2,000 lines. Each output ends by holding itself
  to the logged run: on the M1, `split`'s rows are not that run's, while its code, R, unmarked,
  seed and count of surveys are, so the machine is the one thing left.

  So the difference cannot be removed without changing how the model is fitted, and rounding
  what is written would not make two machines agree. The run records its machine instead
  (owner, 2026-11-18): the table at the head of this section. A third-decimal change in
  `split`'s rows with that table's machine changed is the machine, and the logged run says so
  when it replaces a bundle made on another. To keep the numbers as they are, rebuild on the
  machine the table names.

Which checks failed, where any did, and which were not run:

<!-- table: occupancy flags -->
| design | check | share of fits |
|---|---|---|
| `low_p` | optimiser | 0.076 |
| `low_p` | boundary: psi | 0.281 |
| `small` | optimiser | 0.004 |
| `small` | boundary: psi | 0.018 |
| `rare` | optimiser | 0.005 |
| `rare` | hessian | 0.004 |
| `rare` | standard_errors | 0.001 |
| `rare` | boundary: psi | 0.015 |
| `rare` | boundary: p | 0.004 |
| `closure` | hessian | 0.117 |
| `closure` | standard_errors | 0.094 |
| `closure` | boundary: psi | 0.117 |
| `falling_p` | hessian | 0.001 |
| `falling_p` | standard_errors | 0.001 |
| `falling_p` | boundary: psi | 0.004 |
| `split` | optimiser | 0.992 |
| `split` | hessian | 0.008 |
| `split` | boundary: psi | 0.766 |
| `split` | boundary_fitted: psi | 1.000 |
| `falling_p_by_pass` | boundary: psi | 0.001 |
| every design | gof | not run |
<!-- end table -->

### The boundary, and what a fit reports there

Decided at #19's gate (owner, 2026-11-16). Before it, a fit at a boundary printed a standard
error near zero beside an interval of nearly the whole scale, and with covariates the boundary
check read one value a parameter.

- **An estimate the boundary check flags keeps its value and has no standard error and no
  interval**, in `fit$estimates` and from `predict()`. The coefficient table keeps what the
  search returned. That holds on every platform; whether such a fit had an interval used to
  turn on the sign of an eigenvalue near zero.
- **With covariates the check reads every fitted value** (`boundary_fitted`, one row a
  parameter with a covariate). A fitted value within 0.01 of 0 or 1 fails when its interval,
  at the fit's level, reaches past one half: its logit is under 1.96 standard errors from
  zero at 95%. Both numbers are ones the fit already had.
- **A failed `boundary_fitted` row takes the interval from the values that are stuck, not from
  the parameter.** `predict()` holds each value it returns to the same rule. A level of a
  factor that has run away has no interval and the other levels keep theirs.

The rule was the second tried. The first, a slope's standard error times the standard
deviation of its column of the design held to 4.6, caught a continuous covariate that splits
the sites and missed a runaway level of a factor, because a dummy column's spread falls with
the level's share of the survey. The table and the three points under it were measured for #19,
before #85 searched a design of two or more columns on its form, which climbs farther along a
separation (`split`, above): they record why the rule was chosen, not what the fit does today.
Fits flagged, of 60 seeded surveys a row (30 at 2,000 sites, 100 for the quadratic); in the
factor rows another check failed in 1 fit of 450:

| surveys | fits | first rule | headline row | rule kept |
|---|---|---|---|---|
| covariate splits 80 sites, 4 visits, p 0.9 | 60 | 60 | 31 | 60 |
| same, 3 visits, p 0.5 | 60 | 59 | 33 | 59 |
| same, 400 sites | 60 | 60 | 43 | 60 |
| same, 2,000 sites | 30 | 30 | 24 | 29 |
| `p ~ pass`, first pass always detects, 150 sites | 60 | 60 | 0 | 60 |
| same, 600 sites | 60 | 20 | 0 | 60 |
| same, 2,000 sites | 30 | 15 | 0 | 21 |
| `psi ~ hab`, a level detected at all 5 of 200 sites | 60 | 31 | 0 | 60 |
| same, 20 of 200 | 60 | 55 | 0 | 60 |
| same, 5 of 1,000 | 60 | 1 | 0 | 60 |
| same, 50 of 1,000 | 60 | 9 | 0 | 60 |
| `psi ~ 0 + hab`, 5 of 200 | 60 | 33 | 0 | 60 |
| sound, slope 0, 80 sites | 60 | 0 | 0 | 0 |
| sound, slope 0, 30 sites | 60 | 2 | 2 | 2 |
| sound, slope 1, 150 sites | 60 | 0 | 0 | 0 |
| sound, slope 3, 150 sites | 60 | 0 | 0 | 0 |
| slope 3, 60 sites | 60 | 1 | 0 | 5 |
| sound, slope 5, 300 sites | 60 | 0 | 0 | 0 |
| sound, quadratic in a covariate far from zero | 100 | 7 | 0 | 1 |
| sound, `p ~ pass`, 150 sites | 60 | 0 | 0 | 0 |
| sound, `p ~ pass`, first pass at 0.97, 600 sites | 60 | 0 | 0 | 0 |

So the rule kept flags 649 of 660 fits that have run away and 3 of the 520 in the rows marked
sound, 2 of which are fits the headline row flags too. Three things to know of it:

- **It misses a runaway level in a large survey about one time in three**: 9 of 30 at 2,000
  sites. There the search stops at a detection of 0.9999 or so with a standard error small
  enough that the interval stays above one half. That estimate is wrong only in its interval,
  and the headline row does not see it.
- **It flags a steep real slope in a small survey**: 5 of 60 at a slope of 3 on 60 sites,
  surveys small enough to be nearly split.

- **It flags a sound steep effect fitted with more terms than it needs.** With a true slope of
  2.5 fitted as `x + I(x^2)`, the row failed in 29 of 60 fits at 150 sites, 12 of 60 at 300 and
  1 of 60 at 1,000, and in 15 of 60 with `poly(x, 2)` at 300; with a true slope of 1.5, none of
  60. A site in the tail is fitted near 0 or 1 with a wide interval, and the flag is true of
  that site. Fitted with the slope alone, or with a second covariate that does nothing, a steep
  effect did not fail in any of 360 fits (slopes of 2.5 to 6, 150 to 1,000 sites). This is why
  the row blanks values and not the parameter: the first build blanked every interval of a
  flagged parameter, and the owner changed that on these numbers (2026-11-16).

**Produced by** three probes run for #19 on seeded surveys, whose code and full output are in the
issue's findings, archived under `planning/archive/` with issue 19. The `split` design above is
the first row of the table made permanent: tested live and logged.

### The state of a site with no detection

A fit carries, at `fit$states$site`, the probability that each fitted site holds the species
given what its visits showed (#20): 1 at a site with a detection, and at a site with none
`psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi)` over the visits made, with a Wald interval
on the logit of that value, which is exactly `logit(psi) + sum(log(1 - p))`, from every
coefficient's uncertainty. Each design holds it in the same run as its estimates. Over a
survey's sites with no detection: the mean probability less what the formula gives at the
simulated values (bias), the share of intervals holding that value (coverage), and the mean
probability less the share of those sites the simulator had occupied (calibration). Then the
mean over surveys.

**The rule**, fixed in #20's plan before this code had a result: on a standard design the bias
and the calibration are each within 0.02 and coverage is at least 0.90. They are the bar's two
numbers. A site with no interval is a miss.

<!-- table: occupancy states -->
| design | kind | truth | bias | MC error | coverage | calibration | its MC error | with no interval | meets the rule |
|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | 0.055 | +0.004 | 0.000 | 0.953 | +0.003 | 0.001 | 0.000 | yes |
| `pcr_visits` | standard | 0.018 | +0.001 | 0.000 | 0.954 | +0.001 | 0.000 | 0.000 | yes |
| `drops` | standard | 0.113 | +0.006 | 0.001 | 0.936 | +0.005 | 0.001 | 0.000 | yes |
| `long_weak` | standard | 0.125 | +0.017 | 0.002 | 0.967 | +0.017 | 0.002 | 0.000 | yes |
| `covariates` | standard | 0.104 | +0.006 | 0.001 | 0.955 | +0.005 | 0.001 | 0.000 | yes |
| `low_p` | hard | 0.422 | +0.144 | 0.008 | 0.667 | +0.143 | 0.008 | 0.281 | no |
| `small` | hard | 0.144 | +0.075 | 0.004 | 0.969 | +0.075 | 0.005 | 0.018 | no |
| `rare` | hard | 0.037 | +0.032 | 0.003 | 0.962 | +0.032 | 0.003 | 0.015 | no |
| `closure` | hard | 0.055 | +0.355 | 0.005 | 0.001 | -0.163 | 0.006 | 0.117 | no |
| `falling_p` | hard | 0.309 | +0.138 | 0.003 | 0.994 | +0.137 | 0.003 | 0.004 | no |
| `split` | hard | 0.000 | +0.000 | 0.000 | 0.000 | +0.000 | 0.000 | 0.995 | no |
| `falling_p_by_pass` | standard | 0.309 | +0.010 | 0.002 | 0.957 | +0.010 | 0.003 | 0.001 | yes |
<!-- end table -->

- **Every standard design meets it.** `long_weak` is the near one: +0.017 with a Monte Carlo
  error of 0.002, and +0.016 on a second seed of 2,000 surveys (seed 7, 2026-11-17, not logged
  as a file). It is inside the rule by about two standard errors, and the live test at 1,000
  surveys reads +0.019. A weak detection over many visits leaves occupancy itself a little
  high on that design (+0.007 in the first table), and a site's probability carries it.
- **Where occupancy runs high, so does the state.** `low_p` gives a site with no detection
  0.57 where 0.42 is right, and 0.28 of those sites have no interval, the share of fits the
  boundary check flags. `small`, `rare` and `falling_p` follow their occupancy the same way.
- **`closure`.** The formula at the simulated values is the truth of a model that does not
  hold there: it says 0.05 and the fit says 0.41. Against whether a site was ever used, which
  is the state the simulator can give, the probability is too low by 0.16. Neither reading
  makes the number a statement about the site.
- **`split`.** The value is right, almost exactly 0 at a site on the empty side, and 0.995 of
  those sites have no interval, since the occupancy behind each is where the search stopped.
  Coverage reads 0 because an interval on the logit cannot hold a truth of exactly 0.
- **Calibration adds a check, not a second measurement.** Where a design's truth is the
  probability of the state the simulator drew, calibration has the bias's expectation and
  more noise; what it adds is the simulator's own states, with no formula between. It caught
  nothing the bias did not, on these designs. A plot of sites binned by the probability given
  was planned and dropped: on a design with one true probability the spread of the estimates
  across surveys is estimation error, so the sites "given 0.3" hold the species at the
  constant, and the plot would read as miscalibration.

**Which sites lose their interval.** A site with a detection never does. If the boundary check
flags the estimate of occupancy or of detection, every site with no detection does. In any
other fit a site does where its own value is stuck at 0 or 1, where the fitted occupancy or a
fitted detection behind it is, by the rule of the fitted-value check at the fit's level, or
where the fit has no covariance. Each of those arms has a test fit that only it reaches and a
row of the mutation table that removes it: the branch review found that the tests first
written reached only occupancy's, because the best-known boundary fit takes three arms at
once.

**The interval was chosen on a probe** at #20's gate (400 seeded surveys a design, read-only,
before the code existed): the Wald interval on the logit held the true value at 0.93 to 0.99
of sites with no detection on the six standard designs, and an interval simulated from the
coefficients' covariance at 0.89 to 0.94 on 100 surveys each. The Wald interval needs no
random draw, so a fit stays the same fit.

**Produced by** `data-raw/recovery_run.R` (`research/recovery_states.csv`, first logged in
`data-raw/logs/recovery_run/20261117_02_recovery_run_occupancy.txt` and byte for byte the same
from the run the table at the head of "## Occupancy" names); the probe's code and
output are in #20's findings, archived under `planning/archive/` with issue 20.

### Goodness of fit

The check is the parametric bootstrap of MacKenzie and Bailey's chi-square
(doi:10.1198/108571104X3361). Its statistic is held to four hand calculations in
`tests/testthat/test-pk_diag_gof.R`. How often it rejects at 0.05:

<!-- table: occupancy gof -->
| scenario | surveys | the check ran on | simulated surveys each | rejected at 0.05 | median p |
|---|---|---|---|---|---|
| model holds: 100 sites, 8 visits, psi 0.5, p 0.3 | 200 | 200 | 99 | 0.040 | 0.50 |
| detection differs among sites: 100 sites, 8 visits, psi 0.5, p 0.6, 0.1 | 200 | 200 | 99 | 0.545 | 0.04 |
| detection differs strongly among sites: 200 sites, 5 visits, psi 0.9, p 0.95, 0.05 | 200 | 200 | 99 | 1.000 | 0.01 |
| closure broken: 100 sites, 8 visits, psi 0.5, p 0.3, state redrawn with probability 0.3 | 200 | 200 | 99 | 0.130 | 0.27 |
| model holds, visits stop at a site's first detection: 100 sites, 5 visits, psi 0.5, p 0.4 | 200 |   0 | 99 | not run |  |
<!-- end table -->

Where the model holds, the check rejects at about its level. It rejects every survey with a
large departure and about half of those with a moderate one, and it passes broken closure in
0.87 of surveys. So a pass is weak evidence that the assumptions hold, and a rejection is strong
evidence that they do not. At the size the tests run it (40 surveys, 39 simulated surveys each)
the counts were 0, 15 and 4 of 40 for the first, second and fourth scenario.

**Visits that stop at a detection (#21).** The check gives each simulated survey the data's own
missing visits, so it takes them as fixed before the survey. In the fifth scenario the model
holds and no site is visited after its first detection. With the check run on such surveys it
rejected 40 of 40 (seed 61, 39 simulated surveys each, on the code before #21's change; 12 of
12 at seed 12 for #18's review): every simulated site keeps the visits the real site had,
whatever it would have detected. So the check is not run there. A fit's `gof` row says so, and
the table has no rate for the scenario, since the check ran on none of its surveys.

The rule that decides it reads the history: no site was visited after its first detection,
and at least one site had an occasion left after it. That is a pattern and not the protocol,
and it is wrong in both directions at its edges. Measured on 2,000 surveys each with no
stopping rule, half the sites visited once and half twice (seed 71): at psi 0.3 and a
detection of 0.3 the pattern showed in 374 surveys of 30 sites, 107 of 60 and 7 of 120, and at
psi 0.5 and a detection of 0.4 in 2 of 60 sites. Such a survey loses the check. And of 12
stopped surveys with one site's later visits restored (seed 72), all 12 were run and all 12
rejected. None of the twelve recovery designs and none of the other four scenarios showed the
pattern in 200 surveys each, which the tests hold. Whether the fit should be told the rule, so
that nothing is guessed and the check can simulate it, is #38. A probe for #21's plan applied
the rule to each simulated survey of the fifth scenario's design, 39 simulated surveys each:
the check then rejected 2 of 60 sound surveys (seed 21), so it holds its level, and 1 of 60
whose detection was 0.6 at half the sites and 0.1 at the rest (seed 22), so what it can then
see is not shown.

**Produced by** the probes in #21's findings, archived under `planning/archive/` with issue
21, and for the table's row `data-raw/recovery_run.R`.

### The default start

The plan review's probe found that `unmarked::occu()`, from its default starting values (every
coefficient 0), can stop with psi at 1, convergence code 0 and no warning, at a likelihood well
below the maximum. Reproduced on 1,000 surveys of the `long_weak` design: 46 fits with psi above
0.99, their log-likelihood a median of 4.54 below a fit started from the data; one of the 46
was a true boundary. A fourth case was already in the package's own tests, where `occu()` had
been used as the oracle for a fit with `p ~ effort` and returned a logit psi of 14.6.

`pk_fit_occupancy()` therefore fits twice, from the default and from the share of sites with a
detection and the detection rate at those sites, and keeps the default's fit unless the other's
log-likelihood is more than 0.001 higher. Two fits to the same optimum differ by about 1e-5, so
an ordinary fit whose formulas each give one column is `occu()`'s own to the last digit (a fit
searched on a design's form, below, is not). How often the kept fit came from the data:

<!-- table: occupancy starts -->
| design | surveys | kept from the data's start |
|---|---|---|
| `camera_weeks` | 2000 | 0.000 |
| `pcr_visits` | 2000 | 0.000 |
| `drops` | 2000 | 0.000 |
| `long_weak` | 2000 | 0.049 |
| `covariates` | 2000 | 0.000 |
| `falling_p_by_pass` | 2000 | 0.000 |
<!-- end table -->

unmarked 1.5.2 was the version on CRAN on the day. Nothing has been reported to its maintainers. The
general problem is known to them: an open pull request there (2026-07) shows by simulation that
another start often reaches a better likelihood, and a helper for trying several starts is
their chosen direction. The owner decided on 2026-11-16 to send nothing (peek#17).

### The search on each design's form

Until #85 `pk_fit_occupancy()` handed unmarked the columns of each design as written, and a
covariate far from zero beside its square left the search short of the top, mostly with every
check passing: on 120 surveys (150 sites, 5 visits, p 0.4, x drawn around 30 with a standard
deviation of 1, occupancy `plogis(1.5 * (x - 30))`), `psi ~ x + I(x^2)` ended lower in
log-likelihood than `poly(x, 2)` by more than 0.001 in 119, by up to 5.96, and in the 89 where
neither fit failed a check it was short in all 89. The fit now searches each design of two or
more columns that are not linearly dependent on the orthogonal form multi-scale occupancy
searches on (`design_search()`, below), over its rows with data: every kept site for psi, the
visits made for p. The coefficients and their covariance are carried back to the formula as
written, the Hessian a fit keeps is the search's, and the map lives in the frame a
goodness-of-fit refit is handed, so a refit searches on the form too.

At unmarked's default stopping rule the search on the form still ended short of the top: by
more than 1e-6 in 31 of the 103 surveys where the fit of `poly(x, 2)` before #85 (unmarked on
`poly`'s columns as written, two starts) fails no check, by up to 8.8e-4, where that fit was short by up to 9.7e-4 and unmarked called once on `poly`'s columns, from its default start, by up to 1.3e-3. So wherever a design is
searched on its form, the whole fit hands `optim()` a relative tolerance of `1e-12` and a limit
of 1,000 steps (owner, 2026-11-27); a fit whose formulas each give one column keeps unmarked's
default and is `occu()`'s own. Measured on the fit as shipped (`planning/archive/`, issue 93,
findings), on those 103 surveys:

- `x + I(x^2)` is never more than 2.0e-10 below the top, found by a tight search of the
  likelihood written apart; the rule #40 was held to, 1e-6, is met;
- it fails a check in 16 of the 120, `boundary_fitted` alone, the same 16 as the shipped fit of
  `poly(x, 2)` (the fit before #85 failed one in 17);
- `predict()` from the two formulas agrees to 1.0e-7 in the estimate and 8.8e-8 in a bound.

The logged run moved only the three designs with a design of two or more columns. On
`covariates` and `falling_p_by_pass` every number of the summary moved by under 1e-5, a
search's noise; the coverage of a site's state moved by at most 5e-4 (0.958 to 0.957 on
`falling_p_by_pass`), and the share of fits kept from the data's start went from 0.0005 and
0.001 to none. On `split`, which has no optimum, the tighter search climbs farther along the
split before it stops: the optimiser's code fails in 0.992 of fits where it failed in 0.949,
the headline `boundary` row in 0.766 where it failed in 0.658, and the Hessian check in 0.008
where it failed in none; a site's state has no interval at 0.995 of sites where it had none at
0.986, and detection's estimate moved by 2.4e-5. Every other design came back identical in
every number.

Four kinds of formula are searched as written, which `?pk_fit_occupancy` names: an intercept
alone; one column with no intercept, where with x around 30 the fits measured came within 1.4e-4
in log-likelihood of the same model with x divided by 30; columns that repeat one another, which
fail the Hessian check; and a covariate whose spread is a tiny share of its distance from zero
beside its square, one column to `qr()`'s tolerance (at a spread of 1e-4 of the mean, all 120
fits measured failed the Hessian check, where at 1e-3 the form reaches the top). None was found
short of its best fit with every check passing.

### Each guard shown red

`data-raw/recovery_mutate.R` restores one defect at a time in a worktree of the commit and
runs the tests named for it, after showing that those tests pass with no defect. Since #63
it runs rows side by side, `--workers` at once (4 by default), each worker in a worktree of
its own and each row's tests in an Rscript of their own, as before. The rows expected to take
longest start first, priced by what their test files took in the run with no mutation. A row's
stamp in the log is when it ended, so the stamps are no longer in order and a row's time is
the seconds printed beside it. Which rows ran beside a row does not change what it finds: at
#63 a run side by side and a run of the serial script from `main` at `4d14dbb`, both at `06c5ff5`, were compared row by
row ("Richness and coverage", "Each guard shown red").
At `401dad3` on 2026-11-16 all 96 defects were noticed, in 48 minutes
(`data-raw/logs/recovery_run/20261116_03_recovery_mutate_occupancy.txt`), and 116 of the suite's
123 tests turned red under at least one of them. The 7 that did not test something no defect
in the model's code reaches: how a fit prints (1), a seed giving the same result twice (3), the
naming scheme (2) and DESCRIPTION's tagline (1). Thirteen rows came with #19: an interval kept
at a boundary by the fit or by `predict()`, a stuck prediction keeping its interval or judged at
the wrong level, a whole parameter blanked for one fitted value, the fitted-value row dropped,
always passing, blind to the interval, the level, the distance or a missing standard error, or
reading the largest ratio, and the `split` design made smooth. Three came with #22: a check no
fit ran logged as a share of 0, a share taken over the fits that ran the check, and the logged
run's refusal blind to fits that raised an error (83 defects, 105 tests, at `c87d6e4`,
`20261116_02_recovery_mutate_occupancy.txt`). The first run, at `7175d6a` (80 defects, 102
tests, `20261116_recovery_mutate_occupancy.txt`), left an eighth test, the bundle's own record
of which designs meet the bar, with no such reason; the reversed-bar row now runs the bundle's
tests as well, and run that way the test goes red
(`20261116_recovery_mutate_occupancy_bar-reversed.txt`, at `7e4d0d1`).

#2 added 101 rows for the detection-record table and the steps after the read (the table's
check, events, effort and the occupancy history). With them, at `75317ab` on 2026-11-17, all
197 defects were noticed, in 74 minutes
(`data-raw/logs/recovery_run/20261117_recovery_mutate_occupancy.txt`), and 166 of the suite's
173 tests turned red. The 7 that did not are the seven above, so every test of the four new
functions is shown red and none is on the list.

#20 added 29 rows for the state of a site with no detection: the table's value, its gradient
and its numbering, each half of the boundary rule and the level it is held at, what the
harness counts and the rule it holds a design to, and each design's truth. At `a89daa1` on
2026-11-17 all 224 defects then in the table were noticed, in 89 minutes
(`data-raw/logs/recovery_run/20261117_02_recovery_mutate_occupancy.txt`), and 187 of the suite's
196 tests turned red. Two of the 9 that did not were this issue's own, with no reason to be
there: that `fit$states` is a named list of tables, and that a design with no `states` returns
none. Each got a row, and run with those two rows each test goes red
(`20261117_02_recovery_mutate_occupancy_states-shape.txt`, at `a0ee327`). That leaves the seven
above.

#35 added 4 rows for the machine a logged run records: the machine without its CPU, a field
holding the host's name, the BLAS's path recorded whole when it is under the home directory,
and a neighbouring directory read as under it. At `39f26ef` on 2026-11-18 all 230 defects
were noticed, in 108 minutes on the Apple M4 Max
(`data-raw/logs/recovery_run/20261118_recovery_mutate_occupancy.txt`), and 191 of the suite's
198 tests turned red. The 7 that did not are the seven above. The first of the four names the
bundle's tests too, where any edit to a source reddens the digest test, so it is read by its
`red:` lines: the machine's own test and the bundle's record of where it came from. The
guards of #35 that are not tests of `R/` were each shown red by hand when written: the tables
script's stops on a bundle that names no machine and on a bundle and CSVs of two runs, and
the per-fit script's refusals of an uncommitted input, of an output its checksum does not
give, of two outputs of different code or line format, and of lines that do not tally to the
harness's own shares (`planning/archive/`, the issue's `progress.md`).

#21 added six rows for a check that says when it does not apply: the skip never fires; any
missing visit is read as a stopping rule; the rule is read only where no other visit is
missing; it is read where no site had an occasion left; a model with no reason of its own is
told its check does not apply; and the stopping scenario is simulated with every visit made.
Its branch and #35's were open at once, so each first ran its table without the other's rows:
the 226 before either and its own. On #21's branch, at `b7b5038` on 2026-11-18, all 232
defects were noticed (`data-raw/logs/recovery_run/20261118_02_recovery_mutate_occupancy.txt`),
and 193 of that branch's 200 tests turned red. That run took 3 hours 29 minutes by its own
stamps, on the Apple M1 Max, with a review, a package check and the alignment check's planted
defects running beside it; what took the rest was not looked for, and the time is not a
measurement of the table.

With `main` merged into #21's branch the table has 236 rows, #35's four and #21's six among
them. At `7cf4d3e` on 2026-11-20 all 236 were noticed, in 122 minutes on the Apple M4 Max
(`data-raw/logs/recovery_run/20261120_recovery_mutate_occupancy.txt`), and 195 of the suite's
202 tests turned red. The 7 that did not are the seven above: each test #21 or #35 added goes
red under a row. Three guards of #21 are not tests of `R/` and were shown red by hand, in its
archive: the article's guard on the fifth scenario, on seven wrong bundles; the bundle test's
three new assertions, on three; and the logged run's count of the surveys the check ran on,
through those assertions.

#11 added 97 rows: 91 for multi-scale occupancy (its simulator, each term of the likelihood
and its gradient, the two starts, the designs built from the data the fit keeps, what the fit
returns, both state tables with their gradients and the fitted values each is held to, its
checks, its recovery designs and the truths they are held to), one for a state table that
names its parameters row by row, and five for the history with replicates kept apart. Three of
#2's history rows and #20's `state-boundary-kept` were re-pointed at source that had moved. At
`801745d` on 2026-11-18 all 323 defects were noticed, in 187 minutes
(`data-raw/logs/recovery_run/20261118_recovery_mutate_multiscale.txt`), and 263 of the suite's
272 tests turned red. The 9 that did not are the seven above and two of this model's: that the
same seed gives the same survey, for the reason occupancy's is on the list, and the comparison
with `goccu()` at 23 samples, which unmarked 1.5.2 cannot run. That test is skipped, so it
cannot be shown red until a release can run it. The script now takes a named list of the skips
it expects and stops on any other, and on a test file in which no test ran.

The rows were first run by id at `e87e84e`, before the logged runs, and one was not noticed:
`ms-state-inputs-own`, an empty sample beside a positive one not held to its own theta and p.
No survey in the tests had such a sample with a stuck detection behind it. A test was added
with a replicate run by a method that never shows the DNA, and the row is noticed. That run
also listed a test no row could turn red, that the kept fit is never worse than either start
alone: its surveys were ones on which the two starts agree. It was dropped for the test on an
uncentred quadratic, where they differ in each direction.

**All of them together.** #35 and then #21 were merged into #11's branch (`8def7c9` on
2026-11-20, and `ca55987` on 2026-11-21): the script holds #21's and #35's rows and #11's, 333
in all, and five more for the multi-scale check that says when it does not apply, as #21's six
are for occupancy's; `ms-stop-rule` is re-pointed at the function that check and the stopping
scenario now share. At `5ae5bc9` on 2026-11-21 all 338 defects were noticed, in 211 minutes on
the Apple M4 Max with a package check running beside it for the first ten
(`data-raw/logs/recovery_run/20261121_recovery_mutate_multiscale.txt`), and 275 of the suite's
284 tests turned red. The 9 that did not are the nine above: the seven, multi-scale's
same-seed test, and the comparison with `goccu()` at 23 samples, which is skipped. Both tests
of the samples bundle go red under a row.

Six of #2's rows restore a guard whose input a later line then refuses in other words
(a table that is not a data frame, a missing column, a visit of zero days, units with no
dates, two strings for `visit`). Their tests go red on the wording, and the input is refused
either way. How #2's review got from "a row per guard" to "every documented behaviour tied
to an expectation that was seen to fail" is in its archive
(`planning/archive/2026-11-issue-2-detection-record-table/review-close.md`).

What it reaches is a defect in the package's code that a test exists to catch: in the
simulator, the fit, the checks, the harness and the designs. It cannot reach a guard that is
not a test of `R/`: the article's `stopifnot()`s, the scripts' refusals and the workflow's
`noindex` job were each shown red by hand when they were written. One limit shows in its rows:
a 90% interval returned as a 95% one is noticed by the tests that compare an interval with
`unmarked`'s, and not by the recovery tests, whose floor is 0.90.

Six review rounds went over this branch, and each of the last five found something inside the
fixes of the round before. Two lessons came out of that, and both are now how the work is done.

- **A guard is not finished until it has been seen red.** Guards written beside a fix kept
  passing with the defect put back: a p-value standing in for a statistic, a test whose data
  could not reach the defect, a description checked by which numbers it held, a tolerance wider
  than the number it compared, an error pattern that another error also matched. Each row above
  is that check made repeatable, and the script counts the tests no row reaches.
- **One design, not two.** `pk_fit_occupancy()` used to give unmarked the caller's formulas and
  build a design matrix of its own beside unmarked's. Five rounds each found a case where the
  two disagreed, and each patch made another. The fit now builds each design once, from the
  data it keeps, and hands unmarked the columns. The logged run after that change reproduced
  every number in `recovery.csv`.

### A penalised fit

peek fits by maximum likelihood on purpose (owner, 2026-11-16, #18). Both books it was read
against propose a weak prior for the case `low_p` shows, an estimate that runs to the edge
(`research/bayesian_alignment.md`, row `likelihood_no_prior`). This measures one, as a
measurement and not a change (#23). `data-raw/recovery_run-penalised.R` fits every design with
`unmarked::occuPEN(pen.type = "Bayes")` standing in for `unmarked::occu()` inside
`pk_fit_occupancy()`, on the same 2,000 surveys as the tables above. Everything else is the
package's own: the two starts, the checks, and `predict()`. Its tables are from the run logged
in `data-raw/logs/recovery_run/20261128_i70_recovery_run-penalised_occupancy.txt`, made on the
Apple M4 Max (its header reads `cpu Apple M4 Max`); the run before it,
`20261116_04_recovery_run-penalised_occupancy.txt`, gave the same rows on every design but the
three searched on a form. The script writes only where its unpenalised fits reproduce
`recovery.csv`, so on another machine `split` stops it (#35).

- **The penalty.** It is a Normal(0, sd) prior on every logit coefficient, intercepts
  included, and the estimate is its mode. It pulls each coefficient toward 0, a probability of
  one half. The fitted probabilities need not follow, since the mode is joint: on `rare`,
  detection moves away from one half at every scale.
- **The three scales,** fixed before any result: sd 10 (BDA3 p. 418, for a constant term),
  2.5 (BDA3 pp. 418-419, for a coefficient) and 1.5 (Rethinking p. 328, for a logit intercept).
  occuPEN puts one scale on every coefficient. So on an intercept-only design sd 10 and 1.5 are
  a book's prior for an intercept, and sd 2.5 is BDA3's coefficient scale put on intercepts,
  a point between them.
- **The interval** is the normal approximation at the penalised mode, from the Hessian of
  occuPEN's own objective. occuPEN computes none itself. Its bootstrap is measured below, under
  "The bootstrap interval" (#31).
- **A fit flagged at a boundary has no interval** (#19, above) and counts as not covering. That
  is why, on the designs with fits at the edge, coverage of occupancy under maximum likelihood
  is below coverage under a penalty that takes those fits off the edge: on `low_p`, 0.635
  against 0.916 at sd 10. The first run of this table, before #19, counted an interval of
  nearly 0 to 1 as covering (0.916 for both).
- **On `covariates`, `split` and `falling_p_by_pass` the penalty acts on the form's
  coefficients** (owner, 2026-11-28, #70), since #85 `pk_fit_occupancy()` searches each design of
  two or more independent columns on its form and occuPEN stands in for `occu()` there. The form's
  covariate columns are centred with a mean square of 1, so an sd of 1, and its intercept is the
  logit at the covariates' means; for a factor such as the passes, at the mean of its dummy
  columns, which is no one pass. BDA3 sets its scale of 2.5 on inputs centred and scaled to an sd
  of 0.5 (p. 415), so sd 2.5 on the form's columns is BDA3's scale on an input of sd 1, the same as
  sd 5 on BDA3's inputs: about half as strong. A rescaling or a shift of a covariate leaves the
  form, and so the penalised fit, where it was (`tests/testthat/test-penalty-units.R`); on the
  columns as written it would not. Measured on the form, 34 of these three designs' 40 rows
  moved, ML rows among them (now `recovery.csv`'s since #93); none of the other designs' 84 rows
  did.
- **Two designs were added for this.** Their surveys are `low_p`'s, with occupancy 0.2 and
  0.8, because `low_p`'s truth is one half, the probability every coefficient is pulled toward.
- **Checked first.** At a penalty of zero, the stand-in gives the package's fit on every
  survey, intervals and checks included. The unpenalised rows of the twelve package designs below
  are `research/recovery.csv`'s, reproduced; the two added designs' rows are new.

<!-- table: occupancy penalised -->
| design | kind | quantity | truth | bias, ML | bias, sd 10 | bias, sd 2.5 | bias, sd 1.5 | coverage, ML | coverage, sd 10 | coverage, sd 2.5 | coverage, sd 1.5 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | psi | 0.500 | +0.000 | +0.000 | +0.000 | +0.000 | 0.952 | 0.952 | 0.953 | 0.954 |
| `camera_weeks` | standard | p | 0.300 | -0.000 | -0.000 | +0.000 | +0.001 | 0.944 | 0.944 | 0.946 | 0.946 |
| `pcr_visits` | standard | psi | 0.400 | +0.000 | +0.000 | +0.001 | +0.002 | 0.951 | 0.951 | 0.950 | 0.952 |
| `pcr_visits` | standard | p | 0.700 | -0.001 | -0.001 | -0.001 | -0.003 | 0.948 | 0.949 | 0.949 | 0.950 |
| `drops` | standard | psi | 0.600 | +0.001 | +0.001 | -0.000 | -0.001 | 0.948 | 0.948 | 0.948 | 0.948 |
| `drops` | standard | p | 0.400 | -0.001 | -0.001 | -0.001 | +0.000 | 0.945 | 0.945 | 0.945 | 0.944 |
| `long_weak` | standard | psi | 0.500 | +0.007 | +0.007 | +0.005 | +0.002 | 0.966 | 0.966 | 0.966 | 0.965 |
| `long_weak` | standard | p | 0.150 | -0.001 | -0.001 | +0.000 | +0.002 | 0.953 | 0.954 | 0.953 | 0.950 |
| `covariates` | standard | psi at elev -1 | 0.269 | -0.002 | -0.001 | +0.000 | +0.003 | 0.960 | 0.960 | 0.959 | 0.960 |
| `covariates` | standard | psi at elev 0 | 0.500 | +0.005 | +0.005 | +0.004 | +0.002 | 0.958 | 0.958 | 0.958 | 0.958 |
| `covariates` | standard | psi at elev 1 | 0.731 | +0.007 | +0.007 | +0.004 | -0.001 | 0.956 | 0.957 | 0.956 | 0.955 |
| `covariates` | standard | p at 2 days | 0.200 | -0.001 | -0.001 | -0.000 | +0.001 | 0.942 | 0.942 | 0.943 | 0.946 |
| `covariates` | standard | p at 7 days | 0.347 | -0.001 | -0.001 | -0.001 | +0.000 | 0.955 | 0.955 | 0.954 | 0.954 |
| `low_p` | hard | psi | 0.500 | +0.122 | +0.095 | -0.025 | -0.095 | 0.635 | 0.916 | 0.916 | 0.891 |
| `low_p` | hard | p | 0.100 | +0.007 | +0.009 | +0.024 | +0.042 | 0.722 | 0.760 | 0.962 | 0.951 |
| `small` | hard | psi | 0.500 | +0.039 | +0.036 | +0.021 | +0.009 | 0.969 | 0.986 | 0.984 | 0.981 |
| `small` | hard | p | 0.300 | -0.006 | -0.006 | +0.001 | +0.010 | 0.963 | 0.963 | 0.964 | 0.966 |
| `rare` | hard | psi | 0.100 | +0.030 | +0.027 | +0.021 | +0.024 | 0.964 | 0.978 | 0.978 | 0.980 |
| `rare` | hard | p | 0.300 | -0.006 | -0.006 | -0.007 | -0.009 | 0.945 | 0.949 | 0.953 | 0.962 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | +0.273 | +0.256 | +0.250 | +0.241 | 0.029 | 0.035 | 0.029 | 0.030 |
| `closure` | hard | psi, against sites ever used | 0.840 | -0.066 | -0.083 | -0.089 | -0.099 | 0.528 | 0.643 | 0.612 | 0.537 |
| `falling_p` | hard | psi | 0.700 | +0.057 | +0.056 | +0.049 | +0.039 | 0.991 | 0.994 | 0.993 | 0.986 |
| `split` | hard | p | 0.900 | +0.000 | -0.000 | -0.002 | -0.006 | 0.951 | 0.949 | 0.954 | 0.950 |
| `falling_p_by_pass` | standard | psi | 0.700 | +0.002 | +0.002 | -0.001 | -0.007 | 0.954 | 0.954 | 0.951 | 0.946 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | +0.002 | +0.002 | +0.004 | +0.006 | 0.950 | 0.950 | 0.949 | 0.952 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | +0.001 | +0.001 | +0.003 | +0.005 | 0.950 | 0.952 | 0.951 | 0.953 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | +0.000 | +0.000 | +0.001 | +0.004 | 0.956 | 0.956 | 0.955 | 0.954 |
| `low_p_psi_0.2` | hard | psi | 0.200 | +0.410 | +0.270 | +0.041 | -0.002 | 0.663 | 0.961 | 0.961 | 0.966 |
| `low_p_psi_0.2` | hard | p | 0.100 | +0.002 | +0.005 | +0.025 | +0.042 | 0.410 | 0.929 | 0.964 | 0.964 |
| `low_p_psi_0.8` | hard | psi | 0.800 | -0.014 | -0.039 | -0.145 | -0.222 | 0.525 | 0.892 | 0.855 | 0.739 |
| `low_p_psi_0.8` | hard | p | 0.100 | +0.012 | +0.014 | +0.030 | +0.047 | 0.917 | 0.943 | 0.954 | 0.906 |
<!-- end table -->

The share of fits each fit puts within 0.01 of 0 or 1, which the boundary check flags:

<!-- table: occupancy penalised_boundary -->
| design | psi, ML | psi, sd 10 | psi, sd 2.5 | psi, sd 1.5 | p, ML | p, sd 10 | p, sd 2.5 | p, sd 1.5 |
|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `pcr_visits` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `drops` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `long_weak` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `covariates` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `low_p` | 0.281 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `small` | 0.018 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `rare` | 0.015 | 0.000 | 0.000 | 0.000 | 0.004 | 0.000 | 0.000 | 0.000 |
| `closure` | 0.117 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `falling_p` | 0.004 | 0.002 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `split` | 0.766 | 0.029 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `falling_p_by_pass` | 0.001 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `low_p_psi_0.2` | 0.297 | 0.000 | 0.000 | 0.000 | 0.067 | 0.000 | 0.000 | 0.000 |
| `low_p_psi_0.8` | 0.368 | 0.002 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
<!-- end table -->

What it shows:

- **Inside the range, every design stays inside the bar.** Every standard design meets the bar
  at every penalty.
  The largest bias under a penalty is +0.007 (occupancy on `long_weak` at sd 10; on
  `falling_p_by_pass` at sd 1.5 it is -0.007), and the lowest coverage under a penalty 0.942.
- **The boundary check stops firing.** At sd 2.5 and 1.5 no fit on any design is at the
  boundary. At sd 10 the share is at most 0.002, apart from `split`, where it is 0.029.
- **On the three low-detection designs, every penalty lowers mean occupancy and raises mean
  detection, whatever the truth.** It removes the fits at occupancy 1 (all of them at sd 2.5
  and 1.5), and detection rises with it:
  - At occupancy 0.2, the fits that ran to 1 go, and the bias falls from +0.410 to +0.041 at
    sd 2.5.
  - At 0.5, it falls from +0.122 to -0.025 at sd 2.5 and overshoots to -0.095 at sd 1.5.
  - At 0.8, where a fit at 1 was near the truth, maximum likelihood was within -0.014. The
    penalty drags it to -0.145 at sd 2.5 and -0.222 at sd 1.5, with coverage 0.739.

  No penalty brings all three within the bar, and the scale that brings occupancy nearest at
  0.2 is the one furthest off at 0.8. Detection rises on all three, to between +0.042 and +0.047
  at sd 1.5, outside the bar. On `low_p` its coverage rises from 0.722 to 0.962 at sd 2.5.
- **Where the model is wrong, it does not fix it.** On `closure`, occupancy against occupancy
  at a visit falls from +0.273 to +0.241 at sd 1.5, with coverage 0.030, and against the sites
  ever used it worsens from -0.066 to -0.099. `falling_p` falls by a third, from +0.057 to
  +0.039, and stays outside the bar.
- **One hard design comes inside the bar.** `small` falls from +0.039 to +0.009 at sd 1.5, the
  one hard design a penalty brings within the bar (at sd 2.5 it is just outside, +0.021).
  `rare` comes nearest at sd 2.5, just outside at +0.021, and is +0.024 at sd 1.5.

So at low detection a penalty trades a flagged failure for an unflagged bias whose sign and
size depend on the truth and the scale (at sd 1.5 all three are negative). With maximum
likelihood, 0.281 of `low_p`'s fits are at the edge and say so. With a penalty, none is, and
mean occupancy is lowered whatever the truth.

Two limits on the reading:

- On `covariates`, `split` and `falling_p_by_pass` the scale is not the books' even on the
  form: its covariate columns have an sd of 1 where BDA3's inputs have 0.5 (pp. 415, 418), and
  occuPEN puts the coefficients' scale on the intercept as well, where BDA3 puts 10.
- occuPEN's penalty is the occupancy literature's, so the method is read against it with #8.

If a penalty were ever adopted, the cost would be:

- every fit would move, so an ordinary fit would stop being `occu()`'s own to the last digit;
- the tests that hold the fit to `occu()` would go;
- every standard design would have to meet the bar again in the package's own logged run.

**Decided (owner, 2026-11-16): peek stays maximum likelihood.** A penalty swaps a failure the
boundary check flags for a bias nothing flags, whose sign depends on a truth the survey cannot
tell, and on the standard designs it changes nothing worth the cost above. This is revisited only
if the method's own paper, Hutchinson et al. 2015 (read with the detection literature for #8),
gives a reason. Using a weak penalty as a check instead, flagging a survey whose estimate it
moves, was measured for #33 (below) and is built, if at all, at #107.


#### The bootstrap interval

Measured for #31: the same penalised fits, with unmarked's nonparametric bootstrap (`nonparboot()`, 100 resamples a
fit) in place of the Hessian's interval: every design at 2,000 surveys, the run logged in
`data-raw/logs/recovery_run/20261128_i70_recovery_run-penalised_occupancy_bootstrap.txt` (M4 Max,
`data-raw/recovery_run-penalised.R 2000 bootstrap 100`), written to
`research/recovery_penalised_bootstrap.csv` after its unpenalised fits reproduced `recovery.csv`.
Its estimates are the Hessian run's, survey for survey, wherever no bootstrap covariance failed to
invert (`data-raw/recovery_tables.R` holds the two runs' means equal there); only the interval
differs. How it is read:

- **Both of the package's starts are bootstrapped,** so a fit costs two bootstraps.
- **A resample is refitted from the start its fit was given,** without the package's two-start
  rule: the default start's resamples refit from the default, where a fit can stop at psi = 1.
- **The package reads the interval through `unmarked::vcov()`,** so the script stores the inverse
  of the bootstrap covariance as the fit's Hessian, and the Hessian check then reads a bootstrap
  precision.
- **A covariance `solve()` cannot invert drops that start's fit.** The run counts them: 6 at each
  penalty on `low_p_psi_0.2`, from 3 surveys where both starts failed, which then count as fits
  that raised an error (1,997 surveys), and none on any other design. A fit whose search did not
  converge is not bootstrapped, since unmarked 1.5.2's `nonparboot()` would never return on it
  (the conventions repo's issue 1360); the run had none.

<!-- table: occupancy penalised_bootstrap -->
| design | kind | quantity | truth | coverage, ML | Hessian, sd 10 | bootstrap, sd 10 | Hessian, sd 2.5 | bootstrap, sd 2.5 | Hessian, sd 1.5 | bootstrap, sd 1.5 |
|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | psi | 0.500 | 0.952 | 0.952 | 0.950 | 0.953 | 0.950 | 0.954 | 0.950 |
| `camera_weeks` | standard | p | 0.300 | 0.944 | 0.944 | 0.944 | 0.946 | 0.943 | 0.946 | 0.943 |
| `pcr_visits` | standard | psi | 0.400 | 0.951 | 0.951 | 0.948 | 0.950 | 0.948 | 0.952 | 0.949 |
| `pcr_visits` | standard | p | 0.700 | 0.948 | 0.949 | 0.950 | 0.949 | 0.951 | 0.950 | 0.948 |
| `drops` | standard | psi | 0.600 | 0.948 | 0.948 | 0.950 | 0.948 | 0.949 | 0.948 | 0.947 |
| `drops` | standard | p | 0.400 | 0.945 | 0.945 | 0.942 | 0.945 | 0.942 | 0.944 | 0.942 |
| `long_weak` | standard | psi | 0.500 | 0.966 | 0.966 | 0.974 | 0.966 | 0.967 | 0.965 | 0.961 |
| `long_weak` | standard | p | 0.150 | 0.953 | 0.954 | 0.944 | 0.953 | 0.939 | 0.950 | 0.934 |
| `covariates` | standard | psi at elev -1 | 0.269 | 0.960 | 0.960 | 0.968 | 0.959 | 0.962 | 0.960 | 0.958 |
| `covariates` | standard | psi at elev 0 | 0.500 | 0.958 | 0.958 | 0.967 | 0.958 | 0.962 | 0.958 | 0.958 |
| `covariates` | standard | psi at elev 1 | 0.731 | 0.956 | 0.957 | 0.967 | 0.956 | 0.962 | 0.955 | 0.953 |
| `covariates` | standard | p at 2 days | 0.200 | 0.942 | 0.942 | 0.942 | 0.943 | 0.940 | 0.946 | 0.938 |
| `covariates` | standard | p at 7 days | 0.347 | 0.955 | 0.955 | 0.949 | 0.954 | 0.947 | 0.954 | 0.947 |
| `low_p` | hard | psi | 0.500 | 0.635 | 0.916 | 0.726 | 0.916 | 0.838 | 0.891 | 0.838 |
| `low_p` | hard | p | 0.100 | 0.722 | 0.760 | 0.737 | 0.962 | 0.725 | 0.951 | 0.703 |
| `small` | hard | psi | 0.500 | 0.969 | 0.986 | 0.982 | 0.984 | 0.961 | 0.981 | 0.947 |
| `small` | hard | p | 0.300 | 0.963 | 0.963 | 0.916 | 0.964 | 0.911 | 0.966 | 0.904 |
| `rare` | hard | psi | 0.100 | 0.964 | 0.978 | 0.980 | 0.978 | 0.970 | 0.980 | 0.949 |
| `rare` | hard | p | 0.300 | 0.945 | 0.949 | 0.947 | 0.953 | 0.928 | 0.962 | 0.906 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | 0.029 | 0.035 | 0.174 | 0.029 | 0.047 | 0.030 | 0.036 |
| `closure` | hard | psi, against sites ever used | 0.840 | 0.528 | 0.643 | 0.714 | 0.612 | 0.647 | 0.537 | 0.539 |
| `falling_p` | hard | psi | 0.700 | 0.991 | 0.994 | 0.992 | 0.993 | 0.959 | 0.986 | 0.938 |
| `split` | hard | p | 0.900 | 0.951 | 0.949 | 0.949 | 0.954 | 0.945 | 0.950 | 0.925 |
| `falling_p_by_pass` | standard | psi | 0.700 | 0.954 | 0.954 | 0.955 | 0.951 | 0.948 | 0.946 | 0.941 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | 0.950 | 0.950 | 0.948 | 0.949 | 0.946 | 0.952 | 0.946 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | 0.950 | 0.952 | 0.947 | 0.951 | 0.945 | 0.953 | 0.945 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | 0.956 | 0.956 | 0.965 | 0.955 | 0.962 | 0.954 | 0.958 |
| `low_p_psi_0.2` | hard | psi | 0.200 | 0.663 | 0.961 | 0.636 | 0.961 | 0.873 | 0.966 | 0.891 |
| `low_p_psi_0.2` | hard | p | 0.100 | 0.410 | 0.929 | 0.443 | 0.964 | 0.432 | 0.964 | 0.473 |
| `low_p_psi_0.8` | hard | psi | 0.800 | 0.525 | 0.892 | 0.776 | 0.855 | 0.796 | 0.739 | 0.465 |
| `low_p_psi_0.8` | hard | p | 0.100 | 0.917 | 0.943 | 0.912 | 0.954 | 0.880 | 0.906 | 0.733 |
<!-- end table -->

What it shows:

- **On the standard designs the two intervals agree closely.** The bootstrap covers the truth in
  0.934 to 0.974 of fits, the Hessian in 0.942 to 0.966, both at or above the bar's 0.90 on
  every quantity and penalty.
- **On the low-detection designs the bootstrap covers far less.** On `low_p` occupancy's coverage
  is 0.726 to 0.838 against the Hessian's 0.891 to 0.916, and detection's 0.703 to 0.737 against
  0.760 to 0.962; at occupancy 0.2 detection's is 0.432 to 0.473 against 0.929 to 0.964. Why is
  not measured here.
- **Where the Hessian's interval covers less than 0.90, the bootstrap's covers less again,** on
  every such row but `closure`'s. On `closure`, whose model does not hold, it covers more and
  still far from 0.90 (0.174 against 0.035 for occupancy at a visit, at sd 10).

So the bootstrap gives a penalised fit no better interval than the normal approximation #23
measured: about as good on the standard designs, and short of it at low detection. The Hessian's
interval stays the one these tables hold the penalty to. On a shared M4 Max a bootstrapped penalty
took 2,328 to 9,146 s for a design's 2,000 surveys on twelve designs, about 14,600 s on
`falling_p_by_pass` and 16,600 s on `covariates`: 1.2 to 8.3 s a survey.

#### How far a weak penalty moves one survey

Measured for #33. The design means above say a weak penalty barely moves an estimate where the data decide it and
moves it a lot where they do not. This measures it survey by survey, as a possible check. The
Hessian run above also refits each survey at sd 2.5 and compares, for each quantity a design is
held to, the package's estimate with the refit's and the truth, noting whether the package's fit
failed a boundary row; `research/recovery_sensitivity.csv` keeps one summary row a design. A survey's **move** is the largest
difference between the two fits, on the probability scale, over its quantities.

The rule was fixed at #70's gate (owner, 2026-11-28), before any result. A survey is flagged when
its move is above 0.02. The check adds signal only if (a) every standard design flags at most 2%
of its surveys, and (b) on `small` or `rare`, at least 5% of the surveys the boundary check does
not flag are flagged, and their mean absolute error in occupancy is at least twice that of the
unflagged ones. Each part carries its margin in Monte Carlo errors: for a share, the standard error
a share on the line would have over those surveys; for the ratio, the delta method's.

<!-- table: occupancy sensitivity -->
| design | kind | median move | 90% | 99% | flagged | flagged surveys also at the boundary | flagged, of those not at the boundary | mean error in psi, flagged | not flagged | ratio | rule's part | margin (MC errors) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | 0.0005 | 0.0008 | 0.0013 | 0.000 |   0 | 0.000 |  | 0.043 |  | a: yes | 6.4 |
| `pcr_visits` | standard | 0.0008 | 0.0010 | 0.0012 | 0.000 |   0 | 0.000 |  | 0.030 |  | a: yes | 6.4 |
| `drops` | standard | 0.0007 | 0.0013 | 0.0020 | 0.000 |   0 | 0.000 |  | 0.040 |  | a: yes | 6.4 |
| `long_weak` | standard | 0.0016 | 0.0047 | 0.0113 | 0.003 |   0 | 0.003 | 0.249 | 0.064 | 3.87 | a: yes | 5.6 |
| `covariates` | standard | 0.0027 | 0.0050 | 0.0092 | 0.001 |   0 | 0.001 |  |  |  | a: yes | 6.2 |
| `low_p` | hard | 0.0872 | 0.3547 | 0.5447 | 0.705 | 563 | 0.589 | 0.164 | 0.222 | 0.74 |  |  |
| `small` | hard | 0.0074 | 0.0436 | 0.2250 | 0.238 |  35 | 0.225 | 0.210 | 0.095 | 2.21 | b: yes | 35.6, 3.0 |
| `rare` | hard | 0.0039 | 0.0079 | 0.6283 | 0.041 |  29 | 0.027 | 0.270 | 0.033 | 8.15 | b: no | -4.7, 8.1 |
| `closure` | hard | 0.0051 | 0.1167 | 0.2159 | 0.117 | 235 | 0.000 |  |  |  |  |  |
| `falling_p` | hard | 0.0055 | 0.0144 | 0.0403 | 0.044 |   9 | 0.040 | 0.207 | 0.066 | 3.12 |  |  |
| `split` | hard | 0.0022 | 0.0027 | 0.0034 | 0.001 |   0 | 0.002 |  |  |  |  |  |
| `falling_p_by_pass` | standard | 0.0027 | 0.0065 | 0.0162 | 0.008 |   1 | 0.007 | 0.206 | 0.048 | 4.26 | a: yes | 3.8 |
| `low_p_psi_0.2` | hard | 0.4914 | 0.7834 | 0.8518 | 0.601 | 725 | 0.374 | 0.656 | 0.077 | 8.48 |  |  |
| `low_p_psi_0.8` | hard | 0.1416 | 0.2478 | 0.3200 | 0.875 | 737 | 0.801 | 0.152 | 0.394 | 0.38 |  |  |
<!-- end table -->

What it shows:

- **The check adds signal, by the rule.** Every standard design flags at most 0.008 of its
  surveys (`falling_p_by_pass`; none on three of the six), margins 3.8 to 6.4. On `small` it flags
  0.225 of the surveys the boundary check passes, and their occupancy is off by 0.210 against the
  rest's 0.095, a ratio of 2.21: margins 35.6 and 3.0. `rare` falls short, 0.027 of those surveys
  flagged (margin -4.7), though they are off by 8.15 times as much.
- **On the low-detection designs a move does not reliably mark a worse fit.** The rule did not
  read them. On `low_p` and at occupancy 0.8 the flagged surveys the boundary check passes are
  off by less than the rest (ratios 0.74 and 0.38); there the penalty drags estimates toward one
  half. At occupancy 0.2 the ratio is 8.48.
- **Where the model is wrong it adds nothing.** Every survey `closure` flags, 0.117 of them, the
  boundary check flags too.

Building it, a diagnostics row every later model would carry, is #107, with the questions above
for its gate. peek stays maximum likelihood either way: the check would refit with a penalty and
report the move, not report the penalised estimate.

## Multi-scale occupancy

`pk_fit_multiscale()` (#11) is for a survey with two levels of repeats, such as water samples at
a site each run as several PCR replicates. It estimates occupancy (psi), the probability that a
sample taken at a site that holds the species carries its DNA (theta), and the probability that
one replicate of such a sample shows it (p).

Decided at #11's gate (owner, 2026-11-18): the fitter is peek's own likelihood, with
`unmarked::goccu()` as its test oracle; the arguments are `site`, `sample` and `replicate`, and
the two state tables `fit$states$site` and `fit$states$sample`; the review of the model against
the two books is its own issue (#39).

### The likelihood, and what it is held to

`goccu()` of unmarked 1.5.2 sums over every on-off pattern of a site's samples, 2^samples of
them. A sample holds or lacks the DNA apart from the site's other samples, so that sum is a
product over the samples and needs no pattern. peek's likelihood is that product, kept on the
log scale, with its gradient written out: on the logit of each probability the slope is what
the data say less what the model expects. It began as `gocc_fit()` in the first-user repo's
`fish-detection/scripts/goby_occupancy.R`, read at the first-user repo `9f3efd3`.

It is held three ways in `tests/testthat/test-pk_fit_multiscale.R`:

- **A loop over sites and samples**, written from the model's definition, at ten random
  parameter vectors with covariates on all three parts and missing data, to 1e-10; and the
  gradient against a central difference, to 1e-6.
- **`goccu()` 1.5.2 at 8 samples**, on a constant fit, a fit with a site, a sample and a
  replicate covariate, and one with replicates not run and whole samples not taken: the
  log-likelihood at the estimates and at ten random parameter vectors to 1e-9 of its size, the
  coefficients to 1e-3 and the standard errors to 1e-2. Two optimisers stop at slightly
  different places; the likelihood is one function.
- **A test at 23 samples that skips** unless the installed unmarked is newer than 1.5.2, since
  1.5.2 cannot run it. unmarked's development version has the product form (read 2026-11-16);
  no release did on 2026-11-18. The test has not run, and cannot be shown red until one does.
  The mutation script names it in `expected_skips`, and it is on the list of tests no row
  turned red for that reason.

The code-check reviewers also held the likelihood and both state tables to a full enumeration
of every site state and sample pattern, and the gradient to `numDeriv` (2e-9); their reports are
in #11's archive under `planning/archive/`.

Fit time, on surveys of 39 sites and 6 replicates drawn from the `goby_like` design's values
(`data-raw/logs/multiscale_time/20261118_multiscale_time_goccu.txt`, at `445f2ec`; peek's time
is the median of 20 fits, both starts and the checks included):

| samples a site | patterns `goccu()` sums | `pk_fit_multiscale()` | `goccu()` 1.5.2 |
|---|---|---|---|
| 8 | 256 | 0.015 s | 0.4 s |
| 12 | 4,096 | 0.023 s | 1.7 s |
| 16 | 65,536 | 0.026 s | 35.8 s |
| 23 | 8,388,608 | 0.035 s | not run: it enumerates the patterns |
| 1 to 23 (`goby_like`) | 8,388,608 | 0.029 s | not run |

Where both ran, the coefficients agreed to 4.8e-4 or better and the log-likelihood to 1.4e-6.

### The designs, and the rule

The rule for a standard design (`recovery_rule_multiscale`), read on a survey's mean over its
sites and on the replicates the protocol planned: at least 35 sites; psi from 0.3 to 0.7; theta
from 0.1 to 0.9; a probability that the samples and replicates taken at a site detect the
species where it is of at least 0.93 up to psi 0.5, 0.96 up to 0.6 and 0.98 up to 0.7
(`recovery_rule_multiscale_high`, #109); at least 0.8 that a sample's replicates show DNA that
is in it; and at least half the sites with three or more samples.

#11's plan wrote it before any result, but for four parts chosen later on measurements, each by
a rule of its own written before its grid was run: the floor on site detection, 0.8 in #11's
plan, 0.96 from #68 and 0.93 from #92, read on three samples a site, a line chosen after both
lines' results had been seen ("The floor on site detection", below), so two samples until #92;
the half of the sites that need the three samples ("How much of a survey needs three
samples"); the range of occupancy at that floor, 0.3 to 0.7 until #92 and 0.3 to 0.5 since ("The
range of occupancy"); and the floor above 0.5, which since #109 reaches 0.7 again ("Above 0.5, a
floor that rises with occupancy"). The floor put `long_weak`, at 0.84, outside the rule: it is a hard case from #68
on, with every number it had as a standard design. The rest of the designs kept their place
through each change.

The logged run every table in this section is from, as its bundle records it:

<!-- table: multiscale built -->
| the logged run | value |
|---|---|
| commit | `e23e9dd` |
| date | 2026-12-02T18:26:13Z |
| surveys a design | 2000 |
| seed | 20261115 |
| R | R version 4.5.2 (2025-10-31) |
| unmarked | 1.5.2 |
| iNEXT | 3.0.2 |
| platform | aarch64-apple-darwin20 |
| os | macOS Tahoe 26.6.2 |
| cpu | Apple M4 Max |
| blas | /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib |
| lapack | /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib 3.12.1 |
<!-- end table -->

<!-- table: multiscale list -->
| design | kind | what survey it is |
|---|---|---|
| `goby_like` | standard | Samples that differ in number: 39 sites, 1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23 samples in turn, 6 replicates, psi 0.5, theta 0.75, p 0.75 |
| `balanced` | standard | A balanced survey: 40 sites, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6 |
| `theta_covariate` | standard | A covariate on theta: 60 sites, 6 samples, 3 replicates, 0.1 of replicates not run, psi 0.5, logit theta = 0.3 + 0.8 * x, x standard normal by sample, p 0.6 |
| `long_weak` | hard | Many samples, DNA in few: 60 sites, 12 samples, 3 replicates, psi 0.5, theta 0.15, p 0.6 |
| `stop_after_positive` | standard | Replicates stopped at a sample's first positive: 40 sites, 5 samples, 6 replicates planned, psi 0.5, theta 0.6, p 0.4 |
| `one_sample` | hard | One sample a site: 40 sites, 1 sample, 6 replicates, psi 0.5, theta 0.6, p 0.6 |
| `theta_high` | hard | DNA in nearly every sample: 40 sites, 5 samples, 3 replicates, psi 0.5, theta 0.97, p 0.6 |
| `low_p` | hard | Few replicates, low detection: 40 sites, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.15 |
<!-- end table -->

<!-- table: multiscale designs -->
| design | kind | quantity | truth | bias | MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `goby_like` | standard | psi | 0.500 | +0.001 | 0.002 | 0.953 | yes | 0.000 | 10 of 11 | +0.001 | 0.953 |
| `goby_like` | standard | theta | 0.750 | +0.000 | 0.001 | 0.953 | yes | 0.000 | 10 of 11 | +0.000 | 0.953 |
| `goby_like` | standard | p | 0.750 | +0.000 | 0.000 | 0.955 | yes | 0.000 | 10 of 11 | +0.000 | 0.955 |
| `balanced` | standard | psi | 0.500 | +0.003 | 0.002 | 0.960 | yes | 0.000 | 10 of 11 | +0.003 | 0.960 |
| `balanced` | standard | theta | 0.600 | +0.002 | 0.001 | 0.962 | yes | 0.000 | 10 of 11 | +0.002 | 0.962 |
| `balanced` | standard | p | 0.600 | -0.002 | 0.001 | 0.951 | yes | 0.000 | 10 of 11 | -0.002 | 0.951 |
| `theta_covariate` | standard | psi | 0.500 | -0.001 | 0.001 | 0.956 | yes | 0.000 | 11 of 12 | -0.001 | 0.956 |
| `theta_covariate` | standard | theta at x -1 | 0.378 | -0.003 | 0.001 | 0.945 | yes | 0.000 | 11 of 12 | -0.003 | 0.945 |
| `theta_covariate` | standard | theta at x 0 | 0.574 | +0.002 | 0.001 | 0.948 | yes | 0.000 | 11 of 12 | +0.002 | 0.948 |
| `theta_covariate` | standard | theta at x 1 | 0.750 | +0.003 | 0.001 | 0.953 | yes | 0.000 | 11 of 12 | +0.003 | 0.953 |
| `theta_covariate` | standard | p | 0.600 | +0.003 | 0.001 | 0.943 | yes | 0.000 | 11 of 12 | +0.003 | 0.943 |
| `long_weak` | hard | psi | 0.500 | +0.008 | 0.002 | 0.966 | yes | 0.000 | 10 of 11 | +0.008 | 0.966 |
| `long_weak` | hard | theta | 0.150 | +0.000 | 0.001 | 0.959 | yes | 0.000 | 10 of 11 | +0.000 | 0.959 |
| `long_weak` | hard | p | 0.600 | -0.001 | 0.001 | 0.959 | yes | 0.000 | 10 of 11 | -0.001 | 0.959 |
| `stop_after_positive` | standard | psi | 0.500 | +0.000 | 0.002 | 0.958 | yes | 0.000 | 10 of 11 | +0.000 | 0.958 |
| `stop_after_positive` | standard | theta | 0.600 | +0.004 | 0.001 | 0.960 | yes | 0.000 | 10 of 11 | +0.004 | 0.960 |
| `stop_after_positive` | standard | p | 0.400 | +0.003 | 0.001 | 0.949 | yes | 0.000 | 10 of 11 | +0.003 | 0.949 |
| `one_sample` | hard | psi | 0.500 | +0.043 | 0.002 | 0.156 | no | 1.000 | 10 of 11 |  |  |
| `one_sample` | hard | theta | 0.600 | -0.057 | 0.002 | 0.156 | no | 1.000 | 10 of 11 |  |  |
| `one_sample` | hard | p | 0.600 | -0.001 | 0.001 | 0.961 | yes | 1.000 | 10 of 11 |  |  |
| `one_sample` | hard | psi x theta | 0.300 | -0.000 | 0.002 | 0.000 | no | 1.000 | 10 of 11 |  |  |
| `theta_high` | hard | psi | 0.500 | +0.001 | 0.002 | 0.965 | yes | 0.316 | 10 of 11 | +0.005 | 0.965 |
| `theta_high` | hard | theta | 0.970 | -0.002 | 0.001 | 0.617 | no | 0.316 | 10 of 11 | -0.015 | 0.902 |
| `theta_high` | hard | p | 0.600 | +0.002 | 0.001 | 0.954 | yes | 0.316 | 10 of 11 | +0.009 | 0.963 |
| `low_p` | hard | psi | 0.500 | +0.039 | 0.003 | 0.954 | no | 0.224 | 10 of 11 | +0.037 | 0.978 |
| `low_p` | hard | theta | 0.600 | +0.060 | 0.005 | 0.739 | no | 0.224 | 10 of 11 | -0.024 | 0.942 |
| `low_p` | hard | p | 0.150 | +0.001 | 0.001 | 0.859 | no | 0.224 | 10 of 11 | +0.018 | 0.959 |
<!-- end table -->

The checks a fit failed, by design:

<!-- table: multiscale flags -->
| design | check | share of fits |
|---|---|---|
| `one_sample` | hessian | 0.994 |
| `one_sample` | standard_errors | 0.844 |
| `one_sample` | sites_resampled | 1.000 |
| `theta_high` | optimiser | 0.049 |
| `theta_high` | boundary: theta | 0.316 |
| `low_p` | optimiser | 0.066 |
| `low_p` | hessian | 0.001 |
| `low_p` | boundary: psi | 0.019 |
| `low_p` | boundary: theta | 0.207 |
| every design | gof | not run |
<!-- end table -->

### Inside the range

Every quantity on every standard design meets the bar. The largest bias is +0.004 (theta on
`stop_after_positive`) and the lowest coverage 0.943, and no fit on a standard design failed a
check among the ten run (eleven with the covariate).

`stop_after_positive` runs a sample's replicates only to its first positive. What is skipped
depends only on what earlier replicates showed, so the likelihood of what was run is the
model's own, and the estimates are as sound as with every replicate run: biases of +0.000,
+0.004 and +0.003, coverage 0.949 or more. Measured for this model here; for occupancy it was
measured in #18's review.

### Outside it

- **`long_weak`.** Twelve samples a site with theta 0.15 give a site detection of 0.837, under
  the rule's 0.93 (0.96 when #68 made it a hard case). It meets the bar all the same: psi +0.008, theta +0.000, p -0.001,
  coverage 0.958 or more, and no fit with a failed check. What sits near its line is its site
  state, below. Its test asserts that the estimates meet the bar and that the site state runs
  high and under 0.03, as its 1,000 live surveys measure (+0.015, Monte Carlo error 0.002),
  not that the state meets its rule.
- **`one_sample`.** With one sample a site the data hold how often a site shows a positive,
  which is psi times theta, and nothing that separates the two. The product is recovered
  (-0.000, Monte Carlo error 0.002). The split is where the search happened to stop: the
  start of zeros treats psi and theta alike and ends with the two equal, the start from the
  data ends elsewhere at the same likelihood, and a tie keeps the first. So psi reads +0.043
  and theta -0.057. `sites_resampled` fails on every fit, the Hessian check on
  0.994 and `standard_errors` on 0.844. p is told apart by the replicates and meets the bar.
- **`theta_high`.** theta is flagged at its boundary in 0.316 of fits, which then report no
  interval for it: coverage 0.617 over all fits and 0.902 among the rest, with a bias of -0.002
  and -0.015. psi and p meet the bar. The optimiser's own check fails in 0.049 of fits, all of
  them fits the boundary check also flags: the share with any failed check is the boundary's
  own.
- **`low_p`.** Three replicates at p 0.15 show a sample's DNA with probability 0.39. psi runs
  high, +0.039 over all fits and +0.037 among those with no failed check, so no check says so
  for most of them. theta is flagged at its boundary in 0.207 of fits; it reads +0.060 over all
  fits and -0.024 among the rest.

### The two unseen states

A fit carries the probability that each site holds the species (`fit$states$site`) and that
each sample taken held its DNA (`fit$states$sample`), given what the survey showed. With q the
probability that a sample's replicates are all empty when it holds the DNA: an empty sample at
a site with a positive elsewhere has `theta * q / (theta * q + 1 - theta)`; a site with no
positive has `psi * F / (psi * F + 1 - psi)`, F the product over its samples of
`theta * q + 1 - theta`; and an empty sample at such a site has the product of the two. Each
interval is a Wald interval on the state's own logit, from every coefficient.

Both are held on every design by #20's rule: bias and calibration within 0.02 and coverage at
least 0.90, over a survey's units with no positive.

<!-- table: multiscale states -->
| design | kind | state | truth | bias | MC error | coverage | calibration | its MC error | with no interval | meets the rule |
|---|---|---|---|---|---|---|---|---|---|---|
| `goby_like` | standard | site | 0.025 | +0.001 | 0.000 | 0.949 | +0.001 | 0.001 | 0.000 | yes |
| `goby_like` | standard | sample | 0.000 | +0.000 | 0.000 | 0.952 | +0.000 | 0.000 | 0.000 | yes |
| `balanced` | standard | site | 0.016 | +0.004 | 0.000 | 0.954 | +0.004 | 0.001 | 0.000 | yes |
| `balanced` | standard | sample | 0.027 | +0.002 | 0.000 | 0.953 | +0.002 | 0.000 | 0.000 | yes |
| `theta_covariate` | standard | site | 0.014 | +0.002 | 0.000 | 0.946 | +0.002 | 0.001 | 0.000 | yes |
| `theta_covariate` | standard | sample | 0.037 | +0.000 | 0.000 | 0.950 | +0.001 | 0.000 | 0.000 | yes |
| `long_weak` | hard | site | 0.140 | +0.018 | 0.002 | 0.969 | +0.017 | 0.002 | 0.000 | yes |
| `long_weak` | hard | sample | 0.005 | +0.000 | 0.000 | 0.959 | +0.000 | 0.000 | 0.000 | yes |
| `stop_after_positive` | standard | site | 0.014 | +0.003 | 0.000 | 0.951 | +0.003 | 0.001 | 0.000 | yes |
| `stop_after_positive` | standard | sample | 0.020 | +0.003 | 0.000 | 0.956 | +0.003 | 0.000 | 0.000 | yes |
| `one_sample` | hard | site | 0.287 | +0.065 | 0.001 | 0.156 | +0.065 | 0.002 | 0.844 | no |
| `one_sample` | hard | sample | 0.002 | +0.001 | 0.000 | 0.950 | +0.001 | 0.000 | 0.000 | yes |
| `theta_high` | hard | site | 0.000 | +0.000 | 0.000 | 0.649 | +0.000 | 0.000 | 0.316 | no |
| `theta_high` | hard | sample | 0.059 | -0.001 | 0.000 | 0.650 | -0.001 | 0.001 | 0.316 | no |
| `low_p` | hard | site | 0.211 | +0.068 | 0.004 | 0.762 | +0.067 | 0.005 | 0.224 | no |
| `low_p` | hard | sample | 0.209 | +0.050 | 0.003 | 0.753 | +0.050 | 0.003 | 0.218 | no |
<!-- end table -->

Every standard design meets the rule for both states, none nearer than +0.004 (the site state
of `balanced`). `long_weak`'s site state is the narrow one, as it was while the design was
standard: +0.0175 (Monte Carlo error 0.0017), with a calibration of +0.0171 (0.0021), against
0.02. #11's plan review had put it at about +0.019 and a miss at three or four seeds in ten.
It is inside the states' rule at the logged seed by about one and a half standard errors, and
occupancy's `long_weak` sits in the same place (+0.017). A run at another seed may read it
over, and since #68 that would refuse nothing: the design is outside the rule on site
detection, and a hard case is logged for what it shows.

**A state table names its parameters row by row.** An empty sample beside a positive one is
computed from theta and p only, so it keeps its interval when occupancy alone is at a
boundary; a sample at a site with no positive reads all three. `state_checked()` took one set
of parameters for a whole table until #11. On a covariate that splits the sites, 99 empty
samples beside a positive kept their interval and 236 at sites with no positive lost it (one
survey, in the tests).

### Goodness of fit

The statistic counts the samples with 0, 1, ... k positive replicates against what the fitted
values expect, grouped by the replicates run. It is held to a version that writes out every
pattern of a sample's replicates. How often it rejects at 0.05:

<!-- table: multiscale gof -->
| scenario | surveys | the check ran on | simulated surveys each | rejected at 0.05 | median p |
|---|---|---|---|---|---|
| model holds: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.4 | 200 | 200 | 99 | 0.045 | 0.47 |
| p differs among samples: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.9, 0.2 | 200 | 200 | 99 | 1.000 | 0.01 |
| theta differs among sites: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.9, 0.2, p 0.4 | 200 | 200 | 99 | 0.020 | 0.51 |
| model holds, replicates stopped at a sample's first positive: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.4 | 200 |   0 | 99 | not run |  |
<!-- end table -->

- **It sees replicates of a sample that agree more than one p allows**, as when samples differ
  in how much DNA they hold: every such survey rejected.
- **It does not see theta that differs among sites**, and that is algebra, not power: with
  equal samples and replicates the fitted number of samples with a positive equals the
  observed number at the maximum, so the zero class adds nothing and what is left compares
  counts of positive replicates among positive samples with one p. It rejects such surveys at
  the rate it rejects sound ones. Found in #11's plan review; #39 reads the choice of
  statistic against the two books.
- **It is not run on a survey whose replicates stop at a positive.** A simulated survey keeps
  the data's replicates not run, not the rule that left them out, so it shows counts the data
  could not have: before the check said so it rejected every such survey, 200 of 200 in #11's
  logged runs of 2026-11-18 and 2026-11-20. `gof_skip.pk_multiscale()` reads the pattern (no
  sample had a replicate run after its first positive, and some sample had one left), and the
  row is then not run and says why, as #21 did for occupancy; the table's last row is the
  check running on none of 200. The fit under that rule is sound (above). The pattern is not
  the protocol: a survey that planned fewer replicates of some samples and has few positives
  can show it too. How often was measured for occupancy (above) and not for this model, and
  what the check could do under a named rule is #38.
- **A rule that stops after a batch is not read, and the check rejected every sound survey
  measured under one.** On
  the scenario where the model holds, with replicates 4 to 6 not run in a sample whose first
  three showed a positive, the pattern showed in none of 20 surveys and the check rejected 20
  of 20 (`tests/testthat/test-recovery-multiscale-hard.R`, seed 61, 39 simulated surveys each;
  round 9's reviewer had 40 of 40). A positive sample there has replicates run after its
  first positive, which is what the pattern rules out. `?pk_diag_gof`, `?pk_fit_multiscale`
  and the article say so; #38 holds it.
- **A count the fit expects almost never is not guarded.** One sample in a class expecting
  0.008 adds over 100 to the statistic. The simulated surveys are drawn from the same fitted
  values, so the test's size holds (0.045); its power is what the table measures.

At the size the tests run it (40 surveys, 39 simulated surveys each) the counts were 0, 40 and
2 of 40, and the check ran on none of the 40 whose replicates stop.

### The two starts

The fit runs from every coefficient at zero and from a crude estimate from the data, and
keeps the first unless the second's log-likelihood is more than 0.001 higher, as occupancy
does. How often the kept fit came from the data:

<!-- table: multiscale starts -->
| design | surveys | kept from the data's start |
|---|---|---|
| `goby_like` | 2000 | 0.000 |
| `balanced` | 2000 | 0.000 |
| `theta_covariate` | 2000 | 0.000 |
| `stop_after_positive` | 2000 | 0.000 |
<!-- end table -->

On the designs the second start never ends anywhere else: 0 of 2,000 on every standard design,
0 of 400 `theta_high` surveys and 0 of 150 on each of five weak or unscaled designs tried by
hand for #11. It is kept because the gate chose it, and because of what follows.

**It matters where theta is near 1.** One of the two searches can end with theta at 1, short
of where the other ends, and it can be either. `data-raw/multiscale_starts.R` (#89) counts how
often, on the 24 settings of a scan first made by hand for #68's first review: 80 sites, 4
samples and 3 replicates; theta 0.9, 0.99, 0.997 and 1; psi 0.5 and 0.95; p 0.2, 0.5 and 0.9;
25 surveys each from one seed, both searches of every survey held to the fit's own
(`data-raw/logs/multiscale_starts/20261127_i92_*`). Of the 600 surveys, the data's start ended
more than 0.001 ahead, and was kept, in 53, 16 of them fits with no failed check; the start of
zeros was more than 0.001 ahead in 72. The optimiser's code does not mark the search that
stopped short: from zero it was 0 in 49 of the 53 surveys where the data's start was ahead.
(The scan by hand, unseeded, read 46, 11 and 86.) A survey of this kind is a test: there the
search from zero stops at a theta of 1 without converging, 6.2 lower in log-likelihood than the
search from the data ends, at 0.98, with no check failed. `theta_high`, at 0.97 with 40 sites
and 5 samples, is not such a design.

**It used to matter on an uncentred polynomial, and no longer does (#40).** With
`psi ~ x + I(x^2)` and x drawn around 30, the search on the design as written stopped short of
the top from either start, at a different place from each. Of 120 surveys the data's start
ended more than 0.001 ahead in 21 and the start of zeros in 25, by up to 0.24 and 0.35 in
log-likelihood, and the kept fit failed the Hessian check, with a standard error it could not
compute, in all 120. An earlier draft of this paragraph, and #40 as first filed, said these
fits passed every check. That was assumed, not measured; #11's fourth review round ran the
checks and found it false.

The fit now searches each design of two or more columns on an orthogonal form of its columns
(`design_search()`, in `R/utils.R` since #85): Q of the design's QR decomposition over its
rows with data, scaled so that each column has a mean square of 1. The coefficients and their
covariance are carried back to the design as written, so `fit$coefficients`, `fit$vcov`,
`predict()` and the states are of the formula the reader wrote. The scale is not 1 because
the Hessian check's limit is an absolute 1e-6: on this form an intercept is the column of ones
it was, and the Hessian a fit keeps, the search's, has its eigenvalues on the scale they have
for a fit with no covariate. Measured on the same 120 surveys (2026-11-25, #68's archive,
`findings.md`, "Phase 2"):

- the fit of `x + I(x^2)` is never more than 8.8e-9 short of the log-likelihood a search on
  `poly(x, 2)`'s own columns reaches, and is above it by up to 3.6e-7, over all 120; the
  gate's rule asked for 1e-6 wherever `poly`'s fit fails no check, which is 101 of them;
- the two starts end within 1e-6 of each other in all 120, and in all 900 surveys of #11's
  six weak or unscaled settings they end within 0.001;
- 19 fits fail a check, the same 19 as with `poly(x, 2)`, none of them on the Hessian, a
  standard error or the optimiser;
- `predict()` from the two formulas agrees to 2.5e-8 in the estimate and 3.7e-8 in a bound of
  its interval, where `poly`'s fit fails no check.

A design of one column is searched as written, so a fit with no covariate is the fit it was,
to the last bit. The logged run shows it: seven of the eight designs have no covariate and
came back identical in every number, and `theta_covariate` moved by at most 1.3e-8.

Four kinds of formula are still searched as written, and `?pk_fit_multiscale` names them: an
intercept alone; one column with no intercept, where the covariate's units do matter; columns
that repeat one another; and a covariate whose spread is a tiny share of its distance from
zero, beside its square, which are one column to `qr()`'s tolerance of 1e-7 (x around 10,000
with a standard deviation of 1 is such; around 3,000 it is not). The last two fail the Hessian
check.

Occupancy searches on the same form since #85 ("Occupancy", "The search on each design's
form").

### The floor on site detection

The rule's floor on site detection was 0.8 when #11's plan wrote it. No standard design sat
there, and `data-raw/multiscale_samples.R` then measured surveys that did, 10,000 each, with 3
replicates, psi 0.5 and p 0.6 (#43; `data-raw/logs/multiscale_samples/20261120_04_*`). Four
sat at 0.808: two samples a site with theta 0.6 at 35, 40 and 60 sites, and five samples with
theta 0.3 at 40 sites. **None met what a standard design is held to.** The bias of psi was
+0.0354, +0.0318, +0.0203 and +0.0199 (Monte Carlo error 0.0015, 0.0014, 0.0011 and 0.0012),
and the site state's +0.069, +0.060, +0.040 and +0.041 against its rule's 0.02. Three samples
a site with theta 0.6 at 40 sites, a site detection of 0.916, met it by 1.4 errors. So the
floor was below where the bar holds, which is #49.

**The rule that chooses the floor** was written at #68's gate before its grid was run, and
is code (`recovery_floor_multiscale`, `recovery_floor_choose()` in `R/recovery-multiscale.R`).
The grid: a site detection of 0.84, 0.87, 0.90, 0.93 and 0.96 at 35, 40 and 60 sites, with one
number of samples at every site and theta solved for each. The floor is the lowest value at
which every kind at it and at every larger value meets what a standard design is held to with
a margin of at least 2 Monte Carlo errors, at every number of sites; where no value qualifies,
0.96. The margin is of the number nearest its line among all the verdict reads: the bias and
the coverage of psi, theta and p, and the bias, calibration and coverage of both states. Until
#68 it left coverage out: no verdict then measured needed one, each kind that missed having a
bias or a calibration outside its line.

The grid was measured on 2026-11-25 with two samples a site and with three
(`data-raw/logs/multiscale_samples/20261125_i68_*`), and again on 2026-11-27 for #92, every
number the same (`20261127_i92_*`). "yes" is inside, with a margin of 2 or more:

| site detection | 3 samples: 35, 40, 60 sites | 2 samples: 35, 40, 60 sites |
|---|---|---|
| 0.84 | no (-16.1), no (-14.5), no (-2.9) | no (-19.5), no (-17.7), no (-9.4) |
| 0.87 | no (-11.8), no (-9.5), meets, narrowly (+0.7) | no (-15.5), no (-14.1), no (-4.4) |
| 0.90 | no (-6.6), no (-2.6), yes (+7.2) | no (-10.8), no (-9.4), yes (+2.1) |
| 0.93 | yes (+3.3), yes (+5.9), yes (+16.7) | no (-4.1), no (-0.8), yes (+10.2) |
| 0.96 | yes (+17.3), yes (+18.6), yes (+24.2) | no (-3.0), meets, narrowly (+0.8), yes (+13.1) |

- **Read on three samples a site the rule gives 0.93, and that is the floor (#92).** Every
  kind from 0.93 up is inside by 3.3 errors or more; at 0.90 a survey of 35 or 40 sites misses.
  The rule reads one line, and which line was chosen at #92's gate after both had been seen,
  so that choice was made on results. What keeps it honest is the rule below, written before
  its run, which says how much of a survey must have the three samples.
- **Read on two samples a site no value qualifies**, and from #68 to #92 the floor was that
  reading's fallback, 0.96. Up to 0.93 a survey of 35 or 40 sites misses on the site state, as
  at 0.808: its bias or calibration is 0.020 to 0.055. At 0.96 the bias is inside with room,
  and what misses is coverage. Two samples reach 0.96 only with theta at 0.855, and theta is
  then estimated at its boundary in some fits, which report no interval: 7.0% of fits of 35
  sites and 5.9% of 40 fail a check, theta's coverage is 0.896 and 0.904, and the sample
  state's 0.891 and 0.902, against 0.90. So the floor of 0.96 admitted a survey measured to
  miss (35 sites, two samples) and turned away one measured to meet with room (three samples
  at 0.93). A site with two samples now counts towards the floor on site detection, a mean over
  every site, and not towards the share of sites the rule asks to have three.
- **What the floor costs.** `long_weak` (12 samples, theta 0.15, a site detection of 0.837)
  meets the bar and is outside the rule. One number cannot say that many samples of low theta
  do better than two or three of high theta at the same site detection: a probe at 2,000
  surveys had 12 samples a site at 35 sites meeting at 0.90, narrowly, and at 0.93.

### How much of a survey needs three samples

The rule asks for at least half the sites with three or more samples. Whether "half" may stand
was decided by a rule written at #92's gate before its run (#88; `recovery_form_multiscale`,
`recovery_form_cells()` and `recovery_form_choose()`): it stands only if every weakest survey
the wording admits is inside by 2 errors, and any cell outside makes it "every site". The
weakest such surveys have three samples at half the sites, rounded up (18 of 35, 20 of 40,
30 of 60), and fewer at the rest, with theta solved so that the mean site detection over all
the sites is 0.93 or 0.96: two samples at the rest with p 0.6, and one with p 0.9. With one
sample at the rest, 0.93 at p 0.6, and 0.96 at any p, need a theta above the rule's 0.9, so the
wording does not admit those surveys and they are not measured. Measured on 2026-11-27,
10,000 surveys each, psi 0.5:

| at the rest | site detection | 35 sites | 40 sites | 60 sites |
|---|---|---|---|---|
| 2 samples, p 0.6 | 0.93 | yes (+5.2) | yes (+7.4) | yes (+20.8) |
| 2 samples, p 0.6 | 0.96 | yes (+16.6) | yes (+19.9) | yes (+23.4) |
| 1 sample, p 0.9 | 0.93 | yes (+19.3) | yes (+22.4) | yes (+24.1) |

Every cell is inside, so the wording stays "half". The nearest is three samples at 18 of 35
sites and two at the rest, at 0.93, theta 0.719, where the site state's calibration is
5.2 errors from its line.

### The range of occupancy

Every design has psi 0.5, and until #92 the rule claimed 0.3 to 0.7. Its range at the floor is
chosen by a rule written at #92's gate before its run (#86; `recovery_psi_range_multiscale`,
`recovery_psi_range_choose()`): occupancy 0.3, 0.4, 0.5, 0.6 and 0.7, with three and with five
samples at every site, at the floor's site detection, 0.93, at 35, 40 and 60 sites; each end of
the range is the farthest value from 0.5 at which every cell at it, and at every value between
it and 0.5, is inside by 2 errors. Where 0.4 or 0.6 misses, that end stays at 0.5. Measured on
2026-11-27, 10,000 surveys each, p 0.6:

| psi | 3 samples: 35, 40, 60 sites | 5 samples: 35, 40, 60 sites |
|---|---|---|
| 0.3 | yes (+10.9), yes (+14.4), yes (+21.3) | yes (+15.3), yes (+17.5), yes (+23.8) |
| 0.4 | yes (+9.2), yes (+11.8), yes (+22.9) | yes (+11.7), yes (+14.9), yes (+22.8) |
| 0.5 | yes (+3.3), yes (+5.9), yes (+16.7) | yes (+5.7), yes (+7.8), yes (+17.7) |
| 0.6 | no (-4.5), no (-0.7), yes (+7.5) | no (-3.1), yes (+3.1), yes (+11.8) |
| 0.7 | no (-11.6), no (-8.6), no (-0.3) | no (-12.0), no (-6.9), yes (+3.1) |

- **So at the floor of 0.93 the rule's occupancy runs from 0.3 to 0.5** (above 0.5 it asks for
  more detection since #109, below). The low end is the grid's own. The high end at the floor
  stays at 0.5: at 0.6 three cells miss, each on the site state's bias, +0.024 (35 sites, three
  samples), +0.021 (40, three) and +0.022 (35, five) against its line of 0.02. The site state at
  a site with no positive is the probability it holds the species all the same, which grows with
  occupancy, and so does its bias. Every miss at 0.7 is on the site state too.
- **Not taken at #92:** the range the plan expected, 0.3 to 0.7; and a floor on site detection
  that rises with occupancy (#86's second option), a second form to measure, at twice the kinds.
  #109 measured that form (below).

### Above 0.5, a floor that rises with occupancy

At #109's gate (owner, 2026-12-02) the form was chosen before any run: a floor on site detection
that rises with occupancy, over a range that widens with the number of sites. The misses at 0.6
are on the site state's bias at sites with no positive, which a higher detection shrinks. The
grid: occupancy 0.6 and 0.7, at site detections of 0.93 (the range's own kinds), 0.96 and 0.98,
with three and with five samples at every site, at 35, 40 and 60 sites, theta solved for each.
The rule, written before the run (`recovery_psi_floor_multiscale`, `recovery_psi_floor_choose()`):
for each occupancy in order, its floor is the lowest detection at which every cell at it and at
every higher detection is inside by 2 Monte Carlo errors, never below a lower occupancy's floor;
the range climbs while each occupancy has one. A survey between grid values takes the floor of the
next value up (0.55 reads 0.6's), and one above 0.7 is outside (`recovery_in_rule_multiscale()`,
the one reader of the rule since #109). Measured on 2026-12-02, 10,000 surveys each, p 0.6
(`data-raw/logs/multiscale_samples/20261202_i109_*`; the cells at 0.93 are the range's, as above):

| psi, detection | 3 samples: 35, 40, 60 sites | 5 samples: 35, 40, 60 sites |
|---|---|---|
| 0.6, 0.93 | no (-4.5), no (-0.7), yes (+7.5) | no (-3.1), yes (+3.1), yes (+11.8) |
| 0.6, 0.96 | yes (+7.0), yes (+10.0), yes (+19.0) | yes (+10.8), yes (+11.9), yes (+21.7) |
| 0.6, 0.98 | yes (+20.6), yes (+22.6), yes (+22.9) | yes (+19.7), yes (+23.5), yes (+23.9) |
| 0.7, 0.93 | no (-11.6), no (-8.6), no (-0.3) | no (-12.0), no (-6.9), yes (+3.1) |
| 0.7, 0.96 | no (-2.1), meets, narrowly (+1.5), yes (+8.7) | no (-0.6), yes (+2.5), yes (+12.5) |
| 0.7, 0.98 | yes (+9.7), yes (+13.5), yes (+21.3) | yes (+11.8), yes (+15.0), yes (+22.9) |

- **So the floor is 0.96 at occupancy 0.6 and 0.98 at 0.7, and the rule's occupancy runs to
  0.7.** Every cell at and above each floor is inside by 7.0 errors or more. At 0.7 and 0.96 three
  cells are outside, each with 35 or 40 sites, on the site state as at 0.93.
- **The expectation it was set to.** `recovery_rule_multiscale_high` was set before the run to
  what a probe of 1,000 surveys a kind read (#109's archive, `findings.md`): the same answer. The
  samples script stops, writing no bundle, where its answer is not the package's.
- **Not taken:** a range that widens with the number of sites. At 0.93, 60 sites hold the bar at
  0.6 with three and five samples, and at 0.7 with five; that form would keep 0.93 for larger
  surveys, where this one asks every survey above 0.5 for more detection.

### Sites that share water

The fit multiplies its likelihood over sites. `data-raw/multiscale_shared.R` (#50, #90) measures
what that costs where sites come in pairs on one stream: 40 pairs, an upper and a lower site,
with 3 replicates, psi 0.5 and p 0.6, 10,000 surveys a kind through the recovery harness
(`data-raw/logs/multiscale_shared/20261127_i92_*`, bundled as
`inst/vignette-data/shared_multiscale.rds`). It does so on three designs, each inside the rule:
`balanced`, the balanced design's 5 samples a site and theta 0.6 (#50); and two named at #92's
gate before their run, near the rule's edges (#90): `fewer`, 3 samples a site and theta 0.65, a
site detection of 0.940, and `rarer`, 9 samples a site and theta 0.3, 0.949. Each design's kind
with no dependence is its control, and the script stops unless every control meets the bar:
they do, by 22.4, 21.7 and 23.8 errors. A control cannot see a fault in the dependence itself,
so the script also stops unless each kind's surveys were drawn as it names: the correlation
between a pair's states, and the share of samples that held DNA at each of the six classes of
site the draw tells apart (an upper site with the species and without; a lower site by its own
state and the upper's).

**States that go together.** The lower site takes the upper's state with a probability, the
correlation between the two.

| design | correlation | psi, mean | coverage of psi | spread of the estimates | mean reported standard error |
|---|---|---|---|---|---|
| `balanced` | 0 | 0.501 | 0.953 | 0.0570 | 0.0567 |
| `balanced` | 0.25 | 0.502 | 0.928 | 0.0636 | 0.0566 |
| `balanced` | 0.5 | 0.500 | 0.899 | 0.0694 | 0.0565 |
| `balanced` | 0.75 | 0.503 | 0.870 | 0.0750 | 0.0564 |
| `balanced` | 1 | 0.502 | 0.851 | 0.0794 | 0.0563 |
| `fewer` | 0 | 0.503 | 0.956 | 0.0612 | 0.0611 |
| `fewer` | 0.25 | 0.504 | 0.931 | 0.0674 | 0.0611 |
| `fewer` | 0.5 | 0.502 | 0.905 | 0.0729 | 0.0609 |
| `fewer` | 0.75 | 0.503 | 0.882 | 0.0780 | 0.0609 |
| `fewer` | 1 | 0.503 | 0.865 | 0.0821 | 0.0608 |
| `rarer` | 0 | 0.500 | 0.953 | 0.0596 | 0.0595 |
| `rarer` | 0.25 | 0.502 | 0.930 | 0.0662 | 0.0595 |
| `rarer` | 0.5 | 0.501 | 0.904 | 0.0716 | 0.0593 |
| `rarer` | 0.75 | 0.501 | 0.877 | 0.0776 | 0.0592 |
| `rarer` | 1 | 0.501 | 0.853 | 0.0817 | 0.0592 |

On every design the estimates do not move. The interval is too narrow, since the standard error
is that of 80 independent sites whatever the pairs do: at a correlation of 1 the estimates spread
1.41, 1.35 and 1.38 times it, near the square root of 2. Coverage is under the bar from a
correlation of 0.75 on, on all three; at 0.5 `balanced` is under it by 0.3 Monte Carlo errors,
and `fewer` and `rarer` over it by 1.6 and 1.4, so at 0.5 each verdict is narrow. Theta, p and
both states stay inside their lines.

**DNA carried downstream.** The states are independent, and a sample at a lower site also
holds DNA from an upper site that holds the species, with a probability that is a share of
theta. Each estimate is held against where the species is, not where its DNA is: psi against
the share of sites that hold it, and theta against what a site's own DNA gives (0.6, 0.65 and
0.3), though with DNA carried in more samples than that hold it at a site with the species.

| design | share of theta carried | psi, mean (0.5) | coverage of psi | theta, mean | sites with a positive that did not hold the species |
|---|---|---|---|---|---|
| `balanced` | 0.25 | 0.573 | 0.748 | 0.572 | 0.118 |
| `balanced` | 0.5 | 0.607 | 0.543 | 0.582 | 0.169 |
| `balanced` | 1 | 0.623 | 0.427 | 0.651 | 0.199 |
| `fewer` | 0.25 | 0.565 | 0.832 | 0.628 | 0.094 |
| `fewer` | 0.5 | 0.601 | 0.648 | 0.636 | 0.149 |
| `fewer` | 1 | 0.622 | 0.481 | 0.702 | 0.198 |
| `rarer` | 0.25 | 0.572 | 0.778 | 0.291 | 0.113 |
| `rarer` | 0.5 | 0.604 | 0.590 | 0.302 | 0.163 |
| `rarer` | 1 | 0.617 | 0.484 | 0.346 | 0.198 |

Occupancy runs high on every design, by about as much on each.

**No fit in either set failed a check**: 0 of 240,000. Nothing in a fit says its sites were
paired. The gate's outcome for #50 was this measurement and the article's section, with no
hard case and no row of the sample check; #90 added the two designs and changed nothing under
`R/`.

### What this does not show for multi-scale occupancy

- **Occupancy above 0.7, and the floors between grid values.** Above 0.5 the rule's floor on
  site detection rises with occupancy, measured at 0.6 and 0.7 only ("Above 0.5", above); a survey
  between them takes the higher value's floor, which no run measured at that occupancy, and
  nothing above 0.7 is measured. The floor above 0.5 asks every size of survey for more
  detection, where 60 sites hold the bar at 0.6 at the lower floor. Every design is at 0.5.
- **The other corners of the rule.** No design is near the high end of theta or the floor on
  sample detection. The floor on site detection is measured ("The floor on site detection",
  above) with two and with three samples a site, and the weakest surveys "half the sites with
  three or more samples" admits are measured with two and with one at the rest
  ("How much of a survey needs three samples"), at psi 0.5 alone.
- **Sites with one sample beside sites with three.** The samples measurement
  (`data-raw/multiscale_samples.R`) has three samples at 12 of 40 sites, and at 30 of 100, and
  one at the rest. Both are outside the rule on site detection (0.668 with theta 0.6, 0.385
  with theta 0.3) and on the share of sites with three or more samples (0.3).
  With theta 0.6 the bias of psi is +0.028 at 40 sites, which misses the bar, and +0.008 at
  100, which meets it with both states; 305 and 5 of the 10,000 fits fail a check. With theta
  0.3 it is +0.118 and +0.070, and 2,974 and 1,220 fail one.
- **A first measurement, kept.** `20261120_multiscale_samples_occupancy.txt` and `_02_` are the
  script before it ran on the harness: its own tally of occupancy alone, 2,000 surveys for the
  kinds with theta 0.3. It put five samples a site with theta 0.3 inside the bar (+0.014,
  Monte Carlo error 0.0027), and this file said for an hour and a half that the miss came with two
  samples a site and not with the site detection. At 10,000 surveys, with the states held, it
  comes with both. Review round 6 found it.
- **A stuck fitted value for theta or p**, and **a replicate covariate held to the bar.** The
  tests have surveys of each; no recovery design does.
- **A species that arrives or leaves between samples, and a positive from contamination.**
  Neither is simulated. Sites that are not independent are measured ("Sites that share
  water", above), for pairs and for DNA carried downstream, and no further.

## Removal

`pk_fit_removal()` (#12) is for catches on repeated passes through a closed site, such as
electrofishing passes between stop nets. It estimates the capture probability of one pass (p),
shared by every site and pass, and the abundance at each site (N).

Decided at #12's gate (owner, 2026-11-21, decisions 7 to 15 in the issue): abundance at each
site with one p across sites; every fit counts; FSA as an oracle; abundance's rows in
`fit$estimates`, a site with no catch at 0 with no interval; the rule's catch floor from the
papers. Decided by question during the build, each after a measurement: the likelihood of the
catches given each site's total (the plan's N at each site as a parameter beside p measured p
0.447 where the truth is 0.4, the incidental-parameter problem); N's interval on log(N − T)
widened to whole fish (without it, 0.33 coverage at `four_pass`, since it could never hold
N = T); and Chao's (1987, eq. 12) spread on that log scale (the first-order step put the upper
end at 4,260 where 30 sites caught 40, 4, 0). The review against the two books is its own
issue, as #39 is for multi-scale occupancy.

### The likelihood, and what it is held to

The catches of a site given its total catch T are multinomial over the passes, with
probabilities p q^(j − 1) / (1 − q^K), q = 1 − p. That is the part of the multinomial removal
model across sites (Royle 2004; Dorazio et al. 2005) that carries p; abundance is then
T / (1 − q^K). The model is an exponential family in log q, so its fitted mean pass of capture is
the observed one, and p has a maximum inside (0, 1) only where the observed mean pass is below
the middle pass, (K + 1) / 2: the `catch_declines` check reads exactly that. With one parameter
the search is `stats::optimize()` over logit(p) in [−20, 20], so there are no two starts and
no starts table: BFGS from zero with a numerical gradient ran to p near 0 on 10 of 1,000 surveys
of the floor design. `optimize()` returns no convergence code, so the fit's `optimiser` row is
not run and says so (#95); until #95 the fit wrote a code of 0 and the row passed on every fit
without reading anything. The Hessian and standard-error rows read the fit as for any model.

It is held three ways in `tests/testthat/test-pk_fit_removal.R`:

- **By hand:** the log-likelihood at the estimate equals `dmultinom()` summed over sites, to
  1e-10, and is higher a step either side; abundance, its standard error and Chao's interval
  are written out again from their formulas.
- **`FSA::removal()` 0.10.1 on one site:** the fit equals its `Seber2` (two passes) and `Seber3`
  (three) to 1e-6, N and p both. Zippin's differs by definition, the full likelihood with N a
  whole number: 85 where ours is 86.29 on (45, 22, 10); Moran's, the same likelihood with N
  continuous, 84.66; Carle and Strub's, weighed by a prior, 84.
- **`unmarked::multinomPois()` 1.5.2 across sites:** p, its standard error on the logit scale,
  and the mean abundance against its lambda, each to 1e-5 or better, at three and four passes.
  In the Poisson model the catches given each site's total are the same multinomial, so its p
  is ours by construction.

The code-check rounds (#12's archive) held every expression the fish missed,
T q^K / (1 − q^K), reaches to a 300-bit reference over p from plogis(−20) to plogis(20), 2 to
20 passes and catches of 0 to 2e9: all sound where p is between 0.01 and 0.99, the range in
which an abundance interval reaches a user. Outside it the boundary check flags p and every
abundance loses its interval.

### The designs, and the rule

The rule for a standard design (`recovery_rule_removal`), written before any result: at least
30 sites; an expected catch a site of at least 30 fish, N (1 − (1 − p)^K) averaged over sites;
3 or 4 passes; and one p, from 0.4 to 0.7, for every pass. The catch floor is Riley and Fausch's
(1992) as Hedger et al. (2013, accepted manuscript lines 94–96) restate it: at least 30
individuals caught before a multi-pass removal estimate. The original was not read. No paper
read sets a number of sites; 30 is ours. The floor design moved from the gate's N 20 to N 40
with it, before any fit.

The logged run every table in this section is from, as its bundle records it:

<!-- table: removal built -->
| the logged run | value |
|---|---|
| commit | `e23e9dd` |
| date | 2026-12-02T17:03:38Z |
| surveys a design | 2000 |
| seed | 20261115 |
| R | R version 4.5.2 (2025-10-31) |
| unmarked | 1.5.2 |
| iNEXT | 3.0.2 |
| platform | aarch64-apple-darwin20 |
| os | macOS Tahoe 26.6.2 |
| cpu | Apple M4 Max |
| blas | /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib |
| lapack | /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib 3.12.1 |
<!-- end table -->

<!-- table: removal list -->
| design | kind | what survey it is |
|---|---|---|
| `floor` | standard | At the rule's floor: 30 sites, 3 passes, N 40 at each site, p 0.4 |
| `four_pass` | standard | Four passes, high capture: 30 sites, 4 passes, N 50 at each site, p 0.7 |
| `varied_n` | standard | Abundance that differs by site: 40 sites, 3 passes, N drawn from a Poisson of mean 40 at each site, p 0.55 |
| `two_pass_low_p` | hard | Two passes, low capture, few fish: 30 sites, 2 passes, N 10 at each site, p 0.2 |
| `falling_p` | hard | Capture that falls by pass: 30 sites, 3 passes, N 40 at each site, p 0.60, 0.45, 0.30 by pass |
| `p_differs` | hard | Capture that differs among sites: 30 sites, 3 passes, N 40 at each site, p 0.7, 0.3 at half the sites each |
<!-- end table -->

### Inside the range, and outside it

<!-- table: removal designs -->
| design | kind | quantity | truth | bias | MC error | bias / truth | its MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `floor` | standard | p | 0.400 | +0.001 | 0.001 |  |  | 0.953 | yes | 0.000 | 5 of 8 | +0.001 | 0.953 |
| `floor` | standard | N | 40.000 | +0.058 | 0.035 | +0.001 | 0.001 | 0.966 | yes | 0.000 | 5 of 8 | +0.058 | 0.966 |
| `four_pass` | standard | p | 0.700 | +0.000 | 0.000 |  |  | 0.946 | yes | 0.000 | 5 of 8 | +0.000 | 0.946 |
| `four_pass` | standard | N | 50.000 | +0.003 | 0.003 | +0.000 | 0.000 | 1.000 | yes | 0.000 | 5 of 8 | +0.003 | 1.000 |
| `varied_n` | standard | p | 0.550 | -0.000 | 0.000 |  |  | 0.957 | yes | 0.000 | 5 of 8 | -0.000 | 0.957 |
| `varied_n` | standard | N | 39.984 | +0.021 | 0.012 | +0.001 | 0.000 | 0.973 | yes | 0.000 | 5 of 8 | +0.021 | 0.973 |
| `two_pass_low_p` | hard | p | 0.200 | -0.001 | 0.003 |  |  | 0.798 | no | 0.130 | 5 of 8 | +0.029 | 0.917 |
| `two_pass_low_p` | hard | N | 10.000 | +94729404.122 | 6049249.057 | +9472940.412 | 604924.906 | 0.843 | no | 0.130 | 5 of 8 | +4.474 | 0.968 |
| `falling_p` | hard | p | 0.450 | +0.230 | 0.000 |  |  | 0.000 | no | 0.000 | 5 of 8 | +0.230 | 0.000 |
| `falling_p` | hard | N | 40.000 | -5.021 | 0.011 | -0.126 | 0.000 | 0.586 | no | 0.000 | 5 of 8 | -5.021 | 0.586 |
| `p_differs` | hard | p | 0.500 | +0.052 | 0.000 |  |  | 0.278 | no | 0.000 | 5 of 8 | +0.052 | 0.278 |
| `p_differs` | hard | N (p 0.7) | 40.000 | +2.800 | 0.014 | +0.070 | 0.000 | 0.664 | no | 0.000 | 5 of 8 | +2.800 | 0.664 |
| `p_differs` | hard | N (p 0.3) | 40.000 | -11.117 | 0.022 | -0.278 | 0.001 | 0.125 | no | 0.000 | 5 of 8 | -11.117 | 0.125 |
<!-- end table -->

For abundance, `truth` is the mean of the sites' truths and `coverage` the share of sites,
pooled over surveys; the bar is the bias over the truth, 0.05 (decision 4), and its Monte Carlo
error is taken over surveys, since a survey's sites share its fit. Every standard verdict is at
least 9 Monte Carlo errors inside its line: the nearest is `four_pass`'s coverage of p, 0.946,
9.1 standard errors above 0.90. Abundance's coverage runs above 95% (0.966, 1.000, 0.973),
since its interval is widened to whole fish: at `four_pass`, where about one fish in 125 is
missed, it holds the truth at nearly every site.

- **`two_pass_low_p`:** the catch summed over the sites did not fall in 0.130 of surveys. Those
  fits put p at its lower edge and abundance without bound (the mean over all fits, near 1e8,
  is theirs); each is flagged by `catch_declines`, `boundary: p` and `hessian`, and has no
  interval. Among the rest, abundance runs high, averaging 14.5 fish where the truth is 10,
  and p's interval holds the truth in 0.917 of them.
- **`falling_p`:** p of 0.6, 0.45 and 0.3 on the passes in turn. The fit reads p as 0.680, above
  even the first pass's, and abundance 12.6% low, 34.98 where the truth is 40, with intervals
  holding the truth at 0.586 of sites. None of the five checks the recovery fits run flags it;
  goodness of fit, not run there, seldom does: `gof` fails 0.115 of such surveys and `gof_sites`
  0.070, against 0.045 and 0.035 where the model holds (below). Peterson et al. (2004, p. 462) report
  capture efficiency 1.71 times lower with each successive pass in streams with marked fish,
  and removal estimates that ran low.
- **`p_differs`** (#96): half the sites at p 0.7 and half at 0.3, the goodness-of-fit scenario's
  facts, with abundance held to its truth in each half apart. Where p is 0.3 abundance averages
  28.88 fish where the truth is 40, 27.8% low, and the interval holds the truth at 0.125 of
  sites; where it is 0.7, 42.80, 7.0% high, held at 0.664. p reads 0.552 against the mean of the
  two, 0.5, which no site has. No check the recovery fits run flags any fit; of the two
  goodness-of-fit rows, not run there, `gof` fails 0.180 of such surveys and `gof_sites` every
  one (below). The rule written at #96's gate before the
  run (`recovery_verdict_p_differs()` in `R/recovery-removal.R`) asks whether either half's
  abundance misses the bar a count is held to on a standard design: every one of its four
  numbers misses, the nearest, coverage where p is 0.7, by 22 Monte Carlo errors (coverage's
  taken as the bound sqrt(c (1 − c) / surveys)) and the farthest, bias where p is 0.3, by 409. So
  a goodness-of-fit statistic that keeps the sites apart was worth having (#105): since #109
  it is `gof_sites`.

<!-- table: removal flags -->
| design | check | share of fits |
|---|---|---|
| `two_pass_low_p` | hessian | 0.130 |
| `two_pass_low_p` | standard_errors | 0.011 |
| `two_pass_low_p` | boundary: p | 0.130 |
| `two_pass_low_p` | catch_declines | 0.130 |
| every design | gof | not run |
| every design | gof_sites | not run |
| every design | optimiser | not run |
<!-- end table -->

### Goodness of fit

A fit has two rows, both read on the same simulated surveys (#109). `gof` is a chi-square of the
catch on each pass, summed over the sites, against the fitted expectation. It has one degree of
freedom at three passes, and none at two, where the model matches the summed catch exactly
wherever the catch fell: that row is not run there, and says so. `gof_sites` is the same
chi-square taken site by site, each site's catch shared among its passes as the fit expects,
and summed; the fit does not match each site's catch, so it runs at two passes too. Neither is
run where the catch did not fall, at any number of passes, since the fit then has no abundance
to simulate from; until #98 a two-pass fit was given the two-pass reason whatever its catch
did, and the fit of a catch that rose matches it nowhere.

<!-- table: removal gof -->
| scenario | check | surveys | the check ran on | simulated surveys each | rejected at 0.05 | median p |
|---|---|---|---|---|---|---|
| model holds: 30 sites, 3 passes, N 40, p 0.5, p_sites 0.5 | `gof` | 200 | 200 | 99 | 0.045 | 0.51 |
| model holds: 30 sites, 3 passes, N 40, p 0.5, p_sites 0.5 | `gof_sites` | 200 | 200 | 99 | 0.035 | 0.54 |
| p falls by pass: 30 sites, 3 passes, N 40, p 0.60, 0.45, 0.30, p_sites 0.5 | `gof` | 200 | 200 | 99 | 0.115 | 0.41 |
| p falls by pass: 30 sites, 3 passes, N 40, p 0.60, 0.45, 0.30, p_sites 0.5 | `gof_sites` | 200 | 200 | 99 | 0.070 | 0.41 |
| p differs among sites: 30 sites, 3 passes, N 40, p 0.5, p_sites 0.7, 0.3 | `gof` | 200 | 200 | 99 | 0.180 | 0.20 |
| p differs among sites: 30 sites, 3 passes, N 40, p 0.5, p_sites 0.7, 0.3 | `gof_sites` | 200 | 200 | 99 | 1.000 | 0.01 |
| model holds, two passes: 30 sites, 2 passes, N 40, p 0.5, p_sites 0.5 | `gof` | 200 |   0 | 99 | not run |  |
| model holds, two passes: 30 sites, 2 passes, N 40, p 0.5, p_sites 0.5 | `gof_sites` | 200 | 200 | 99 | 0.020 | 0.53 |
| p differs among sites, two passes: 30 sites, 2 passes, N 40, p 0.5, p_sites 0.7, 0.3 | `gof` | 200 |   0 | 99 | not run |  |
| p differs among sites, two passes: 30 sites, 2 passes, N 40, p 0.5, p_sites 0.7, 0.3 | `gof_sites` | 200 | 200 | 99 | 0.885 | 0.01 |
<!-- end table -->

`gof` holds its level where the model holds, and seldom sees a p that falls by pass or differs
among sites: summed over the sites, those catches still fall much as one p's would. `gof_sites`
holds its level at three passes and at two, rejects every survey where p differs among sites at
three passes and 0.885 at two, and sees a p that falls by pass no better than `gof` does. Every
`gof` number is the one the run before #109 measured: each simulated survey is still drawn once
and refitted once, and both statistics are read on it.

**How `gof_sites` was chosen.** #96's rule, fixed before #93's run, said a second statistic
that keeps the sites apart was worth having: on `p_differs`, abundance at the sites at 0.3 runs
27.8% low with no check seeing it (#105). Which one was chosen by a rule written at #109's gate
before its run (`recovery_gof_choose_removal()`, R/recovery-removal.R), on two candidates measured
by `data-raw/removal_gof_choose.R` on the five scenarios above, 1,000 surveys each with 99
simulated, both on the same surveys: the per-site chi-square, and a statistic on how far each
site's mean pass of capture lies from the fitted one. A candidate is eligible where its share
rejected where the model holds is at most 0.05 and 2 Monte Carlo errors, at three passes and at
two (a share below 0.05 is eligible however far below); then the candidates whose share rejected
where p differs among sites at three passes is within 2 Monte Carlo errors of the highest stay
in, the error here that of the difference between the two shares, taken as if they were measured
on different surveys, and the same is read at two passes among those; a tie left goes to the per-site chi-square,
which reads every pass of a site and not only its mean. Measured on 2026-12-02 on the Apple M4 Max (`inst/vignette-data/gof_removal.rds`; and,
the same numbers, first on the Apple M1 Max, `data-raw/logs/removal_gof/20261202_i109_*`):

<!-- the candidates, typed from data-raw/logs/removal_gof/20261202_i109_02_removal_gof_choose.txt -->
| scenario | pooled (`gof`) | per-site chi-square | each site's mean pass |
|---|---|---|---|
| model holds, 3 passes | 0.041 | 0.037 | 0.036 |
| p falls by pass | 0.150 | 0.066 | 0.053 |
| p differs among sites | 0.165 | 1.000 | 1.000 |
| model holds, 2 passes | not run | 0.046 | 0.046 |
| p differs among sites, 2 passes | not run | 0.881 | 0.881 |

Both candidates are eligible, under the line of 0.0638, and tie on both powers: at two passes the
two are the same statistic, each site's split between its two passes. So the rule's last step
took the per-site chi-square. Not taken: a statistic in place of the pooled one (the owner chose a
second row at #109's gate, keeping what `gof` sees where p falls by pass, 0.150 against 0.066
here); and the mean-pass statistic, which tied with it at every step of the rule.

### Each guard shown red

Removal added 50 rows: its simulator, likelihood, interval, checks, designs and history counts,
and what it added to every model's code (the boundary check's reach, the count bar, the Monte
Carlo error over surveys). At `22c0a06` on 2026-11-22 all 388 defects were noticed, in 3 hours
37 minutes on the Apple M4 Max (`data-raw/logs/recovery_run/20261122_i12_recovery_mutate_removal.txt`),
and 316 of the suite's 328 tests turned red. Of the 12 that did not, nine are those above: how a
fit prints, the naming scheme (2), DESCRIPTION's tagline, four tests that the same seed gives the
same result, and the comparison with `goccu()` at 23 samples, which is skipped. A tenth is
removal's own same-seed test, for the same reason as the others. The last two had no row that
restores a defect they exist to catch: `predict()` on a removal fit, and the simulator's shape
and truth. Two rows were added after the run, p's design read at a mean of 0 and a truth
carrying only the first pass's p, and run by id at `088255d` each turns its test red
(`data-raw/logs/recovery_run/20261122_i12_02_recovery_mutate_removal.txt`).

Two earlier starts of the full table were stopped. Wrapping the rows to the line length left
`boundary-interval-kept` with one string, so the script wrote `R/fit-object.R` as `NA` and the
row read as noticed whatever the guard did; and `rem-rule-one-p`'s replacement opened a
parenthesis it never closed, so its planted file did not parse, with the same result. Both
were found by code review, not by the script: a row that breaks the file it plants into is
counted as noticed. The script now refuses, before anything runs, an edit that is not two
strings and a row whose planted R file does not parse; all 390 rows pass both.

## Activity overlap

`pk_fit_overlap()` (#13) is for the times of day two species were detected, as camera traps
record them. It estimates how much the two species' activity patterns overlap: the coefficient
of overlapping, 1 where the patterns are the same and 0 where the species are never active at
the same time.

It is the first estimate in peek with no model behind it. It has no likelihood, so `loglik`
and `aic` are `NA`, its convergence rows are not run, and the goodness-of-fit check has no
fitted model to simulate a survey from and is not run either. It has no design, so the
boundary check gives it no row and `predict()` says there is nothing to predict. What it is
judged by is this section: how it behaves over surveys simulated from known patterns.

Decided at #13's gate (owner, 2026-11-22, in the issue): times of day come in as radians, and
the step from records to them is #55; the two species' times are `a` and `b`; the designs' fits
draw 200 resamples and a fit's default is 999; the review against the two books is its own
issue. Decided by question during the build, each after a measurement: the smoothing is set by
a logged run whose rule was written first, since the paper's misses the bar; the estimator
changes at 50 detections of the scarcer species, the overlap package's count, since the paper
gives none. Decided by rules written before their runs: the smoothing and the detections floor
of the standard range, and the interval a fit reports.

### The estimator, and what it is held to

Each species' pattern is a kernel density on the circle (Ridout and Linkie 2009): the mean of
a von Mises kernel at each detection, with concentration ν = c [3 n κ² I₂(2κ) /
(4 π^½ I₀(κ)²)]^(2/5), Taylor's (2008) rule through the paper's equation 6, where κ is the
largest of the three concentrations that the sample's first three trigonometric moments give
(κₖ solves Iₖ(κ)/I₀(κ) = the kth moment's length). The paper's two estimators are both used:
Δ̂1, the area under the lower density on 512 times of day, where the scarcer species has fewer
than 50 detections, with the paper's c = 1.25; and Δ̂4, each species' mean over its detections
of the other's density as a share of its own, capped at 1, from 50, with c = 1.5 where the
paper has 1 (next section). The paper says Δ̂1 is the better for small samples and Δ̂4 for
large, and gives no count; 50 is the overlap package's help page. Taylor (2008) was read against the library's PDF at #94 (`research/references.md`).

The density is computed as a trigonometric series, (1 + 2 Σₖ Aₖ(ν)(cₖ cos kx + sₖ sin kx)) / 2π
with Aₖ = Iₖ/I₀ and cₖ, sₖ the sample's moments, which is the kernel sum written by its Fourier
coefficients: the terms below 1e-12 are left out, and it equals the sum to 1e-14 in the tests.
A bootstrap resample is then the count of times each detection was drawn, and its moments are
a matrix product, so a fit of 200 resamples takes 0.04 to 0.11 s where the kernel sum took
0.27 to 0.64 s. The three κₖ of both species are found together by Newton's method from a
table, with `uniroot()` behind any root that does not settle. An estimate or a resample the
series puts within 1e-12 past 0 or 1 is held there.

It is held three ways in `tests/testthat/test-pk_fit_overlap.R`:

- **By hand:** the density, the concentration, both estimators and a resample are written out
  again by the kernel sum and R's own root-finder, and equal the package's to 1e-8 or better.
  The overlap is the same whichever species is called `a`; Δ̂4 is the same wherever the day is
  taken to start, and Δ̂1 for a turn of whole steps of its grid. Any other turn moves the grid
  against the detections and Δ̂1 with it: by less than 1 part in 100,000 on the test's survey
  of 30 and 45 detections, which the test holds, and over 40 surveys and five turns each (code
  review round 5, `planning/archive`, issue 13) by up to 3.2e-5 on such surveys and up to
  0.0046 on 10 and 12 detections of concentration 300. That is the grid's error; the estimate's
  own standard deviation over 200 surveys of the last kind is 0.13.
- **activity 1.3.4:** the density equals `dvmkern()`'s at the same concentration to 1e-10, and
  the concentration over c equals `bwcalc()` to 1e-4. The difference is its root-finder, which
  stops sooner.
- **overlap 0.3.9:** the density equals `densityFit()`'s to 1e-10 and the concentration
  `getBandWidth()`'s to 1e-4; Δ̂4 equals `overlapEst(type = "Dhat4", adjust = 1 / c)` to 1e-6
  on 130 detections, and Δ̂1 equals `Dhat1` to 1e-6 on a grid of 513. Past 140 detections the
  package reads Δ̂4 off a grid of 128 by interpolation, and differs in the fourth decimal.

The simulator, `pk_sim_overlap()`, draws each detection from one or two von Mises peaks by
Best and Fisher's (1979) rejection sampler, held by its first two trigonometric moments at
concentrations of 0.5, 2 and 30. The sampler is written from its standard statement; the paper's
entry was checked at #94 (`research/references.md`) and its algorithm was not compared. The true overlap is 1 less half the area between the two densities, summed
on 65,536 times of day, which is exactly 1 for a pattern against itself.

### The smoothing, and the detections floor

With the paper's c = 1 for Δ̂4 the estimate is the overlap package's and misses the bar. A
prototype put its mean 0.025 to 0.028 above the truth on two of three first-proposed designs,
at 100 to 400 detections, and 0.03 to 0.05 below it near a true overlap of 0.88. So c was set
by a run whose patterns, sizes, values of c and rule were written before it
(`recovery_smoothing_overlap`, `recovery_smoothing_choose()`, `data-raw/overlap_smoothing.R`):
ten patterns of one or two peaks, all 45 pairs, 100, 200 and 400 detections of each species,
c of 1, 1.25, 1.5 and 2, 1,000 surveys a pair and size with every c on the same surveys. A
pair is in range where its true overlap is from 0.4 to 0.8 (25 of the 45). The floor is the
smallest number of detections at which some c puts the worst pair in range within the bar by
two Monte Carlo errors, there and at every larger number run; c is that one, a tie going to
the value nearest the paper's.

<!-- table: overlap smoothing -->
| detections of each | c | the pair furthest from its truth | truth | bias | MC error | inside the bar | lowest bias in range | highest |
|---|---|---|---|---|---|---|---|---|
| 100 | 1 | `dusk_even` and `dusk_wide` | 0.794 | -0.029 | 0.0017 | no | -0.029 | +0.027 |
| 100 | 1.25 | `dusk_even` and `dusk_wide` | 0.794 | -0.036 | 0.0017 | no | -0.036 | +0.018 |
| 100 | 1.5 | `dusk_even` and `dusk_wide` | 0.794 | -0.042 | 0.0017 | no | -0.042 | +0.011 |
| 100 | 2 | `dusk_even` and `dusk_wide` | 0.794 | -0.051 | 0.0017 | no | -0.051 | +0.003 |
| 200 | 1 | `night_2` and `dusk_uneven` | 0.477 | +0.025 | 0.0012 | no | -0.018 | +0.025 |
| 200 | 1.25 | `dusk_even` and `dusk_wide` | 0.794 | -0.023 | 0.0012 | no | -0.023 | +0.019 |
| 200 | 1.5 | `dusk_even` and `dusk_wide` | 0.794 | -0.027 | 0.0012 | no | -0.027 | +0.014 |
| 200 | 2 | `dusk_even` and `dusk_wide` | 0.794 | -0.033 | 0.0012 | no | -0.033 | +0.008 |
| 400 | 1 | `night_2` and `dusk_uneven` | 0.477 | +0.021 | 0.0009 | no | -0.009 | +0.021 |
| 400 | 1.25 | `night_2` and `dusk_uneven` | 0.477 | +0.015 | 0.0009 | yes | -0.011 | +0.015 |
| 400 | 1.5 | `dusk_even` and `dusk_wide` | 0.794 | -0.013 | 0.0009 | yes | -0.013 | +0.012 |
| 400 | 2 | `dusk_even` and `dusk_wide` | 0.794 | -0.017 | 0.0009 | yes | -0.017 | +0.007 |
<!-- end table -->

It chose c = 1.5 and a floor of 400 detections of each species, where the worst pair is 0.013
from its truth, 7.8 Monte Carlo errors inside the bar. Three values of c are inside at 400
(1.25, 1.5 and 2), and the choice among them is narrow: the rule ties two whose worst pairs
are within twice the larger of their Monte Carlo errors, and 1.25's, 0.0155, is 0.59 of one
past that line. A tie would have gone to 1.25, the nearer the paper's; by twice the standard
error of the difference the two would tie. The rule as coded before the run is followed
(decision 21 of #13's plan; the owner told). The run made on the M4 Max wrote the same CSV,
byte for byte, as the one made on the M1 Max that chose. At the paper's c the worst pair is
outside at every size: the patterns come out too smooth, and two different patterns look more
alike than they are. A sharper kernel brings that down and pushes the estimate low where the
true overlap is high. At 200 detections and c = 1.5, 24 of the 25 pairs are within the bar and
`dusk_even` and `dusk_wide`, two peaks each and a true overlap of 0.794, are 0.027 low; with
the range cut at 0.75 the floor would be 200. That was not taken: the range was written before
the run (owner told, 2026-11-22). The prototype had pointed to 200, on 12 pairs with none like
that one.

### The interval

Three intervals can be read from one fit's resamples (`overlap_intervals()`): their quantiles
(percentile), those reflected about the estimate (basic), and those moved by the bootstrap's
own bias, the resamples' mean less the estimate (moved), the last two held inside 0 and 1. The
rule was written at the gate (`recovery_interval_choose()`): the one whose lowest coverage
over the standard designs is highest, among those at the bar on every one, a tie within two
Monte Carlo errors going to the simplest. `data-raw/overlap_interval.R` runs the standard
designs at 2,000 surveys each on a seed of its own, and one design again at 999 resamples.

<!-- table: overlap interval -->
| design | resamples | interval | coverage | MC error | mean width | surveys |
|---|---|---|---|---|---|---|
| `one_two_peaks` | 200 | percentile | 0.934 | 0.0055 | 0.109 | 2000 |
| `one_two_peaks` | 200 | basic | 0.888 | 0.0070 | 0.109 | 2000 |
| `one_two_peaks` | 200 | moved | 0.915 | 0.0062 | 0.109 | 2000 |
| `shifted` | 200 | percentile | 0.946 | 0.0051 | 0.114 | 2000 |
| `shifted` | 200 | basic | 0.905 | 0.0065 | 0.114 | 2000 |
| `shifted` | 200 | moved | 0.930 | 0.0057 | 0.114 | 2000 |
| `unequal` | 200 | percentile | 0.924 | 0.0059 | 0.093 | 2000 |
| `unequal` | 200 | basic | 0.886 | 0.0071 | 0.093 | 2000 |
| `unequal` | 200 | moved | 0.908 | 0.0065 | 0.093 | 2000 |
| `high_end` | 200 | percentile | 0.821 | 0.0086 | 0.108 | 2000 |
| `high_end` | 200 | basic | 0.911 | 0.0064 | 0.108 | 2000 |
| `high_end` | 200 | moved | 0.918 | 0.0061 | 0.108 | 2000 |
| `one_two_peaks` | 999 | percentile | 0.955 | 0.0066 | 0.111 | 1000 |
| `one_two_peaks` | 999 | basic | 0.912 | 0.0090 | 0.111 | 1000 |
| `one_two_peaks` | 999 | moved | 0.934 | 0.0078 | 0.111 | 1000 |
<!-- end table -->

The moved interval is kept. A resample repeats some detections and leaves others out, so its
two densities are rougher and overlap less: the resamples sit below the estimate on every
design. Where the estimator itself runs low, at the top of the range, the percentile interval
is low twice over; where it runs high, the move costs a point or two of coverage. The first
application of the rule, in the prototype at the paper's c and on designs since replaced, had
kept the percentile interval. The margin is narrow both ways: the moved interval's lowest coverage, 0.908 at `unequal`,
is 1.2 Monte Carlo errors above 0.90, and the basic interval's two misses, 0.8865 and 0.8885,
are 1.9 and 1.6 below it, so on other surveys the rule could keep the basic interval. At 999
resamples the moved interval covers 0.934 on `one_two_peaks`, against 0.9155 at 200 on other
surveys of the same design: 1.8 standard errors of the difference, so the run shows the
interval holds at 999 and not that more resamples help. The run made on the M4 Max wrote the
same CSV, byte for byte, as the one made on the M1 Max that chose.

### The designs, and the rule

The rule for a standard design (`recovery_rule_overlap`): at least 400 detections of each
species; a true overlap from 0.4 to 0.8; one or two peaks for each species, none above a
concentration of 5. The range of overlap and the limits on the peaks were written at the gate.
The floor is the smoothing run's. The designs were fixed after that run and before any
recovery run of the package's code; their patterns are the smoothing run's, by name.

The logged run every table below is from, as its bundle records it:

<!-- table: overlap built -->
| the logged run | value |
|---|---|
| commit | `e23e9dd` |
| date | 2026-12-02T18:14:53Z |
| surveys a design | 2000 |
| seed | 20261115 |
| R | R version 4.5.2 (2025-10-31) |
| unmarked | 1.5.2 |
| iNEXT | 3.0.2 |
| platform | aarch64-apple-darwin20 |
| os | macOS Tahoe 26.6.2 |
| cpu | Apple M4 Max |
| blas | /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib |
| lapack | /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib 3.12.1 |
<!-- end table -->

<!-- table: overlap list -->
| design | kind | what survey it is |
|---|---|---|
| `one_two_peaks` | standard | One peak against two: 400 and 400 detections; one peak at 00 h, concentration 2; peaks at 05 and 19 h, concentration 3; true overlap 0.515 |
| `shifted` | standard | One peak each, three hours apart: 400 and 400 detections; one peak at 00 h, concentration 2; one peak at 03 h, concentration 1.5; true overlap 0.649 |
| `unequal` | standard | Twice the detections of one species: 400 and 800 detections; one peak at 00 h, concentration 2; peaks at 06 and 19 h, concentration 4 and 2; true overlap 0.477 |
| `high_end` | standard | Two peaks each, near the top of the range: 400 and 400 detections; peaks at 05 and 19 h, concentration 3; peaks at 04 and 20 h, concentration 2; true overlap 0.794 |
| `few` | hard | Few detections: 25 and 25 detections; one peak at 00 h, concentration 2; peaks at 05 and 19 h, concentration 3; true overlap 0.515 |
| `hundred` | hard | A hundred detections: 100 and 100 detections; peaks at 05 and 19 h, concentration 3; peaks at 04 and 20 h, concentration 2; true overlap 0.794 |
| `two_hundred` | hard | Two hundred detections: 200 and 200 detections; peaks at 05 and 19 h, concentration 3; peaks at 04 and 20 h, concentration 2; true overlap 0.794 |
| `sharp_peaks` | hard | Sharp peaks: 400 and 400 detections; one peak at 00 h, concentration 2; peaks at 05 and 19 h, concentration 30; true overlap 0.221 |
| `identical` | hard | The same pattern twice: 400 and 400 detections; one peak at 00 h, concentration 2; one peak at 00 h, concentration 2; true overlap 1.000 |
<!-- end table -->

### Inside the range, and outside it

<!-- table: overlap designs -->
| design | kind | quantity | truth | bias | MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `one_two_peaks` | standard | overlap | 0.515 | +0.012 | 0.001 | 0.924 | yes | 0.000 | 2 of 6 | +0.012 | 0.924 |
| `shifted` | standard | overlap | 0.649 | +0.006 | 0.001 | 0.940 | yes | 0.000 | 2 of 6 | +0.006 | 0.940 |
| `unequal` | standard | overlap | 0.477 | +0.011 | 0.001 | 0.909 | yes | 0.000 | 2 of 6 | +0.011 | 0.909 |
| `high_end` | standard | overlap | 0.794 | -0.015 | 0.001 | 0.914 | yes | 0.000 | 2 of 6 | -0.015 | 0.914 |
| `few` | hard | overlap | 0.515 | +0.018 | 0.002 | 0.914 | yes | 1.000 | 2 of 6 |  |  |
| `hundred` | hard | overlap | 0.794 | -0.043 | 0.001 | 0.865 | no | 0.000 | 2 of 6 | -0.043 | 0.865 |
| `two_hundred` | hard | overlap | 0.794 | -0.024 | 0.001 | 0.898 | no | 0.000 | 2 of 6 | -0.024 | 0.898 |
| `sharp_peaks` | hard | overlap | 0.221 | +0.008 | 0.000 | 0.921 | yes | 0.000 | 2 of 6 | +0.008 | 0.921 |
| `identical` | hard | overlap | 1.000 | -0.067 | 0.000 | 0.004 | no | 0.000 | 2 of 6 | -0.067 | 0.004 |
<!-- end table -->

Every standard design meets the bar. The mean is within 0.015 of the truth, high on the three
designs below 0.7 and low on the one at 0.794, each at least 8.7 Monte Carlo errors inside
0.02. Coverage is 0.9095 to 0.9395, and narrowly inside: the nearest, `unequal`, is 1.5 Monte
Carlo errors above 0.90. These are the surveys of the logged run's seed; the interval run, on
another, has the same design at 0.908.

- **`few`:** 25 detections of each, where Δ̂1 is used. The mean is 0.018 above the truth,
  with a Monte Carlo error of 0.002, so inside the bar's distance and not clear of it, and the
  estimates' standard deviation is 0.097 against 0.028 at 400 detections of the same patterns.
  Coverage is 0.9145. Every fit fails both counts of
  detections.
- **`hundred` and `two_hundred`:** the pair that keeps 200 detections out of the range, below
  the floor. The mean is 0.043 and 0.024 below the truth and coverage 0.8645 and
  0.8985. No check fails: the counts of detections pass from 50.
- **`sharp_peaks`:** two peaks of concentration 30, outside the rule twice, since its true
  overlap, 0.221, is also below the range. It meets the bar's numbers all the same (the mean 0.008
  above the truth, coverage 0.921): the kernel is as sharp as the detections call for.
- **`identical`:** a true overlap of 1. The mean is 0.933 and 0.0035 of intervals hold 1 (7 of
  2,000). The truth is at the edge, not the estimate, so no check on the estimate
  can fire, as #18's review said of this case.

<!-- table: overlap flags -->
| design | check | share of fits |
|---|---|---|
| `few` | detections_a | 1.000 |
| `few` | detections_b | 1.000 |
| every design | gof | not run |
| every design | hessian | not run |
| every design | optimiser | not run |
| every design | standard_errors | not run |
<!-- end table -->

### Each guard shown red

Activity overlap added 76 rows: 71 on its simulator, its estimator, the interval, its checks,
its designs and the two rules that chose its smoothing and its interval, and 5 on what it added
to every model's code (a fit with no optimiser, with no design, and with no goodness-of-fit
check). At `910b471` on 2026-11-22 all 466 defects were noticed, in 4 hours 7 minutes on the
Apple M4 Max (`data-raw/logs/recovery_run/20261122_i13_recovery_mutate_overlap.txt`), and 374
of the suite's 387 tests turned red. Of the 13 that did not, ten are the kinds above: how a fit
prints, the naming scheme (2), DESCRIPTION's tagline, five tests that the same seed gives the
same result, and the comparison with `goccu()` at 23 samples, which is skipped. The other three
are overlap's, for the same reasons: its two same-seed tests, the simulator's and the fit's,
and how a fit with no design prints.

The rows were run by id as they were written, before the long runs, and that found two things
the full table would have found four hours later. One test, that a fit with no resamples has
no interval, was turned red by no row, and got one (`ovl-interval-none`). And the row for the
detections check planted its defect on species b's count alone, so species a's was held by
nothing but the live runs; it got a test and a row of its own (`ovl-check-floor-a`, code
review round 4). After the table, code review round 5 tightened one test, a turn of the clock,
to 1 part in 100,000 on its survey; at `f212afe`, `ovl-delta1-upper` run by id still turns it
red.

## Richness and coverage

`pk_fit_richness()` (#14) is for which species each unit of a survey detected, such as each
camera station. It estimates how many species the community the units sample holds, and the
survey's sample coverage: of all the detections a unit is expected to make, the share that
belongs to species the survey detected.

Both numbers are computed by iNEXT (3.0.2): it is the second fit peek wraps, after occupancy.
Like activity overlap it has no likelihood, so `loglik` and `aic` are `NA`, its convergence
rows are not run, and the goodness-of-fit check has no fitted model to simulate a survey from
and is not run either. It has no design, so the boundary check gives it no row and `predict()`
says there is nothing to predict. What it is judged by is this section: how it behaves over
surveys simulated from communities of known size.

Decided at #14's gate (owner, 2026-11-23, in the issue): the truth is the community the units
sample, every species with some chance of being detected in a unit, and the simulator also
records the species present at the sampled sites; the step from records to the species x units
matrix is #59; the review against the two books is its own issue. Decided by question after a
prototype, each on a measurement below: richness's interval starts at the species observed and
not where iNEXT's does, and is held to the bar a count is held to; sample coverage is reported
with no interval. Decided by a rule the owner approved before its run: the range of sizes a
standard design is held to. The gate had first set richness a bar for a lower bound (an
interval that holds the truth in 90% of surveys, and a mean not above the truth); the
prototype showed the estimate is no lower bound from about 150 units, and that bar was
withdrawn.

### The estimator, and what it is held to

Richness is `iNEXT::ChaoRichness()` on the survey's incidence frequencies: the number of units
`T`, then the number of units each observed species was detected in. With `Q1` species
detected in exactly one unit and `Q2` in exactly two, it is the species observed plus
`(T - 1) / T * Q1^2 / (2 * Q2)`; where `Q2` is 0 and `Q1` above 1, plus
`(T - 1) / T * Q1 * (Q1 - 1) / 2`; and otherwise the species observed. The first is Chao's
(1987) estimator (its equation 8) with the factor for the units, and the first two are
Colwell et al.'s (2012) equations 21 and 22. Chao (1987) derives it as a lower bound on the
size of a population whose members differ in how likely they are to be caught, for many
occasions and small probabilities, and says that where the members caught three times and
more carry information it "can be regarded only as a lower bound". The standard error is
Chao's (1987) variance with the units' factor carried through its terms, and iNEXT rounds
the estimate, the standard error and the interval to 3 decimals. Where its estimate adds no
species (none detected in exactly one unit, or one and none in exactly two) iNEXT uses another
variance and a normal interval, which none of the papers read gives, as none gives the
variance of its second form; that variance can come out below zero, and a fit then reports the estimate with no
standard error or interval.

Sample coverage is `iNEXT::estimateD()` at the units surveyed with no resamples:
`1 - (Q1 / U) * (T - 1) Q1 / ((T - 1) Q1 + 2 Q2)`, with `U` the detections in all, the
estimator of Chao et al. (2014, the note to their table 2). Where no species is detected in
exactly two units iNEXT uses another form, with the species not observed counted as in
richness's second form (`Q0 = (T - 1) / T * Q1 (Q1 - 1) / 2`):
`1 - (Q1 / U) * T Q0 / (T Q0 + Q1)`, which is 1 where `Q1` is 1 or 0. The test's
`coverage_by_hand()` writes out both. `iNEXT::DataInfo()` gives the same number rounded to 4
decimals, and gives the fit `Q1` and `Q2`.

It is held two ways in `tests/testthat/test-pk_fit_richness.R`:

- **By hand:** the estimate in each of its three forms, and the coverage where a species was
  detected in exactly two units, are written out again from the papers' formulas. So is the
  form of the first two forms' interval (Chao 1987, equation 12). The first form's variance is
  Chao's (1987) with the units' factor as iNEXT carries it, once on its first term and squared
  on the other two: the test holds it between the paper's variance times the factor and times
  its square. The second form's variance, the third's standard error and upper end, and the
  coverage where no species was detected in exactly two units are in no paper read: they are
  written out from iNEXT 3.0.2's source, so a change to any is seen. Each agrees with
  the fit's to a relative 1e-4 for richness (1e-3 for the standard error of the second and
  third forms; iNEXT rounds to 3 decimals) and to 1e-12 for coverage.
- **iNEXT 3.0.2:** the estimate, the standard error and the upper end are `ChaoRichness()`'s
  number for number, and the coverage is `DataInfo()`'s at its 4 decimals.

Five papers were read: Chao (1987) in full, and the parts this estimate rests on of Colwell et al.
(2012), Chao et al. (2014), Chao and Jost (2012) and Hsieh, Ma and Chao (2016). Chao et al.
(2009), on how much sampling the estimator needs, is not in the group library and its
publisher refused an automated read: nothing is taken from it. Appendices G and H of Chao et
al. (2014), which hold the bootstrap and the derivations for sampling units, were not read
either. No paper read gives a floor on sample coverage or on `Q1` and `Q2`, so the two limits
of the sample check are ours, the first as written at the gate: an estimated coverage of at least 0.9, and
a species detected in exactly two units where two or more were detected in exactly one. The
second was two rows at first, one for each count, each failing at 0; the range run showed both
failing on the best surveys, where nothing is left to find (in every survey of 600 units and
more with equal detection, each of which was estimated exactly), so the check now fails only
where the estimate uses its second form.

The simulator, `pk_sim_richness()`, draws which sites hold each species and then each visit's
detection of a species its site holds, so a unit is one visit to one site. With one visit a
site the units are independent and a species is detected in `psi * p` of them: the Bernoulli
product model of Colwell et al. (2012), which the estimator assumes. With several visits a
site they are not. Its truth is the community (the species with `psi * p` above 0), the
species of it present at one or more of the sites drawn, and the survey's own sample
coverage: the detected species' share of the summed `psi * p`.

### What iNEXT's intervals did, and what a fit reports

A prototype came before any test (plain R and iNEXT, 1,000 surveys of each design first
written, at 60 and 150 units of the camera spread and on a spread with many rare species). It
found three things, each since measured again by a script that is kept
(`data-raw/richness_range.R`, next section):

- **iNEXT's interval for richness holds the truth too seldom, and least at 1,000 units of
  the eight sizes run.** `ChaoRichness()` has three branches. In two, where its estimate adds species to
  those observed, it takes the species not observed as log-normal and adds them to the species
  observed, so its lower end is above the count observed, unless the estimate adds so little
  (about 0.02 of a species at a level of 0.95) that rounding to 3 decimals hides it: a survey
  that has found every species gets an estimate above the truth and, but for that rounding, an
  interval that is wholly above it. In the third, where no species is detected in exactly one
  unit (or one is and none in exactly two), the estimate is the species observed and the interval a normal one about a count above
  them, cut off below at the species observed, which none of the papers read gives. It is short
  where nearly every species was detected in many units. Where many were detected in exactly two it is
  not, and can start above the species observed: 35.639 to 43.547 for 35 species, 30 of them
  each in two of 200 units. On the camera spread iNEXT's interval holds the truth in 0.861 of surveys at 60 units, 0.913 at
  250, 0.825 at 600, 0.611 at 1,000 and 0.747 at 2,000, where three fits in four are in the
  third branch (code review round 2, on 400 surveys).
- **The estimate is no lower bound from about 150 units.** Its mean is 2 to 4% above the truth
  from 150 to 1,000 units of the camera spread, by up to 12 Monte Carlo errors: it divides by
  the number of species detected in exactly two units, which is small there.
- **iNEXT's interval for the sample coverage is too narrow for a survey's own coverage.** It
  is the estimate plus and minus a normal quantile times the spread of the estimate over
  bootstrap surveys. A survey's own coverage moves too, with the species it happened to find,
  and the estimate less it spreads half as far again as the estimate alone (0.020 against
  0.014 at 60 units, in the prototype).

The owner decided on those (2026-11-23, by question). Richness's interval runs from the
species observed, which the community holds at least, to iNEXT's upper end; it is held to the
bar a count is held to. Sample coverage is reported with no interval, and held to its bias
alone: a `"point"` in `recovery_meets_bar()`. Not taken: the bar for a lower bound first
written; iNEXT's interval reported as measured; another published estimator, which the owner
was told had an unknown gain, since nothing recovers species expected in a tenth of a unit.

<!-- table: richness range_theirs -->
| spread | units | surveys | resamples | holds the survey's own coverage | MC error | holds the coverage expected | its MC error | mean width |
|---|---|---|---|---|---|---|---|---|
| `camera` |  60 | 500 | 50 | 0.780 | 0.0185 | 0.884 | 0.0143 | 0.0480 |
| `camera` | 150 | 500 | 50 | 0.730 | 0.0198 | 0.902 | 0.0133 | 0.0210 |
| `camera` | 600 | 500 | 50 | 0.700 | 0.0205 | 0.962 | 0.0086 | 0.0043 |
<!-- end table -->

That table is the second measurement of the range run: 500 surveys of the camera spread at
each of three sizes, drawn after the range's surveys from a seed of their own, each with
iNEXT's interval for coverage at its default 50 resamples. It holds a survey's own coverage
in 0.70 to 0.78 of them. Against the coverage such surveys are expected to have, a fixed
number and what the interval is built for, it holds in 0.884 to 0.962.

### The range

The first designs written, at 60 and 150 units, could not be held to a count's bar: at 60
the mean is 17% low. So the range of sizes was chosen by a run whose spreads, sizes and rule
the owner approved before it (`recovery_range_richness`, `recovery_range_choose()`,
`data-raw/richness_range.R`): four spreads at 60, 100, 150, 250, 400, 600, 1,000 and 2,000
units, one visit a site, 2,000 surveys a spread and size. A size is inside where richness's
mean is within 5% of the truth, its interval holds the truth in at least 0.90 of surveys, and
the coverage estimate's mean is within 0.02 of the surveys' own coverage, each with two Monte
Carlo errors to spare. The floor is the smallest size inside at that size and at every larger
size run. The camera spread chooses; the other three are reported.

<!-- table: richness range -->
| spread | units | species | observed | mean estimate | off, as a share of the truth | MC error | interval holds the truth | its MC error | iNEXT's own interval holds it | coverage estimate off by | inside | fits failing the coverage check | fits failing seen_twice |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera` |   60 | 30 | 16.1 | 24.94 | 0.1688 | 0.0070 | 0.865 | 0.0076 | 0.861 | 0.0000 | no | 0.000 | 0.173 |
| `camera` |  100 | 30 | 18.7 | 28.82 | 0.0393 | 0.0077 | 0.909 | 0.0064 | 0.895 | 0.0003 | no | 0.000 | 0.099 |
| `camera` |  150 | 30 | 20.9 | 30.80 | 0.0268 | 0.0083 | 0.926 | 0.0058 | 0.898 | 0.0000 | yes | 0.000 | 0.051 |
| `camera` |  250 | 30 | 23.8 | 30.71 | 0.0237 | 0.0064 | 0.950 | 0.0049 | 0.913 | 0.0001 | yes | 0.000 | 0.018 |
| `camera` |  400 | 30 | 26.2 | 31.26 | 0.0420 | 0.0052 | 0.956 | 0.0046 | 0.880 | 0.0001 | no | 0.000 | 0.016 |
| `camera` |  600 | 30 | 27.8 | 31.13 | 0.0377 | 0.0035 | 0.949 | 0.0049 | 0.825 | 0.0000 | yes | 0.000 | 0.026 |
| `camera` | 1000 | 30 | 29.1 | 30.66 | 0.0219 | 0.0019 | 0.974 | 0.0036 | 0.611 | 0.0000 | yes | 0.000 | 0.057 |
| `camera` | 2000 | 30 | 29.9 | 30.05 | 0.0018 | 0.0004 | 0.966 | 0.0040 | 0.747 | 0.0000 | yes | 0.000 | 0.026 |
| `camera_62` |   60 | 62 | 22.4 | 38.34 | 0.3817 | 0.0059 | 0.624 | 0.0108 | 0.624 | 0.0003 | no | 0.002 | 0.045 |
| `camera_62` |  100 | 62 | 26.7 | 47.82 | 0.2287 | 0.0075 | 0.785 | 0.0092 | 0.781 | 0.0002 | no | 0.000 | 0.049 |
| `camera_62` |  150 | 62 | 30.7 | 52.90 | 0.1467 | 0.0083 | 0.827 | 0.0085 | 0.823 | 0.0004 | no | 0.000 | 0.012 |
| `camera_62` |  250 | 62 | 36.4 | 56.44 | 0.0897 | 0.0076 | 0.878 | 0.0073 | 0.872 | 0.0001 | no | 0.000 | 0.006 |
| `camera_62` |  400 | 62 | 42.0 | 59.96 | 0.0329 | 0.0065 | 0.927 | 0.0058 | 0.912 | 0.0000 | yes | 0.000 | 0.002 |
| `camera_62` |  600 | 62 | 47.1 | 62.11 | 0.0018 | 0.0050 | 0.969 | 0.0039 | 0.945 | 0.0001 | yes | 0.000 | 0.000 |
| `camera_62` | 1000 | 62 | 53.1 | 62.88 | 0.0142 | 0.0031 | 0.972 | 0.0037 | 0.926 | 0.0001 | yes | 0.000 | 0.000 |
| `camera_62` | 2000 | 62 | 59.1 | 63.04 | 0.0167 | 0.0018 | 0.982 | 0.0030 | 0.858 | 0.0000 | yes | 0.000 | 0.001 |
| `many_rare` |   60 | 30 | 12.2 | 15.06 | 0.4980 | 0.0036 | 0.512 | 0.0112 | 0.512 | 0.0007 | no | 0.000 | 0.374 |
| `many_rare` |  100 | 30 | 13.7 | 19.29 | 0.3570 | 0.0056 | 0.723 | 0.0100 | 0.723 | 0.0002 | no | 0.000 | 0.577 |
| `many_rare` |  150 | 30 | 15.2 | 25.19 | 0.1602 | 0.0079 | 0.887 | 0.0071 | 0.879 | 0.0001 | no | 0.000 | 0.477 |
| `many_rare` |  250 | 30 | 17.9 | 32.52 | 0.0840 | 0.0101 | 0.950 | 0.0049 | 0.923 | 0.0001 | no | 0.000 | 0.203 |
| `many_rare` |  400 | 30 | 21.1 | 35.02 | 0.1674 | 0.0106 | 0.972 | 0.0037 | 0.909 | 0.0000 | no | 0.000 | 0.044 |
| `many_rare` |  600 | 30 | 23.9 | 33.12 | 0.1042 | 0.0078 | 0.980 | 0.0031 | 0.904 | 0.0001 | no | 0.000 | 0.004 |
| `many_rare` | 1000 | 30 | 27.3 | 31.47 | 0.0489 | 0.0040 | 0.979 | 0.0032 | 0.841 | 0.0000 | no | 0.000 | 0.002 |
| `many_rare` | 2000 | 30 | 29.6 | 30.43 | 0.0144 | 0.0012 | 0.996 | 0.0015 | 0.456 | 0.0000 | yes | 0.000 | 0.015 |
| `even` |   60 | 30 | 25.2 | 31.43 | 0.0476 | 0.0043 | 0.990 | 0.0022 | 0.912 | 0.0067 | no | 0.887 | 0.000 |
| `even` |  100 | 30 | 28.6 | 30.64 | 0.0214 | 0.0020 | 0.980 | 0.0031 | 0.715 | 0.0013 | yes | 0.035 | 0.002 |
| `even` |  150 | 30 | 29.7 | 30.44 | 0.0146 | 0.0012 | 0.999 | 0.0009 | 0.437 | 0.0007 | yes | 0.000 | 0.018 |
| `even` |  250 | 30 | 30.0 | 30.01 | 0.0003 | 0.0001 | 0.997 | 0.0012 | 0.961 | 0.0002 | yes | 0.000 | 0.003 |
| `even` |  400 | 30 | 30.0 | 30.00 | 0.0000 | 0.0000 | 1.000 | 0.0000 | 1.000 | 0.0000 | yes | 0.000 | 0.000 |
| `even` |  600 | 30 | 30.0 | 30.00 | 0.0000 | 0.0000 | 1.000 | 0.0000 | 1.000 | 0.0000 | yes | 0.000 | 0.000 |
| `even` | 1000 | 30 | 30.0 | 30.00 | 0.0000 | 0.0000 | 1.000 | 0.0000 | 1.000 | 0.0000 | yes | 0.000 | 0.000 |
| `even` | 2000 | 30 | 30.0 | 30.00 | 0.0000 | 0.0000 | 1.000 | 0.0000 | 1.000 | 0.0000 | yes | 0.000 | 0.000 |
<!-- end table -->

**It chose 600 to 2,000 units** (`data-raw/logs/richness_range/20261123_i14_*`), on the M1
Max and again on the M4 Max. The floor's cell is 3.5 Monte Carlo errors inside on the mean
and 10 on the interval. At 400 units the mean is 4.2% above the truth: inside the bar, and
half an error short of the two to spare (0.0420 + 2 x 0.0052 = 0.0524), so 400 is outside
and the sizes below it do not count, though 150 and 250 are each inside on their own. The
exploratory runs before it had pointed to a floor of about 150, and the owner was told so
with the result. **Not taken, and the owner's alone to take:** a floor of 150, which the rule
gives only if 400 is let in. Read with no errors to spare the floor is 100. Either changes a
rule written before its run.

The second camera spread (62 species, 20 of them at 0.001) is inside from 400 units, so with
both spreads choosing, as the owner was offered at the gate of the rule, the floor is still
600. `many_rare` is inside only at 2,000 units: half the community at 60, 17% too many at
400. Equal detection is inside from 100.

The run was made three times on the M1 Max at one seed, with the same cells number for
number: before the designs were fixed, on the final fit and designs, and with iNEXT's own
two intervals measured beside the fit's.

### The designs, and the rule

The rule for a standard design (`recovery_rule_richness`): the camera spread, one visit a
site, 600 to 2,000 units. The spread was fixed at the gate: the share of units that detected
each of the 30 species of a published camera-trap survey of 565 units, to 3 decimals, from
0.504 to 0.002, with six species at the last. A share is split evenly between presence at a
site and detection on a visit. The range is the range run's. The designs were fixed after
that run and before any recovery run of them, but for `repeat_few`, which was added after the
first: `repeat_visits`, 60 sites visited 10 times, met the bar, because nearly every species
is at one or more of 60 sites, and what repeat visits cost the average
shows only with few sites. A hard
case asserts what it measures and moves no bar.

The rule first written at the gate was one visit a site, at least 60 units and an expected
sample coverage of at least 0.9. `many_rare`, written as a hard case, met every part of it:
its expected coverage is 0.98, because ten common species make nearly every detection. That
was found from the designs' facts before any fit, and the rule was replaced by the range
run's with the owner's two decisions.

The logged run every table below is from, as its bundle records it:

<!-- table: richness built -->
| the logged run | value |
|---|---|
| commit | `e23e9dd` |
| date | 2026-12-02T17:03:58Z |
| surveys a design | 2000 |
| seed | 20261115 |
| R | R version 4.5.2 (2025-10-31) |
| unmarked | 1.5.2 |
| iNEXT | 3.0.2 |
| platform | aarch64-apple-darwin20 |
| os | macOS Tahoe 26.6.2 |
| cpu | Apple M4 Max |
| blas | /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib |
| lapack | /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib 3.12.1 |
<!-- end table -->

<!-- table: richness list -->
| design | kind | what survey it is |
|---|---|---|
| `six_hundred` | standard | At the range's floor: 30 species (camera), 600 sites, one visit each; 27.8 species expected observed, 30.0 at the sites |
| `thousand` | standard | A thousand units: 30 species (camera), 1000 sites, one visit each; 29.1 species expected observed, 30.0 at the sites |
| `two_thousand` | standard | At the range's ceiling: 30 species (camera), 2000 sites, one visit each; 29.9 species expected observed, 30.0 at the sites |
| `sixty` | hard | Sixty units: 30 species (camera), 60 sites, one visit each; 16.1 species expected observed, 29.5 at the sites |
| `one_fifty` | hard | A hundred and fifty units: 30 species (camera), 150 sites, one visit each; 20.9 species expected observed, 30.0 at the sites |
| `four_hundred` | hard | Four hundred units: 30 species (camera), 400 sites, one visit each; 26.1 species expected observed, 30.0 at the sites |
| `few_units` | hard | Fifteen units: 30 species (camera), 15 sites, one visit each; 10.6 species expected observed, 23.3 at the sites |
| `repeat_visits` | hard | The same sites visited again: 30 species (camera), 60 sites, 10 visits each; 26.9 species expected observed, 29.5 at the sites |
| `repeat_few` | hard | Few sites visited again: 30 species (camera), 15 sites, 10 visits each; 19.0 species expected observed, 23.3 at the sites |
| `many_rare` | hard | Many rare species: 30 species (many_rare), 60 sites, one visit each; 12.2 species expected observed, 28.7 at the sites |
| `many_rare_400` | hard | Many rare species, more units: 30 species (many_rare), 400 sites, one visit each; 21.0 species expected observed, 30.0 at the sites |
| `second_survey` | hard | A longer tail of rare species: 62 species (camera_62), 250 sites, one visit each; 36.3 species expected observed, 62.0 at the sites |
| `even` | hard | Every species detected alike: 30 species (even), 60 sites, one visit each; 25.2 species expected observed, 30.0 at the sites |
<!-- end table -->

### Inside the range, and outside it

<!-- table: richness designs -->
| design | kind | quantity | truth | bias | MC error | bias / truth | its MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `six_hundred` | standard | richness | 30.000 | +1.039 | 0.100 | +0.035 | 0.003 | 0.949 | yes | 0.028 | 2 of 6 | +0.899 | 0.947 |
| `six_hundred` | standard | coverage | 0.998 | -0.000 | 0.000 |  |  | no interval | yes | 0.028 | 2 of 6 | +0.000 | no interval |
| `thousand` | standard | richness | 30.000 | +0.572 | 0.054 | +0.019 | 0.002 | 0.964 | yes | 0.057 | 2 of 6 | +0.502 | 0.962 |
| `thousand` | standard | coverage | 0.999 | +0.000 | 0.000 |  |  | no interval | yes | 0.057 | 2 of 6 | +0.000 | no interval |
| `two_thousand` | standard | richness | 30.000 | +0.063 | 0.014 | +0.002 | 0.000 | 0.967 | yes | 0.032 | 2 of 6 | +0.024 | 0.966 |
| `two_thousand` | standard | coverage | 1.000 | +0.000 | 0.000 |  |  | no interval | yes | 0.032 | 2 of 6 | +0.000 | no interval |
| `sixty` | hard | richness | 30.000 | -5.525 | 0.206 | -0.184 | 0.007 | 0.852 | no | 0.144 | 2 of 6 | -6.114 | 0.839 |
| `sixty` | hard | coverage | 0.967 | +0.000 | 0.000 |  |  | no interval | yes | 0.144 | 2 of 6 | +0.001 | no interval |
| `one_fifty` | hard | richness | 30.000 | +0.143 | 0.239 | +0.005 | 0.008 | 0.915 | yes | 0.042 | 2 of 6 | -0.356 | 0.911 |
| `one_fifty` | hard | coverage | 0.984 | +0.000 | 0.000 |  |  | no interval | yes | 0.042 | 2 of 6 | +0.001 | no interval |
| `four_hundred` | hard | richness | 30.000 | +1.220 | 0.146 | +0.041 | 0.005 | 0.959 | yes | 0.017 | 2 of 6 | +1.041 | 0.958 |
| `four_hundred` | hard | coverage | 0.995 | -0.000 | 0.000 |  |  | no interval | yes | 0.017 | 2 of 6 | -0.000 | no interval |
| `few_units` | hard | richness | 30.000 | -14.312 | 0.145 | -0.477 | 0.005 | 0.590 | no | 0.507 | 2 of 6 | -17.927 | 0.290 |
| `few_units` | hard | coverage | 0.905 | +0.001 | 0.002 |  |  | no interval | yes | 0.507 | 2 of 6 | +0.040 | no interval |
| `repeat_visits` | hard | richness | 30.000 | +0.320 | 0.115 | +0.011 | 0.004 | 0.922 | yes | 0.037 | 2 of 6 | +0.147 | 0.919 |
| `repeat_visits` | hard | coverage | 0.996 | +0.002 | 0.000 |  |  | no interval | yes | 0.037 | 2 of 6 | +0.002 | no interval |
| `repeat_few` | hard | richness | 30.000 | -5.798 | 0.143 | -0.193 | 0.005 | 0.771 | no | 0.076 | 2 of 6 | -5.951 | 0.755 |
| `repeat_few` | hard | coverage | 0.976 | +0.013 | 0.000 |  |  | no interval | yes | 0.076 | 2 of 6 | +0.013 | no interval |
| `many_rare` | hard | richness | 30.000 | -14.880 | 0.116 | -0.496 | 0.004 | 0.503 | no | 0.360 | 2 of 6 | -15.749 | 0.441 |
| `many_rare` | hard | coverage | 0.983 | +0.001 | 0.000 |  |  | no interval | yes | 0.360 | 2 of 6 | +0.005 | no interval |
| `many_rare_400` | hard | richness | 30.000 | +4.754 | 0.316 | +0.158 | 0.011 | 0.963 | no | 0.041 | 2 of 6 | +3.830 | 0.961 |
| `many_rare_400` | hard | coverage | 0.992 | +0.000 | 0.000 |  |  | no interval | yes | 0.041 | 2 of 6 | +0.000 | no interval |
| `second_survey` | hard | richness | 62.000 | -5.972 | 0.451 | -0.096 | 0.007 | 0.882 | no | 0.005 | 2 of 6 | -6.195 | 0.881 |
| `second_survey` | hard | coverage | 0.983 | +0.000 | 0.000 |  |  | no interval | yes | 0.005 | 2 of 6 | +0.000 | no interval |
| `even` | hard | richness | 30.000 | +1.395 | 0.130 | +0.047 | 0.004 | 0.988 | yes | 0.884 | 2 of 6 | -3.581 | 0.913 |
| `even` | hard | coverage | 0.838 | -0.006 | 0.002 |  |  | no interval | yes | 0.884 | 2 of 6 | +0.090 | no interval |
<!-- end table -->

**Inside.** The three standard designs meet the bar. Richness's mean is above the truth in
each, by 3.5% at 600 units (4.6 Monte Carlo errors inside the bar), 1.9% at 1,000 and 0.2% at
2,000, and its interval holds the truth in 0.9485 to 0.967 of surveys. The coverage estimate
is within 0.0001 of the surveys' own. 2.8 to 5.7% of fits fail the `seen_twice` check.

**Fewer units of the camera spread.** At 60 units the mean is 24.5 of 30, where 16.1 species
are expected observed, and the interval holds the truth in 0.8515; 14% of fits are flagged.
At 15 units the mean is 15.7, the interval 0.5895, and half the fits are flagged, 0.44 for
coverage; the fits no check flags are further off (17.9 low, 0.29). At 150 and 400 units
the designs meet the bar as a logged run reads it, with no errors to spare (0.5% and 4.1%
off, intervals 0.915 and 0.959): they are outside the rule by the range run's margin alone.

**Many rare species.** At 60 units the mean is 15.1 of 30 and the interval holds the truth in
0.503, with an estimated coverage that averages 0.98 and is under its floor in no fit, and
36% of fits flagged for `seen_twice`.
At 400 units the mean is 34.8, 16% above the truth, and the interval holds it in 0.963: wide
enough to. Sample coverage says what share of detections belongs to species found; with ten
common species it is near 1 whatever the other twenty do.

**A longer tail.** The second camera spread at 250 units: 56.0 of 62, the interval 0.882, and
0.5% of fits flagged.

**Repeat visits.** 60 sites visited 10 times each meet the bar (1.1% off, 0.922): 29.5 of
the 30 species are expected at one or more sites. 15 sites visited 10 times each do not: 23.3
are expected at the sites, the mean is 24.2, the interval holds the community in 0.7715, and
8% of fits are flagged. The coverage estimate is 0.013 high there, its largest miss, and
0.0016 high with 60 sites.

Those count each visit as a unit, as the simulator does. `pk_history_matrix()` (#59) makes each
site one unit, its visits read together. `data-raw/richness_units.R` fits 2,000 surveys of each
design both ways, drawn apart from the run above
(`data-raw/logs/richness_units/20261226_i131_richness_units_pooled.txt`, at `332575c` on the M4 Max;
its bundle is `units_richness.rds`). The truth is 30:

| design | a unit is | units | mean | Monte Carlo error | root mean square error | interval holds 30 | median width | coverage estimate less the survey's own | flagged |
|---|---|---|---|---|---|---|---|---|---|
| `repeat_visits` | a visit | 600 | 30.25 | 0.11 | 4.7 | 0.9215 | 14.3 | 0.0016 | 0.0360 |
| | a site | 60 | 31.36 | 0.13 | 6.1 | 0.9560 | 18.6 | -0.0004 | 0.0135 |
| `repeat_few` | a visit | 150 | 24.13 | 0.15 | 8.9 | 0.7750 | 22.0 | 0.0128 | 0.0630 |
| | a site | 15 | 29.06 | 0.25 | 11.4 | 0.9050 | 37.6 | -0.0001 | 0.1835 |

With 15 sites the pooled average is much the closer; with 60 it is 4.5% above the truth, one
Monte Carlo error inside the 5% bar, so which side of it is not claimed. The pooled estimates
have the larger root mean square error on both designs, though one of them is the closer of the
two in 61% of surveys at 15 sites and 50% at 60: their large misses are larger. So a site is the
unit because the estimate takes units as independent, and because on both designs its interval
holds the truth more often, not for accuracy. Both designs make 10 visits a site; other numbers
of visits were not run. Units of unequal effort, such as sites visited an unequal number of
times, are not measured.

**Equal detection.** 30 species each in 3% of 60 units: 4.7% above the truth, the interval
0.9875, and 88% of fits fail the coverage check, the design where it fails most.

<!-- table: richness flags -->
| design | check | share of fits |
|---|---|---|
| `six_hundred` | seen_twice | 0.028 |
| `thousand` | seen_twice | 0.057 |
| `two_thousand` | seen_twice | 0.032 |
| `sixty` | seen_twice | 0.144 |
| `one_fifty` | seen_twice | 0.042 |
| `four_hundred` | seen_twice | 0.017 |
| `few_units` | coverage | 0.440 |
| `few_units` | seen_twice | 0.162 |
| `repeat_visits` | seen_twice | 0.037 |
| `repeat_few` | seen_twice | 0.076 |
| `many_rare` | seen_twice | 0.360 |
| `many_rare_400` | seen_twice | 0.041 |
| `second_survey` | seen_twice | 0.005 |
| `even` | coverage | 0.884 |
| every design | gof | not run |
| every design | hessian | not run |
| every design | optimiser | not run |
| every design | standard_errors | not run |
<!-- end table -->

**What the checks see.** Not the misses. The coverage check fails where a survey's
detections are incomplete, which is at 15 units and under equal detection, and passes every
fit of `many_rare`, `sixty` and `second_survey`. `seen_twice` fails most where the estimate
is worst for its size (36% of `many_rare`), and in 3 to 6% of fits inside the range.

### Each guard shown red

Richness added 71 rows, 70 of them before the whole table and one after it: on its simulator, the fit's wrapping and its interval, the sample
check, the range rule, the spreads, the rule and the designs, and on what it added to every
model's code (the bar for an estimate with no interval, a scale the bar does not know, its
name among the fits with no likelihood, and the version a wrapped package is asked for). One row of an earlier model quoted a line this
issue changed and was brought to it.

The rows were run by id as they were written, before the long runs: 66 of the first 67 were
noticed at `93a36af`, in 8 minutes on the Apple M1 Max. The miss was the range rule's margin
for the interval taken in the mean's Monte Carlo error: the test's made-up table gave both
errors one value, so the swap changed nothing. The table's errors differ now, and the row is
noticed. Two tests no row turned red were each given one: a new row for the simulator's
truth losing its detection probabilities, and for the two-thousand-unit design an existing
row widened to reach it. That design's interval holds the truth at any level once every
species is found, so only the row that holds coverage to an interval it does not have turns
it red. The rows added and changed after that were noticed 7 of 7 at
`8b2998a`.

With the logged run's bundles committed, at `115ab9c` on 2026-11-23, all 536 defects were
noticed, in 4 hours 10 minutes on the Apple M4 Max
(`data-raw/logs/recovery_run/20261123_i14_recovery_mutate_richness.txt`), and 420 of the
suite's 436 tests turned red. Of the 16 that did not, fourteen are the kinds above: how a fit
prints (2), the naming scheme (2), DESCRIPTION's tagline, eight tests that the same seed gives
the same result, richness's simulator's among them, and the comparison with `goccu()` at 23
samples, which is skipped. The other two were richness's and had no such reason, and each got
a row. No richness row ran the bundle's tests, so the test that the richness bundle was built from
the designs, the fit and the checks as they are now was reached by none; the row that holds
coverage against 1 now runs them. Its edit, a change to code, also moves the richness and range
bundles' code digests, so that row is read by its `red:` lines, which must name that test, as
#35's first row is. And nothing changed the
resamples of the range run's smaller measurement, which a test holds to iNEXT's default; a new
row does (`rich-range-theirs-resamples`). Run by id at `51552a4`, both turn their test red.

After #14 merged, #63 ran the whole table twice at `06c5ff5` on 2026-11-24, on the Apple M4 Max,
before #67's rows and tests (below) had reached its branch: with its rows side by side at 4
workers, then with `main`'s serial script as it was at `4d14dbb`, before #67, copied out of the
tree and run on the same commit.
Both noticed all 537 defects, and in both 422 of the suite's 436 tests turned red. The 14 that
did not are the fourteen tests the paragraph above names, and no other. The two logs agree row
by row in every verdict, count and red test
(`data-raw/logs/recovery_run/20261124_i63_recovery_mutate_workers4.txt`,
`20261124_i63_recovery_mutate_serial.txt`, and `data-raw/recovery_mutate-compare.R`'s output,
`20261124_i63_recovery_mutate-compare_workers4-serial.txt`). Side by side the table took 2 hours
10 minutes against 4 hours 29 minutes one row after another: 18 minutes each for the run with no
mutation, then 112 minutes of rows against 251. That is 2.1 times as fast with 4 workers, not 4:
the rows' own seconds side by side came to 1.79 times what they took one after another, a
median 1.66 times (1.19 to 3.06) for the 52 rows that take over a minute alone, which are 84% of
the time. Each of the four test processes had a core to itself, but other work ran on the
machine during both runs (another session's R jobs), and how much of the 1.79 is the rows
slowing one another was not measured apart from it. The rows that take longest start first,
and they packed the four workers: the rows' seconds over 4 come to 112.1 minutes against the
112.4 the rows took.

The references record (#60, #67) added four tests in `tests/testthat/test-references.R`, and
two rows. `keys-first` restores a citation reader that returns only an article's first key, and
turns red the test that every citing line of an article has a row. `refs-entry` rewords a
reference entry under `R/` with its row left as it was, and turns red the test that each row's
anchor is on one line of its file and the test that each entry of a function's references has
a row. The fourth test, that each literature entry of a `.bib` has a row, reads the `.bib`
files, the record, `DESCRIPTION` and the script that writes the `.bib`, and no file under
`R/`, and it calls no function of the package. A row restores a defect in the package's code
(the mutation script's own rule: each of its rows edits a file under `R/`), so none is
written for this test. It stays on the list of tests no row turns red for that reason, and
was shown red by hand, with the entries' rows taken out of a copy of the record
(`planning/active/findings.md` on #67's branch, archived with the issue).
Both rows came after #63's two runs of the whole table, above; run by id at its merge with
`main`, `38da9ef`, both were noticed
(`data-raw/logs/recovery_run/20261125_i63_recovery_mutate_references.txt`).

#68 took the table from 537 rows to 586. Its rows are for the check of a formula's terms that
occupancy and multi-scale occupancy now share (#44: the helper broken once for each test that
must notice it, its own and each fit's, and each fit's call dropped); the form a multi-scale
design is searched on and the rule that keeps one of two searches (#40); and the rule that
chose the floor on site detection, with its grid, the floor itself and the design it put
outside the rule (#49). Each was run by id as it was written, and all were noticed.

With every bundle rebuilt, at `34ba4bb` on 2026-11-25, the whole table noticed 584 of 584
defects, in 1 hour 31 minutes at 4 workers on the Apple M4 Max
(`data-raw/logs/recovery_run/20261125_i68_recovery_mutate_multiscale.txt`): 18 minutes for the
run with no mutation and 73 for the rows. 452 of the suite's 468 tests turned red. Of the 16
that did not, fifteen are the kinds above: the fourteen, and the test of each `.bib`'s
literature entries. The sixteenth was this branch's: the bundle test that holds the package's
floor on site detection to the rule's answer on the measured grid. The rule's rows name the
rule's own tests, kept apart from the live runs so that each costs seconds, and so none ran
the bundle's. Two rows now do (`ms-floor-bundle-value`, `ms-floor-bundle-rule`). Each edits a
file the bundles' digests read, so, as #35's first row is, each is read by its `red:` lines,
which name that test: run by id at `737ed6e`, both do
(`data-raw/logs/recovery_run/20261125_i68_recovery_mutate_floor.txt`). The tests of the
shared-water bundle (#50) are turned red by those two rows as well.

#93 took the table to 693 rows, adding 27 and re-pointing six older rows inside
`design_search()` to `R/utils.R`. The 27: nine for occupancy's search on a form (the form not
handed to unmarked, the map left off the coefficients or the covariance, detection's form built
over visits not made, the refit given the designs as written, the tighter tolerance left off or
given to every fit, and the two edits of `design_search()` planted once more for occupancy's
tests), three for the reader of an article's keys (a key in a chunk's string, planted once for each test file,
and an escaped quote), one for the order of removal's two goodness-of-fit tests, five for its
`optimiser` row not run, and nine for capture that differs among sites and the rule that reads
it. Each was run by id as it was written, and all were noticed. With every bundle rebuilt, at
`24a3cd0` on 2026-11-28, the whole table noticed 693 of 693 defects, in 3 hours 46 minutes at 4
workers on the Apple M4 Max with another session's jobs on the machine, its load near 26 at two
readings during the rows (#93's archive, `progress.md`)
(`data-raw/logs/recovery_run/20261128_i93_recovery_mutate_occupancy.txt`): 23 minutes for the
run with no mutation and 3 hours 23 for the rows. 529 of the suite's 544 tests turned red. The
15 that did not are the fifteen kinds above: the fourteen, and the test of each `.bib`'s
literature entries.

Before the flip (#8), at `fb2d3ca` on 2026-12-01, the whole table ran again, with the row #70
added and the tests added or changed since `24a3cd0`: 694 of 694 defects noticed, in 2 hours 12
minutes at 4 workers on the Apple M4 Max (20 minutes for the run with no mutation, then the
rows) (`data-raw/logs/recovery_run/20261201_i8_recovery_mutate_flip.txt`). 530 of the suite's
547 tests turned red. The 17 that did not are the fifteen above and two tests #94 added to
`tests/testthat/test-references.R`: that each work of the record is a library item with a
well-formed key, or is named as outside the library, and that no `.bib` author is written with a
suffix inside the family name. Like the test of each `.bib`'s literature entries, they read the
record and the `.bib` files, no file under `R/`, and call no function of the package, so no row
is written for them. Each was shown red by hand on 2026-12-01, in a worktree at `fb2d3ca`: a
library item key lower-cased in `research/references_sources.csv`, and an author written
`Rowcliffe Jr., Marcus` in `vignettes/overlap.bib`, each turned its test red and only that test.

#109 added 35 rows and re-pointed six whose source it changed: the bootstrap's rows and reasons
for each statistic, removal's site by site statistic and its two-pass reason, the rule that
chose it, the two-pass scenarios, the floor above occupancy 0.5 and the one reader of the rule.
Run by id at `25b2851`, 37 of 39 were noticed; the two that were not had tests that could not
tell (the level read at two passes reached the same answer through the preferred candidate, and
with two candidates the two-pass step never meets one that lost at three passes), and both were noticed once their
tests were strengthened (`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_rows.txt`, the
first run). With every bundle rebuilt, at `7ff5213` on 2026-12-02, the whole table noticed 761 of
761 defects, in 2 hours 17 minutes at 4 workers on the Apple M4 Max (20 minutes for the run with
no mutation, then the rows) (`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_table.txt`).
566 of the suite's 582 tests turned red. The 16 that did not are the kinds above: how a fit
prints (2), the naming scheme (2), DESCRIPTION's tagline, the comparison with `goccu()` at 23
samples, which is skipped, the seven tests that the same seed gives the same result, and the three
tests of the reference record and the `.bib` files. None is a test #109 added. The samples script's
new stop, on a floor above 0.5 that is not the package's, is a guard outside `R/`, shown red by
hand on 2026-12-02: its own expression, read from the script and evaluated on the bundle's answer,
passes with the package's floor and stops with each of two wrong ones (a floor at 0.6 alone, and
0.98 at 0.6). The bundle test that holds the package's floor to the bundle's answer is the row
`ms-high-constant`.

What no row reaches are the guards that are not tests of `R/`: the article's `stopifnot()`s,
shown red on thirteen wrong bundles, and the two scripts' own refusals, the shared-water
script's on five faults planted in its draw. Those are in #68's archive (`findings.md`).

## What this does not show

- **Real data.** Every survey here is simulated from the model that is then fitted, apart from
  the hard cases that break one assumption on purpose. Heterogeneity among sites, observers
  who differ, and detections that are not independent are not here.
- **Depletion.** Occupancy's `falling_p` is detection that differs by pass. It has no abundance
  and no dependence between passes, so it does not answer whether occupancy can be fitted to
  electrofishing passes; removal's simulator has abundance, and its own `falling_p` is the
  depletion case ("Removal", above).
- **Bayesian fits.** None is taken. The convergence checks here are for an optimiser.
- **Richness beyond the communities tried.** The range a richness fit is held to rests on one
  spread of detection among 30 species, a camera-trap survey's; a second, of 62 species, is
  inside from 400 units. No community here has five species or five hundred, units of unequal
  effort, or species mistaken for one another, and a real survey does not know how rare its
  rarest species are, which is what decides whether the estimate holds.
