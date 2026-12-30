## Checklist read

- `code-check-python.md`: in full.
- `code-check.md` (by heading): the prose of every H3 under `## Mechanisms`, table rows skipped; also "Documentation Staleness". The other stand-alone, security and spreadsheet headings were not read.
- `code-check-r.md` (by heading): "Rscript reads a script as it runs" and "`sort()` and `order()` collate by `LC_COLLATE`" (the latter down to its evidence block). The other headings were not read.
- `code-check-shell.md` (by heading): "Git plumbing calls whose default answers a different question" (opening part). The other headings were not read.
- `code-check-spatial.md`: no heading names anything this diff uses; none read.
- index, diff and changed files read from file (the index by its headings and first sentences; the diff by way of the old and new files and `git diff c9d6a0e` for the small files).

Both check scripts were run against `c9d6a0e` and print OK.

## Findings

- **[severity: bug]** research/lessons_results.md:31-32: "A comparison that skips a key must not report it: count the keys compared." The example that gave "it" its meaning is gone (`runs_compare.R` printed "every number identical" over keys it had never compared). As written, the lesson says a skipped key must not be reported at all, which is close to the opposite. It should say that a skipped key must not be counted or reported as compared or identical.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/lessons_results.md:33-34: "Logged runs side by side on the M4 Max: four in 36 minutes (peek#12 ...)". The four did not run side by side. The `20261122_i12_*` logs show occupancy, multi-scale and removal started together at 00:23:15, and the samples run started at 00:42:33, the moment multi-scale finished, ending 01:00:24. So it was three side by side and then one. A session budgeting four parallel runs would be misled. In the same sentence, "and 78 at #92" is a different four (multi-scale, samples, shared water, starts scan), and which runs they were is no longer said, so the two read as one configuration taking 36 or 78 minutes. An earlier round already changed this lesson (the 52-minute figure).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/lessons_results.md:152-153: "A number found in a log has a producer, not the right one." This says the producer is always the wrong one. The old text was "proves the number has a producer, not that it is the right one". The words "proves ... that it is" must come back.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:148-150: "The list that ends a review loop ... Make it before the first reviewer reads, since it finds wrong values first." A list cannot both end the loop and be made before the first reviewer. No source gives that instruction: #70 reports that the claim list found seven wrong values before any reviewer, and #68 and #69 made the list after rounds had run. "Since it finds wrong values first" also does not say first before what. A list made before review is also stale after the fixes, and has no reader to credit, which the next sentence requires. An earlier round added this sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:69-73: an earlier round's fix added "the two timed on different runners" (the two being the side-by-side run and the serial one). The next "those two", in "Mac builds of those two link none", now reads as those two runs, not `unmarked` and `TMB`, especially after a list of three (R, `unmarked`, `TMB`). The same parenthesis also gives "the suite side by side took about four times its serial time" without "without it", so it can be read as true with `OMP_NUM_THREADS=1`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:114-115: "one at the margin of its first run failed on the next." The source says it failed "on the next run of the same seed". That is the condition that matters, because a fixed seed did not protect it. Without it, the sentence after "at every seed tried" reads as "failed on the next seed".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:26-27: "hold each bundle to its rows with `recovery_tables.R`". "Its rows" were the rows `recovery_run-merge.R` puts into `research/`, and that sentence was cut as superseded. The only rows the lesson now names are `runs_list.tsv`'s, so a reader takes it to mean those. "and tar files back" has also lost where from (the clone on the other machine).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:89-91: "Say the choice wherever the rule it feeds is said". The condition "made on results" was cut from the lead, so it no longer says which choice. "Chosen after seeing both" has also lost what both are (the two sample lines' results, per `research/recovery.md`).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:124-125: "so a test holding a fit to `unmarked` called directly gives both one tolerance and one set from measurement". This cannot be parsed by someone without the old file, where it read "gives both the same tolerance and a tolerance set from measurement". It should say: give both searches the same stopping tolerance, and set the comparison's tolerance from measurement.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:80: "check every row's `tests` pattern picks what it picked". "Before" was cut, so there is no "picked when" (the source says "picked before" the split).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:47-48: "check the driver on short rows". In the old #63 bullet, "the driver" was the mutation script's side-by-side runner. In the new file, "the driver" is `runs_launch.sh` and `runs_collect.sh` for the logged runs (line 21), which have no short rows. Name `recovery_mutate.R`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:140-143: "Render and lint an article for review from an install of the branch". The source (#14) is "Lint and render against an install of the branch", which covers linting at all. The stale user-library problem hits any `lintr` run on package code, but the lesson now limits it to an article under review.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons.md:89-91: "assert an exact vector in both locales, since a set of events passes in C." The source is "passes on `main` in C", meaning the set assertion passes even with the defect. Without that, the stated reason is that the set test passes, which explains nothing.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons.md:202-203: "one command's two outputs were read as one repository's." This is untrue. The source says the command printed one URL, flooded's, and it was read as peek's. There were not two outputs. The missing second output is why the misreading was possible.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons.md:198-199: "read its `mergeable_state` first". The trigger was cut ("No checks after many minutes on a pull request whose base moved"), so "first" has nothing to be before and the reader is not told when to look.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons.md:140-142: "a bundle of each candidate deployment's pictures reads in seconds where the survey takes over a minute, with identical dropped rows." "Candidate" has lost its referent (the pictures the fix could touch, found by a first pass over the image files). "With identical dropped rows" was a result measured for three deployments on one fix, and now reads as a guarantee for any fix on any cut, including one whose rule reads across deployments.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** research/lessons_results.md:127 and :171: two smaller compression faults.
  - "expect a check's row to move across its limit" turns one observed move (a separation's `boundary` row) into an expectation, so a later session could accept an unexplained flip without looking. "Can move" is what the source supports.
  - "a reach in hours was reworded three times" does not say the reach of what (the clock sign check's).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No finding in the header lines of the four research files, `CLAUDE.md`'s pointer, `research/README.md`'s rows, or the two check scripts. The scripts do not read non-bullet prose or the preamble of `histories.md`, which I read by eye. No private text of these kinds was seen in the diff: host names, home paths, private repo links or names, client names.
