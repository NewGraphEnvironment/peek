# The packages peek could build on: use, wrap or build

**Verified:** 2026-11-15 · **Issues:** #7 (first worked example of the dependency rule proposed in
soul); it feeds #2, #3 and #5 · **Produced by:** `data-raw/dependencies_measure.R` over
`data-raw/dependencies_candidates.csv`, which writes `dependencies.csv`; the tables below are
written from that file by `data-raw/dependencies_tables.py`; the rule is `data-raw/dependencies_rule.R` · **Log:**
`data-raw/logs/dependencies_measure/20261115_*` · **Status:** reading, simulation and argument
checks settled; every fitting verdict is provisional until #3's recovery test.

## What was decided

peek takes two dependencies now: **chk** for argument checks and our own **crate** for the
detection-record schema. It takes **camtrapdp** if #5 decides peek reads Camtrap DP. For
fitting it wraps **unmarked** (occupancy, multi-scale occupancy) and **iNEXT** (richness and
coverage), and builds its own removal and activity-overlap estimators, each tested against the
published package it replaces. All four fitting choices are provisional: #3 simulates surveys
from known values, and a package that does not recover them is replaced whatever it scored
here. Readers, events, effort, detection histories and simulations are our own.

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
candidate is ruled out. peeking already holds the readers, the checks and one likelihood,
which is what makes building cheap in those places.

`data-raw/dependencies_rule.R` applies the clauses to every candidate, so the "ruled out of
use by" column in each table is the rule and not a judgement. A clause that could not be
tested from what was read is listed as untested, and is not a pass:

<!-- table: clauses -->
| clause | candidates | which |
|---|---|---|
| not on CRAN | 14 | camtraptor, wildrtrax, naturecounts, bisonpictools, eDNAoccupancy, msocc, embr, jmbr, smbr, smbr2, tmbr, mcmcderive, rescale, ssdsims |
| needs a separate install | 8 | camtrapR, bisonpictools, ubms, flocker, occumb, jmbr, smbr, smbr2 |
| unmaintained | 5 | eDNAoccupancy, msocc, nimbleEcology, activity, mcmcderive |
| CRAN check error | 3 | occumb, lme4, rlang |
| no licence stated | 1 | msocc |
| no public source read | 1 | flick |
| **any clause** | **23 of 47** | |
| a clause that could not be tested | 3 | eDNAoccupancy, overlap, flick |
<!-- end table -->

Two clauses changed once the measurements were in, one is applied by name only, and one
should change:

- **"A system library beyond a compiler" became "something the user installs apart from R
  packages":** JAGS, Stan, ExifTool, Python. As first written it would have caught every
  package that reaches libxml2 or GDAL, which CRAN's binaries carry. It is matched by name, in
  a requirement that is not marked optional or in a package the candidate brings (rjags, rstan,
  cmdstanr). So it does not see a package that compiles models at run time by other means:
  nimbleEcology through nimble, tmbr through TMB. Both are ruled out by other clauses.
- **The licence clause reads the licence's name.** A name that says non-commercial rules a
  candidate out. Where only a licence file is named, the terms are untested.
- **A fork counts only where CRAN does not name it as the home.** CRAN names a fork for iNEXT
  and iNEXT.3D.
- **The CRAN check clause is too blunt.** rlang and lme4 each showed an ERROR on 2 of CRAN's
  13 platforms on the day, which rules out two of the most used packages in R. peek needs
  neither, so nothing turns on it here, but the clause should count an ERROR that persists.

overlap is the case of an untested clause that matters: CRAN names no repository for it, so
its commits were not read and "unmaintained" could not be tested, though its last CRAN release
is from January 2024.

## How to read the tables

Each number was read on 2026-11-15, over the 12 months before it unless the column says
otherwise. "Not read" means the read failed or there was nothing to read from, never zero.

- **Commits by people** leaves out commits by bots, and commits that are one change landing in
  three or more of an organisation's repos on one day (a sweep). Authors are the distinct
  people behind what is left. A last-push date measures none of this: one organisation's
  110 public repos include 26 last pushed on the same day, 2026-10-13. In the two looked at,
  that push was a bot raising a version number, the day after one person changed the CI setup
  in 13 of the candidates here.
- **Outside issues and pull requests answered** counts, over 24 months and among the newest 50
  of each, those opened by a person who did not commit to the repo in the last year, and how
  many got a reply from anyone else, or were merged by anyone else. Items opened by bots are
  left out. The median
  is days to that first reply. The counts are small for most candidates.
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
| camtraptor | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 418 (5) | 14; 92.9% | 18 of 20; 2.9 d | 98; GDAL | not on CRAN | build; read as a reference |
| camtrapdp | 0.6.1, 2026-10-23; OK 13 | 6,357; 1 | MIT + file LICENSE | 99 (5) | 26; 100% | 7 of 10; 0.2 d | 65; nothing more | nothing | use, when peek#5 takes Camtrap DP |
| R2camtrapdp | 2.0.0, 2026-06-29; OK 13 | 1,349; 0 | MIT + file LICENSE | 122 (3) | 3; none published | 1 of 2; 53 d | 44; nothing more | nothing | not taken |
| frictionless | 2.0.1, 2026-10-29; OK 13 | 12,538; 2 | MIT + file LICENSE | 499 (4); 0 sweep, 4 bot | 24; 100% | 2 of 2; 0.2 d | 35; nothing more | nothing | comes with camtrapdp |
| camtrapR | 3.1.0, 2026-07-28; OK 13 | 17,609; 0 | GPL (>= 2) | 47 (1) | 27; 67.3% | 6 of 9; 12.6 d | 94; ExifTool, GDAL | needs ExifTool | build; read as a reference |
| wildrtrax | not on CRAN | not on r-universe | MIT + file LICENSE | 158 (4); 0 sweep, 2 bot | 6; 70.5% | 15 of 22; 1 d | 66; GDAL, ImageMagick | not on CRAN | out of peek: a fetch |
| rgbif | 3.9.0, 2026-10-05; OK 13 | 122,169; 12 | MIT + file LICENSE | 21 (2); 0 sweep, 23 bot | 72; 62.9% | 8 of 15; 1 d | 42; nothing more | nothing | out of peek: a fetch |
| naturecounts | not on CRAN | r-universe: 0 dependents | GPL-3 | 23 (1) | 14; none published | 8 of 10; 3 d | 51; nothing more | not on CRAN | out of peek: a fetch |
| bisonpictools | not on CRAN | not on r-universe | Apache License (>= 2) | 30 (2); 3 sweep, 3 bot | 27; 100% | none opened | 100; Stan, GDAL; plus whatever chktemplate, mcmcdata and timer would add | needs Stan; not on CRAN | not taken; read as a reference |
| our own | | | | | | | | | build |
<!-- end table -->

- **camtrapdp** reads and checks the Camtrap DP standard, which #5 names as one of two that the
  detection-record table maps to. It is on CRAN with clean checks, MIT, publishes complete
  coverage, and answered 7 of 10 outside issues, half of those within a day. It is at 0.6.1,
  and its NEWS shows `read_camtrapdp()` changing what it returns between versions as the
  standard moves, so peek calls it in one place and converts at once to its own table.
- **camtraptor** and **camtrapR** both go on to build what peek builds: record tables, effort,
  detection histories. They are the two best references for how others have done it.
  camtraptor is not on CRAN, and camtrapR installs 94 packages and needs ExifTool. Neither
  model of a survey covers electrofishing passes or PCR replicates, which is peek's point.
- **wildrtrax**, **rgbif** and **naturecounts** are clients for web services. Fetching is not
  peek's subject (`boundary.md`), so they are #5's question for the fetching side. peeking uses
  rgbif for species names, which is the open taxonomy question in `boundary.md`.
- **bisonpictools** is built for one species' camera programme and is not on CRAN. It is worth
  reading for how its authors define an independent event.
- **Our own:** peeking's `wi_bundle_read.R` and `wi_checks.R` already read and check Wildlife
  Insights bundles, with tests. They move into peek.

## Fitting

<!-- table: fitting -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| unmarked | 1.5.2, 2026-08-20; OK 13 | 115,206; 6 | GPL (>= 3) | 20 (3) | 42; none published | 5 of 5; 0.8 d | 7; compiled | nothing | wrap (provisional) |
| ubms | 1.2.9, 2026-04-22; OK 8, NOTE 5 | 8,015; 0 | GPL (>= 3) | 2 (2) | 24; 90.6% | 2 of 3; 1 d | 56; compiled, Stan | needs Stan | not taken |
| spOccupancy | 0.8.2, 2026-10-07; OK 13 | 10,318; 0 | GPL (>= 3) | 29 (2) | 30; 69.9% | 6 of 6; 4.5 d | 15; compiled | nothing | wrap, second (provisional) |
| flocker | 1.1-0, 2026-10-16; OK 13 | 3,395; 0 | BSD_3_clause + file LICENSE | 108 (3) | 19; 93.6% | 6 of 6; 4.4 d | 72; Stan | needs Stan | not taken |
| occumb | 1.3.0, 2026-04-06; OK 11, ERROR 2 | 5,368; 0 | GPL (>= 3) | 34 (3) | 16; 73.7% | 2 of 2; 0.6 d | 11; JAGS | CRAN check error; needs JAGS | not taken |
| eDNAoccupancy | not on CRAN | not on r-universe | file LICENSE | 0 (0) | 0; none published | none opened | 31; nothing more | unmaintained; not on CRAN; untested: licence terms (only a licence file is named) | not taken |
| msocc | not on CRAN | not on r-universe | None. | 0 (0) | 0; none published | none opened | 28; nothing more | no licence stated; unmaintained; not on CRAN | not taken |
| nimbleEcology | 0.5.0, 2024-06-27; OK 13 | 5,735; 0 | GPL-3 | 0 (0) | 9; none published | 2 of 7; 2.1 d | 14; nothing more | unmaintained | not taken |
| detect | 0.5-2, 2026-09-01; OK 13 | 7,120; 0 | GPL-2 | 8 (1) | 1; 72% | none opened | 2; nothing more | nothing | not taken |
| Hmsc | 3.3-7, 2025-08-28; OK 8, NOTE 5 | 27,898; 0 | GPL-3 or file LICENSE | 25 (1) | 8; none published | 16 of 26; 0.1 d | 39; nothing more | nothing | not taken |
| FSA | 0.10.1, 2026-01-10; OK 13 | 239,040; 9 | GPL (>= 2) | 12 (1) | 36; 87.8% | 3 of 4; 0.1 d | 63; nothing more | nothing | build, tested against it (provisional) |
| overlap | 0.3.9, 2024-01-19; OK 13 | 19,754; 1 | GPL (>= 3) | no repo read | no repo read | no repo read | 10; compiled, GDAL | nothing; untested: unmaintained | build, tested against it (provisional) |
| activity | 1.3.4, 2023-09-27; OK 11, NOTE 2 | 12,806; 1 | GPL-3 | 0 (0) | 0; none published | 0 of 5 | 1; nothing more | unmaintained | build, tested against it (provisional) |
| iNEXT | 3.0.2, 2025-07-30; OK 13 | 70,015; 2 | GPL (>= 3) | 0 (0) | 2; none published | 1 of 2; 0 d | 23; compiled | nothing | wrap (provisional) |
| iNEXT.3D | 1.0.12, 2025-10-31; OK 13 | 8,699; 2 | GPL (>= 3) | 0 (0) | 2; none published | 0 of 1 | 40; compiled | nothing | not taken |
| vegan | 2.7-6, 2026-08-31; OK 8, NOTE 5 | 1,548,840; 179 | GPL-2 | 368 (9) | 19; 52% | 23 of 33; 0.1 d | 1; compiled | nothing | not taken |
| lme4 | 2.1-0, 2026-10-23; OK 11, ERROR 2 | 8,350,464; 341 | GPL (>= 2) | 895 (12); 0 sweep, 18 bot | 99; none published | 20 of 21; 0.1 d | 7; compiled | CRAN check error | not taken |
| MuMIn | 1.48.19, 2026-03-27; OK 13 | 264,290; 16 | GPL-2 | no repo read | no repo read | no repo read | 1; nothing more | nothing | not taken |
| embr | not on CRAN | r-universe: 4 dependents | MIT + file LICENSE | 105 (4); 7 sweep, 17 bot | 35; 54.1% | 1 of 1; 0.3 d | 61; nothing more; plus whatever mcmcdata would add | not on CRAN | not taken now |
| jmbr | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 9 (2); 26 sweep, 30 bot | 6; 87.5% | 0 of 2 | 64; JAGS; plus whatever mcmcdata and timer would add | needs JAGS; not on CRAN | not taken now |
| smbr | not on CRAN | r-universe: 1 dependents | MIT + file LICENSE | 9 (2); 6 sweep, 5 bot | 6; 90% | 3 of 10; 3.7 d | 79; Stan; plus whatever mcmcdata and timer would add | needs Stan; not on CRAN | not taken now |
| smbr2 | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 48 (3); 2 sweep, 0 bot | 12; none published | 1 of 2; 146.9 d | 81; Stan; plus whatever cmdstanr, mcmcdata and timer would add | needs Stan; not on CRAN | not taken now |
| tmbr | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 5 (1); 7 sweep, 6 bot | 5; 74% | 0 of 1 | 65; nothing more; plus whatever mcmcdata and timer would add | not on CRAN | not taken now |
| mcmcr | 0.7.0, 2026-08-30; OK 8, NOTE 5 | 5,246; 1 | MIT + file LICENSE | 21 (2); 9 sweep, 11 bot | 55; 87.9% | 1 of 1; 0.1 d | 19; nothing more | nothing | not taken now |
| mcmcderive | not on CRAN | r-universe: 9 dependents | MIT + file LICENSE | 0 (0); 7 sweep, 5 bot | 3; 99.3% | 1 of 1; 0.7 d | 20; nothing more | unmaintained; not on CRAN | not taken now |
| universals | 0.0.5, 2022-09-22; OK 8, NOTE 5 | 7,656; 4 | MIT + file LICENSE | 1 (1); 6 sweep, 5 bot | 14; 52.2% | 1 of 1; 0 d | 0; nothing more | nothing | not taken now |
| term | 0.4.0, 2026-08-30; OK 13 | 5,608; 2 | MIT + file LICENSE | 59 (2); 25 sweep, 8 bot | 41; 94.9% | none opened | 8; nothing more | nothing | not taken now |
| nlist | 0.5.0, 2026-08-27; OK 13 | 5,319; 2 | MIT + file LICENSE | 14 (1); 7 sweep, 9 bot | 41; 88.8% | none opened | 18; nothing more | nothing | not taken now |
| extras | 0.10.0, 2026-07-15; OK 13 | 6,884; 3 | MIT + file LICENSE | 365 (3); 5 sweep, 13 bot | 52; 97.1% | 1 of 2; 0.6 d | 4; nothing more | nothing | not taken now |
| newdata | 0.1.0, 2026-11-07; OK 13 | 272; 0 | MIT + file LICENSE | 23 (1); 26 sweep, 26 bot | 13; 95.4% | 0 of 1 | 22; nothing more | nothing | not taken now |
| rescale | not on CRAN | r-universe: 8 dependents | MIT + file LICENSE | 3 (1); 5 sweep, 3 bot | 6; 91.7% | none opened | 8; nothing more | not on CRAN | not taken now |
| our own | | | | | | | | | build, for removal and activity overlap |
<!-- end table -->

**Occupancy.** unmarked is the lead: on CRAN with clean checks on all 13 platforms, 7 packages
installed, three people committing, all 5 outside issues answered, and it fits single-season
occupancy (`occu()`), multi-scale occupancy (`goccu()`) and removal (`multinomPois()`). Its
NEWS for 1.5.0 and 1.5.1 records an overhaul of the fit object's methods and says saved fits
from older versions may stop working, which is the reason to wrap and not to hand its objects
through. peeking measured that `goccu()` enumerates every on-off pattern across primary
periods, so its work doubles with each period, and holds a product form of the same likelihood
that agrees to 1e-10; that is the build alternative if #3 needs many periods. spOccupancy is
the second backend if #3 needs spatial or multi-species models.

ubms and flocker need Stan. occumb needs JAGS and failed CRAN's checks on two
platforms. eDNAoccupancy and msocc are not on CRAN, have no test files and had no commit by a
person in the year; msocc states no licence. nimbleEcology had no commit by a person in the
year and was last on CRAN in June 2024. detect and Hmsc fit models #3 does not list.

**Removal.** FSA is healthy (clean checks, 36 test files, 9 CRAN packages need it) but
installs 63 packages for one function peek would call. Removal estimators are closed-form or a
short likelihood, so peek builds them and tests against `FSA::removal()` and
`unmarked::multinomPois()`.

**Activity overlap.** activity is ruled out as unmaintained: last published in September 2023,
no commit by a person in the year, none of 5 outside issues answered. overlap was last
published in January 2024, and CRAN names no repository for it, so its activity could not be
read. The estimators are kernel densities on a circle. peek builds them and tests against both
packages.

**Richness and coverage.** iNEXT's estimators are intricate and widely used (70,015 downloads in
the year), so peek wraps it. Two cautions: the repo CRAN names is a fork of the original, with
no commit by a person in the year, and it has 2 test files. #3's simulations are the test it
does not carry.

**The model-builder family** (embr, jmbr, smbr, smbr2, tmbr, with mcmcr, mcmcderive,
universals, term, nlist, extras, newdata and rescale). These are a framework for writing a
model in JAGS, Stan or TMB code and working with its posterior samples. Taking it means
writing our own models on it, so it is a way to build, not a package to wrap. The five fitting
packages are not on CRAN; jmbr needs JAGS, and smbr and smbr2 need Stan. The helpers
are mostly on CRAN, MIT and well tested (extras publishes 97.1% coverage). None is taken now,
because every model #3 lists has a wrapped package or a short likelihood. They come back if #3
finds a model nothing fits. newdata, for prediction grids, comes back sooner if tables made
from a fit become functions (`boundary.md`, question 5).

If that happens, a question to its authors would settle faster than measuring which of smbr
and smbr2 a new model should start on: smbr2 has 48 commits by people in the year and no
release, smbr has 9 and one release from 2018.

lme4, MuMIn and vegan are used in peeking for models #3 does not list.

## Simulation

<!-- table: simulation -->
| package | CRAN: version, published; checks | downloads in a year; CRAN packages that need it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; what else it needs | ruled out of use by | verdict |
|---|---|---|---|---|---|---|---|---|---|
| ssdsims | not on CRAN | r-universe: 0 dependents | Apache License (== 2.0) or file LICENSE | 176 (4); 16 sweep, 15 bot | 44; 88.4% | none opened | 68; nothing more | not on CRAN | not taken; read as a reference |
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
| chk | 0.11.0, 2026-09-03; OK 13 | 227,585; 31 | MIT + file LICENSE | 132 (3); 24 sweep, 33 bot | 80; 97.7% | 2 of 2; 6.4 d | 3; nothing more | nothing | use |
| checkmate | 2.3.4, 2026-02-03; OK 13 | 9,375,743; 592 | BSD_3_clause + file LICENSE | 1 (1) | 65; 97.1% | 8 of 25; 88.7 d | 1; compiled | nothing | not taken |
| rlang | 1.3.0, 2026-07-05; OK 4, NOTE 7, ERROR 2 | 29,851,167; 4061 | MIT + file LICENSE | 215 (11); 0 sweep, 1 bot | 83; 84.9% | 17 of 28; 0.7 d | 0; compiled | CRAN check error | not taken |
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
| crate | not on CRAN | not on r-universe | MIT + file LICENSE | 260 (1); 0 sweep, 16 bot | 26; none published | none opened | 35; nothing more | nothing | use |
| bag | not on CRAN | not on r-universe | MIT + file LICENSE | 109 (2); 0 sweep, 12 bot | 17; none published | none opened | 95; GDAL | nothing | not a dependency |
| flick | not on CRAN | not read | not read | no repo read | no repo read | no repo read | not read | no public source read; untested: the repo could not be read | not a dependency |
<!-- end table -->

crate holds the detection-record schema (owner, 2026-11-15) and peek reads to that shape with
its functions. It is not on CRAN, so while peek imports it peek cannot go to CRAN either. bag
fetches the files peek reads and is not a dependency. flick has no repo yet.

## What the survey could not read

- **overlap** and **MuMIn** have no repository that CRAN names, so their commits, tests and
  replies were not measured. A copy of overlap on GitHub is behind CRAN (0.3.5 against 0.3.9) and
  was left out for that reason.
- **Commit authors without a GitHub account** are counted as people by the name on the commit,
  but cannot be matched to the login on an issue, so an issue they opened counts as an
  outsider's.
- **Breaking changes** were read by hand from NEWS for camtrapdp, unmarked, chk and FSA, and
  not for iNEXT.
- **Sweeps** are found only among the candidates, so a sweep that touched fewer than three of
  them is counted as ordinary work.
- **Recovery of known values**, the deciding test for a model, is #3's.

## Measuring again

```bash
Rscript data-raw/dependencies_measure.R
Rscript data-raw/dependencies_rule_check.R
python3 data-raw/dependencies_tables.py
```

The first rewrites `dependencies.csv` and the day's log, in about five minutes. The second
recomputes the rule from the file and then writes into each passing row what a failed read
would have left, to show that the rule marks the clause untested instead of passing it. The
third rewrites the tables above in place, and stops if a candidate has no verdict or if one
marked "use" has a clause that fired or went untested. The prose is not rewritten: after a new measurement,
read it against the tables. Downloads, commits, response times, last push, coverage and CRAN
check results move with the day. Licence, what a package needs and the fork and mirror flags
do not, short of a release.
