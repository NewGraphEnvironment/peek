# Task: Dependency survey: add flick now its repo exists, and measure again (#15)

The issue-7 archive README owes this: "`data-raw/dependencies_candidates.csv` gains flick's repo once it exists, and the survey is measured again". flick's repo now exists, and `research/boundary.md` and `research/dependencies.md` still say it has none. knowledge's row (added by #26) is still missing from `research/dependencies.csv`, and `research/dependencies.md` is over the research check's word line.

What exploration found (2026-12-17):
- flick is public, with 11 exports in 5 families (index, check, derive, organise, sheet; the plan review's correction). It imports chk, cli, crate, digest, fs and tibble, and its names and boundary issue is closed.
- `data-raw/dependencies_candidates.csv` has a flick row with no repo, so it reads "no public source read". knowledge's repo is set, but its row is not in `research/dependencies.csv`, which is still dated 2026-11-15.
- `research_check.sh` counts `research/dependencies.md` at 3,080 words against 3,000. `boundary.md` is at 754 words.

## Decided at the gate

- Owner, 2026-12-17 (issue body): measure flick now. Taking flick on as a dependency comes later, so its verdict stays "not a dependency".
- Mechanism: a full re-measure, so every row carries one date and the rule check's one-date test holds. knowledge's verdict is "wrap", as #26 settled.
- No NEWS line and no version bump: nothing that ships in the package changes, because `research/` and `data-raw/` are build-ignored.

## Phase 1: Measure

- [x] Set flick's repo to `NewGraphEnvironment/flick` in the candidates CSV.
- [x] Run `Rscript data-raw/dependencies_measure.R` (about 6 minutes). It writes `research/dependencies.csv` and `data-raw/logs/dependencies_measure/20261217_dependencies_measure_candidates.txt`. Read the log for failed reads. (The first run got a Codecov HTTP 500 for flick and knowledge, which answered 200 a minute later; the run was repeated the same day, read every source, and differs from the first only in those two reads.)
- [x] Add a `VERDICT` entry for knowledge ("wrap") in `data-raw/dependencies_tables.py`, then run it. It runs the rule check and rewrites the tables.
- [x] If a package marked "use" (chk, crate) is now barred, or a verdict would move, stop and bring the numbers to the owner. Never loosen the rule, and never re-run on another day to clear a CRAN check error (plan review). None did: rlang's check error cleared, occumb is still barred (JAGS), flick passes, knowledge enters clean; 22 of 48 barred.
- [x] Re-run `data-raw/dependencies_rule_mutate.py`, since which rows are clean changed (plan review): 89 of 89, logged as `20261217_dependencies_rule_mutate_rule.txt`. The fail check is not re-run: the measuring script did not change.
- [x] Commit the candidates CSV, `research/dependencies.csv`, the two logs, the tables and the verdict entry.

## Phase 2: Revise the prose in place

- [x] `dependencies.md`: read every measured or dated statement in the prose against the CSV and the 20261217 log, not only the tables (the plan review lists about 20: "47 packages", rlang's check error, "read on 2026-11-15", poissonconsulting's last-push days, "30 of the 44 with a repo read", the verdict paragraphs, overlap's GitHub copy, universals and mcmcderive). Replace the paragraph that says knowledge's row is pending with its measured row, and replace "flick has no repo yet" with what was read.
- [x] Say in "How to read the tables" and "Our own" that our own four repos now count as one owner's candidates, so a convention sync is a sweep; and say that flick's ExifTool code is invisible to the rule, since flick declares no SystemRequirements (plan review).
- [x] The Log line names both dates (the 20261217 measure and mutate logs, the 20261115 fail check). Scope the Verified line to what was re-measured.
- [x] Cut what the new measurement supersedes and what is a second copy (the Status recap, the recovery figures that are `recovery.md`'s, the knowledge paragraph, the restated rule-check header), so `research_check.sh` reads OK, aiming near 2,850 words. Report the count before (3,080) and after (2,773).
- [x] `boundary.md`: flick's row becomes active with 11 exports, checked against all 16 subject words (`flk_organise_visit` hits "visit": read it and record the relation); the intro's "29 tool rows, plus flick, which has no repo yet" and "peek has no row in `ecosystem.yml` yet" are fixed; flick's photo tables are registered in crate (`nge/photo_files`, `nge/photo_links`) and the detection-record table is not. The Verified line says only flick's row and these sentences were re-read on 2026-12-17, not the whole tool table.
- [x] Logs README: no new naming is needed (plan review: it still describes the logs).

Noted, not owed here (plan review): `dependencies.md` says peek takes crate now, while DESCRIPTION imports only chk; the prose pass leaves it as a decision and names it in the PR. `planning/backlog.md`'s mentions of #15 are the next backlog sweep's.

## Validation

- [x] `Rscript data-raw/dependencies_rule_check.R` passes, and the tables script exits 0.
- [x] `research_check.sh` reads OK on both files.
- [x] `devtools::test()` is green (no R/ change): 5,122 passed, 0 failed, 1 skipped.
- [x] `/code-check branch` clean (three rounds, ended by an enumeration: `review-verdict.md`). `python3 data-raw/public_scan.py --only tree` clean before `/planning-archive`.
- [x] PWF checkboxes match landed work.
- [x] `/planning-archive` on completion, then `/gh-pr-push`.

Verification: the rule check and the tables script prove the CSV and the tables agree with the rule; `research_check.sh` proves the word count; every number left in the prose is read against the new tables by hand, as "Measuring again" asks.
