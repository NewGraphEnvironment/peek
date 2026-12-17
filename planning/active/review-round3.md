## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with the `|` table rows and the evidence blocks skipped. Under the other sections only the index lines were used; none names a tool or shape this diff uses beyond what the Mechanisms cover.
- code-check-r.md: no section read in full. The diff changes no R code (a CSV, two logs, one dict entry in a Python script, prose and planning files). All its headings were left at their index line.
- code-check-shell.md: no section read in full. The diff has no shell. All headings were left at their index line.
- code-check-spatial.md: no section read in full. The diff has no spatial code. All headings were left at their index line.

Sources read to check the claims:
- `research/dependencies.csv`, recomputed: 52 rows, 48 judged, 22 barred, one measured date (2026-12-17), 30 on CRAN, 46 repos read, 30 with a coverage figure, 46 public. The three "use" rows have no clause fired or untested. flick and knowledge are clean. smbr has 1 release (2018) and smbr2 none. CRAN names a fork for iNEXT and iNEXT.3D.
- The 20261217 measure and mutate logs, and the 20261115 fail-check log's last line.
- `data-raw/dependencies_fail_check.R` (header, `reads`, `log_only`), `data-raw/dependencies_rule.R` (`install_word`), `data-raw/logs/dependencies_measure/README.md`.
- peek's `DESCRIPTION` (Imports chk, stats, utils; Suggests includes activity, FSA, iNEXT (>= 3.0.0), knowledge, overlap, unmarked). `R/pk_records_fdis.R` has one `knowledge::` call.
- Through the API: flick's `DESCRIPTION` (no SystemRequirements; exiftoolr in Suggests) and `NAMESPACE` (11 exports); crate's `NAMESPACE` (15 exports, `crt_schema_*` present) and `inst/extdata/crate_registry.csv` (`nge/photo_files` and `nge/photo_links`, no detection-record schema); the conventions repo's registry (31 tool rows: flick, mm and peek present, altools absent); mm and flick public.
- Issues #2 (closed 2026-11-17), #4 and #5 (open), #25 (closed 2026-11-26), #26 (closed 2026-11-25) and #29 (open, "Register the detection-record schema in crate and read to it").
- Every line the branch adds (`git diff 71545b9...HEAD`), against host, home-path and private-name patterns and the conventions repo's private-repo and bare-name lists. No match except flick, which GitHub reports public.

## Mechanism

**The shared assumption.** The branch re-read the prose against what the new measurement changed: the CSV, the log and the tables. It treated every other sentence as still true. But the false claims in rounds 1 and 2 were not survey numbers. They were facts about time and about other systems:
- a plan written in the future tense ("registered then"), after the event came and went without happening;
- a decision written in the present tense as if it were a state ("crate holds the schema");
- a figure from one day stated as current (rlang's ERROR);
- what a script does, compressed until a qualifier was lost ("each of the reads").

None of these has its source in the CSV, so a pass against the CSV cannot see them. Each fix also corrected the copy in front of it and not its neighbours. In shape these are two mechanisms in code-check.md:
- "Written data outlives the fix": a stored claim that an event (#2 closing, a check clearing) made false.
- The compression paragraph of "A guard's scope, escape hatches, and remedies": a sentence that gained a quantifier or a tense change is unsupported until its own source is read.

**Where it reaches.** Each place below holds a claim about state, time or another system that rests on a source other than the CSV.
- In lines the branch wrote:
  - research/boundary.md:16-17, "schema lives in crate". Finding 1.
- Copies of facts the branch changed that round 2's enumeration missed:
  - data-raw/logs/dependencies_measure/README.md:11-13 and data-raw/dependencies_fail_check.R:1. Finding 2.
- Older lines the branch did not write. They are listed for the caller, not as findings:
  - research/boundary.md:77-78 says "#2 plans an FDIS reader carried over from the first-user repo's `fdis_passes.R`". #2 closed on 2026-11-17 without it. The reader was built in #26 from knowledge's per-pass files, as the same file says at lines 7-8 and 90. This is the same "#2 as a future event" shape as round 1's finding about "registered then". The file's Verified line keeps 2026-11-15 for text it did not re-read, which is the only thing that dates it.
  - research/dependencies.md:236 says "every model listed (#3, #11 to #14) has a wrapped package or a short likelihood". #13 has neither: it is a kernel estimate with no likelihood, as line 219 of the same file and CLAUDE.md both say. The branch rewrote the Verified line (line 3) to "2026-12-17", and it no longer carries 2026-11-15, so this sentence is now dated 2026-12-17.
  - research/dependencies.md:154-155 says the first-user repo's Wildlife Insights scripts "move into peek". That move happened in #25 (`R/pk_records_wi.R`). The Verified line re-dates it the same way.
  - research/dependencies.md:13-14 says peek "takes ... crate for the detection-record schema" now. This is the accepted DESCRIPTION item, and the same shape.
  - CLAUDE.md:309 says "peek#2 ... is the next issue this applies to". #2 is closed. This is above the marker.

## Findings

- **[fragile] research/boundary.md:16-17.** The diff wrote this line. It says the detection-record table's "schema lives in crate (owner, 2026-11-15)". The next clause says "crate holds no such schema yet".
  - Against crate's registry, the first sentence is false as a present-tense statement: the registry has `photo_files` and `photo_links` and no detection-record schema, and #29 is open.
  - It also disagrees with the other two copies, which round 2 reworded to the future: CLAUDE.md:320 ("The schema is to live in crate") and research/dependencies.md:288 ("is where the detection-record schema is to live").
  - Round 2's enumeration lists boundary.md 17-18 in that fact's row with no note that its wording differs. The decision was kept in the present tense in one copy of three. This is round 1's and round 2's finding a third time, in the line both of those fixes edited.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[fragile] data-raw/logs/dependencies_measure/README.md:11-13** (and the header of data-raw/dependencies_fail_check.R:1). The README says the fail-check log is "each of the measuring script's reads made to fail on three candidates". The script's header says "Make each read in data-raw/dependencies_measure.R fail for real".
  - Both are false against the script and its log. The script never forces two of its reads (`log_only <- c("the GitHub rate limit", "repos of")`). The cited 20261115 log ends "12 reads in the measuring script, 10 that fill a column each failed for real on 3 candidates".
  - This is the copy of the fact round 1 corrected in research/dependencies.md:323 ("the ten reads that fill a column"). Round 2's enumeration lists dependencies.md:323 as the fact's only copy.
  - Neither line is in the diff. They are in scope because the enumeration was meant to hold every tracked copy of a fact the branch changed, and it misses this one. The README indexes the log that the dependencies.md sentence cites.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Checked and found to hold, beyond rounds 1 and 2:
- dependencies.md:29-31: 22 of 48 barred. None that peek takes (chk, crate, camtrapdp) or wraps (unmarked, iNEXT, knowledge) is barred. The three "use" rows are fully tested.
- dependencies.md:84-85: rlang showed `ERROR 2` on 2026-11-15 and `OK 5, NOTE 8` on 2026-12-17.
- dependencies.md:101-105: four NewGraphEnvironment candidates, sweep threshold 3; 113 repos with 26 on 2026-10-13; 13 candidates on 2026-10-12.
- dependencies.md:116: 30 of 46.
- dependencies.md:121: every candidate with a repo is public.
- dependencies.md:196-197, 207, 211-212, 216-217, 223-225, 241-242, 256, 271-273: the unmarked, occumb, FSA, activity, iNEXT, smbr/smbr2, ssdsims, chk and checkmate figures all match the CSV.
- dependencies.md:288-293: #29 open. flick passes every clause, has no SystemRequirements and suggests exiftoolr. The rule matches ExifTool only as a word in a requirement.
- dependencies.md:298-299: overlap's GitHub copy is dated.
- dependencies.md:323: "the ten reads that fill a column" matches the 20261115 log.
- boundary.md:27-28 and 41: 31 tool rows, with flick, mm and peek added and altools removed. crate has 15 exports including `crt_schema_*`; flick has 11.
- CLAUDE.md:320-321: matches #29's title and crate's registry.
- `data-raw/dependencies_tables.py`: the knowledge `VERDICT` is a "wrap" string, so the stop on "use" verdicts is not reached.
- No private repo, host or home path is in any added line.

index, diff and changed files read from file

## Triage (2026-12-17)

Both findings probed and fixed. boundary.md's schema sentence was found short a third time, so it was cut to what crate and #29 show ("is to live in crate ... registering it there is #29"). The fail check's scope is fixed in its two further copies (the logs README and the script's header comment; nothing in R/ or tests/ reads that script). Of the older lines listed: dependencies.md's "They move into peek" (now #25's `pk_records_wi()`) and "a wrapped package or a short likelihood" (now with activity overlap's kernel estimate) are fixed, since the file's Verified date now covers them; the Status line's "settled" was narrowed to leave camtrapdp waiting on #5 (open). boundary.md:77-78 and :81 stand in a section verified 2026-11-15, and CLAUDE.md:309's "peek#2 is the next issue" is outside #15: both are named in the PR.

## Enumeration that ends the loop

The mechanism: prose checked against the new measurement only, so a claim whose source is not the CSV (a plan whose event has passed, a decision written as a state, one day's figure, a shortened qualifier) kept its old wording, and each fix corrected only the copy in front of it.

The set, by construction: every prose line the branch adds outside the generated tables, the CSV and the logs (61 lines, from `git diff 71545b9 -- research/dependencies.md research/boundary.md CLAUDE.md data-raw/logs/dependencies_measure/README.md data-raw/dependencies_fail_check.R data-raw/dependencies_tables.py data-raw/dependencies_candidates.csv`), each read against its source on 2026-12-17: the CSV (22 of 48, 30 of 46, the use rows' empty rule columns, 56 packages and GDAL, 95, 70, 72, 71,255), the 20261217 log (113 repos, 26 on 2026-10-13, the sweep definition), DESCRIPTION (Suggests: FSA, overlap, activity, iNEXT >= 3.0.0, knowledge), flick's DESCRIPTION and NAMESPACE (11 exports, exiftoolr suggested, no SystemRequirements), crate's registry (photo_files, photo_links, no detection-record schema), the conventions repo's ecosystem.yml then and now (flick, mm, peek added; altools dropped), and the states of #2 (closed), #5 (open), #25 (closed), #29 (open). Every line agrees. Plus each copy elsewhere of each fact changed (round 2's list, and this round's grep for "lives in crate", "move into peek", "short likelihood" and the fail check's reads): all agree, but for the two lines in boundary.md's 2026-11-15 section named above.
