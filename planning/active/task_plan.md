# Task: Dependency survey: add flick now its repo exists, and measure again (#15)

The issue-7 archive README owes this: "`data-raw/dependencies_candidates.csv` gains flick's repo once it exists, and the survey is measured again". flick's repo now exists, and `research/boundary.md` and `research/dependencies.md` still say it has none. knowledge's row (added by #26) is still missing from `research/dependencies.csv`, and `research/dependencies.md` is over the research check's word line.

What exploration found (2026-12-17):
- flick is public, with 11 exports in 6 families (index, check, derive, organise, sheet). It imports chk, cli, crate, digest, fs and tibble, and its names and boundary issue is closed.
- `data-raw/dependencies_candidates.csv` has a flick row with no repo, so it reads "no public source read". knowledge's repo is set, but its row is not in `research/dependencies.csv`, which is still dated 2026-11-15.
- `research_check.sh` counts `research/dependencies.md` at 3,080 words against 3,000. `boundary.md` is at 754 words.

## Decided at the gate

- Owner, 2026-12-17 (issue body): measure flick now. Taking flick on as a dependency comes later, so its verdict stays "not a dependency".
- Mechanism: a full re-measure, so every row carries one date and the rule check's one-date test holds. knowledge's verdict is "wrap", as #26 settled.
- No NEWS line and no version bump: nothing that ships in the package changes, because `research/` and `data-raw/` are build-ignored.

## Phase 1: Measure

- [ ] Set flick's repo to `NewGraphEnvironment/flick` in the candidates CSV.
- [ ] Run `Rscript data-raw/dependencies_measure.R` (about 6 minutes). It writes `research/dependencies.csv` and `data-raw/logs/dependencies_measure/20261217_dependencies_measure_candidates.txt`. Read the log for failed reads.
- [ ] Add a `VERDICT` entry for knowledge ("wrap") in `data-raw/dependencies_tables.py`, then run it. It runs the rule check and rewrites the tables.
- [ ] If a package marked "use" (chk, crate) is now barred, or a verdict would move, stop and bring the numbers to the owner. Never loosen the rule.
- [ ] Commit the CSV, the log, the tables and the verdict entry.

## Phase 2: Revise the prose in place

- [ ] `dependencies.md`: read every number in the prose against the new tables ("47 packages", chk's 97.7% and 31, crate, and the count barred). Replace the paragraph that says knowledge's row is pending with its measured row, replace "flick has no repo yet" with what was read, and update the Verified line and the Log line.
- [ ] Cut what the new measurement supersedes, so `research_check.sh` reads OK (under 3,000 words). Report the word count before and after.
- [ ] `boundary.md`: change flick's row from "planned, none yet" to active with 11 exports, and fix the intro sentence that says flick "has no repo yet". Check its exports against peek's subject words (photo, camera) and record the result. Update the Verified line.
- [ ] Logs README: no new naming is needed; check it still describes the logs.

## Validation

- [ ] `Rscript data-raw/dependencies_rule_check.R` passes, and the tables script exits 0.
- [ ] `research_check.sh` reads OK on both files.
- [ ] `devtools::test()` is green (no R/ change, so a quick confirmation).
- [ ] `/code-check branch` clean. `python3 data-raw/public_scan.py --only tree` clean before `/planning-archive`.
- [ ] PWF checkboxes match landed work.
- [ ] `/planning-archive` on completion, then `/gh-pr-push`.

Verification: the rule check and the tables script prove the CSV and the tables agree with the rule; `research_check.sh` proves the word count; every number left in the prose is read against the new tables by hand, as "Measuring again" asks.
