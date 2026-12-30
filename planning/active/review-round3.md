# Code-check round 3 (#132): enumeration

## Checklist read
- code-check-python.md: in full.
- code-check.md: the preamble and every H3 under `## Mechanisms` (prose, table rows skipped), with `Documentation Staleness` and the opening of `An assertion that matches an interpolated value`; the other headings under `Rules that stand alone`, `Security` and `Spreadsheets and PDFs` not read.
- code-check-r.md: `R CMD build ships every top-level directory not in .Rbuildignore`; the other 141 H3 not read.
- code-check-shell.md: `Git plumbing calls whose default answers a different question` (its first 40 lines); the other 78 H3 not read.
- code-check-spatial.md: none of 103 H3 (no spatial tool in the diff).

index, diff and changed files read from file. new.txt and old.txt were read in full. `lessons_check.py 7da2e43` and `records_sections_check.py 7da2e43` both print OK. The moved history sections were read in the diff and held to the old file by the second script, not line by line by me. `planning/active/review-round1.md` and `review-round2.md` were not read.

## Mechanism
A story is what bound a lesson's words. When the story is cut, or two bullets are spliced into one sentence, the words that stay lose what they pointed at: a noun loses its antecedent ("its count", "the launch clone", "each new page"), an instruction loses the case it was about and reads as about every case, a number loses the condition it was measured under, a command loses the noun that said where (the website, the checkout), and two clauses joined by a comma or "and" take an order of time or cause their sources did not have. `lessons_check.py` reads names and numbers, so it passes all of these.

That reaches any new sentence that (a) has a pronoun or "the X" whose X sat in a cut sentence, (b) joins two old sentences, (c) states generally what was said of one case, or (d) keeps a number or a list without its condition. I walked all 152 new sentences against their sources for these four, then each old sentence for what did not arrive. No lesson is missing outright.

## Findings
- **F1 [severity: fragile]** research/lessons_results.md:130-131 -- Cause garbled. "reseed it, and a check's row can move across its limit" says reseeding may move a row. The source says reaching the top moved the row (a separation's `boundary` row), and the seeds were changed for other tests. A later session could blame a moved check row on a new seed. Words: "A seed chosen to show a case on a fit that stopped short can stop showing it once the fit reaches the top, so reseed it; a check's row can also move across its limit when the fit does."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F2 [severity: fragile]** research/lessons.md:165-167 -- "each new page read on its page" cannot be acted on. The source is two new rows, each with a book page, each read on that page. Words: "add and remove rows as the code did, each new row's page read in the book".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F3 [severity: fragile]** research/lessons.md:206-208 -- "needs a capabilities section and a How It Works step on the website" puts both on the website. The source puts the section in the organisation's capabilities file, which the registry check reads, and only the step on the website. A session would add the section in the wrong place. Words: "needs a section in the organisation's capabilities file (the registry check fails without it) and a How It Works step on the public website (its build fails without it)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F4 [severity: fragile]** research/lessons_results.md:53-54 -- Widened. The source says to give a test **that has a row of its own** a stem no other filter matches. The new text says it of every new test file, which is wrong for a split file: the split lesson lower down needs the old rows' patterns to go on picking the new `-hard` files. The harm is also gone (every matching row runs the new file). Words: "so a new test file whose stem contains an old row's filter is run by every such row: give a test with a row of its own a stem no other filter matches (`test-penalty-units.R`)."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F5 [severity: fragile]** research/lessons.md:203-205 -- "its count printed first" and "one URL" have lost what is counted: the story's webhooks. A reader cannot tell what to print. Words: "Probe one repository per call when its answer decides something, printing first how many items came back (one `gh api` call a repository): a command that listed two repositories' webhooks printed one URL, and it was read as the wrong repository's."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F6 [severity: fragile]** research/lessons_results.md:30-32 -- Order and an instruction. "Before writing a word of the results, read ... , and design the change so the run can show what did not" puts the design step after the runs, when it is too late. The source's "Say before the runs which numbers may move" is gone, and "the same to the last bit" no longer says the same as what. Words: "Before the runs, say which numbers may move and design the change so the run can show what did not (a design of one column is searched as written, so a fit with no covariate is, to the last bit, the fit it was before). Before writing a word of the results, read `runs_compare.R origin/main` against that."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F7 [severity: fragile]** research/lessons_results.md:19-20 -- The check lost its test. "count every edit's source once" reads as how often to count, not that each source must be found exactly once in the tree, and "without running any" is gone. A reader cannot tell what fails. Words: "Before rows by id, check without running any that every row's source is found exactly once in the tree (parse `mutations` and count), since a run by id checks only the rows it names, and run by id every row on each file the branch touched."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F8 [severity: fragile]** research/lessons_results.md:21-26 -- "when this checkout is ahead of it, any but the launch clone" has no noun ("any" reads as any run) and lost the instruction to collect there. `runs_collect.sh` refuses any checkout whose HEAD is not the runs' commit. "(a clone and a port, `R_PARALLEL_PORT`, a run)" reads as a list of three things. Words: "(one clone and one port, `R_PARALLEL_PORT`, for each run)" and "(refuses a run not finished at that commit, and a checkout not at it: when this checkout is ahead, collect in the launch clone)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F9 [severity: fragile]** research/lessons_results.md:34-38 -- Times without their condition. The old bullets said the samples run was the last to end, at 42 kinds for the 41 minutes and 102 kinds (24 new) for the 2 hours. Both are gone, so "ten in 41" beside "four in 78" beside "eleven in 2 hours at a load near 42" reads as load alone, and a session budgeting the next set would not look at how many kinds the samples script now runs. Words, after the list: "the samples run ends last, so budget by its kinds: 42 in the 41 minutes, 102 in the 2 hours."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F10 [severity: fragile]** research/lessons.md:78-80 and 105-109; research/lessons_results.md:100-101 -- Three conditions dropped, none overtaken. (i) The absence lesson lost that a missing number formatted as text is the string "NA", which `anyNA()` does not see; the list of forms does not hold that string, so a guard built from it passes it. Words: add "and the text \"NA\" a missing number formats to, which `anyNA()` does not see". (ii) The CSV lesson lost that two stray quotes pair across lines, so a check that quotes balance passes them. Words: "(a stray quote swallows rows with no warning, and two pair across lines, so balanced quotes prove nothing)". (iii) The producer lesson lost that a bundle test holds the numbers a help page quotes, the only guard a help page can have. Words: add "and a bundle test holds each number a help page quotes".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **F11 [severity: fragile]** research/lessons_results.md:81-83 -- "proved by its parsed code, results and mutation rows, each by script (`data-raw/check_time-split.R`)" names one script for three proofs. That script compares code and the rows' patterns only; results are compared by `data-raw/check_time.R --compare`, whose tables the pattern check also takes. A session could run the one script and believe the results were held. Words: "code and rows by `data-raw/check_time-split.R`, results by `data-raw/check_time.R --compare`".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

### New sentences
N1.1 ok; N1.2 ok; N2.1 ok; N2.2 ok; N3.1 ok; N3.2 ok; N4.1 ok; N4.2 ok
N5.1 ok; N6.1 ok; N7.1 ok; N8.1 ok; N9.1 ok; N10.1 ok; N11.1 ok; N12.1 ok
N13.1 ok; N14.1 ok; N15.1 ok; N16.1 ok; N17.1 ok; N18.1 ok; N19.1 ok; N20.1 ok
N21.1 F10; N22.1 ok; N23.1 ok; N24.1 ok; N25.1 ok; N26.1 ok; N27.1 ok; N28.1 ok
N29.1 ok; N30.1 F10; N30.2 ok; N30.3 ok; N31.1 ok; N32.1 ok; N33.1 ok; N34.1 ok
N35.1 ok; N36.1 ok; N37.1 ok; N38.1 ok; N38.2 ok; N39.1 ok; N40.1 ok; N40.2 ok
N41.1 ok; N42.1 ok; N43.1 ok; N44.1 ok; N45.1 ok; N46.1 ok; N47.1 ok; N48.1 ok
N49.1 ok; N50.1 F2; N51.1 ok; N52.1 ok; N53.1 ok; N54.1 ok; N55.1 ok; N56.1 ok
N57.1 ok; N58.1 ok; N59.1 ok; N60.1 ok; N61.1 ok; N62.1 ok; N63.1 ok; N64.1 F5
N65.1 F3; N66.1 ok; N67.1 ok; N68.1 ok; N68.2 F7; N69.1 F8; N69.2 ok; N69.3 ok
N70.1 F6; N70.2 ok; N71.1 ok; N71.2 F9; N71.3 ok; N71.4 ok; N71.5 ok; N72.1 ok
N73.1 ok; N73.2 ok; N74.1 ok; N75.1 ok; N76.1 F4; N77.1 ok; N78.1 ok; N79.1 ok
N80.1 ok; N81.1 ok; N82.1 ok; N83.1 ok; N83.2 ok; N83.3 ok; N84.1 ok; N84.2 ok
N85.1 F11; N86.1 ok; N86.2 ok; N87.1 ok; N88.1 ok; N89.1 ok; N89.2 ok; N90.1 F10
N91.1 ok; N91.2 ok; N91.3 ok; N92.1 ok; N93.1 ok; N94.1 ok; N95.1 ok; N96.1 ok
N97.1 ok; N98.1 ok; N99.1 ok; N100.1 ok; N101.1 F1; N102.1 ok; N103.1 ok; N104.1 ok
N105.1 ok; N106.1 ok; N107.1 ok; N108.1 ok; N108.2 ok; N108.3 ok; N109.1 ok; N109.2 ok
N109.3 ok; N110.1 ok; N111.1 ok; N112.1 ok; N113.1 ok; N114.1 ok; N115.1 ok; N116.1 ok
N117.1 ok; N118.1 ok; N119.1 ok; N120.1 ok; N121.1 ok; N121.2 ok; N122.1 ok; N123.1 ok

### Old sentences
O1.1 N1.1; O2.1 N1.2; O2.2 N1.2; O3.1 N2.1; O3.2 N2.1; O3.3 N2.2
O4.1 N3.1; O4.2 N3.1; O4.3 story; O4.4 N3.2; O5.1 N5.1; O5.2 N5.1
O6.1 N6.1; O6.2 story; O7.1 N4.1; O7.2 N4.1; O7.3 N4.2; O8.1 N7.1
O8.2 N7.1; O9.1 N75.1; O9.2 N75.1; O10.1 N68.1; O10.2 N71.3; O11.1 N71.2
O11.2 superseded; O11.3 N69.1; O11.4 N69.1; O11.5 N69.2; O12.1 N79.1; O12.2 N79.1
O13.1 N80.1; O14.1 N82.1; O14.2 superseded; O14.3 superseded; O14.4 N82.1; O15.1 N81.1
O16.1 N71.4; O16.2 superseded; O17.1 N74.1; O17.2 N74.1; O17.3 N74.1; O18.1 N78.1
O19.1 F6; O19.2 N70.1; O19.3 F6; O20.1 F9; O20.2 N69.3; O20.3 N71.4
O21.1 N69.1; O21.2 N71.2,N71.4; O21.3 N70.1; O22.1 N77.1; O22.2 N77.1; O23.1 N71.2
O24.1 N73.1; O24.2 N73.1; O24.3 N73.1; O24.4 N73.2; O25.1 N72.1; O25.2 N72.1
O26.1 F4; O26.2 F4; O27.1 F8; O27.2 N69.2; O28.1 F9; O28.2 N70.2
O28.3 N70.2; O29.1 F7; O29.2 N68.2; O30.1 N84.1; O30.2 N84.2; O30.3 N84.1
O31.1 F11; O31.2 N85.1; O31.3 N85.1; O32.1 N83.1; O32.2 N83.1; O32.3 N83.1
O32.4 N83.1; O32.5 N83.3; O32.6 N83.2; O33.1 N89.1; O33.2 N89.1; O33.3 N90.1
O34.1 N91.1; O34.2 N91.1; O34.3 N91.3; O35.1 N92.1; O35.2 N92.1; O35.3 N91.1
O36.1 N86.1; O36.2 N86.1; O36.3 N86.2; O37.1 N96.1; O37.2 N96.1; O38.1 N91.2
O38.2 story; O38.3 story; O38.4 N91.3; O39.1 N93.1; O39.2 story; O39.3 N93.1
O40.1 N90.1; O40.2 F10; O41.1 N94.1; O41.2 N94.1; O41.3 N94.1; O42.1 N86.2
O42.2 story; O42.3 N86.2; O43.1 N95.1; O43.2 story; O43.3 N95.1; O44.1 N96.1
O44.2 story; O44.3 N96.1; O45.1 N89.2; O45.2 story; O45.3 story; O46.1 N88.1
O46.2 story; O46.3 N88.1; O47.1 N97.1; O47.2 story; O47.3 N97.1; O48.1 N98.1
O48.2 N98.1; O49.1 N87.1; O49.2 N87.1; O50.1 N99.1; O50.2 N99.1; O51.1 N100.1
O52.1 F1; O53.1 N102.1; O53.2 N102.1; O54.1 N103.1; O54.2 N103.1; O55.1 N104.1
O55.2 story; O55.3 N104.1; O55.4 N104.1; O56.1 N8.1; O57.1 N16.1; O57.2 story
O58.1 N15.1; O58.2 story; O58.3 N15.1; O59.1 N17.1; O59.2 N17.1; O60.1 N10.1
O60.2 N10.1; O61.1 N11.1; O61.2 N11.1; O62.1 N9.1; O62.2 N9.1; O62.3 N9.1
O63.1 N20.1; O63.2 N20.1; O64.1 N19.1; O64.2 story; O64.3 N19.1; O65.1 story
O65.2 N27.1; O65.3 N27.1; O66.1 N28.1; O66.2 story; O67.1 N12.1; O67.2 story
O68.1 N18.1; O69.1 N12.1; O69.2 N12.1; O69.3 N12.1; O70.1 N12.1; O70.2 story
O70.3 N12.1; O71.1 N21.1; O71.2 F10; O71.3 N21.1; O72.1 N24.1; O72.2 N24.1
O72.3 N24.1; O73.1 N25.1; O73.2 N25.1,N36.1; O73.3 N25.1; O74.1 N22.1; O74.2 N22.1
O75.1 N23.1; O75.2 N23.1; O75.3 N23.1; O76.1 N13.1; O76.2 story; O76.3 N13.1
O77.1 N14.1; O77.2 N14.1; O77.3 N14.1; O78.1 N26.1; O78.2 N26.1; O79.1 N29.1
O79.2 N29.1; O79.3 N29.1; O80.1 N34.1; O81.1 N33.1; O81.2 N33.1; O82.1 N30.1
O82.2 story; O82.3 F10; O82.4 N30.2; O82.5 N30.2; O82.6 N30.3; O83.1 N31.1
O83.2 story; O83.3 N31.1; O84.1 N32.1; O84.2 N32.1; O84.3 N32.1; O85.1 N35.1
O85.2 N35.1; O85.3 N35.1; O85.4 superseded; O86.1 N39.1; O87.1 N36.1; O87.2 N36.1
O87.3 N36.1; O88.1 N37.1; O88.2 N37.1; O88.3 N37.1; O89.1 N38.1; O89.2 N38.1,N38.2
O89.3 N38.2; O90.1 N40.1; O90.2 N40.1; O90.3 N40.1,N40.2; O91.1 N41.1; O91.2 N41.1
O92.1 N42.1; O92.2 N42.1; O92.3 N42.1; O93.1 N43.1; O93.2 N43.1; O94.1 N44.1
O94.2 N44.1; O95.1 N105.1; O96.1 N105.1; O97.1 N112.1; O97.2 N112.1; O98.1 N118.1
O98.2 story; O99.1 N109.1; O99.2 story; O99.3 N109.1; O100.1 N106.1; O100.2 N106.1
O101.1 N109.1; O101.2 N109.3; O101.3 N109.1; O101.4 N109.2; O102.1 N121.1; O102.2 story
O102.3 N121.1; O103.1 N107.1; O103.2 N107.1; O103.3 N108.1; O104.1 N119.1; O104.2 story
O105.1 N108.1; O105.2 N108.1; O106.1 N122.1; O107.1 N113.1; O107.2 N113.1,N109.3; O108.1 N113.1
O108.2 N113.1; O109.1 N108.2; O109.2 N108.2; O110.1 N123.1; O111.1 N110.1; O111.2 story
O111.3 story; O112.1 N108.2; O112.2 story; O112.3 N108.3; O113.1 N120.1; O113.2 N120.1
O114.1 N117.1; O114.2 N107.1; O115.1 N116.1; O115.2 N116.1; O115.3 N116.1; O116.1 N114.1
O116.2 N114.1; O116.3 story; O116.4 N117.1; O117.1 N121.2,N122.1; O117.2 story; O118.1 N115.1
O118.2 story; O118.3 story; O118.4 N115.1; O119.1 N111.1; O119.2 N111.1; O119.3 N111.1
O120.1 N121.1; O120.2 N121.1; O121.1 N45.1; O122.1 N46.1; O122.2 story; O123.1 N47.1
O123.2 N47.1; O124.1 N48.1; O124.2 N48.1; O124.3 story; O125.1 N49.1; O125.2 N49.1
O126.1 N50.1; O126.2 F2; O126.3 N50.1; O127.1 N51.1; O127.2 N51.1; O128.1 N52.1
O129.1 N53.1; O129.2 N53.1; O130.1 N54.1; O131.1 N55.1; O132.1 N56.1; O132.2 N56.1
O133.1 N57.1; O133.2 N57.1; O134.1 N58.1; O135.1 N59.1; O135.2 N59.1; O136.1 N60.1
O137.1 N61.1; O137.2 story; O137.3 N61.1; O138.1 N62.1; O138.2 N62.1; O139.1 N63.1
O139.2 story; O139.3 N63.1; O140.1 N64.1; O140.2 F5; O140.3 F5; O141.1 N65.1
O141.2 F3; O141.3 N65.1; O142.1 N66.1; O142.2 N66.1; O143.1 N67.1; O143.2 story
O143.3 N67.1

### Other statements
- lessons.md preamble: title ok; Verified ok; Issues ok (equals its tags, by the script); Produced by ok; "Read the topics ..." ok; "This file holds ..." ok; "A branch adds ..." ok; "The story behind a tag ..." ok (the three fallback directories and the others named by tags exist) -- 8
- lessons_results.md preamble: title ok; Verified ok; Issues ok; Produced by ok; "Read the topics ..." ok; "This file holds ..." ok; "A branch adds ..." ok; "The story behind a tag ..." ok -- 8
- histories.md preamble: title ok; Verified ok; Issues ok; Produced by ok (each section has its own line) -- 4
- records.md: Verified list ok; Issues list ok (#55 and #121 still cited below, #59, #79 and #130 not); repoint `pk_history_units()` ok; repoint `pk_fit_overlap()` ok; repoint "the example's log that ... names" (now in histories.md) ok -- 5
- research/README.md rows: histories.md ok; lessons.md ok; lessons_results.md ok -- 3
- CLAUDE.md paragraph: "is in two files ..." ok; "holds models ... holds logged runs ..." ok; "Read the topics ..." ok; "A branch's new lessons ..." ok -- 4
- data-raw/logs/history_units_measure/README.md changed line: ok -- 1

### Totals
- New sentences: 152 of 152 rows; 139 ok, 13 under a finding.
- Old sentences: 349 of 349 rows; 288 carried to a new sentence, 39 story, 5 superseded, 17 under a finding.
- Other statements: 33, all ok.
- Not read: nothing in the two sentence sets or the other statements. The unread checklist headings are listed above.
