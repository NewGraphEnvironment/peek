# What the help, an article and the notes say that no longer holds (#170)

## Outcome

Backlog move 20, batches 24 and 25: help text and prose, with no change to what any function returns. `?pk_fit_occupancy`
and `?pk_fit_multiscale` say that the fitted values are of the sites the fit keeps, in the order of
`fit$states$site$site`, with an example that puts them back beside the sites passed in (#145); an expectation and a
mutation row hold occupancy's `fitted$p` to that order. `?pk_diag_gof` says when a c-hat measures nothing and to read the
p-value there (#166), for the multi-scale fit too, which a review round found does the same. The removal article and
`research/recovery.md` give the rounding to whole fish, not a least width, as why abundance's interval is wide (#99), and
`research/boundary.md`, `research/dependencies.md` and `CLAUDE.md` say what is built and what peek imports (#137). The
owner chose the smallest remedy for each of the three questions left open at the park. Learned: a planted defect belongs
only where the new expectation is the one to see it (`research/lessons_results.md`).

## Measurement

- **The mutation row:** the rows of `fitted$p` reversed always turn 4 tests red without the new expectation; reversed only
  where a site was left out, none; with it, 1 of 51.
- **c-hat, occupancy** (39 simulated surveys each): 0.99 to 1.19 at 100 sites, 5 visits and a detection of 0.3; 0.01 to
  0.17 at 150 sites, 27 visits and 0.08, the model true in both.
- **c-hat, multi-scale** (80 sites, 3 samples, 4 surveys a setting): 0.48 to 10.9 at 24 replicates with the model true;
  1.3e11 to 1.7e12 with three samples of high detection, each with a p-value of 0.025. This widened the help's sentence
  to both fits.
- **Abundance's interval:** width 0 on 30 of 30 sites at 20 passes and a capture probability of 0.95. At `four_pass` the
  narrowest was 3 fish, so a least width of one fish never explained the coverage there; the rounding does.
- **A wrong turn:** the first mutation run named a second row, whose tests include occupancy's whole recovery file, and was
  stopped after 10 minutes; the planned row alone takes 40 seconds.

## Evidence

- `data-raw/logs/recovery_run/20261230_i170_*`
- `data-raw/logs/bayesian_alignment/20261230_i170_*`

Closed by: the pull request for branch 170-backlog-move-20-what-the-help-an-article
