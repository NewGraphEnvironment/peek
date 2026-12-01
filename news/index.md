# Changelog

## peek 0.0.0.9000 (development version)

- Package scaffold: structure, checks, CI and citation, with no
  functions yet
  ([\#1](https://github.com/NewGraphEnvironment/peek/issues/1)).
- Naming scheme: exported functions are `pk_<family>_<detail>`, with
  seven families (`records`, `events`, `effort`, `history`, `fit`,
  `sim`, `diag`), and a test fails on an export off the scheme
  ([\#7](https://github.com/NewGraphEnvironment/peek/issues/7)).
- Single-season occupancy, the first model: simulate a survey from known
  values, fit it, and read the estimates with the checks that say
  whether they can be trusted. The fit is tested on every build against
  simulated surveys, and [an
  article](https://newgraphenvironment.github.io/peek/articles/occupancy.html)
  shows how close it comes and where it breaks
  ([\#3](https://github.com/NewGraphEnvironment/peek/issues/3)).
- The recovery log says what ran: a check no fit ran is logged as not
  run rather than as one that never failed, and the logged run refuses
  when a standard design has a fit that raised an error
  ([\#22](https://github.com/NewGraphEnvironment/peek/issues/22)).
- A fit at a boundary no longer reports a standard error and interval it
  cannot measure: an estimate the boundary check flags keeps its value
  and has `NA` for `se`, `lower` and `upper`, in `fit$estimates` and
  from [`predict()`](https://rdrr.io/r/stats/predict.html). With
  covariates the check also reads every fitted value
  (`boundary_fitted`), so it flags a covariate that splits the sites and
  a factor level where the species was always found, and
  [`predict()`](https://rdrr.io/r/stats/predict.html) returns such a
  value with no interval
  ([\#19](https://github.com/NewGraphEnvironment/peek/issues/19)).
- The detection-record table and the steps after the read:
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
  says whether a data frame is the table and lists every problem it
  finds in one message,
  [`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md)
  groups detections into independent events,
  [`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
  counts effort by visit, day or week, and
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  builds the history
  [`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  takes. [An
  article](https://newgraphenvironment.github.io/peek/articles/peek.html)
  walks a simulated survey through them. No reader for a file format is
  included
  ([\#2](https://github.com/NewGraphEnvironment/peek/issues/2)).
- Multi-scale occupancy, the second model, for surveys with two levels
  of repeats such as water samples each run as several PCR replicates:
  [`pk_sim_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_multiscale.md)
  simulates one and
  [`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  estimates occupancy, how often a sample carries the species’ DNA and
  how often a replicate shows it, with covariates on each, the checks,
  and the probability that each site holds the species and each sample
  its DNA (`fit$states$site`, `fit$states$sample`). It is fitted by
  peek’s own likelihood, which fits 23 samples a site in milliseconds.
  `pk_history_build(replicate = TRUE)` builds the array it takes from
  detection records. Its goodness-of-fit check is not run where no
  sample had a replicate run after its first positive and some sample
  had one left, as when a laboratory stops at a positive, and the row
  says why. [An
  article](https://newgraphenvironment.github.io/peek/articles/multiscale.html)
  shows how close it comes and where it breaks
  ([\#11](https://github.com/NewGraphEnvironment/peek/issues/11)).
- Was it here? An occupancy fit now carries, at `fit$states$site`, the
  probability that each site holds the species given what its visits
  showed, with an interval: 1 at a site with a detection, and lower than
  occupancy at a site with none
  ([\#20](https://github.com/NewGraphEnvironment/peek/issues/20)).
- The logged recovery run records the machine it was made on, by R
  platform, OS, CPU, BLAS and LAPACK: a design whose fits have no
  optimum gives different third decimals on another machine with nothing
  changed in the code
  ([\#35](https://github.com/NewGraphEnvironment/peek/issues/35)).
- The goodness-of-fit check says when it does not apply. It takes the
  visits that were not made as fixed before the survey, so where no site
  was visited after its first detection and some site had an occasion
  left, as under a protocol that stops at a detection, its row now says
  it was not run rather than failing a survey the model fits.
  [`?pk_diag_gof`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)
  says what the check assumes, and the estimates are unaffected
  ([\#21](https://github.com/NewGraphEnvironment/peek/issues/21)).
- Shares in the articles are percents, and each truth sits beside its
  average estimate. The occupancy article’s answer says how it was
  tested and names only the surveys simulated, its bar is defined in
  percentage points, and its second figure counts sites by how many
  visits found the species
  ([\#45](https://github.com/NewGraphEnvironment/peek/issues/45)).
- Removal, the third model, for catches on repeated passes such as
  electrofishing between stop nets:
  [`pk_sim_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_removal.md)
  simulates a survey and
  [`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
  estimates the capture probability of one pass, shared by every site,
  and the abundance at each site, with an interval that never falls
  below the fish caught. Its checks flag a catch that did not fall from
  pass to pass, where no abundance can be estimated.
  `pk_history_build(count = TRUE)` builds the catches it takes from
  detection records. On one site it gives FSA’s Seber estimate, and
  across sites
  [`unmarked::multinomPois()`](https://ecoverseR.github.io/unmarked/reference/multinomPois.html)’s
  capture probability. [An
  article](https://newgraphenvironment.github.io/peek/articles/removal.html)
  shows how close it comes and where it breaks: a capture probability
  that falls from pass to pass puts abundance low, and only the
  goodness-of-fit check sees it, in few surveys
  ([\#12](https://github.com/NewGraphEnvironment/peek/issues/12)).
- Activity overlap, the fourth estimate, for the times of day two
  species were detected, as camera traps record them:
  [`pk_sim_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_overlap.md)
  draws detection times from known activity patterns and
  [`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
  estimates how much the two patterns overlap, with a bootstrap interval
  and a check on each species’ detections. It is the first estimate with
  no model behind it, so it has no likelihood and nothing for
  [`predict()`](https://rdrr.io/r/stats/predict.html) to predict, and
  its convergence and goodness-of-fit rows are not run and say why. At
  the same smoothing it gives the overlap package’s number where that
  package reads the densities at each detection, one that differs in the
  third or fourth decimal where it reads them off its grid, and the
  activity package’s density. Its smoothing is not Ridout and Linkie’s
  (2009): with theirs the estimate averaged 2 percentage points or more
  from the truth for some pair of patterns at every number of detections
  tried, so it was set by a logged run, which also put the conditions
  the estimate is held to at 400 detections of each species. [An
  article](https://newgraphenvironment.github.io/peek/articles/overlap.html)
  shows how close it comes and where it breaks: with 100 or 200
  detections of two species whose patterns nearly coincide it runs low,
  and no check sees it
  ([\#13](https://github.com/NewGraphEnvironment/peek/issues/13)).
- Species richness and sample coverage, the fifth estimate, for which
  species each unit of a survey detected, such as each camera station:
  [`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md)
  draws a survey from a community of known size and
  [`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
  estimates how many species the community holds, with an interval, and
  how complete the survey is. Both are computed by iNEXT (3.0.0 or
  later), as Chao’s (1987) estimator and the sample coverage of Chao et
  al. (2014). Like activity overlap the fit has no likelihood, so its
  convergence and goodness-of-fit rows are not run and say why. Two
  things are not iNEXT’s. Richness’s interval starts at the species
  observed: iNEXT’s starts above them wherever its estimate adds
  species, and on simulated surveys of one community it held the truth
  in 61 to 91% of surveys, by their size, where the interval reported
  here held it in 86 to 97%. And sample coverage has no interval:
  iNEXT’s held a survey’s own coverage in about three surveys in four.
  [An
  article](https://newgraphenvironment.github.io/peek/articles/richness.html)
  shows how close it comes and where it breaks: it is held to its bar
  from 600 to 2,000 units of a community like a camera-trap survey’s, a
  range set by a logged run; with 60 units or fewer of the same
  community, with 250 units of a community that has a longer tail of
  rare species, or with repeat visits to a few sites it runs low, often
  with every check passing
  ([\#14](https://github.com/NewGraphEnvironment/peek/issues/14)).
- The citations in the articles and the function documentation were read
  against the page of the work that says it, for every work a copy could
  be had of; four works, cited only in function documentation, could not
  be read. Two citations were added: the occupancy article’s name for
  what an estimate measures where closure is broken is now cited to the
  paper that gives it, and the richness article cites the source of its
  sample coverage estimate. Three reference entries gained an author’s
  suffix
  ([\#60](https://github.com/NewGraphEnvironment/peek/issues/60)).
- The first reader:
  [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  reads electrofishing passes from the files the knowledge package
  writes from the provincial electrofishing export, one survey unit per
  pass, so a pass is a repeat for occupancy and its catch the count a
  removal fit reads through `pk_history_build(count = TRUE)`. A pass
  with no catch record is unknown, never zero, and a species a code on
  the pass could hide gets a row that says unknown, by knowledge’s own
  rules. knowledge is suggested, not imported
  ([\#26](https://github.com/NewGraphEnvironment/peek/issues/26)).
- A multi-scale fit no longer turns on the units of a covariate.
  Wherever a formula gives two or more columns,
  [`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  searches on columns built from them that do not move together and
  gives the coefficients and intervals for the formula as written, so
  `~ x + I(x^2)` with `x` far from zero is the fit `~ poly(x, 2)` gives,
  where it used to stop short of the best fit and fail its `hessian`
  check, with standard errors missing. The `hessian` check reads the
  scale the fit searched on.
  [`?pk_fit_multiscale`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  names the kinds of formula still searched as written
  ([\#40](https://github.com/NewGraphEnvironment/peek/issues/40)).
- The conditions a multi-scale survey is held to ask more of site
  detection: a site that holds the species must give a positive at least
  96% of the time, where they asked 80%. Surveys simulated at the first
  floor missed the bars, and the new one was chosen by a rule written
  before the surveys that set it were run. [The
  article](https://newgraphenvironment.github.io/peek/articles/multiscale.html)
  has the grid, with two and with three samples a site, and says what
  still misses at the floor
  ([\#49](https://github.com/NewGraphEnvironment/peek/issues/49)).
- The multi-scale article measures sites that share water, the usual
  case on one stream. Where the two sites of a pair tend to hold the
  species together the estimates do not move and the interval for
  occupancy is too narrow; where water carries DNA downstream, occupancy
  runs high against where the species is. No check sees either
  ([\#50](https://github.com/NewGraphEnvironment/peek/issues/50)).
- The refusal of an offset and of a `|` in a formula is one check,
  shared by both fits that take a formula
  ([\#44](https://github.com/NewGraphEnvironment/peek/issues/44)).
- The conditions a multi-scale survey is held to now ask for three
  samples at half the sites or more and a site that holds the species
  giving a positive at least 93% of the time, and allow occupancy from
  30% to 50%, where they asked for two samples and 96% and allowed up to
  70%. Each was set by a rule written before the surveys that set it
  were run, but for one choice made on their results: the floor is read
  on surveys with three samples a site, picked after surveys with two
  and with three had both been seen. Every survey of independent sites
  measured inside the conditions meets the bars. At occupancy 60% some
  surveys miss: at the sites with no positive the probability that the
  species is there runs high. [The
  article](https://newgraphenvironment.github.io/peek/articles/multiscale.html)
  has the three tables, and measures sites that share water on two more
  surveys, with three samples a site and with nine, where the interval
  for occupancy is too narrow in the same way
  ([\#88](https://github.com/NewGraphEnvironment/peek/issues/88),
  [\#86](https://github.com/NewGraphEnvironment/peek/issues/86),
  [\#90](https://github.com/NewGraphEnvironment/peek/issues/90)).
- The second reader:
  [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  reads a camera-trap project’s Wildlife Insights download, one survey
  unit per deployment, with a row for each taxon a deployment detected
  at each second and a row for each deployment that detected nothing. An
  end written at midnight is read as the end of that date. A picture
  outside its deployment, or that names nothing, is dropped and counted.
  The checks a bundle needs before a fit come back with it as a table,
  and none stops the read. [An
  article](https://newgraphenvironment.github.io/peek/articles/wildlife-insights.html)
  reads a simulated bundle
  ([\#25](https://github.com/NewGraphEnvironment/peek/issues/25)).
- An occupancy fit no longer stops short of the best fit where a
  covariate far from zero is entered beside its square. Wherever a
  formula gives two or more columns,
  [`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  now searches, as
  [`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  does, on columns built from them that do not move together, held to a
  tighter tolerance than unmarked’s default, and gives the coefficients
  and intervals for the formula as written. On 120 simulated surveys,
  `~ x + I(x^2)` with `x` near 30 ended short of the fit of
  `~ poly(x, 2)` in 119, by up to 5.96 in log-likelihood, mostly with
  every check passing; it now ends within 1e-6 of the best fit on each
  of the 103 where the fit of `poly(x, 2)` before this change failed no
  check. A fit whose formulas each give one column is unmarked’s own, as
  before.
  [`?pk_fit_occupancy`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  names the formulas still searched as written
  ([\#85](https://github.com/NewGraphEnvironment/peek/issues/85)).
- Removal’s checks say what they read. The `optimiser` row is not run,
  and says why:
  [`stats::optimize()`](https://rdrr.io/r/stats/optimize.html), which
  searches removal’s one parameter, returns no convergence code, so the
  row passed on every fit without reading anything
  ([\#95](https://github.com/NewGraphEnvironment/peek/issues/95)). The
  goodness-of-fit row reads the catch before the passes, so a two-pass
  survey whose catch rose or tied is told its catch did not fall, where
  it was told its fit matched the catch on each pass exactly: where the
  catch rose the fit expects equal catches and matches neither pass
  ([\#98](https://github.com/NewGraphEnvironment/peek/issues/98)). A new
  recovery survey has capture that differs among sites, half the sites
  at 0.7 and half at 0.3: abundance runs low where capture is low and
  high where it is high, no check but goodness of fit flags it, and that
  check rejected 18% of 200 such surveys, so a goodness-of-fit statistic
  that keeps the sites apart is worth having by the rule set for it
  before the survey was run
  ([\#96](https://github.com/NewGraphEnvironment/peek/issues/96)).
- A weak penalty on an occupancy fit, measured further and still not
  adopted: peek stays maximum likelihood. The penalty now acts on the
  orthogonal form the fit searches on, so it does not depend on a
  covariate’s units, and a test holds that. unmarked’s bootstrap
  interval gives a penalised fit no better coverage than the normal
  approximation, and less at low detection
  ([\#31](https://github.com/NewGraphEnvironment/peek/issues/31)).
  Refitting each survey with the penalty and flagging those whose
  estimate moves by more than 2 percentage points picks out small
  surveys that are far off where nothing else says so
  ([\#33](https://github.com/NewGraphEnvironment/peek/issues/33));
  whether to build that into the fit’s checks is a later decision
  ([\#107](https://github.com/NewGraphEnvironment/peek/issues/107)).
- The articles’ references are written from the Zotero group library,
  where each cited work is filed with its PDF, and the articles’
  citation keys are the library’s (`data-raw/vignette_bib.R` asked
  Crossref before). Every row of the references read for a work in the
  library is now held to a page and a quote of the work’s own copy; the
  one work with no PDF in the library, Seber and Le Cren (1967), was
  read in JSTOR’s read-only view and is filed there as an item with a
  note, and the sentence in
  [`?pk_fit_removal`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
  that cited it says what that paper gives, the variance of the
  two-catch estimate;
  [`?pk_events_group`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md)
  says 30 minutes is the window O’Brien et al. (2003) used, where it
  said it was common. The occupancy article cites Guillera-Arroita et
  al. (2010) for when a boundary estimate is likely, and the two
  reference entries with a suffix in the family name are written as
  BibTeX reads a suffix
  ([\#73](https://github.com/NewGraphEnvironment/peek/issues/73),
  [\#60](https://github.com/NewGraphEnvironment/peek/issues/60)).
- The repository is written as public from here: the conventions below
  `CLAUDE.md`’s marker are built as for a public repository, and the
  current tree and the current text of issues and pull requests were
  scrubbed of private names, with the exceptions `research/public.md`
  lists. `data-raw/public_scan.py` counts current issue and pull-request
  text apart from earlier revisions, and has a tree-only form
  ([\#103](https://github.com/NewGraphEnvironment/peek/issues/103),
  [\#110](https://github.com/NewGraphEnvironment/peek/issues/110)).
