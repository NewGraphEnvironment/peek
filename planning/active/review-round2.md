## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with the `|` table rows and the evidence blocks skipped. Under the other sections only the index lines were used; none names a tool or shape this diff uses beyond what the Mechanisms cover.
- code-check-r.md: no section read in full. The diff changes no R code (a CSV, two logs, one dict entry in a Python script, prose and planning files). All its headings were left at their index line.
- code-check-shell.md: no section read in full. The diff has no shell. All headings were left at their index line.
- code-check-spatial.md: no section read in full. The diff has no spatial code. All headings were left at their index line.

Sources read to check the claims:
- `research/dependencies.csv` (recomputed: 52 rows, 48 judged, 22 barred, 46 repos read, 30 with a coverage figure, one measured date, every repo public, no "use" or "wrap" row with a clause fired or untested), and the copy at `71545b9`.
- `data-raw/logs/dependencies_measure/20261217_*`, and the 20261115 fail-check log's last line.
- `data-raw/dependencies_rule.R` (the home and unmaintained logic, including the new `repo_behind_cran` case) and `data-raw/dependencies_tables.py` (how a cell and a stop are written).
- crate's `inst/extdata/schemas/nge` tree, through the API.
- flick's `DESCRIPTION` and `NAMESPACE`, through the API (11 exports in 5 families; Imports chk, cli, crate, digest, fs, tibble; exiftoolr in Suggests; no SystemRequirements).
- The conventions repo's registry at each of its commits from 2026-11-12 to 2026-11-16 and at its tip: 29 tool rows before 2026-11-15T17:09Z, then peek and flick joined that day, and against the 29 the tip's 31 are flick, mm and peek added and altools dropped.
- Issues #2 (closed 2026-11-17) and #29 (open, "Register the detection-record schema in crate and read to it").
- Every line the branch adds, in every commit (`git log -p 71545b9..HEAD`), against the conventions repo's private-repo floor and bare-name lists, and for home paths. Only flick matches, and GitHub reports flick public (the floor still lists it, as CLAUDE.md foresees). One other match is the English word "logic" in review-round1.md. No home path.

## Findings

- **[fragile] research/boundary.md:41 and research/dependencies.md:291-292.** Round 1's fix rewrote boundary.md:17-18 to say crate "holds no such schema yet" and that registering it is #29. That is right: crate's `nge` schemas hold `photo_files`, `photo_links` and others, and no detection-record schema; #29 is open.
  - The same file's table row at line 41 still says crate "holds the detection-record schema; peek reads to that shape with `crt_schema_*`".
  - dependencies.md:291 still says "crate holds the detection-record schema (owner, 2026-11-15) and peek reads to that shape with its functions".
  - Both are false against crate's registry, and both contradict boundary.md:18. `R/` has no call to crate (`R/records-columns.R`: "They move to crate when the schema is registered there").
  - boundary.md's Verified line says crate's schemas were re-read on 2026-12-17, so this file now dates the contradiction.
  - This is not the accepted "peek takes crate" item. That item is about DESCRIPTION. This one is a claim about what crate holds, and it is the same fact round 1 corrected one line over.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile] research/dependencies.md:84-88.** Round 1's fix dated the rlang clause but left the bullet's argument resting on the wrong package.
  - The bullet now says that on 2026-12-17 "only lme4's remained", then: "A one-day ERROR rules out some of the most used packages in R", and ends "It should count an ERROR that persists".
  - lme4 shows `OK 11, ERROR 2` on both days measured, in the 71545b9 CSV and in the current one. So lme4 is the one ERROR the data do not show as one-day, and the bullet's own remedy would still bar it.
  - Among heavily used packages, the one-day case is rlang alone. occumb (5,813 downloads) is not one of "the most used".
  - So the plural "some of the most used packages" rests on one package. And the sentence leaves lme4, the only package the clause bars today, looking like an instance of the bluntness when it is the persistent kind.
  - Round 1 flagged this as a lesser point ("now rests on one package that day (lme4)"). The triage did not change it, and that note named the persisting package as the example.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Noted, not a finding

- The new measurement puts camtrapR's repo behind CRAN: 3.1.0 against 3.1.1, the log's line "repo measured is behind CRAN...: camtrapR". So its commits cell reads "repo is behind CRAN: not its home", a state that appears in the survey for the first time.
  - Its test files, coverage and outside-issue counts are still printed from that repo.
  - The prose does not mention it. "What the survey could not read" lists only overlap and MuMIn. "How to read the tables" explains "not read" and not this cell.
  - No sentence is false, and the clause is unaffected: camtrapR's CRAN release of 2026-11-17 settles "unmaintained". It is a fact the measurement added that the prose does not carry.

Checked and found to hold, beyond round 1's list:
- The 22-of-48 clause table and its per-clause counts.
- The two dated rlang figures: on 2026-11-15 rlang, lme4 and occumb each showed `ERROR 2`, and only lme4 still does.
- 113 public repos with 26 on 2026-10-13, and 13 candidates on 2026-10-12.
- Our own four repos and their sweep counts.
- The boundary table's 30 rows, which are 29 plus flick.
- The registry change.
- The Log line's files exist.
- The fail-check sentence matches its 20261115 log ("10 that fill a column each failed for real on 3 candidates").
- The knowledge `VERDICT` entry, and that the tables script stops only on "use" verdicts (`startswith("use")`).
- The prose figures for unmarked, FSA, iNEXT, chk, checkmate, ssdsims, smbr and smbr2, camtrapR's 95, and knowledge's 56 and GDAL.

index, diff and changed files read from file

## Triage (2026-12-17)

Both probed and fixed. The crate finding is inside round 1's fix (the same fact, one line over), so from here only an enumeration ends the loop. The CRAN-check sentence was found short of its source a second time, so it was cut back to the verified claim (rlang's one-day ERROR) rather than reworded again; the passage that was cut (lme4 and occumb's history, and "would rule out chk, camtrapdp and iNEXT") is named in the PR for the owner.

Enumeration of every tracked copy (outside planning archives) of each fact this branch changed, read 2026-12-17:
- flick's repo and state: boundary.md 3, 14, 17-18, 27-28, 43, 53; dependencies.md 3, 284, 290-293; CLAUDE.md 68, 317. All agree.
- knowledge's row and use: dependencies.md 3, 25-27, 285; public.md 26. All agree.
- the detection-record schema in crate: boundary.md 17-18, 41; dependencies.md 14, 288-289; CLAUDE.md 320, which still said "registered once peek#2 fixes its columns" and is fixed here.
- CRAN check errors: dependencies.md 45, 66, 84-85, 178. All agree.
- counts barred and measured: dependencies.md 29, 67. All agree.
- registry tool rows: boundary.md 5, 27-28; public.md 199. All agree.
- the fail check's reads: dependencies.md 323. Agrees.
- sweeps: dependencies.md 98-102, 304-306. All agree with the CSV.
- read date and logs: dependencies.md 3, 7, 94. All agree.
