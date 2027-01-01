# Single-season occupancy on simulated surveys

**Verified:** 2026-12-02 (the two machines compared on `split` 2026-11-18, the boundary rule's probes 2026-11-16) · **Issues:** #3 (the model); #19 (what a fit reports at a boundary); #20 (the state of a site with no detection); #21 (a goodness-of-fit check that says when it does not apply; #38 for what it left open); #35 (why `split` differs between two machines) · **Produced by:** `data-raw/recovery_run.R occupancy`, which writes `recovery_designs.csv`, `recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv`, `recovery_states.csv` and the starts table's `recovery_starts.csv`; the tables here, bar the boundary rule's, which is typed from #19's probes, are written from those by `data-raw/recovery_tables.R`, and one, of where the logged run was made, from the run's bundle; `data-raw/recovery_run-fits.R` prints one design's fits a line each and compares two machines' · **Log:** `data-raw/logs/recovery_run/*_recovery_run_occupancy.txt`, `data-raw/logs/recovery_run/*_recovery_run-fits_*`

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

The rule for a standard design, written before its results existed: at least 60 sites, psi
between 0.3 and 0.7, and a probability of at least 0.8 that the visits made detect the species
at a site that holds it. That describes the fits the first-user repo runs, which are of its
most-detected species.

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

A design is hard when it is outside that rule or breaks an assumption of the model on
purpose. `falling_p` and `falling_p_by_pass` are the same surveys, fitted with one p and with a
p for each pass. `split` meets the rule and breaks the assumption that occupancy changes
smoothly with a covariate: the species is at every site above a value of the covariate and at
none below. It has no occupancy to hold against a truth, so its one quantity is detection, and
it is held to what the checks say of it.

## Inside the range

Every quantity on every standard design meets the bar. The largest bias is +0.007 and the
lowest coverage 0.942, and at most 0.001 of the fits on a standard design have a failed check
among the checks run (eight, and one more for each parameter with a covariate), so those checks
do not flag surveys the model fits well.

## Outside it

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

## The boundary, and what a fit reports there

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

## The state of a site with no detection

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

## Goodness of fit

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
