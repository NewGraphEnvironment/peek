# Richness and coverage on simulated surveys

**Verified:** 2026-12-02 (a site as the unit 2026-12-26) · **Issues:** #14 (the model); #59 and #131 (the step from records to the matrix, and what a unit is) · **Produced by:** `data-raw/recovery_run.R richness`, whose CSVs `data-raw/recovery_tables.R` writes the tables from; `data-raw/richness_range.R`, which writes `recovery_range.csv` and `recovery_range_theirs.csv`, for the range of sizes and for what iNEXT's own two intervals do; `data-raw/richness_units.R` for a visit or a site as the unit · **Log:** `data-raw/logs/recovery_run/*_recovery_run_richness.txt`, `data-raw/logs/richness_range/`, `data-raw/logs/richness_units/`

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

## The estimator, and what it is held to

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

- **By hand:** the estimate in each of its three forms and the coverage are written out
  again from the papers' formulas, and so are the first form's standard error and upper end,
  from Chao's (1987) variance with the units' factor on each term. The second form's
  variance and the third's standard error and upper end are in no paper read: they are
  written out from iNEXT 3.0.2's source, so a change to either is seen. Each agrees with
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

## What iNEXT's intervals did, and what a fit reports

A prototype came before any test (plain R and iNEXT, 1,000 surveys of each design first
written, at 60 and 150 units of the camera spread and on a spread with many rare species). It
found three things, each since measured again by a script that is kept
(`data-raw/richness_range.R`, next section):

- **iNEXT's interval for richness holds the truth too seldom, and least at 1,000 units of
  the eight sizes run.** `ChaoRichness()` has three branches. In two, where its estimate adds species to
  those observed, it takes the species not observed as log-normal and adds them to the species
  observed, so its lower end is above the count observed: a survey that has found every
  species gets an estimate above the truth and an interval that is wholly above it. In the
  third, where no species is detected in exactly one unit (or one is and none in exactly
  two), the estimate is the species observed and the interval a short normal one, cut off
  below at the species observed, which none of the papers read gives. On the camera spread iNEXT's interval holds the truth in 0.861 of surveys at 60 units, 0.913 at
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

## The range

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

## The designs, and the rule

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

## Inside the range, and outside it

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
