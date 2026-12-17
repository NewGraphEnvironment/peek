# The packages peek could build on: use, wrap or build

**Verified:** 2026-11-15; removal's verdict settled 2026-11-22 (#12), activity overlap's the same day (#13), richness's on 2026-11-23 (#14), and knowledge's on 2026-11-24 (#26) · **Issues:** #7 (first worked example of the dependency rule proposed in
the conventions repo); it feeds #2, #3, #5 and #11 to #14 · **Produced by:** `data-raw/dependencies_measure.R` over
`data-raw/dependencies_candidates.csv`, which writes `dependencies.csv`; the tables below are
written from that file by `data-raw/dependencies_tables.py`; the rule is `data-raw/dependencies_rule.R` · **Log:**
`data-raw/logs/dependencies_measure/20261115_*` · **Status:** reading, simulation and argument
checks settled. Single-season occupancy is confirmed by its recovery test (#3, `recovery.md`),
and multi-scale occupancy became our own there; removal is confirmed as our own by its recovery
test (#12), and activity overlap by its own (#13), with a smoothing that is not the published
packages'; richness is confirmed as a wrap by its own (#14), with two of the things iNEXT
reports not passed on as it gives them.

## What was decided

peek takes two dependencies now: **chk** for argument checks and our own **crate** for the
detection-record schema. It takes **camtrapdp** if #5 decides peek reads Camtrap DP. For
fitting it wraps **unmarked** for single-season occupancy and **iNEXT** for richness and
coverage, and builds its own multi-scale occupancy, removal and activity-overlap estimators, each
tested against the published package it replaces. #3's recovery test confirmed unmarked for
occupancy, with one change: from its default starting values `occu()` stops at psi = 1 on about
1 survey in 20 of one camera design, so peek runs it from two starts (`recovery.md`). Multi-scale
became our own in #3, because `goccu()` cannot fit the 23 samples a site our eDNA design has
(#11). Removal's own estimator met the bar on every standard design (#12, `recovery.md`), and
equals `FSA::removal()`'s Seber estimators on one site and `unmarked::multinomPois()` across
sites; FSA is in Suggests as that oracle. Activity overlap's own estimator gives the overlap
package's number and the activity package's density at the published smoothing, where it misses
the bar; with its kernel made sharper by a logged run it meets the bar on every standard design,
from 400 detections of each species (#13, `recovery.md`). Both packages are in Suggests as its
oracles. Richness keeps iNEXT for both of its estimates (#14, `recovery.md`). Its estimate of
richness meets the bar a count is held to from 600 to 2,000 units of a camera survey's spread
of detection among species, a range set by a logged run, and its estimate of sample coverage
sits within 0.001 of the surveys' own there. Its two intervals are not reported as it gives them:
richness's starts at the species observed, where iNEXT's starts above them wherever its
estimate adds species and held the truth in as few as 61% of surveys; and sample coverage has
none, since iNEXT's held a survey's own coverage in 70 to 78% of surveys. iNEXT is in Suggests,
at 3.0.0 or later. Readers, events, effort, detection histories and simulations are our own.

knowledge, our own, is in Suggests for the electrofishing reader (#26), which calls one of its
functions, `knw_fdis_species()`, for the rules on which species a catch code hides. It is
suggested rather than imported for its weight: it imports sf, crate, DBI, dplyr, janitor,
readxl and more, for that one call. Measured alone on 2026-11-24 it passes every clause of
the rule, with what crate brings untested
(`data-raw/logs/dependencies_measure/20261124_i26_dependencies_measure_knowledge.txt`). Its row
joins `dependencies.csv` and the tables at the next full survey (#15), since every row there is
measured on one day.

The rule below bars about half of the 47 packages measured from being used directly; its
table counts them and says which. None of the five named above is among them, and each of the
three marked "use" passed every clause with every clause tested.

## The three verdicts

- **Use:** peek calls it directly and lists it in `Imports`.
- **Wrap:** peek's own function is the interface, and the package is one backend behind it, in
  `Suggests`. A fit object carries peek's diagnostics whatever fitted it.
- **Build:** we write it.

The rule was written before any measurement was read. A candidate is ruled out of *use* by
any one of:

- no public source, no stated licence, or a licence that bars redistribution or commercial use;
- archived, or the repo measured is a fork or mirror and not the package's home;
- a CRAN check ERROR on any platform on the day measured;
- no commit by a person in 12 months and no CRAN publication in 24;
- something the user installs apart from R packages, which makes it wrap at most;
- not on CRAN, unless it is our own: an import from outside CRAN needs `Remotes:` and bars
  peek from CRAN later.

We build when what peek needs is small enough to hold and test ourselves, or when every
candidate is ruled out. The first-user repo already holds the readers, the checks and one likelihood,
which is what makes building cheap in those places.

`data-raw/dependencies_rule.R` applies the clauses to every candidate, so the "ruled out of
use by" column in each table is the rule and not a judgement. A clause that could not be
tested from what was read is listed as untested, and is not a pass:

<!-- table: clauses -->
| clause | candidates | which |
|---|---|---|
| not on CRAN | 14 | camtraptor, wildrtrax, naturecounts, bisonpictools, eDNAoccupancy, msocc, embr, jmbr, smbr, smbr2, tmbr, mcmcderive, rescale, ssdsims |
| needs a separate install | 8 | camtrapR, bisonpictools, ubms, flocker, occumb, jmbr, smbr, smbr2 |
| unmaintained | 6 | eDNAoccupancy, msocc, nimbleEcology, activity, mcmcderive, universals |
| no licence stated | 1 | msocc |
| CRAN check error | 1 | lme4 |
| **any clause** | **22 of 48** | |
| a clause that could not be tested | 8 | bisonpictools, eDNAoccupancy, overlap, embr, jmbr, smbr, smbr2, tmbr |
<!-- end table -->

Two clauses changed once the measurements were in, one is applied by name only, and one
should change:

- **"A system library beyond a compiler" became "something the user installs apart from R
  packages":** JAGS, Stan, ExifTool, Python. As first written it would have caught every
  package that reaches libxml2 or GDAL, which CRAN's binaries carry. It is matched by name: as
  a whole word in a requirement that is not marked optional, or as a package the candidate
  brings (rjags, jagsUI, runjags, R2jags, rstan, StanHeaders, cmdstanr). So it does not see a package that compiles models at run time by other means:
  nimbleEcology through nimble, tmbr through TMB. Both are ruled out by other clauses.
- **The licence clause reads the licence's name.** A name that says non-commercial rules a
  candidate out. Where only a licence file is named, the terms are untested.
- **A fork counts only where CRAN does not name it as the home.** CRAN names a fork for iNEXT
  and iNEXT.3D.
- **The CRAN check clause is too blunt.** rlang and lme4 each showed an ERROR on 2 of CRAN's
  13 platforms on the day, which rules out two of the most used packages in R. The clause is
  applied to a candidate and not to what it brings, or it would rule out chk, camtrapdp and
  iNEXT, which all bring rlang. It should count an ERROR that persists.

overlap is the case of an untested clause that matters: CRAN names no repository for it, so
its commits were not read and "unmaintained" could not be tested, though its last CRAN release
is from January 2024. The other common one is an import that is neither on CRAN nor among the
candidates, so what it would bring was not read.

## How to read the tables

Each number was read on 2026-11-15, over the 12 months before it unless the column says
otherwise. "Not read" means the read failed or there was nothing to read from, never zero.

- **Commits by people** leaves out commits by bots, and commits that are one change by a
  person landing in three or more of an organisation's repos within three days (a sweep).
  Authors are the distinct people behind what is left. A sweep can only be seen across an
  owner's repos, so where one of them could not be read, "unmaintained" is untested for the
  others. A last-push date measures none of this: one organisation's
  110 public repos include 26 last pushed on the same day, 2026-10-13. In the two looked at,
  that push was a bot raising a version number, the day after one person changed the CI setup
  in 13 of the candidates here.
- **Outside issues and pull requests answered** counts, over 24 months and among the newest 50
  of each, those opened by a person GitHub marks as having no tie to the repo (not its owner, a
  member, a collaborator or a past contributor), and how many got a reply from anyone else, or
  were merged by anyone else. Items opened by bots are left out. The median is days to that
  first reply. The counts are small for most candidates.
- **Packages it installs** is every package its imports bring that does not come with R,
  followed through CRAN's package database, and through the DESCRIPTION of a candidate that is
  not on CRAN. Where an import is in neither, the cell names it and the count leaves out what
  it brings. **What else it needs** names what must be on the machine beyond R packages,
  including what an import brings (rjags brings JAGS).
- **Coverage** is what the package publishes on Codecov: 30 of the 44 with a repo read publish
  a figure. Publishing none says nothing about a package's tests.

`dependencies.csv` holds every measurement, including the ones the tables leave
out: whether the repo is a fork or a mirror, whether CRAN names it, its releases and tags, and
its visibility. Every candidate with a repo is public.

## Reading

<!-- table: reading -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| camtraptor | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 413 (5) | 14; 92.9% | 3 of 3; 0.2 d | 102; GDAL | not on CRAN | build; read as a reference |
| camtrapdp | 0.6.1, 2026-10-23; OK 13 | 6,936; 1 | MIT + file LICENSE | 99 (5) | 26; 100% | 5 of 8; 0.2 d | 69; nothing more | nothing | use, when peek#5 takes Camtrap DP |
| R2camtrapdp | 2.1.0, 2026-11-24; OK 13 | 1,851; 0 | MIT + file LICENSE | 153 (3) | 7; none published | none opened | 48; nothing more | nothing | not taken |
| frictionless | 2.0.1, 2026-10-29; OK 13 | 13,270; 2 | MIT + file LICENSE | 493 (4); 0 sweep, 4 bot | 24; 100% | 2 of 2; 0.2 d | 39; nothing more | nothing | comes with camtrapdp |
| camtrapR | 3.1.1, 2026-11-17; OK 13 | 16,916; 0 | GPL (>= 2) | repo is behind CRAN: not its home | 27; 67.3% | 5 of 7; 22.8 d | 95; ExifTool, GDAL | needs ExifTool | build; read as a reference |
| wildrtrax | not on CRAN | not on r-universe | MIT + file LICENSE | 143 (4); 0 sweep, 2 bot | 6; 70.5% | 7 of 11; 1 d | 70; GDAL, ImageMagick | not on CRAN | out of peek: a fetch |
| rgbif | 3.9.0, 2026-10-05; OK 13 | 118,144; 13 | MIT + file LICENSE | 18 (2); 0 sweep, 23 bot | 72; 62.9% | 6 of 11; 1 d | 42; nothing more | nothing | out of peek: a fetch |
| naturecounts | not on CRAN | r-universe: 0 dependents | GPL-3 | 10 (1) | 14; none published | 2 of 2; 4.8 d | 57; nothing more | not on CRAN | out of peek: a fetch |
| bisonpictools | not on CRAN | not on r-universe | Apache License (>= 2) | 33 (2); 7 sweep, 3 bot | 27; 100% | none opened | 104; GDAL, Stan; plus whatever chktemplate, mcmcdata and timer would add | needs Stan; not on CRAN; untested: what chktemplate, mcmcdata, timer would bring | not taken; read as a reference |
| our own | | | | | | | | | build |
<!-- end table -->

- **camtrapdp** reads and checks the Camtrap DP standard, which #5 names as one of two that the
  detection-record table maps to. It is on CRAN with clean checks, MIT, publishes complete
  coverage, and answered 5 of 8 outside issues, half of those within a day. It is at 0.6.1,
  and its NEWS shows `read_camtrapdp()` changing what it returns between versions as the
  standard moves, so peek calls it in one place and converts at once to its own table.
- **camtraptor** and **camtrapR** both go on to build what peek builds: record tables, effort,
  detection histories. They are the two best references for how others have done it.
  camtraptor is not on CRAN, and camtrapR installs 94 packages and needs ExifTool. Neither
  model of a survey covers electrofishing passes or PCR replicates, which is peek's point.
- **wildrtrax**, **rgbif** and **naturecounts** are clients for web services. Fetching is not
  peek's subject (`boundary.md`), so they are #5's question for the fetching side. The first-user repo uses
  rgbif for species names, which is the open taxonomy question in `boundary.md`.
- **bisonpictools** is built for one species' camera programme and is not on CRAN. It is worth
  reading for how its authors define an independent event.
- **Our own:** the first-user repo's `wi_bundle_read.R` and `wi_checks.R` already read and check Wildlife
  Insights bundles, with tests. They move into peek.

## Fitting

<!-- table: fitting -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| unmarked | 1.5.2, 2026-08-20; OK 13 | 111,811; 6 | GPL (>= 3) | 23 (3) | 42; none published | 6 of 6; 0.5 d | 7; compiled | nothing | wrap: confirmed for occupancy (peek#3); multi-scale is our own (peek#11) |
| ubms | 1.2.9, 2026-04-22; OK 8, NOTE 5 | 7,307; 0 | GPL (>= 3) | 7 (2) | 24; 90.6% | 3 of 4; 0.3 d | 56; compiled, Stan | needs Stan | not taken |
| spOccupancy | 0.8.2, 2026-10-07; OK 13 | 10,725; 0 | GPL (>= 3) | 43 (3) | 37; 69.9% | 7 of 7; 3 d | 15; compiled | nothing | second, if a spatial or multi-species model is needed |
| flocker | 1.1-0, 2026-10-16; OK 13 | 3,721; 0 | BSD_3_clause + file LICENSE | 110 (4) | 19; 93.9% | 6 of 6; 4.4 d | 78; Stan | needs Stan | not taken |
| occumb | 1.3.0, 2026-04-06; OK 13 | 5,813; 0 | GPL (>= 3) | 34 (3) | 16; 73.7% | none opened | 11; JAGS | needs JAGS | not taken |
| eDNAoccupancy | not on CRAN | not on r-universe | file LICENSE | 0 (0) | 0; none published | none opened | 31; nothing more | unmaintained; not on CRAN; untested: licence terms (only a licence file is named) | not taken |
| msocc | not on CRAN | not on r-universe | None. | 0 (0) | 0; none published | none opened | 28; nothing more | no licence stated; unmaintained; not on CRAN | not taken |
| nimbleEcology | 0.5.0, 2024-06-27; OK 13 | 4,842; 0 | GPL-3 | 0 (0) | 9; none published | 1 of 2; 0.3 d | 14; nothing more | unmaintained | not taken |
| detect | 0.5-2, 2026-09-01; OK 13 | 7,226; 0 | GPL-2 | 8 (1) | 1; 72% | none opened | 2; nothing more | nothing | not taken |
| Hmsc | 3.3-7, 2025-08-28; OK 8, NOTE 5 | 26,110; 0 | GPL-3 or file LICENSE | 38 (1) | 9; none published | 17 of 27; 0.1 d | 39; nothing more | nothing | not taken |
| FSA | 0.10.2, 2026-11-27; OK 13 | 234,080; 9 | GPL (>= 2) | 23 (2) | 36; 87.8% | 2 of 3; 0.5 d | 70; nothing more | nothing | build, tested against it (peek#12; in Suggests as the oracle) |
| overlap | 0.3.9, 2024-01-19; OK 13 | 18,157; 1 | GPL (>= 3) | no repo read | no repo read | no repo read | 10; compiled, GDAL | nothing; untested: unmaintained | build, tested against it (peek#13; in Suggests as an oracle) |
| activity | 1.3.4, 2023-09-27; OK 11, NOTE 2 | 11,809; 1 | GPL-3 | 0 (0) | 0; none published | none opened | 1; nothing more | unmaintained | build, tested against it (peek#13; in Suggests as an oracle) |
| iNEXT | 3.0.2, 2025-07-30; OK 13 | 71,255; 2 | GPL (>= 3) | 0 (0) | 2; none published | 1 of 2; 0 d | 23; compiled | nothing | wrap, its two intervals not as given (peek#14; in Suggests) |
| iNEXT.3D | 1.0.12, 2025-10-31; OK 13 | 8,192; 2 | GPL (>= 3) | 1 (1) | 2; none published | 0 of 1 | 45; compiled | nothing | not taken |
| vegan | 2.7-8, 2026-11-18; OK 13 | 1,528,210; 181 | GPL-2 | 383 (10) | 21; 52.6% | 23 of 33; 0.1 d | 1; compiled | nothing | not taken |
| lme4 | 2.1-0, 2026-10-23; OK 11, ERROR 2 | 8,386,803; 347 | GPL (>= 2) | 839 (17); 0 sweep, 18 bot | 99; none published | 14 of 18; 0.1 d | 7; compiled | CRAN check error | not taken |
| MuMIn | 1.48.19, 2026-03-27; OK 13 | 261,340; 16 | GPL-2 | no repo read | no repo read | no repo read | 1; nothing more | nothing | not taken |
| embr | not on CRAN | r-universe: 4 dependents | MIT + file LICENSE | 104 (4); 8 sweep, 17 bot | 35; 54.1% | 1 of 1; 0.3 d | 67; nothing more; plus whatever mcmcdata would add | not on CRAN; untested: what mcmcdata would bring | not taken now |
| jmbr | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 8 (1); 25 sweep, 28 bot | 6; 87.5% | none opened | 70; JAGS; plus whatever mcmcdata and timer would add | needs JAGS; not on CRAN; untested: what mcmcdata, timer would bring | not taken now |
| smbr | not on CRAN | r-universe: 1 dependents | MIT + file LICENSE | 8 (1); 7 sweep, 5 bot | 6; 90% | none opened | 85; Stan; plus whatever mcmcdata and timer would add | needs Stan; not on CRAN; untested: what mcmcdata, timer would bring | not taken now |
| smbr2 | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 46 (3); 4 sweep, 0 bot | 12; none published | none opened | 87; Stan; plus whatever cmdstanr, mcmcdata and timer would add | needs Stan; not on CRAN; untested: what cmdstanr, mcmcdata, timer would bring | not taken now |
| tmbr | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 4 (1); 8 sweep, 6 bot | 5; 74% | none opened | 71; nothing more; plus whatever mcmcdata and timer would add | not on CRAN; untested: what mcmcdata, timer would bring | not taken now |
| mcmcr | 0.7.0, 2026-08-30; OK 8, NOTE 5 | 5,570; 1 | MIT + file LICENSE | 20 (2); 10 sweep, 11 bot | 55; 87.9% | none opened | 26; nothing more | nothing | not taken now |
| mcmcderive | not on CRAN | r-universe: 9 dependents | MIT + file LICENSE | 0 (0); 7 sweep, 5 bot | 3; 99.3% | none opened | 27; nothing more | unmaintained; not on CRAN | not taken now |
| universals | 0.0.5, 2022-09-22; OK 8, NOTE 5 | 7,800; 4 | MIT + file LICENSE | 0 (0); 7 sweep, 5 bot | 14; 52.2% | none opened | 0; nothing more | unmaintained | not taken now |
| term | 0.4.0, 2026-08-30; OK 13 | 5,937; 2 | MIT + file LICENSE | 52 (2); 30 sweep, 8 bot | 41; 94.9% | none opened | 8; nothing more | nothing | not taken now |
| nlist | 0.5.0, 2026-08-27; OK 13 | 5,657; 2 | MIT + file LICENSE | 12 (1); 9 sweep, 9 bot | 41; 88.8% | none opened | 25; nothing more | nothing | not taken now |
| extras | 0.10.0, 2026-07-15; OK 13 | 7,063; 3 | MIT + file LICENSE | 362 (3); 8 sweep, 13 bot | 52; 97.1% | none opened | 4; nothing more | nothing | not taken now |
| newdata | 0.1.0, 2026-11-07; OK 13 | 658; 0 | MIT + file LICENSE | 22 (1); 26 sweep, 25 bot | 13; 95.4% | none opened | 28; nothing more | nothing | not taken now |
| rescale | not on CRAN | r-universe: 8 dependents | MIT + file LICENSE | 1 (1); 7 sweep, 3 bot | 6; 91.7% | none opened | 15; nothing more | not on CRAN | not taken now |
| our own | | | | | | | | | build, for multi-scale occupancy, removal and activity overlap |
<!-- end table -->

**Occupancy.** unmarked is the lead: on CRAN with clean checks on all 13 platforms, 7 packages
installed, three people committing, all 4 outside issues answered, and it fits single-season
occupancy (`occu()`), multi-scale occupancy (`goccu()`) and removal (`multinomPois()`). Its
NEWS for 1.5.0 and 1.5.1 records an overhaul of the fit object's methods and says saved fits
from older versions may stop working, which is the reason to wrap and not to hand its objects
through. The first-user repo measured that `goccu()` enumerates every on-off pattern across primary
periods, so its work doubles with each period, and holds a product form of the same likelihood
that agrees to 1e-10. At 23 samples a site `goccu()` held 6.2 GB after five minutes with no
result, so the product form is the fit and `goccu()` its oracle at small sample counts (#11).
spOccupancy is the second backend if a spatial or multi-species model is needed; none is listed.

ubms and flocker need Stan. occumb needs JAGS and failed CRAN's checks on two
platforms. eDNAoccupancy and msocc are not on CRAN, have no test files and had no commit by a
person in the year; msocc states no licence. nimbleEcology had no commit by a person in the
year and was last on CRAN in June 2024. detect and Hmsc fit models no issue lists.

**Removal.** FSA is healthy (clean checks, 36 test files, 9 CRAN packages need it) but
installs 63 packages for one function peek would call. Removal estimators are closed-form or a
short likelihood, so peek builds them and tests against `FSA::removal()` and
`unmarked::multinomPois()`.

**Activity overlap.** activity is ruled out as unmaintained: last published in September 2023,
with no commit by a person in the year. overlap was last
published in January 2024, and CRAN names no repository for it, so its activity could not be
read. The estimators are kernel densities on a circle. peek builds them and tests against both
packages (#13): its density is theirs to 1e-10, and its two estimators are overlap's to 1e-6
where that package reads the densities at each detection.

**Richness and coverage.** iNEXT's estimators are intricate and widely used (70,015 downloads in
the year), so peek wraps it. Two cautions: the repo CRAN names is a fork of the original, with
no commit by a person in the year, and it has 2 test files. #14's simulations are the test it
does not carry. They found its two estimates sound inside a measured range and its two
intervals not (`recovery.md`, "Richness and coverage"): the estimates are kept, and the
intervals are replaced and left out.

**The model-builder family** (embr, jmbr, smbr, smbr2, tmbr, with mcmcr, mcmcderive,
universals, term, nlist, extras, newdata and rescale). These are a framework for writing a
model in JAGS, Stan or TMB code and working with its posterior samples. Taking it means
writing our own models on it, so it is a way to build, not a package to wrap. The five fitting
packages are not on CRAN; jmbr needs JAGS, and smbr and smbr2 need Stan. The helpers
are mostly on CRAN, MIT and well tested (extras publishes 97.1% coverage). None is taken now,
because every model listed (#3, #11 to #14) has a wrapped package or a short likelihood. They come back if one
finds a model nothing fits. newdata, for prediction grids, is not needed for now: tables made from a fit
live on the fit, and `predict()` takes a data frame (`boundary.md`, question 5).

If that happens, a question to its authors would settle faster than measuring which of smbr
and smbr2 a new model should start on: smbr2 has 46 commits by people in the year and no
release, smbr has 8 and one release from 2018.

lme4, MuMIn and vegan are used in the first-user repo for models no issue lists.

## Simulation

<!-- table: simulation -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| ssdsims | not on CRAN | r-universe: 0 dependents | Apache License (== 2.0) or file LICENSE | 147 (4); 21 sweep, 11 bot | 44; 88.4% | none opened | 72; nothing more | not on CRAN | not taken; read as a reference |
| our own | | | | | | | | | build |
<!-- end table -->

ssdsims is a worked example of testing a method by simulation, for a different kind of model.
It is not on CRAN and installs 68 packages. peek's simulations draw detections from known
occupancy and detection probabilities with base R, so there is nothing to depend on. It is
worth reading for how it organises scenarios.

## Argument checks

<!-- table: argument checks -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| chk | 0.11.0, 2026-09-03; OK 13 | 207,535; 31 | MIT + file LICENSE | 118 (3); 34 sweep, 31 bot | 80; 97.7% | 1 of 1; 0.1 d | 3; nothing more | nothing | use |
| checkmate | 2.3.4, 2026-02-03; OK 13 | 9,526,394; 602 | BSD_3_clause + file LICENSE | 1 (1) | 65; 97.1% | 4 of 11; 6.5 d | 1; compiled | nothing | not taken |
| rlang | 1.3.0, 2026-07-05; OK 5, NOTE 8 | 30,182,784; 4151 | MIT + file LICENSE | 202 (10); 0 sweep, 1 bot | 83; 84.9% | 15 of 37; 0.6 d | 0; compiled | nothing | not taken |
| our own | | | | | | | | | not taken |
<!-- end table -->

chk is on CRAN with clean checks, MIT, installs 3 packages, publishes 97.7% coverage and is
needed by 31 CRAN packages. checkmate is used far more widely and is lighter still, but had
one commit by a person in the year. Writing our own would mean a helper file every package of
ours then copies. chk's NEWS shows it retiring functions slowly, by soft deprecation first; it
is still below 1.0.

## Our own

<!-- table: our own -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| crate | not on CRAN | not on r-universe | MIT + file LICENSE | 333 (1); 28 sweep, 25 bot | 32; none published | none opened | 39; nothing more | nothing | use |
| bag | not on CRAN | not on r-universe | MIT + file LICENSE | 94 (2); 28 sweep, 12 bot | 17; none published | none opened | 99; GDAL | nothing | not a dependency |
| flick | not on CRAN | not on r-universe | MIT + file LICENSE | 157 (1); 20 sweep, 3 bot | 16; none published | none opened | 40; nothing more | nothing | not a dependency |
| knowledge | not on CRAN | not on r-universe | MIT + file LICENSE | 2587 (2); 101 sweep, 75 bot | 65; none published | none opened | 56; GDAL | nothing | wrap: one call from the electrofishing reader (peek#26; in Suggests) |
<!-- end table -->

crate holds the detection-record schema (owner, 2026-11-15) and peek reads to that shape with
its functions. It is not on CRAN, so while peek imports it peek cannot go to CRAN either. bag
fetches the files peek reads and is not a dependency. flick has no repo yet.

## What the survey could not read

- **overlap** and **MuMIn** have no repository that CRAN names, so their commits, tests and
  replies were not measured. A copy of overlap on GitHub is behind CRAN (0.3.5 against 0.3.9) and
  was left out for that reason.
- **Who is outside a repo** is GitHub's word, not ours. It counts a past contributor as tied
  to the repo however long ago they contributed.
- **Breaking changes** were read by hand from NEWS for camtrapdp, unmarked, chk and FSA, and
  not for iNEXT.
- **Sweeps** are found only among the candidates, so a sweep that touched fewer than three of
  them is counted as ordinary work. Two packages that got the same housekeeping in the year
  and nothing else now both read as unmaintained (universals, mcmcderive); with sweeps matched
  by the day alone, one of them had not.
- **Recovery of known values**, the deciding test for a model, is `recovery.md`'s: #3 for
  occupancy, #11 to #14 for the rest.

## Measuring again

```bash
Rscript data-raw/dependencies_measure.R
python3 data-raw/dependencies_tables.py
Rscript data-raw/dependencies_fail_check.R
```

The first rewrites `dependencies.csv` and the day's log, in about five and a half minutes.
The second runs `data-raw/dependencies_rule_check.R` and then rewrites the tables above in
place. It stops if the check fails, if a candidate has no verdict, or if one marked "use" has
a clause that fired or went untested. The check recomputes the rule from the file, writes into
each passing row what a failed read would have left to show the clause comes out untested and
not passed, and runs a list of known answers through the function that writes the rule's
columns: one for every word and package the rule matches on, and the thresholds and the
requirement grammar at their edges. The third, about four minutes, takes the measuring
script's twelve reads from its own text, makes each of the ten that fill a column fail for
real on three candidates, and holds the check's picture of a failed read to what the script
wrote and the tables printed. It also leaves one repo's commits unread to see what that does
to the owner's other repos. Run it after changing the measuring script. After changing the
rule, `python3 data-raw/dependencies_rule_mutate.py` restores one defect at a time in a copy of
it and reports any the check does not notice. The prose is not rewritten: after a new measurement,
read it against the tables. Downloads, commits, response times, last push, coverage and CRAN
check results move with the day. Licence, what a package needs and the fork and mirror flags
do not, short of a release.
