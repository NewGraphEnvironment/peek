# The packages peek could build on: use, wrap or build

**Verified:** 2026-11-15 · **Issues:** #7 (first worked example of the dependency rule proposed in
soul); it feeds #2, #3 and #5 · **Produced by:** `data-raw/dependencies_measure.R` over
`data-raw/dependencies_candidates.csv`, which writes `dependencies.csv`; the tables below are
written from that file by `data-raw/dependencies_tables.py` · **Log:**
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

Three candidates were disqualified by the rule below and two more only for use as written.
Thirteen, the model-builder family, are not taken now because peek fits no model that needs them yet.

## The three verdicts

- **Use:** peek calls it directly and lists it in `Imports`.
- **Wrap:** peek's own function is the interface, and the package is one backend behind it, in
  `Suggests`. A fit object carries peek's diagnostics whatever fitted it.
- **Build:** we write it.

The rule was written before any measurement was read. A candidate is disqualified from *use*
by any one of:

- no public source, no stated licence, or a licence that bars redistribution or commercial use;
- archived, or the repo measured is a fork or mirror and not the package's home;
- a CRAN check ERROR on any platform on the day measured;
- no commit by a person in 12 months and no CRAN publication in 24;
- a system library beyond a compiler (JAGS, the Stan toolchain), which makes it wrap at most;
- not on CRAN, unless it is our own: an import from outside CRAN needs `Remotes:` and bars
  peek from CRAN later.

We build when what peek needs is small enough to hold and test ourselves, or when every
candidate is disqualified. peeking already holds the readers, the checks and one likelihood,
which is what makes building cheap in those places.

One clause proved too blunt. rlang and lme4 each showed a check ERROR on 2 of CRAN's 13
platforms on the day, which by the letter disqualifies two of the most used packages in R. peek
needs neither, so the verdicts stand, but the clause should count an ERROR that persists, not
one seen once.

## How to read the tables

Each number was read on 2026-11-15, over the 12 months before it unless the column says
otherwise.

- **Commits by people** leaves out commits by bots, and commits that are one change landing in
  three or more of an organisation's repos on one day (a sweep). Authors are the distinct
  people behind what is left. A last-push date measures none of this: one organisation's
  110 public repos include 26 last pushed on the same day, 2026-10-13. In the two looked at,
  that push was a bot raising a version number, the day after one person changed the CI setup
  in 13 of the candidates here.
- **Outside issues and pull requests answered** counts, over 24 months and among the newest 50
  of each, those opened by someone who did not commit to the repo in the last year, and how
  many got a reply or a merge from anyone else. The median is days to that first reply.
- **Packages it installs** is every package its imports bring, counted through CRAN's package
  database. **Needs** names what must be on the machine beyond R packages, including what an
  import brings (rjags brings JAGS).
- **Coverage** is what the package publishes on Codecov; most publish none, and that says
  nothing about their tests.

`dependencies.csv` holds every measurement, 47 columns, including the ones the tables leave
out: whether the repo is a fork or a mirror, its releases and tags, and its visibility. Every
candidate with a repo is public.

## Reading

| package | CRAN: version, published; checks | downloads in a year; packages that import it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; needs | verdict |
|---|---|---|---|---|---|---|---|---|
| camtraptor | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 418 (4) | 14; 92.9% | 21 of 24; 1.6 d | 109; GDAL | build; read as a reference |
| camtrapdp | 0.6.1, 2026-10-23; OK 13 | 6,357; 1 | MIT + file LICENSE | 99 (5) | 26; 100% | 7 of 10; 0.2 d | 71; none | use, when peek#5 takes Camtrap DP |
| R2camtrapdp | 2.0.0, 2026-06-29; OK 13 | 1,349; 0 | MIT + file LICENSE | 122 (2) | 3; not published | 1 of 2; 53 d | 50; Python | not taken |
| frictionless | 2.0.1, 2026-10-29; OK 13 | 12,538; 2 | MIT + file LICENSE | 499 (4); 0 sweep, 4 bot | 24; 100% | 2 of 2; 0.2 d | 41; none | comes with camtrapdp |
| camtrapR | 3.1.0, 2026-07-28; OK 13 | 17,609; 0 | GPL (>= 2) | 47 (1) | 27; 67.3% | 6 of 9; 12.6 d | 110; GDAL, ExifTool | build; read as a reference |
| wildrtrax | not on CRAN | not on r-universe | MIT + file LICENSE | 158 (3); 0 sweep, 2 bot | 6; 70.5% | 15 of 22; 1 d | 79; GDAL, ImageMagick | out of peek: a fetch |
| rgbif | 3.9.0, 2026-10-05; OK 13 | 122,169; 12 | MIT + file LICENSE | 21 (2); 0 sweep, 23 bot | 72; 62.9% | 24 of 58; 0.4 d | 49; none | out of peek: a fetch |
| naturecounts | not on CRAN | r-universe: 0 dependents | GPL-3 | 23 (1) | 14; not published | 9 of 10; 2.9 d | 58; none | out of peek: a fetch |
| bisonpictools | not on CRAN | not on r-universe | Apache License (>= 2) | 30 (2); 3 sweep, 3 bot | 27; 100% | 1 of 1; 1.5 d | 65; GDAL | not taken; read as a reference |
| our own | | | | | | | | build |

- **camtrapdp** reads and checks the Camtrap DP standard, which #5 names as one of two that the
  detection-record table maps to. It is on CRAN with clean checks, MIT, tested throughout
  (its published coverage is complete), and answered 7 of 10 outside issues, half of those
  within a day. It is at
  0.6.1, and its NEWS shows `read_camtrapdp()` changing what it returns between versions as the
  standard moves, so peek calls it in one place and converts at once to its own table.
- **camtraptor** and **camtrapR** both go on to build what peek builds: record tables, effort,
  detection histories. They are the two best references for how others have done it.
  camtraptor is not on CRAN, and camtrapR brings 110 packages, GDAL and ExifTool. Neither
  model of a survey covers electrofishing passes or PCR replicates, which is peek's point.
- **wildrtrax**, **rgbif** and **naturecounts** are clients for web services. Fetching is not
  peek's subject (`boundary.md`), so they are #5's question for the fetching side. peeking uses
  rgbif for species names, which is the open taxonomy question in `boundary.md`.
- **bisonpictools** is built for one species' camera programme and is not on CRAN. It is worth
  reading for how its authors define an independent event.
- **Our own:** peeking's `wi_bundle_read.R` and `wi_checks.R` already read and check Wildlife
  Insights bundles, with tests. They move into peek.

## Fitting

| package | CRAN: version, published; checks | downloads in a year; packages that import it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; needs | verdict |
|---|---|---|---|---|---|---|---|---|
| unmarked | 1.5.2, 2026-08-20; OK 13 | 115,206; 6 | GPL (>= 3) | 20 (3) | 42; not published | 5 of 5; 0.8 d | 18; compiled | wrap (provisional) |
| ubms | 1.2.9, 2026-04-22; OK 8, NOTE 5 | 8,015; 0 | GPL (>= 3) | 2 (2) | 24; 90.6% | 2 of 3; 1 d | 68; compiled, Stan toolchain | not taken |
| spOccupancy | 0.8.2, 2026-10-07; OK 13 | 10,318; 0 | GPL (>= 3) | 29 (2) | 30; 69.9% | 6 of 6; 4.5 d | 30; compiled | wrap, second (provisional) |
| flocker | 1.1-0, 2026-10-16; OK 13 | 3,395; 0 | BSD_3_clause + file LICENSE | 108 (2) | 19; 93.6% | 6 of 6; 4.4 d | 89; Stan toolchain | not taken |
| occumb | 1.3.0, 2026-04-06; OK 11, ERROR 2 | 5,368; 0 | GPL (>= 3) | 34 (3) | 16; 73.7% | 2 of 2; 0.6 d | 20; JAGS | disqualified |
| eDNAoccupancy | not on CRAN | not on r-universe | file LICENSE | 0 (0) | 0; not published | none opened | 37; none | disqualified |
| msocc | not on CRAN | not on r-universe | None. | 0 (0) | 0; not published | none opened | 34; none | disqualified |
| nimbleEcology | 0.5.0, 2024-06-27; OK 13 | 5,735; 0 | GPL-3 | 0 (0) | 9; not published | 3 of 7; 0.3 d | 22; nimble | not taken |
| detect | 0.5-2, 2026-09-01; OK 13 | 7,120; 0 | GPL-2 | 8 (1) | 1; 72% | none opened | 12; none | not taken |
| Hmsc | 3.3-7, 2025-08-28; OK 8, NOTE 5 | 27,898; 0 | GPL-3 or file LICENSE | 25 (1) | 8; not published | 16 of 26; 0.1 d | 53; none | not taken |
| FSA | 0.10.1, 2026-01-10; OK 13 | 239,040; 9 | GPL (>= 2) | 12 (1) | 36; 87.8% | 3 of 4; 0.1 d | 80; none | build, tested against it (provisional) |
| overlap | 0.3.9, 2024-01-19; OK 13 | 19,754; 1 | GPL (>= 3) | 0 (0) | 0; not published | none opened | 19; compiled, GDAL | disqualified; build, tested against it (provisional) |
| activity | 1.3.4, 2023-09-27; OK 11, NOTE 2 | 12,806; 1 | GPL-3 | 0 (0) | 0; not published | 0 of 5 | 3; none | disqualified; build, tested against it (provisional) |
| iNEXT | 3.0.2, 2025-07-30; OK 13 | 70,015; 2 | GPL (>= 3) | 0 (0) | 2; not published | 1 of 2; 0 d | 30; compiled | wrap (provisional) |
| iNEXT.3D | 1.0.12, 2025-10-31; OK 13 | 8,699; 2 | GPL (>= 3) | 0 (0) | 2; not published | 0 of 1 | 50; compiled | not taken |
| vegan | 2.7-6, 2026-08-31; OK 8, NOTE 5 | 1,548,840; 179 | GPL-2 | 368 (8) | 19; 52% | 23 of 33; 0.1 d | 14; compiled | not taken |
| lme4 | 2.1-0, 2026-10-23; OK 11, ERROR 2 | 8,350,464; 341 | GPL (>= 2) | 895 (12); 0 sweep, 18 bot | 99; not published | 22 of 23; 0.1 d | 21; compiled | not taken |
| MuMIn | 1.48.19, 2026-03-27; OK 13 | 264,290; 16 | GPL-2 | no GitHub home read | no GitHub home read | no GitHub home read | 11; none | not taken |
| embr | not on CRAN | r-universe: 4 dependents | MIT + file LICENSE | 105 (4); 7 sweep, 17 bot | 35; 54.1% | 3 of 3; 0.2 d | 71; none | not taken now |
| jmbr | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 9 (2); 26 sweep, 30 bot | 6; 87.5% | 25 of 38; 0.5 d | 34; JAGS | not taken now |
| smbr | not on CRAN | r-universe: 1 dependents | MIT + file LICENSE | 9 (2); 6 sweep, 5 bot | 6; 90% | 3 of 10; 3.7 d | 76; Stan toolchain | not taken now |
| smbr2 | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 48 (3); 2 sweep, 0 bot | 12; not published | 1 of 2; 146.9 d | 42; none | not taken now |
| tmbr | not on CRAN | r-universe: 0 dependents | MIT + file LICENSE | 5 (1); 7 sweep, 6 bot | 5; 74% | 0 of 1 | 49; none | not taken now |
| mcmcr | 0.7.0, 2026-08-30; OK 8, NOTE 5 | 5,246; 1 | MIT + file LICENSE | 21 (2); 9 sweep, 11 bot | 55; 87.9% | 2 of 2; 0.1 d | 27; none | not taken now |
| mcmcderive | not on CRAN | r-universe: 9 dependents | MIT + file LICENSE | 0 (0); 7 sweep, 5 bot | 3; 99.3% | 1 of 1; 0.7 d | 28; none | not taken now |
| universals | 0.0.5, 2022-09-22; OK 8, NOTE 5 | 7,656; 4 | MIT + file LICENSE | 1 (1); 6 sweep, 5 bot | 14; 52.2% | 1 of 1; 0 d | 0; none | not taken now |
| term | 0.4.0, 2026-08-30; OK 13 | 5,608; 2 | MIT + file LICENSE | 59 (2); 25 sweep, 8 bot | 41; 94.9% | 0 of 2 | 12; none | not taken now |
| nlist | 0.5.0, 2026-08-27; OK 13 | 5,319; 2 | MIT + file LICENSE | 14 (1); 7 sweep, 9 bot | 41; 88.8% | 1 of 1; 0 d | 26; none | not taken now |
| extras | 0.10.0, 2026-07-15; OK 13 | 6,884; 3 | MIT + file LICENSE | 365 (3); 5 sweep, 13 bot | 52; 97.1% | 3 of 4; 0.6 d | 8; none | not taken now |
| newdata | 0.1.0, 2026-11-07; OK 13 | 272; 0 | MIT + file LICENSE | 23 (1); 26 sweep, 26 bot | 13; 95.4% | 12 of 24; 0 d | 28; none | not taken now |
| rescale | not on CRAN | r-universe: 8 dependents | MIT + file LICENSE | 3 (1); 5 sweep, 3 bot | 6; 91.7% | none opened | 12; none | not taken now |
| our own | | | | | | | | build, for removal and activity overlap |

**Occupancy.** unmarked is the lead: on CRAN with clean checks on all 13 platforms, 18
packages installed, three people committing, every outside issue answered, and it fits
single-season occupancy (`occu()`), multi-scale occupancy (`goccu()`) and removal
(`multinomPois()`). Its NEWS for 1.5.0 and 1.5.1 records an overhaul of the fit object's
methods and says saved fits from older versions may stop working, which is the reason to wrap
and not to hand its objects through. peeking measured that `goccu()` enumerates every on-off
pattern across primary periods, so its work doubles with each period, and holds a product form
of the same likelihood that agrees to 1e-10; that is the build alternative if #3 needs many
periods. spOccupancy is the second backend if #3 needs spatial or multi-species models.

ubms and flocker need the Stan toolchain; occumb needs JAGS and failed CRAN's checks on two
platforms; eDNAoccupancy has no tests and no commits in a year, and is not on CRAN; msocc
states no licence and was last changed in 2020. nimbleEcology, detect and Hmsc fit models #3
does not list.

**Removal.** FSA is healthy (clean checks, 36 test files, 9 packages import it) but installs
80 packages for one function peek would call. Removal estimators are closed-form or a short
likelihood, so peek builds them and tests against `FSA::removal()` and
`unmarked::multinomPois()`.

**Activity overlap.** Both candidates fail the maintenance clause: overlap was last published
in January 2024 and activity in September 2023, with no commit by a person in the year, and
activity answered none of 5 outside issues. The estimators are kernel densities on a circle.
peek builds them and tests against both packages.

**Richness and coverage.** iNEXT's estimators are intricate and widely used (70,015 downloads in
the year), so peek wraps it. Two cautions: the repo CRAN names is a fork of the original, and
the two were last pushed a day apart, so which is the home is not clear from outside; and it
has 2 test files. #3's simulations are the test it does not carry.

**The model-builder family** (embr, jmbr, smbr, smbr2, tmbr, with mcmcr, mcmcderive,
universals, term, nlist, extras, newdata and rescale). These are a framework for writing a
model in JAGS, Stan or TMB code and working with its posterior samples. Taking it means
writing our own models on it, so it is a way to build, not a package to wrap. The five fitting
packages are not on CRAN, and jmbr and smbr need JAGS and the Stan toolchain. The helpers are
mostly on CRAN, MIT and well tested (extras publishes 97.1% coverage). None is taken now,
because every model #3 lists has a wrapped package or a short likelihood. They come back if #3
finds a model nothing fits. newdata, for prediction grids, comes back sooner if tables made
from a fit become functions (`boundary.md`, question 5).

If that happens, a question to its authors would settle faster than measuring which of smbr
and smbr2 a new model should start on: smbr2 has 48 commits by people in the year and no
release, smbr has 9 and one release from 2018.

lme4, MuMIn and vegan are used in peeking for models #3 does not list.

## Simulation

| package | CRAN: version, published; checks | downloads in a year; packages that import it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; needs | verdict |
|---|---|---|---|---|---|---|---|---|
| ssdsims | not on CRAN | r-universe: 0 dependents | Apache License (== 2.0) or file LICENSE | 176 (4); 16 sweep, 15 bot | 44; 88.4% | 0 of 9 | 81; none | not taken; read as a reference |
| our own | | | | | | | | build |

ssdsims is a worked example of testing a method by simulation, for a different kind of model.
It is not on CRAN and installs 81 packages. peek's simulations draw detections from known
occupancy and detection probabilities with base R, so there is nothing to depend on. It is
worth reading for how it organises scenarios.

## Argument checks

| package | CRAN: version, published; checks | downloads in a year; packages that import it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; needs | verdict |
|---|---|---|---|---|---|---|---|---|
| chk | 0.11.0, 2026-09-03; OK 13 | 227,585; 31 | MIT + file LICENSE | 132 (3); 24 sweep, 33 bot | 80; 97.7% | 6 of 20; 0.1 d | 6; none | use |
| checkmate | 2.3.4, 2026-02-03; OK 13 | 9,375,743; 592 | BSD_3_clause + file LICENSE | 1 (0) | 65; 97.1% | 11 of 25; 7.8 d | 2; compiled | not taken |
| rlang | 1.3.0, 2026-07-05; OK 4, NOTE 7, ERROR 2 | 29,851,167; 4061 | MIT + file LICENSE | 215 (11); 0 sweep, 1 bot | 83; 84.9% | 18 of 29; 0.6 d | 1; compiled | not taken |
| our own | | | | | | | | not taken |

chk is on CRAN with clean checks, MIT, installs 6 packages, publishes 97.7% coverage and is
imported by 31 CRAN packages. Its weakest number is replies: 6 of 20 outside issues and pull
requests were answered, those within hours. checkmate is used far more widely and is as light, but had one
commit by a person in the year. Writing our own would mean a helper file every package of ours
then copies. chk's NEWS shows it retiring functions slowly, by soft deprecation first; it is
still below 1.0.

## Our own

| package | CRAN: version, published; checks | downloads in a year; packages that import it | licence | commits by people (authors) in 12 months | test files; coverage | outside issues and pull requests answered; median days | packages it installs; needs | verdict |
|---|---|---|---|---|---|---|---|---|
| crate | not on CRAN | not on r-universe | MIT + file LICENSE | 260 (1); 0 sweep, 16 bot | 26; not published | none opened | 41; none | use |
| bag | not on CRAN | not on r-universe | MIT + file LICENSE | 109 (1); 0 sweep, 12 bot | 17; not published | none opened | 105; GDAL | not a dependency |
| flick | not on CRAN | not on r-universe | not read | no GitHub home read | no GitHub home read | no GitHub home read | ?; none | not a dependency |

crate holds the detection-record schema (owner, 2026-11-15) and peek reads to that shape with
its functions. It is not on CRAN, so while peek imports it peek cannot go to CRAN either. bag
fetches the files peek reads and is not a dependency. flick has no repo yet.

## What the survey could not read

- **MuMIn** has no public repository that CRAN names, so its activity was not measured.
- **Codecov** answers with a server error for a repo it does not know, so "not published" and
  "could not be read" look alike for 9 candidates; the log lists them.
- **Breaking changes** were read by hand from NEWS for camtrapdp, unmarked, chk and FSA. iNEXT
  has no NEWS file in the repo CRAN names.
- **Sweeps** are found only among the candidates, so a sweep that touched fewer than three of
  them is counted as ordinary work.
- **Recovery of known values**, the deciding test for a model, is #3's.

## Measuring again

```bash
Rscript data-raw/dependencies_measure.R
python3 data-raw/dependencies_tables.py
```

The first rewrites `dependencies.csv` and the day's log; the second prints the tables above
from it, and stops if a candidate has no verdict. Downloads, commits, response times, last
push, coverage and CRAN check results move with the day. Licence, system needs and the fork
and mirror flags do not, short of a release. Two runs four minutes apart on
2026-11-15 gave the same 51 rows in all 47 columns.
