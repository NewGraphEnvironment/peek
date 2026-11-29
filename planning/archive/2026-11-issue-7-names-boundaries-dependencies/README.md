## Outcome

peek now has a naming scheme, a boundary and a measured answer for every package it could build
on. Functions are named `pk_<family>_<detail>` with seven family stems (`records`, `events`,
`effort`, `history`, `fit`, `sim`, `diag`); a test fails on an export off the scheme and each
stem is a pkgdown reference section. The boundary is one subject: files on disk in, one
detection-record table whose schema lives in crate, tidy tables and fit objects out.
[`research/boundary.md`](../../../research/boundary.md) checks all 29 ecosystem tools and flick
against it and maps the first-user repo's functions to families. [`research/dependencies.md`](../../../research/dependencies.md)
holds the survey: peek takes chk and crate now, camtrapdp if #5 has it read Camtrap DP, wraps
unmarked and iNEXT provisionally, and builds its own removal and activity-overlap estimators.
Every fitting choice waits on #3's recovery test.

Decided by the owner at the plan gate (2026-11-15): the prefix `pk_`, the family stem second, the
schema in crate, and fitting packages shortlisted here and decided in #3.

Learned:

- **knowledge already reads fish records.** It turns the FDIS export and the Fish Data Submission
  workbooks into site visits with catch, presence and absence. Its subject differs, the reading
  overlaps #2's planned FDIS reader. The first-user repo's issue 48 had checked four packages; this was not one of
  the findings it could have made from their names.
- **Three groups of the first-user repo's functions fit no family:** covariates, writing records out, and
  tables made from a fit. A stem is the owner's to add.
- **A rule applied by hand is applied unevenly.** The first write-up marked two packages
  disqualified for a clause that two others also failed. The rule is now code, with three outcomes
  per clause (fires, untested, passes).
- **The wrong turns were in the checks, not the verdicts.** Four review rounds found 29 defects in
  the survey script and its write-up, and none moved a use, wrap or build verdict. Rounds 2 to 4
  each found defects inside the previous round's fixes: a guard that passed when a clause could not
  be measured, a check that modelled a failed read by hand without ever making one happen, a
  mutation table that listed only the mutations its author thought of. What ended it was three
  scripts that can be run again, not a quiet round.
- **A candidate list is a guess too.** overlap was first measured on a GitHub copy four patch
  versions behind CRAN, and flick was listed with a repo that does not exist; with the cross-row
  sweep fix, that one failed read marked crate and bag untested and the tables script refused to
  write.

## Measurement

- **Candidates:** 51 rows, 47 of them packages; 30 on CRAN, 44 with a GitHub repo read. One run
  takes about 5 min 30 s. Two runs of the final script, started nine minutes apart (21:16 and
  21:25 UTC), were identical in all 59 columns; so were the pairs run after rounds 1, 2 and 3.
- **The rule:** 24 of 47 ruled out of use by at least one clause, 8 with a clause that could not
  be tested, 22 clean. The clause as first written ("a system library beyond a compiler") would
  have caught every package reaching GDAL or libxml2, so it became "something installed apart from
  R packages"; a one-day CRAN check ERROR rules out rlang and lme4, which is too blunt and is
  left as found.
- **Last-push dates measure nothing:** 26 of one organisation's 110 public repos were last pushed
  on 2026-10-13. In the two looked at, that was a bot's version bump the day after one person's
  change landed in 13 of the candidate repos.
- **Outside users' issues:** counting who opened them by "no commit in a year" made all five of
  one package's "outside" issues its owner's, and 18 of another's 20 its own bots'. GitHub's
  author association replaced both.
- **Checks on the rule:** 68 of 68 known answers; 7 kinds of missing value written into each of
  the 22 clean rows, none passed; 89 of 89 restored defects noticed (the first version of the
  check noticed 7 of 11, and a reviewer later found 24 it missed).
- **Checks on the measuring script:** its 12 reads are taken from its own text; each of the 10
  that fill a column was made to fail on 3 candidates, 30 rows, each as modelled, in 3 min 52 s.
- **Package:** `devtools::test()` 5 pass; `lintr` 0 lints; `check_pkgdown()` clean;
  `devtools::check()` 0 errors, 0 warnings, 1 note, which is main's empty `NEWS.md` section.
- **Reviews:** a plan review and four code-check rounds (11, 6, 8 and 4 findings), five reviewer
  agents.

## Evidence

`data-raw/logs/dependencies_measure/20261115_*`: the measuring run, the forced failures and the
mutation table. The measurements are `research/dependencies.csv`.

## Owed

- The three function groups with no family (covariates, writing records out, tables made from
      a fit): the owner's call, asked in the final report and carried in #3, #4 and #5.
- The crate issue for the detection-record schema: drafted, shown to the owner, filed with #2.
- `data-raw/dependencies_candidates.csv` gains flick's repo once it exists, and the survey is
      measured again.
- The CRAN check clause of the rule counts a one-day ERROR: change it to one that persists
      (said in `research/dependencies.md` and the conventions repo's issue 869).
- Any Poisson conversation the survey flags: the owner's call.
- `crate` goes into `Imports` with the first function that reads the schema (peek#2), not
      here: an unused import is a check NOTE.
- `research/` is reviewed for what it names before peek goes public (peek#8, step 1).

Closes #7, from branch `7-function-names-families-and-boundaries-a`.
