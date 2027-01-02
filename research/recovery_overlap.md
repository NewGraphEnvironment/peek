# Activity overlap on simulated surveys

**Verified:** 2026-12-02 · **Issues:** #13 (the estimate); #55 (the step from records to times of day); #94 (the papers read) · **Produced by:** `data-raw/recovery_run.R overlap`, whose CSVs `data-raw/recovery_tables.R` writes the tables from; `data-raw/overlap_smoothing.R` and `data-raw/overlap_interval.R`, which write `recovery_smoothing.csv` and `recovery_interval.csv`, for the smoothing, the detections floor and the interval · **Log:** `data-raw/logs/recovery_run/*_recovery_run_overlap.txt`, `data-raw/logs/overlap_smoothing/`, `data-raw/logs/overlap_interval/`

The bar and its terms are in `research/recovery.md`.

`pk_fit_overlap()` (#13) is for the times of day two species were detected, as camera traps
record them. It estimates how much the two species' activity patterns overlap: the coefficient
of overlapping, 1 where the patterns are the same and 0 where the species are never active at
the same time.

It is the first estimate in peek with no model behind it. It has no likelihood, so `loglik`
and `aic` are `NA`, its convergence rows are not run, and the goodness-of-fit check has no
fitted model to simulate a survey from and is not run either. It has no design, so the
boundary check gives it no row and `predict()` says there is nothing to predict. What it is
judged by is this file: how it behaves over surveys simulated from known patterns.

Decided at #13's gate (owner, 2026-11-22, in the issue): times of day come in as radians, and
the step from records to them is #55; the two species' times are `a` and `b`; the designs' fits
draw 200 resamples and a fit's default is 999; the review against the two books is its own
issue. Decided by question during the build, each after a measurement: the smoothing is set by
a logged run whose rule was written first, since the paper's misses the bar; the estimator
changes at 50 detections of the scarcer species, the overlap package's count, since the paper
gives none. Decided by rules written before their runs: the smoothing and the detections floor
of the standard range, and the interval a fit reports.

## The estimator, and what it is held to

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

## The smoothing, and the detections floor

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
(decision 21 of #13's plan; the owner told). The M1 Max run that chose and one on the M4 Max
wrote the same CSV, byte for byte. At the paper's c the worst pair is
outside at every size: the patterns come out too smooth, and two different patterns look more
alike than they are. A sharper kernel brings that down and pushes the estimate low where the
true overlap is high. At 200 detections and c = 1.5, 24 of the 25 pairs are within the bar and
`dusk_even` and `dusk_wide`, two peaks each and a true overlap of 0.794, are 0.027 low; with
the range cut at 0.75 the floor would be 200. That was not taken: the range was written before
the run (owner told, 2026-11-22). The prototype had pointed to 200, on 12 pairs with none like
that one.

## The interval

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
interval holds at 999 and not that more resamples help. The M1 Max run that chose and one on
the M4 Max wrote the same CSV, byte for byte.

## The designs, and the rule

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

## Inside the range, and outside it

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
