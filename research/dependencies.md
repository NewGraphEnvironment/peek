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

Of the 47 packages measured, a clause of the rule below bars 24 from being used directly. None
of the five named above is among them.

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

The measuring script applies the clauses to every candidate, so the "ruled out of use by"
column in each table is the rule and not a judgement:

<!-- table: clauses -->
<!-- end table -->

Two clauses changed once the measurements were in, and one should change:

- **"A system library beyond a compiler" became "something the user installs apart from R
  packages":** JAGS, the Stan toolchain, ExifTool, Python. As first written it would have
  caught every package that reaches libxml2 or GDAL, which CRAN's binaries carry.
- **A fork counts only where CRAN does not name it as the home.** CRAN names a fork for iNEXT
  and iNEXT.3D.
- **The CRAN check clause is too blunt.** rlang and lme4 each showed an ERROR on 2 of CRAN's
  13 platforms on the day, which rules out two of the most used packages in R. peek needs
  neither, so nothing turns on it here, but the clause should count an ERROR that persists.

A clause that cannot be measured does not fire. overlap has no repository that CRAN names, so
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
  many got a reply or a merge from anyone else. Items opened by bots are left out. The median
  is days to that first reply. The counts are small for most candidates.
- **Packages it installs** is every package its imports bring that does not come with R,
  followed through CRAN's package database, and through the DESCRIPTION of a candidate that is
  not on CRAN. Where an import is in neither, the cell names it and the count leaves out what
  it brings. **What else it needs** names what must be on the machine beyond R packages,
  including what an import brings (rjags brings JAGS).
- **Coverage** is what the package publishes on Codecov: 30 of the 44 with a repo read publish
  a figure. Publishing none says nothing about a package's tests.

`dependencies.csv` holds every measurement, 52 columns, including the ones the tables leave
out: whether the repo is a fork or a mirror, whether CRAN names it, its releases and tags, and
its visibility. Every candidate with a repo is public.

## Reading

<!-- table: reading -->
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

ubms and flocker need the Stan toolchain. occumb needs JAGS and failed CRAN's checks on two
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
packages are not on CRAN; jmbr needs JAGS, and smbr and smbr2 the Stan toolchain. The helpers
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
<!-- end table -->

ssdsims is a worked example of testing a method by simulation, for a different kind of model.
It is not on CRAN and installs 68 packages. peek's simulations draw detections from known
occupancy and detection probabilities with base R, so there is nothing to depend on. It is
worth reading for how it organises scenarios.

## Argument checks

<!-- table: argument checks -->
<!-- end table -->

chk is on CRAN with clean checks, MIT, installs 3 packages, publishes 97.7% coverage and is
needed by 31 CRAN packages. checkmate is used far more widely and is lighter still, but had
one commit by a person in the year. Writing our own would mean a helper file every package of
ours then copies. chk's NEWS shows it retiring functions slowly, by soft deprecation first; it
is still below 1.0.

## Our own

<!-- table: our own -->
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
python3 data-raw/dependencies_tables.py
```

The first rewrites `dependencies.csv` and the day's log, in about five minutes. The second
rewrites the tables above from it, in place, and stops if a candidate has no verdict or if one
marked "use" is ruled out by a clause. The prose is not rewritten: after a new measurement,
read it against the tables. Downloads, commits, response times, last push, coverage and CRAN
check results move with the day. Licence, what a package needs and the fork and mirror flags
do not, short of a release.
