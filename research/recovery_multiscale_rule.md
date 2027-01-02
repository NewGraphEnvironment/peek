# What multi-scale occupancy's rule for a standard design rests on

**Verified:** 2026-12-02 (the floor above occupancy 0.5; the floor's grid, the share with three samples, the range and sites that share water 2026-11-27) · **Issues:** #49 (the floor on site detection); #50 and #90 (sites that share water); #86 (the range of occupancy); #88 and #92 (the rule read on three samples a site); #102 and #109 (the floor above 0.5) · **Produced by:** `data-raw/multiscale_samples.R` for surveys at the rule's floors and the grids its answers were chosen on; `data-raw/multiscale_shared.R` for sites that share water · **Log:** `data-raw/logs/multiscale_samples/`, `data-raw/logs/multiscale_shared/`

The bar and its terms are in `research/recovery.md`.

The rule itself, and the designs it admits, are in `research/recovery_multiscale.md`, "The
designs, and the rule".

## The floor on site detection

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

## How much of a survey needs three samples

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

## The range of occupancy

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

## Above 0.5, a floor that rises with occupancy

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

## Sites that share water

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

## What this does not show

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
  script before it ran on the harness, its own tally of occupancy alone, 2,000 surveys for the
  kinds with theta 0.3: they put five samples a site with theta 0.3, a site detection of 0.808,
  inside the bar (+0.014, Monte Carlo error 0.0027), so the miss at that detection seemed to
  come with two samples a site alone. At 10,000 surveys, with the states held, it comes with
  five samples too.
