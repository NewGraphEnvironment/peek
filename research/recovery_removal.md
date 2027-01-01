# Removal on simulated surveys

**Verified:** 2026-12-02 · **Issues:** #12 (the model); #95 (the `optimiser` row not run); #96 and #105 (capture that differs among sites); #98 (a catch that did not fall); #109 (`gof_sites`) · **Produced by:** `data-raw/recovery_run.R removal`, whose CSVs `data-raw/recovery_tables.R` writes the tables from; `data-raw/removal_gof_choose.R` for the second goodness-of-fit statistic · **Log:** `data-raw/logs/recovery_run/*_recovery_run_removal.txt`, `data-raw/logs/removal_gof/`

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

## The likelihood, and what it is held to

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

## The designs, and the rule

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

## Inside the range, and outside it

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

## Goodness of fit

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
