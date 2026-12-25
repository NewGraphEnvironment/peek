# Issue #15: the dependency survey, with flick and knowledge, measured again

## Outcome

flick's repo was added to the dependency survey, and every candidate was measured again on 2026-12-17, so knowledge's row (#26) joins `research/dependencies.csv` with every other row on one date. No verdict moved and nothing marked "use" is barred. flick passes every clause and stays "not a dependency" (owner, 2026-12-17: showing a photo in a report comes later), and knowledge is a wrap in Suggests. The prose of `research/dependencies.md` was read against the new CSV and log and revised in place, from 3,080 to 2,752 words, under the research check's line. `research/boundary.md` records flick as an active tool with 11 exports and its photo tables registered in crate. The detection-record schema is to live in crate, and registering it is #29; `CLAUDE.md`'s line saying so was corrected. The lesson is in `research/lessons.md` ("A re-measure stales more than the numbers it rewrites"): the three review rounds each found another copy of a fact a fix had corrected, and an enumeration of every added line with its source ended the loop.

## Measurement

- 48 packages measured (52 rows, 4 of them "our own" options); 22 are ruled out of use, against 24 of 47 on 2026-11-15. rlang's and occumb's CRAN check errors of 2026-11-15 had cleared, and lme4's remained.
- Our own four repos now count as one owner's candidates, so convention syncs read as sweeps: crate 28, bag 28, flick 20 and knowledge 101 sweep commits in the year.
- The first run got HTTP 500 from Codecov for flick and knowledge, and both answered 200 a minute later. The run was repeated the same day; the second read every source, and differs from the first only in those two reads.
- The rule's mutation run still notices 89 of 89 restored defects on the new rows. The fail check was not re-run, since the measuring script did not change.
- The test suite passed: 5,122 passed, 0 failed, 1 skipped.

## Evidence

`data-raw/logs/dependencies_measure/20261217_*`

Closed by: the pull request for branch 15-dependency-survey-add-flick-now-its-repo
