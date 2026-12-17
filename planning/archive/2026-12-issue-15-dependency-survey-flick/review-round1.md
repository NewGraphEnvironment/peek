## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Under the other sections I used only the index lines; none of them names a tool or shape this diff uses beyond what the Mechanisms cover.
- code-check-r.md: no section read in full. The diff changes no R code: it changes a CSV, a log, one dict entry in a Python script and prose. All its headings (about 150) were left at their index line.
- code-check-shell.md: no section read in full. The diff has no shell. All headings were left at their index line.
- code-check-spatial.md: no section read in full. The diff has no spatial code. All headings were left at their index line.

Sources read to check the claims:
- `research/dependencies.csv`, plus the earlier copy at `71545b9`.
- `data-raw/logs/dependencies_measure/20261217_*` and `20261115_dependencies_fail_check_three-candidates.txt`.
- The headers of `data-raw/dependencies_fail_check.R` and `data-raw/dependencies_rule_check.R`, and the home and unmaintained logic in `data-raw/dependencies_rule.R`.
- peek's `DESCRIPTION`.
- flick's `NAMESPACE`, `DESCRIPTION` and `R/flk_organise_visit.R`, through the GitHub API.
- crate's schema tree and `crate_registry.csv`, through the API.
- The conventions repo's `ecosystem.yml` at its current tip and at its commits of 2026-11-15, through the API.
- That repo's private-name lists, in `skills/_shared/filter_conventions.sh`.
- GitHub visibility of every repo the diff names.

## Findings

- **[security] research/boundary.md:28.** This line names a private repo by its bare name. GitHub reports the repo as private, and the conventions repo puts the name on its bare-name refusal list. CLAUDE.md says the public tree carries no such name; a private repo is described in words. The sentence is also false against the registry:
  - That repo was already one of the 29 `kind: tool` rows of 2026-11-15. It is the "a dormant private repo" row at line 64.
  - No private repo has left the registry.
  - Read from `ecosystem.yml` on 2026-11-15 (29 tool rows) and today (31), the changes are: peek, flick and mm added, and altools dropped. 29 + 3 − 1 = 31.
  - As written, the line says the private row left, which leaves line 64 looking stale when it is not.
  - **Rule:** none

- **[security] planning/active/review-plan.md:5, :6, :28.** Line 6 names the same private repo by its bare name. It repeats the same wrong membership change: that repo listed as "added", and "a private repo gone". Lines 5 and 28 name the conventions repo by its name. CLAUDE.md says that repo is described by its role, never by name. `planning/active/` is committed and is archived into the public tree.
  - **Rule:** none

- **[fragile] research/boundary.md:17-18.** The diff rewrote this sentence to say the detection-record schema "is not registered yet; the columns are fixed in #2 and registered then". peek#2 closed on 2026-11-17. crate's registry still has no detection-record schema: its `nge` schemas include `photo_files` and `photo_links`, and nothing for detection records. So "registered then" describes an event that has passed without happening. The sentence is false as of the date on its Verified line.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[fragile] research/dependencies.md:84-88.** This bullet now reads "on 2026-12-17 only lme4's remained". It then keeps the unchanged present-tense clause "or it would rule out chk, camtrapdp and iNEXT, which all bring rlang".
  - On 2026-12-17 rlang's checks read `OK 5, NOTE 8`, with no ERROR (`dependencies.csv`). Applying the clause to what a candidate brings would not rule those three out through rlang today.
  - The counterfactual held only on 2026-11-15, when rlang showed `OK 4, NOTE 7, ERROR 2`.
  - The sentence needs that date, or a statement that the example is from the first survey.
  - Lesser point: "A one-day ERROR rules out some of the most used packages" now rests on one package that day (lme4).
  - **Rule:** code-check.md "Written data outlives the fix"

- **[fragile] research/dependencies.md:325-327.** The cut rewrote the fail check's description as "makes each of the measuring script's reads fail for real on three candidates". That is false against the code and its log:
  - `data-raw/dependencies_fail_check.R` forces only the reads that fill a column.
  - `log_only <- c("the GitHub rate limit", "repos of")` is never forced.
  - The cited 20261115 log ends "12 reads in the measuring script, 10 that fill a column each failed for real on 3 candidates".
  - The text this replaced carried the qualifier ("each of the ten that fill a column"). The compression dropped it and widened the quantifier.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Checked and found to hold against `dependencies.csv` and the 20261217 log:
- 22 of 48 barred, and the two that wrap and the three marked "use" are clean.
- 30 of 46 publish coverage.
- 113 repos with 26 on 2026-10-13, and 13 candidates on 2026-10-12.
- knowledge installs 56 packages and GDAL; camtrapR installs 95, FSA 70 and ssdsims 72.
- For unmarked: 6 of 6 outside issues answered, three authors and 7 packages.
- iNEXT: 71,255 downloads, fork, 0 commits by people, 2 test files.
- smbr2 has 46 commits and no release; smbr has 8 commits and a release from 2018.
- chk: 3 packages, 97.7% coverage, 31 CRAN packages need it. checkmate: 1 commit by a person.
- The four own repos and their sweep counts (28, 28, 20, 101).
- flick: 11 exports, no SystemRequirements, exiftoolr in Suggests.
- flick's photo schemas are in crate's registry.
- Every candidate with a repo is public.
- iNEXT (>= 3.0.0) and knowledge are in Suggests.

index, diff and changed files read from file

## Triage (2026-12-17)

All five probed and fixed. The two private-name findings were reworded and folded into the commits that carried them (`git commit --fixup` and an autosquash rebase before any push), so no commit on the branch adds either name. The registry diff, checked against `ecosystem.yml` at its last commit before 2026-11-15, is flick, mm and peek added and altools dropped. The schema sentence now points to #29. The rlang clause is dated 2026-11-15, and the fail-check sentence says "the ten reads that fill a column".
