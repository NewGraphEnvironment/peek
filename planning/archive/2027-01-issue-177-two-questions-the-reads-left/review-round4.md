# Review round 4 (terminal enumeration over the review's fixes): branch `177-backlog-move-25-two-questions-the-reads`

Read at commit `590a659`, between 04:26 and 05:00 UTC on 2027-01-01. Nothing in the checkout
was changed but this file. Probes that load the package, run a test file or run the check at
another commit were run on copies made outside the checkout with `git archive` (HEAD, the
merge-base `96e2553`, the park commit `1f97127`).

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see
  the claim around it" and "Extracted PDF text carries corrupted glyphs, and a tolerant parser
  turns them into wrong numbers"; 22 headings not read.
- `code-check-r.md`: 5 headings read in full ("Inserting a helper between a roxygen block and
  its function rebinds `@export`", "`Rscript -e` supplies `--args` itself, so adding your own
  shifts every argument by one", "A `data-raw/` script must load the source tree, not the
  installed package", "Rscript reads a script as it runs, so never edit a script while a run of
  it is in flight", "Moving prose into a code chunk hides it from tools that scan the
  document"); 139 not read.
- `code-check-shell.md`: 5 headings read in full, for this round's own probes ("`git diff a..b` compares TIPS; a change on
  `a` shows up as the branch's", "`gh api` prints an HTTP error's body on stdout and exits 1,
  ignoring `--jq`", "A list read page by page repeats an item when the list grows between
  pages", "`grep -c` prints the count AND exits 1 when it is zero", "A verification command can
  be shadowed by a shell function or alias"); 76 not read.
- `code-check-spatial.md`: no heading read (the diff uses no spatial tool); 103 not read.
- index, diff and changed files read from file

## Enumeration

Sizes: **D 46, E 171** (three rows of E are pointers to rows counted elsewhere: E149, E165,
E171). Holds: D 44 of 46, E 157 of 168. Does not hold: D 1 (D7) and E 5 (E13, E34, E52, E78,
E134), which are four findings (E52 and E134 are one) and one member already filed as an issue
before this branch (E34, not raised again). Not measured: D 1 (D19) and E 6 (E55, E103, E115,
E117, E121, E168), each with its reason.

### What changed outside the branch after round 3 read it

Three events, each read from GitHub on 2027-01-01. None makes a sentence of D or E false that
was true when written, except D7, but each changes a set a sentence here stands for.

- **#198 was filed at 04:20:01 UTC**, five minutes before round 3's fix was committed
  (04:25:27 UTC). Its body names `research/bayesian_alignment.md`, and it carries #182. This is
  what D7 is short of.
- **The default branch moved at 04:25:55 UTC**, to `0821878`: the eDNA readers merged and
  0.12.0 was released. The branch's merge-base is still `96e2553`. Of the files this branch
  changes, the default branch's new commits touch `NEWS.md` only, which now opens at 0.12.0;
  they touch no file a row of an alignment file or of `research/references.csv` anchors.
  Nothing in D or E speaks of the default branch's tip in the present tense: the plan's
  sentences on it are dated to the resume (E157), and Part D's first step merges again.
- **A pull request for #80's read was opened at 04:45:43 UTC** (#199). It changes five files
  this branch changes (`data-raw/bayesian_alignment_check.R`, `research/README.md`,
  `research/bayesian_alignment.md`, `research/bayesian_alignment_overlap.md`,
  `research/references.md`) and its body names the pattern's file too. D40 still holds (the
  read has not merged). Part D's first step names move 28's verdict on a rule fixed before its
  results, and not #80's; the issue's own sentence (`findings.md:25-26`) asks it of whichever
  read merges first.

### How each kind was measured

- **check**: `Rscript data-raw/bayesian_alignment_check.R <model>`, one model a call, at
  `590a659`: occupancy PASS (27 quotes, 140 page citations, Rethinking 25 cited and 25 listed,
  BDA3 30 and 30, 58 rows: aligned 35, differs 10, differs by design 4, no bearing 5, outside
  the books 4); multiscale PASS (4, 61, 15 and 15, 15 and 15, 36 rows: aligned 24, differs 6,
  differs by design 3, no bearing 2, outside the books 1); removal PASS (4, 71, 36 rows);
  overlap PASS (6, 58, 33 rows). No log written, the tree left as committed. The same four
  runs on a copy of the merge-base gave the baseline table.
- **page**: the printed page, from the books' PDFs (`pdftotext -layout`, the printed page the
  PDF's less 16 and less 10, ligatures spelled out). **search**: both books' whole text split
  by printed page.
- **code**: the code read, or run with the package loaded from a copy of the source tree.
- **bundle**: `inst/vignette-data/samples_multiscale.rds` at HEAD, and the same file at the two
  commits before it, read with `readRDS()`.
- **GitHub**: the REST API, read-only, between 04:31 and 05:00 UTC on 2027-01-01; at 05:00 both
  pull requests named here (move 26's and #199) were open and the default branch's tip was
  still `0821878`.
- **words**: lines that do not start with `|`, joined and split on white space, at six commits.

`f` is `planning/active/findings.md`, `t` is `task_plan.md`, `p` is `progress.md`.

### D: what the review's fixes wrote (`4f6ae4c` to `590a659`, the round files left out)

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| D1 | `f:293` | the pattern's header: three rows read again on 2027-01-01; #83 answered by the owner that day | the header at `research/bayesian_alignment.md:10-14`; #177's body, answers 2 and 3 | holds |
| D2 | `f:294` | the clause "... are what is open" was cut, in round 2 | `0ad4a4b` removes it; the header has no such clause | holds |
| D3 | `f:294` | it listed the issues open about the file, and was found short twice | rounds 1 and 2 each have a finding on it | holds |
| D4 | `f:294` | round 1 found #33 in it, closed since 2026-11-29 | GitHub: closed 2026-11-29T05:52:11Z; `review-round1.md` | holds |
| D5 | `f:294` | its rewording named #38 and #107, and round 2 found #182 open and not in it | `be51a28`'s line; `review-round2.md`; GitHub: 182 open | holds |
| D6 | `f:294` | a list of what is open is GitHub's to give | a reason, not a fact; D7 is the same row giving such a list | holds |
| D7 | `f:294` | "GitHub, 2027-01-01: open issues whose body names `bayesian_alignment.md` are #182, #83, #80, #38, this move's #177 and the umbrella #9" | GitHub, 04:54 UTC that day: #9, #38, #80, #83, #177, #182 and #198, and the pull request #199 | **does not hold** (finding 1) |
| D8 | `f:294` | #107 is open and its body does not name the file | GitHub | holds |
| D9 | `f:295` | the pattern's two part headings name the chapters each part cites; changed in round 1 | a script over every part of the four alignment files: both headings name exactly the chapters their parts cite; `be51a28` | holds |
| D10 | `f:295` | the script ran over the three files this branch touched | the branch changes three alignment files (the pattern's, multi-scale's, overlap's); in those three every heading names each chapter its part cites, but "Is the optimiser believed?" (D26) | holds |
| D11 | `f:295` | p. 9 is ch. 1, p. 555 ch. 17 | page: the running heads | holds |
| D12 | `f:313` | `standard_rule` in removal's file and in overlap's: neither cites p. 555 | the two rows | holds |
| D13 | `f:313` | each says its rule was written before the results | removal's "Written before any result of this code"; overlap's "written at #13's gate, before the results" | holds |
| D14 | `f:313` | #83 names the pattern's file and multi-scale's | GitHub: issue 83, its last paragraph of "A rule that refuses a result" | holds |
| D15 | `f:313` | a search of the four files for rows that speak of a rule set before its results or its run found without the page: those two, and removal's `gof_statistic` and `gof_sites_statistic` | every row of the four tables read that holds a word of timing or the word rule: with the page, the pattern's `bar_refuses` and `standard_rule`, multi-scale's `standard_rule`, overlap's `smoothing_rule` and `interval_rule`; without it, the four named. Two more rows give a limit as set at a gate without the words before its results (the pattern's `bar_count` and `bar_coverage`), which the cell's own "(a word search, so it can miss one)" covers | holds |
| D16 | `f:313` | left, and named in the pull request | `t:235-237` has the body carry it | holds |
| D17 | `f:315-316` | words outside tables: the pattern's 4,865 at the merge-base and 5,344 at `4f6ae4c` | words: 4,865 and 5,344 | holds |
| D18 | `f:316-317` | multi-scale's 2,848 (under 3,000) and overlap's 2,998, which the review's fixes have not moved | words: 2,848 and 2,998 at `4f6ae4c`, `be51a28`, `0ad4a4b` and `590a659` | holds |
| D19 | `f:317-318` | the pattern's count after the review is under "After the review", below | **not measured**: the section is written when the review ends, as the round's brief says; the count at `590a659` is 5,345 | not measured |
| D20 | `f:320` | "What the review found that was not changed": two things | the ten findings of rounds 1 to 3: nine were changed or cut, one (round 2's, on `gof_statistic`) was not; round 1 also names the optimiser heading as not the branch's | holds |
| D21 | `f:322` | multi-scale's `gof_statistic` keeps `differs` | `research/bayesian_alignment_multiscale.md:222` | holds |
| D22 | `f:322-325` | round 2 read the row beside the legend and noted that every other row whose difference the owner decided to keep carries `differs by design` | `review-round2.md:80-90`; the four tables: beside this row, the rows that record a decision to keep a difference are the 12 `differs by design` rows; the other `differs` rows that name the owner name a column's name (`diag_pass_fail`) and a verdict (`no_false_positive`, twice) | holds |
| D23 | `f:325-327` | #81's second option, the one the owner answered, says "the read's row stays `differs`, as occupancy's does" | GitHub: issue 81, option 2, those words; #177's answer 1 is "one statistic, as now" | holds |
| D24 | `f:327-328` | the legend says what a `differs by design` row holds, not that a row recording a decision must be one | `research/bayesian_alignment_multiscale.md:202-203` | holds |
| D25 | `f:328-329` | changing it is the owner's; `review-round2.md` lists what a change would touch; the pull request's body names it | `review-round2.md:95-97` lists the label, the part's sentence (line 85), "in the same rows and for the same reasons" (line 46) and the counts in `findings.md`; a search of the tree for the row's name finds no other statement of its verdict; `t:239` | holds |
| D26 | `f:330-331` | the heading "Is the optimiser believed?" names Rethinking ch. 2 and BDA3 ch. 4 and 13, and its part also cites Rethinking ch. 4 and BDA3 ch. 14, since #93 | the script: the part cites Rethinking ch. 2 and 4, BDA3 ch. 4, 13 and 14; both citations entered with the commit that moved `search_form` to the pattern's file | holds |
| D27 | `f:331-332` | not this branch's, and left; the pull request's body names it | the merge-base has the same heading and both citations; `t:237-238` | holds |
| D28 | `p:8` | "paste the block under ### Resume" | `p:10` is that heading, with the block under it | holds |
| D29 | `p:100` | the heading "Session 2027-01-01" over the resume's three entries | the merge commit and `4f6ae4c` are dated 03:17 and 03:29 UTC on 2027-01-01 | holds |
| D30 | `p:102-103` | the default branch merged (move 28, #47 and 0.11.2 were in it); the owner's three answers read and recorded, nothing left open | `git log 1f97127..c57d47c`; `t:74-84`; no `## Open decisions` heading | holds |
| D31 | `p:104-105` | the help sentence in both pages, with its NEWS bullet | both pages and `NEWS.md:3-8` | holds |
| D32 | `p:105-106` | 27 cited lines renumbered and three references rows' line numbers corrected | the diff: 4 and 23 rows; three rows of `research/references.csv` | holds |
| D33 | `p:106-107` | `no_false_positive` differs in both files, `bar_refuses` aligned, `standard_rule` cites p. 555 in both | the five rows | holds |
| D34 | `p:107-108` | the check's pins raised to the counts it reads | check | holds |
| D35 | `p:108` | all four models PASS one at a time | check | holds |
| D36 | `p:109` | next: Part D (the branch review, the suite, then the check's log and the planted defects) | `t:214-240`: those four in that order, among nine steps; the line names what comes next and does not claim to be the part | holds |
| D37 | `t:93-94` | the decision on `standard_rule` was written when #56 was a read still to come: it has merged | GitHub: issue 56 closed 2026-12-31T21:01:27Z, its pull request merged | holds |
| D38 | `t:94-95` | overlap's file has a `standard_rule` row of its own, written before the results and without the page | `research/bayesian_alignment_overlap.md:193` | holds |
| D39 | `t:95` | it is left as removal's is, for the same reason | #83 does not name it; batch 30's Touches line lists neither file | holds |
| D40 | `t:95-96` | #80 is the one read still to come | the models with a read in the tree are occupancy, multi-scale occupancy, removal and activity overlap; richness's is #80, open; no other open issue is a read. Its pull request opened at 04:45 UTC and has not merged | holds |
| D41 | `t:235-239` | what the pull request's body carries: `Bump: patch`; the two `standard_rule` rows left (and the other rows a search found); how far the pattern's file grew; the optimiser heading; `gof_statistic` keeping `differs` | every place in `task_plan.md` and `findings.md` that says the body names or carries something (`t:43`, `t:63`, `t:71` with `t:91`, `t:205`, `f:313`, `f:329`, `f:332`): each is in the list, and the one withdrawn (`t:71`) is not | holds |
| D42 | `t:238` | the heading was already short of two chapters | D26: Rethinking ch. 4 and BDA3 ch. 14 | holds |
| D43 | `t:239-240` | the two counts in `research/README.md` are no longer stale: the default branch corrected them | the README at the park commit had 55 and 37, at the merge-base 58 and 36; check: 58 and 36 | holds |
| D44 | `research/bayesian_alignment.md:13-14` | the header's list of issues now ends "#83 asked two verdicts again, and the owner answered both on 2027-01-01" | GitHub: issue 83 asks of two rows; #177's answers 2 and 3. No clause on what is open is left in the header | holds |
| D45 | `research/bayesian_alignment.md:134` | "(Rethinking ch. 1, 3, 8, 12, 15; BDA3 ch. 1, 9, 22)" | the script: the part cites exactly those | holds |
| D46 | `research/bayesian_alignment.md:264` | "(Rethinking ch. 3, 4, 10, 17; BDA3 ch. 4, 10)" | the script: the part cites exactly those | holds |

### E: sentences of the changed files that stand for a set, found on the `+` lines of the branch's diff

A row of D is not repeated here. A sentence the branch did not write is in E when it stands on
a `+` line (a row renumbered, a paragraph reflowed): E13, E34, E35 to E37, E52 to E55 and E58
are such.

| id | where | the sentence, and its set | measured against | verdict |
|---|---|---|---|---|
| E1 | `NEWS.md:3-5` | `?pk_diag_gof` and `?pk_fit_multiscale` say what the check does not see: the pages that say it | the sentence is in those two pages of `man/` and no other | holds |
| E2 | `NEWS.md:5-6` | the statistic counts the samples with each number of positive replicates over all the sites together | code: `multiscale_chisq()` tabulates every sample taken, within each number of replicates run | holds |
| E3 | `R/pk_diag_gof.R:37-38`, `man/pk_diag_gof.Rd:60-61` | not seen "where the fit gives every site one value" | code; `research/recovery_gof.csv` | holds |
| E4 | `R/pk_diag_gof.R:39-40`, `man/pk_diag_gof.Rd:62-63` | over all the sites together, so which site a sample came from is not in it | code run: statistic 5.262379, and 5.262379 with the 200 samples dealt to other sites | holds |
| E5 | `R/pk_diag_gof.R:40-42`, `man/pk_diag_gof.Rd:63-65` | measured with the same number of samples at every site and of replicates in every sample; failed no more often | `research/recovery_gof.csv`: 40 sites, 5 samples, 6 replicates, 200 surveys; 0.02 against 0.045 | holds |
| E6 | `R/pk_fit_multiscale.R:44-45`, `man/pk_fit_multiscale.Rd:97-98` | as E3, "every site one `theta`" | as E3 | holds |
| E7 | `R/pk_fit_multiscale.R:45-47`, `man/pk_fit_multiscale.Rd:98-100` | as E4 | as E4 | holds |
| E8 | `R/pk_fit_multiscale.R:47-49`, `man/pk_fit_multiscale.Rd:100-102` | as E5 | as E5 | holds |
| E9 | `data-raw/bayesian_alignment_check.R:132` | `n_quotes` 27 | check | holds |
| E10 | `data-raw/bayesian_alignment_check.R:133` | `n_pages` 140 | check | holds |
| E11 | `data-raw/bayesian_alignment_check.R:248` | `n_pages` 61 | check | holds |
| E12 | `research/README.md:22` | multi-scale's file: 36 choices, 24 the pattern's and 12 its own | check: 36 rows; its entry's `pattern` holds 24 names | holds |
| E13 | `research/README.md:22` | the 12 of its own, "among them" five kinds, one "the form its search is made on" | the 12 rows; `research/bayesian_alignment_multiscale.md:33-34` ("twelve are its own, since #93 moved the search on a form (`search_form`) to the pattern file"); the row is the pattern's, line 408 | **does not hold** (finding 3) |
| E14 | `research/README.md:22` | "the four hard designs" | the rows `one_sample_case`, `theta_high_case`, `low_p_case`, `long_weak_case` | holds |
| E15 | `research/README.md:22` | the question it filed of its check, answered: one statistic (#81) | GitHub: #177's answer 1 | holds |
| E16 | `research/bayesian_alignment.md:10-11` | the rows read again on 2027-01-01, "each page open": three | the branch changes the text of those three rows and the line number alone of four more | holds |
| E17 | `research/bayesian_alignment.md:51-53` | "Ten more rows differ, among them" five | check: differs 10; the five named are `differs` rows | holds |
| E18 | `research/bayesian_alignment.md:53` | "none of those ten differences is itself a decision on the record" | the ten rows read: two name the owner, for a column's name (`diag_pass_fail`) and for the verdict (`no_false_positive`), not for the difference; two say no decision is recorded | holds |
| E19 | `research/bayesian_alignment.md:54` | the one about missing visits is open as #38 | GitHub: open | holds |
| E20 | `research/bayesian_alignment.md:156` | "Those pages are about falsification and fit no model" | pages 8 and 9, whole | holds |
| E21 | `research/bayesian_alignment.md:157-158` | a section "that does not use the words false positive" | page 521, section 15.3.2, which begins and ends on it; search: the words are on Rethinking pp. 8, 49, 51, 554 and 581 | holds |
| E22 | `research/bayesian_alignment.md:158-160` | "Where it first names occupancy models" | search: the word is on pp. 249 and 499, then the references and the index | holds |
| E23 | `research/bayesian_alignment.md:160-163` | "Elsewhere" Rethinking has two kinds of false positive and BDA3 two | pages 49, 51; BDA3 pp. 245, 16 to 19. The sentence does not say these are all (p. 554 has a third, of findings, and p. 336 a false alarm) | holds |
| E24 | `research/bayesian_alignment.md:172-174` | "Neither book teaches occupancy models beyond naming them" | search: on no page of BDA3; Rethinking as E22 | holds |
| E25 | `research/bayesian_alignment.md:174-176` | "peek's models assume none" | code: both occupancy simulators multiply the detections drawn by the state (`R/pk_sim_occupancy.R:96`, `R/pk_sim_multiscale.R:125`); a removal pass is drawn from the fish left (`R/pk_sim_removal.R:72`); activity overlap and richness fit no model of a false record | holds |
| E26 | `research/bayesian_alignment.md:176-177` | "Neither passage is about a model of detection" | pages 9 and 521 | holds |
| E27 | `research/bayesian_alignment.md:289-292` | the same page asks that the data be analysed as planned, and allows a documented change; two warnings elsewhere | pages 555, 97, 319 | holds |
| E28 | `research/bayesian_alignment.md:294-295` | "Aligned" with six rows named | each of the six is `aligned`; the parenthesis is not every aligned row of the part and does not say so | holds |
| E29 | `research/bayesian_alignment.md:295-298` | the bar and the rule were written before the results; the run writes nothing where a standard design misses | `R/recovery.R:27-30`; `data-raw/recovery_run.R:116-121`, above both writes (242, 272) | holds |
| E30 | `research/bayesian_alignment.md:300-306` | "Five rows hold a detail" | five rows named after it | holds |
| E31 | `research/bayesian_alignment.md:417-420` | four rows' line numbers: 119, 128, 87, 130 | check | holds |
| E32 | `research/bayesian_alignment.md:430` | `bar_refuses`: writes nothing if a standard design misses or has a fit that raised an error; "the run allows none: it stops" | code run: `recovery_refused()` FALSE, TRUE, TRUE, FALSE on a design that meets, one that misses, one with an error and a hard one; the stop | holds |
| E33 | `research/bayesian_alignment.md:436`, `:448` | `standard_rule`'s three limits; `no_false_positive`, "Neither page is about a model of detection" | check (the rule's values are settings a row owns); pages 9, 521 | holds |
| E34 | `research/bayesian_alignment.md:417` | `gof_refit`: "BDA3 ch. 4, p. 96 names the bootstrap only" | search: BDA3 has the word on pp. 93, 96, 100, 379, 548 and 571. Filed on 2026-12-31 as #182, open, and carried by #198; the branch changed this row's line number alone | **does not hold**, known and filed: not raised again |
| E35 | `research/bayesian_alignment.md:418` | `gof_p_value`: one p-value for each statistic a model has (removal has two); 199 by default; "the 39 the tests use" | check (settings); the three recovery tests of the check's power each use 39 | holds |
| E36 | `research/bayesian_alignment.md:419` | `gof_alpha`: passes at 0.05 or above; 0.040 rejected where the model holds | check (settings, numbers) | holds |
| E37 | `research/bayesian_alignment.md:420` | `gof_chat`: "used for nothing. Neither book has it" | code: c-hat is in the note's text and nowhere else under `R/`; search: on no page of either book | holds |
| E38 | `research/bayesian_alignment.md:505-508` | both rows had the verdict until 2027-01-01; each now rests on a page about something else | the rows at the merge-base; pages 9, 555 | holds |
| E39 | `research/bayesian_alignment.md:530` | Rethinking's pages read: 25 | check, both ways | holds |
| E40 | `research/bayesian_alignment.md:531` | BDA3's pages read: 30 | check, both ways | holds |
| E41 | `research/bayesian_alignment_multiscale.md:3` | the rows read on 2027-01-01: three | the three rows whose text the branch changed | holds |
| E42 | `research/bayesian_alignment_multiscale.md:7-8` | #81 and #83 "both answered by the owner"; #38 is open | GitHub | holds |
| E43 | `research/bayesian_alignment_multiscale.md:51-52` | "The help pages say so" | both pages (E1) | holds |
| E44 | `research/bayesian_alignment_multiscale.md:91-92` | the article says so, and so do both help pages | `vignettes/multiscale.Rmd:1400-1401`; E1 | holds |
| E45 | `research/bayesian_alignment_multiscale.md:94-95` | "None is added: the check stays one statistic" | code run: a multi-scale fit comes back with one `gof` row | holds |
| E46 | `research/bayesian_alignment_multiscale.md:167` | "(Rethinking ch. 3, 17)" | the script: the part cites exactly those | holds |
| E47 | `research/bayesian_alignment_multiscale.md:170-171` | an analysis designed before its data, a change documented and justified | page 555 | holds |
| E48 | `research/bayesian_alignment_multiscale.md:183-184` | a choice made on results and recorded is the change the page allows | page 555 | holds |
| E49 | `research/bayesian_alignment_multiscale.md:207-229` | 23 rows' line numbers | check | holds |
| E50 | `research/bayesian_alignment_multiscale.md:222` | `gof_statistic`: rejects 0.020, 0.045 and 1.000; the help pages say what it does not see; it stays the one statistic | `research/recovery_gof.csv`; E1; E45 | holds |
| E51 | `research/bayesian_alignment_multiscale.md:231`, `:233` | `no_false_positive` "at either scale"; `standard_rule`: "every survey of independent sites measured inside the rule meets the bar with room", "some larger surveys outside it meet too", and its last sentence on p. 555 | check (anchor, the rule's values); bundle: 49 kinds inside the rule, all meet, the least margin 3.33 errors; 16 outside meet; page 555 | holds |
| E52 | `research/bayesian_alignment_multiscale.md:184-185` | "Every kind of survey measured inside the rule, 31 of the 78 the script measures, meets the bar by 3.33 errors or more" | bundle: 102 kinds, 49 inside the rule; the least margin is 3.33 | **does not hold** (finding 2) |
| E53 | `research/bayesian_alignment_multiscale.md:207-229` | sets in the renumbered rows that a cheap probe reaches: intervals default to 0.95 as occupancy's do; three `estimates` rows; 1000 iterations and `1e-12`; the second start kept in 0.000 of fits on every standard design, occupancy's in 0.049 on one, 53 of 600 surveys; four sample checks; 199 simulated surveys by default; each of 20 sound surveys rejected; each formula `~1` | code run (a fit's rows, the defaults); `R/pk_fit_multiscale.R:517`; `research/recovery_starts.csv` (four rows at 0, one of occupancy's six at 0.049); `research/recovery.md:1273-1274`; `tests/testthat/test-recovery-multiscale-hard.R:157-166` | holds |
| E54 | `research/bayesian_alignment_multiscale.md:271` | Rethinking's pages read: 15 | check, both ways | holds |
| E55 | `research/bayesian_alignment_multiscale.md:207-229` | the other sentences of the 23 renumbered rows (what the likelihood, gradient, covariance and states do, and each row's page) | **not measured**: the branch changed each row's line number alone; the check holds the anchor, and the prose and pages are earlier reads' | not measured |
| E56 | `research/bayesian_alignment_overlap.md:7` | the question "this read answers for its own two rules" | the rows `smoothing_rule` and `interval_rule`, both aligned on p. 555; its `standard_rule` is D38's | holds |
| E57 | `research/bayesian_alignment_overlap.md:246-247` | the owner's answer for the pattern's rows: "the same" | `bar_refuses` aligned | holds |
| E58 | `research/references.csv:66`, `:70`, `:72` | lines 77 to 79, 146 to 149, 151 to 154; in the same rows' siblings, "line 12" and "line 10" | the lines printed from both files | holds |
| E59 | `research/references.md:140-141` | "Six of its rows had the verdict ... and it left three topics" | the table: six rows and three topics; the pattern's file at the park commit: six | holds |
| E60 | `research/references.md:142-144` | two of the six now read on the books' pages; "the other four keep the verdict" | check: outside the books 4, the other four by name | holds |
| E61 | `f:3-39` | the issue's context: two rows, both rows, no other move waited on, the Touches line, six rows, two members | GitHub: word for word #177's body. The Touches line is the issue's; the branch also changes `research/README.md` and overlap's file, which `t:146-147` and `f:308` record | holds |
| E62 | `f:45-47` | at the park: PASS for all three models; quotes 25, 4, 4; citations 124, 57, 71 | the check's entries at `1f97127`: three models and those pins. The 10 seconds was not measured | holds |
| E63 | `f:48-51` | rows outside the books: six, two and two, each named | the three tables at `1f97127` | holds |
| E64 | `f:52-55` | the runner reads each model's pins from the check; its last full log had 118 defects; the logs' README does not list each run's log | `data-raw/bayesian_alignment_mutate.py`; the log of 2026-11-28; the README | holds |
| E65 | `f:59-62` | the digest reads each file parsed and deparsed; `code_lines()` drops every line that starts with `#` | `R/recovery.R:305-306`; `data-raw/bayesian_alignment_check-model.R:374-377` | holds |
| E66 | `f:63-66` | four rows of the pattern's file cite `R/pk_diag_gof.R`; twenty-four of multi-scale's cite `R/pk_fit_multiscale.R`, one above `# Diagnostics`; removal's cites neither | the tables at `1f97127`: 4, 24, 0 | holds |
| E67 | `f:67-70` | two rows of `research/references.csv` anchored in one file and four in the other; five of the six name lines | the file at `1f97127`: 2 and 4; five name lines | holds |
| E68 | `f:76-82` | where the tree names #81 and #83: five places in the pattern's file, four in multi-scale's; no file under `R/`, `vignettes/`, `data-raw/` or `tests/` | `git grep` at `1f97127`: those nine lines and no other outside `planning/`, which names them in the backlog and the archives | holds |
| E69 | `f:86-92` | the article's sentence; the rates 0.045, 0.02 and 1 | `vignettes/multiscale.Rmd:1400-1401`; `research/recovery_gof.csv` | holds |
| E70 | `f:96-114` | 13 phrases, each on the page named; BDA3 p. 150 not searched | page: each phrase is on its page | holds |
| E71 | `f:118-120` | move 28 claimed one minute after this move; what it edits | GitHub: the two claim comments, 17:38:30 and 17:39:30 UTC; said of its plan, and what merged is at `f:156-159` | holds |
| E72 | `f:121`, `f:135-137` | move 26: first "on `research/recovery.md`", then the files its parked plan edits | the pair; GitHub: its pull request changes a line of `R/pk_fit_multiscale.R`, the alignment files, `research/references.md` and a log | holds, as a pair |
| E73 | `f:122` | no pull request was open when the plan was written | GitHub: none open between 17:19:41 and 20:35:59 UTC on 2026-12-31; the baseline commit is 18:02 UTC | holds |
| E74 | `f:126-128`, `t:67-69` | three fish-reader tests skip below the newer release | three `skip_if_not_installed()` lines name it | holds |
| E75 | `f:132` | words at the park: 4,838, 2,759, 3,221 | words at `1f97127` | holds |
| E76 | `f:133-134`, `t:70-71` | the check counts 56 and 36 rows; the README says 55 and 37 | `1f97127`: both. Removal's count was off too (35 against 36); all three are right at the merge-base | holds |
| E77 | `f:138-139` | three references rows name lines below the new sentences | E67 | holds |
| E78 | `f:71-72` | "Two rows of `research/references.csv` are anchored on lines of `research/references.md`'s table" | the file at `1f97127` and at HEAD: 12 rows are anchored on that table, the two named among them | **does not hold** (finding 4) |
| E79 | `f:140-144` | the runner prints its log; a run of every model writes the branch's log and a run of one writes none; `recovery_refused()` is what the logged run reads | this round's four runs wrote none; `data-raw/recovery_run.R:116` | holds |
| E80 | `f:150-152` | three answers, each recorded, none left open | GitHub; `t:74-84` | holds |
| E81 | `f:156-159` | of the files the plan names, ten moved on the default branch | `git diff --name-only 1f97127 96e2553` over the plan's 28 names: those ten | holds |
| E82 | `f:159-162` | a fourth model; 58 rows; the README gives the check's counts; overlap aligned on p. 555 "for its two rules written before their runs" | the check at the merge-base; the README; the two rows. Overlap's third such row, `standard_rule`, is named at `f:313` | holds, as a pair |
| E83 | `f:162-163`, `t:92-93` | move 26 is open as a pull request and has not merged | GitHub: open | holds |
| E84 | `f:167-172` | the baseline: quotes, citations, rows and verdicts of four models | the check on a copy of the merge-base: the same 4 rows of numbers | holds |
| E85 | `f:174-176` | all four PASS; lints 0 and 0; words 4,865 (27 more than 4,838), 2,759, 2,995 | the same runs; `lintr::lint()` on both files at the merge-base and at HEAD: 0; words | holds |
| E86 | `f:180-182` | what `multiscale_chisq()` tabulates: no site is in the table | code | holds |
| E87 | `f:186-190` | the scope and the rates; `document()` wrote two pages and nothing else | `research/recovery_gof.csv`; the diff changes two files under `man/` | holds |
| E88 | `f:194-200` | 5 lines added at line 36 and 7 at line 42; four rows and 23 renumbered, each of the 23 by 7; line 11 did not move; removal's and overlap's files cite neither; no prose cites a line of either file | the hunks (one line replaced by six after line 36; seven added after the paragraph that ends at line 42); the diff; searches of the tree | holds |
| E89 | `f:204-211` | the references rows' lines, printed: six rows | the five rows of the two files that name lines are all there, each printed line right; the sixth is one of the simulator's two | holds |
| E90 | `f:213-214` | the references test: 295 passed, none failed, errored or skipped | the test file run on a copy of HEAD with `NOT_CRAN=true`: 295, 0, 0, 0 | holds |
| E91 | `f:218-236` | both books' text by page; 14 rows, each sentence on its page | page: each is; every page `t:165-167` lists has a row | holds |
| E92 | `f:240-246` | the false-detection family: 52 hits, and the pages beyond those above | search with the family as written: 52 matches; the pages with one are exactly those named and those above | holds |
| E93 | `f:246-250` | occupancy models are named on Rethinking pp. 249 and 499 only; BDA3's hits; no hit puts a false detection in a model of detection, and the rows do not say so | search; the rows | holds |
| E94 | `f:251-259` | the plan family's pages beyond those above | search: each page named is a hit. The list is the hits that bear on a plan and not every page with one (BDA3 pp. 93, 98, 133 and 134 have "multiple comparisons" too, in a list of topics, two notes and an exercise); the next sentence rests nothing on its being whole | holds |
| E95 | `f:263-269` | lines 116 to 121 stop above every write; four calls of `recovery_refused()`; the bar set at #3's gate | code: the writes are at lines 242 and 272; code run: FALSE, TRUE, TRUE, FALSE; `R/recovery.R:27` | holds |
| E96 | `f:273-278` | what was added by hand: 2 quotes, 16 page citations (listed), 0 and 4 | counted in the diff: 2, 16, 0, 4; check: 27, 140, 4, 61 | holds |
| E97 | `f:280-282` | the verdicts after | check | holds |
| E98 | `f:284-288` | the heading "Every claim this branch wrote or changed", by a search for eight terms | the table's 22 rows; the pins and the references rows' lines are in their own tables above it. Two of its rows are findings 1 and 2, and the cell of `f:312` quotes one of two phrases of its line (below) | holds |
| E99 | `f:292`, `f:296` | the help and NEWS row; "differs 10, differs by design 4" | E1 to E8; check | holds |
| E100 | `f:297-298` | "Six rows did" and "Six rows were" kept; "nine checks" and "Five of the nine" kept, as checks and not rows | the six rows #18 found should change; code run: an occupancy fit comes back with nine checks | holds |
| E101 | `f:299-303` | the two parts, the three rows, the limits; "four rows" still outside the books | E20 to E38; check: 4 | holds |
| E102 | `f:304-306` | multi-scale's four places, its rule and its `no_false_positive` | E41 to E51 | holds |
| E103 | `f:182-185` | the statistics 1.982111 and 3.510723 | **not measured**: no seed is recorded. The property was reproduced on another survey (E4) | not measured |
| E104 | `f:308` | overlap: two phrases, 2,995 words to 2,998 | the diff; words | holds |
| E105 | `f:309-310` | `references.md`: six, two and four; "Two of the nine" and "one of the nine" kept | E59, E60; the table: `optimiser_code` has no source, `bar_refuses` one outside the store | holds |
| E106 | `f:311-312` | the README row changed; `research/public.md`'s "each row #18 left `outside the books`" kept | E15; `research/public.md:22`. The same cell of that file has a second phrase in the present tense ("the rows `outside the books` ... (12 rows, each with a page"), which reads true as the bar's own shorthand for the six and is not in this row | holds |
| E107 | `f:307` | "Thirty-six choices" kept, as a count of rows | check: 36 | holds |
| E108 | `t:8`, `t:19-20` | two members; one phase, in four parts | GitHub; Parts A to D | holds |
| E109 | `t:12-17` | three questions answered; "each part below says what the review changed" | `t:74-84`; each of the four parts opens with that sentence | holds |
| E110 | `t:24-27` | the logged run measured "one such scenario" | `research/recovery_gof.csv`: one row where theta differs among sites | holds |
| E111 | `t:28-32` | no code under `R/` changes what it does | the diff under `R/`: every changed line is a roxygen line | holds |
| E112 | `t:33-38` | four rows, twenty-four rows, three rows of `research/references.csv` | E66, E67, E77 | holds |
| E113 | `t:39-44`, `t:93-96` | the `standard_rule` rows #83 names; "the two reads still to come (#56, #80)" | the pair: D37 to D40 | holds, as a pair |
| E114 | `t:53-61` | "Two other moves edit files this one edits" | said at the park of moves 26 and 28; at the resume one had merged (`t:86`). Today two open pull requests change files this branch changes: move 26's and #80's | holds, as dated |
| E115 | `f:246-247` | "41 hits" | **not measured**: how a hit was counted is not recorded; the family as written gives 44 matches here, on 42 lines | not measured |
| E116 | `t:62-66` | one NEWS bullet under a new heading; the check passed for all three models | `NEWS.md:1-8`; E62 | holds |
| E117 | `f:251-255` | "77 hits" | **not measured**: the family as written gives 58 matches here, and 81 with `forking` alone, the form that finds the "garden of forking data" the sentence names; how a hit was counted is not recorded | not measured |
| E118 | `t:72-73` | #177 has one comment; #81 and #83 have none | GitHub: 1, 0, 0 | holds |
| E119 | `t:74-84` | the three answers and what each means | GitHub: #177's answers | holds |
| E120 | `t:85-90` | four models; 58 rows, two new; overlap's two rules | E82 | holds, as a pair |
| E121 | `f:267-268` | the script was not run | **not measured**: nothing in the tree can show a run that was not made; no output of one is in the diff | not measured |
| E122 | `t:90-92` | the README "now gives the counts the check gives (58, 36, 36)" | the README gives 58, 36, 36 and 33 and the check gives the same four; the parenthesis names three of them | holds |
| E123 | `t:92` | `NEWS.md` opens at 0.11.2, released | true at the resume and of the branch's tree below its new heading; the default branch has opened at 0.12.0 since 04:25 UTC | holds, as dated |
| E124 | `t:105-115` | Part A: the answers read, the merge, the baseline (at the park 25, 4, 4; 124, 57, 71; 56, 36, 36), the lint baseline | E80, D30, E62, E76, E85 | holds |
| E125 | `t:122-130` | the sentence in both files; "the line" and "the two lines" `research/references.csv` anchors, not reflowed | the anchors are each on one line (E90) | holds |
| E126 | `t:131-137` | the rates; two pages of `man/` change and no other; one heading and one bullet | E5, E87, E116 | holds |
| E127 | `t:138-145` | "the pattern's four"; multi-scale's below the new sentence; "the three that moved" | E88, E58 | holds |
| E128 | `t:146-150` | multi-scale's row, part, "In brief" and header, and the README's row | E41 to E45, E15 | holds |
| E129 | `t:165-169` | each passage #83 lists, 14 pages or ranges, recorded | GitHub: issue 83 lists those; `f:221-236` has a row for each | holds |
| E130 | `t:170-172` | each sentence that says what the books do not have, searched | two such sentences were written (E21, E22); E92, E93 | holds |
| E131 | `t:173-183` | `no_false_positive` in both files; `bar_refuses` held to the code two ways; `standard_rule` in both | D33, E32, E95 | holds |
| E132 | `t:184-188` | each place in the prose brought to the verdicts | E16 to E18, E20 to E30, E38, E41 to E43 | holds |
| E133 | `t:189-191` | "The pages read" in each file changed lists every page now cited; the pins | check, both ways, for the three alignment files changed | holds |
| E134 | `f:307` | "Nine outside it meet too" kept, as a count of surveys | bundle: 16 kinds outside the rule meet the bar, 12 of them by 2 errors or more; before #109's bundle, 12 and 9 | **does not hold** (finding 2) |
| E135 | `t:192-197` | `references.md`: the sentence that moves and the two counts that do not; the table keeps both rows | E59, E60, E105 | holds |
| E136 | `t:198-205` | the list of claims; the words before and after; multi-scale's under 3,000 | E98; D17, D18 | holds |
| E137 | `t:209-212` | what the review changed in Part D | `review-plan.md`, findings 1 to 3 | holds |
| E138 | `t:242-263` | the validation's list; "`recovery_refused()` on three made-up summaries" | four were run (E95), the three named among them | holds |
| E139 | `p:3-8` | the session of 2026-12-31: the branch, the baseline, the park | the baseline commit, 18:02 UTC that day | holds |
| E140 | `p:10-98` | the resume block's seven `git diff` lines over "plan files" | 28 names, the 28 that `review-plan.md` lists | holds |
| E141 | `research/bayesian_alignment_multiscale.md:92-95` | "a second can be asked for in an issue of its own, measured first" | GitHub: issue 81's last line of "Options"; #177's answer 1 | holds |
| E142 | `research/references.md:144-145` | "The verdicts stay in that file" | the table's last column reads the literature, the pattern's file the books | holds |
| E143 | `research/bayesian_alignment.md:285-287` | a test is set before its results are seen; the quote | page 555; the check holds the quote | holds |
| E144 | `research/bayesian_alignment.md:151-154` | said of a sighting of a bird thought extinct and of a measurement in physics; the quote | pages 8 and 9; the check holds the quote | holds |
| E145 | `f:45` and `t:64-66` | "in 10 seconds" | not a set; listed with E62 | holds |
| E146 | `t:45-52` | a row cites the pages that decide its verdict; #81 itself is the issue a split would file; `research/recovery.md` is not edited | rules of work and a decision; the diff does not touch `research/recovery.md` | holds |
| E147 | `t:21-23` | the help sentence carries no number | both pages: none | holds |
| E148 | `f:116-122` | "Other sessions on the same files": three entries | E71 to E73 | holds |
| E149 | `f:293` to `f:295`, `f:313` | four rows of the claims table | D1 to D16 | see D |
| E150 | `t:214-232` | Part D's first eight steps | not yet run, as the round's brief says; nothing in them is a statement of the tree. The first names move 28's verdict alone (see "What changed outside the branch") | holds |
| E151 | `research/bayesian_alignment.md:10-14` | the header's list under "Issues": #18, #3, #19 to #22, #23, #83 | GitHub: each is what the header says of it; the list claims no more than it names | holds |
| E152 | `research/bayesian_alignment_multiscale.md:46-52` | "As the pattern does, in the same rows and for the same reasons" | multi-scale's six `differs` rows each have a pattern row of the same name with `differs`, `no_false_positive` now among them | holds |
| E153 | `research/bayesian_alignment_multiscale.md:185-188` | "five surveys of 60 or 100 sites a floor turns away" and "four at occupancy 0.6 or 0.7 ... three of them at 60 sites and one at 40" | bundle: the five and the four are there as described; see finding 2 for "past its range" and for the three more | holds of the nine it names |
| E154 | `research/README.md:22` | "the row that should change at the first read, the rule that calls a design standard, read again for #92 and aligned" | check: 0 rows should change; `standard_rule` aligned | holds |
| E155 | `research/bayesian_alignment_multiscale.md:233` | `standard_rule`: "Three parts were chosen on measurements, each by a rule written before its grid was run" | `research/recovery.md`, the three sections on the floor, the share and the range, each naming a rule written at a gate before its grid | holds |
| E156 | `f:90-92`, `f:186-189` | "200 surveys, 99 simulated surveys each" | `research/recovery_gof.csv`: `datasets` 200, `nsim` 99 | holds |
| E157 | `t:85-86`, `f:156` | what moved "between the park and the resume" | dated; see "What changed outside the branch" for what has moved since | holds, as dated |
| E158 | `research/bayesian_alignment.md:430` | `bar_refuses`: "a limit is never loosened to pass" | `R/recovery.R:27-30`: the bar's two numbers as set at #3's gate; the stop | holds |
| E159 | `research/bayesian_alignment_multiscale.md:231` | the verdict "is the pattern's row's" | the pattern's row: `differs`, owner, 2027-01-01 | holds |
| E160 | `NEWS.md:6-8` | the article "has how often such surveys failed it" | the article's table under "What does the goodness-of-fit check see?" | holds |
| E161 | `t:86-88` | "two new" rows, `checks_no_optimiser` and `recovery_no_gof` | the pattern's table between the park and the merge-base: those two added | holds |
| E162 | `t:102-103` | Part A's note of what the review changed: three things | `review-plan.md`, findings 2, 3 and 15 | holds |
| E163 | `t:119-120`, `t:161-163` | Parts B and C's notes of what the review changed | `review-plan.md`, findings 8 and 13; 6, 10, 12 and 14 | holds |
| E164 | `f:43-44` | the heading "The check as it stands", at `1f97127` | E62 to E64 | holds |
| E165 | `f:57-58` | the heading "What a help line moves": the digest, the word counts, cited lines, the references rows | E65 to E67; E78 is its last entry | see E78 |
| E166 | `research/bayesian_alignment.md:295-300` | the page is about a study and allows a change where the run allows none; the verdict is the owner's; until then outside the books | page 555; the stop; #177's answer 3; the row at the merge-base | holds |
| E167 | `research/bayesian_alignment.md:174-178` | the verdict is the owner's, of 2027-01-01; until then the row was outside the books | #177's answer 2; the row at the merge-base | holds |
| E168 | `t:233-234` | "If its default branch moved onto a file a log names, merge and make this part's runs again" | **not measured**: the logs are not written yet. The default branch has moved, onto `NEWS.md` among this branch's files | not measured |
| E169 | `research/bayesian_alignment_multiscale.md:51-52`, `:94`, `:222` | "(owner, 2027-01-01, #81)", three times | GitHub: #177's answer 1, of that date | holds |
| E170 | `research/bayesian_alignment.md:430`, `:448` | "The verdict: owner, 2027-01-01, #83", twice | GitHub: answers 3 and 2 | holds |
| E171 | `p:102-109` | the session's three entries | D30 to D36 | see D |

## Findings

- **[severity: fragile]** `planning/active/findings.md:294` — the list the row gives of what is
  open is short again, of #198. (This row was written by round 2's fix and rewritten by round
  3's.) The "checked against" cell reads "GitHub, 2027-01-01: open issues whose body names
  `bayesian_alignment.md` are #182, #83, #80, #38, this move's #177 and the umbrella #9". Issue
  198 was filed at 04:20:01 UTC on 2027-01-01, its body names `research/bayesian_alignment.md`
  in its Touches line and it carries #182, and round 3's fix, which rewrote this row, was
  committed at 04:25:27 UTC. Since 04:45:43 UTC the pull request for #80's read (#199) names
  the file too. The cell carries a date and no time, and the set changed twice on that date,
  so the record is true of GitHub only before 04:20 UTC. It is the fourth place the same list
  has gone short (the header's clause, its rewording, the reason given for the cut, and this
  cell), and the cell beside it says why the first three went: "A list of what is open is
  GitHub's to give". Nothing in `research/` is wrong; the archive keeps this row as what was
  checked.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:184-188` and
  `planning/active/findings.md:307` — two counts in the part the branch added a sentence to
  describe a bundle the tree no longer has. The part says "Every kind of survey measured inside
  the rule, 31 of the 78 the script measures, meets the bar by 3.33 errors or more. Nine outside
  it meet too, by 2 errors or more: five surveys of 60 or 100 sites a floor turns away ... and
  four at occupancy 0.6 or 0.7, past its range". `inst/vignette-data/samples_multiscale.rds` at
  HEAD (built 2026-12-02, for #109) holds 102 kinds, 49 of them inside the rule (the least
  margin is still 3.33), and 16 outside that meet the bar, 12 of them by 2 errors or more: the
  five and the four the sentence names, and three at occupancy 0.7 with a site detection of
  0.96. Since #109 the rule's occupancy reaches 0.7 (`recovery_in_rule_multiscale()`; the row
  `standard_rule` of the same file says so), so the four are outside on the floor for their
  occupancy and not "past its range". The bundle before #109 gives the sentence's numbers
  exactly: 78 kinds, 31 inside, 9 outside by 2 errors or more. The sentence predates this
  branch (written 2026-11-26; the file's header dates only the rule's row to #109). It is
  raised here because the branch inserted its sentence on p. 555 into this paragraph, and its
  list of claims records the paragraph as changed and "Nine outside it meet too" as kept, on
  the ground that it counts surveys and not verdicts: the count was held to what kind of count
  it is and not to the bundle. No check holds a count of kinds or a number of two decimals.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** `research/README.md:22` — the row the branch edited lists, among
  multi-scale's twelve choices of its own, "the form its search is made on". That choice is the
  pattern's row since #93 (`search_form`, `research/bayesian_alignment.md:408`), which the file
  the row describes says in as many words: "twelve are its own, since #93 moved the search on a
  form (`search_form`) to the pattern file" (`research/bayesian_alignment_multiscale.md:33-34`).
  The check's entry for multi-scale lists 24 names shared with the pattern and the twelve rows
  left hold no row on the form. The parenthesis was written on 2026-11-26, when the row read 37
  choices and 13 of its own; the default branch later corrected this row's counts to 36 and 12
  (`task_plan.md:239-240` notes the first) and left the list beside them. It predates this
  branch; it is raised because the branch's diff rewrites this line and `findings.md:311`
  records the row as read.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `planning/active/findings.md:71-72` — "Two rows of
  `research/references.csv` are anchored on lines of `research/references.md`'s table: the rows
  that begin `no_false_positive` and `bar_refuses`." Twelve rows are anchored on that table, at
  the park commit the section names and at HEAD (one or two for each of its nine lines); the
  two named are the ones this move's verdicts bear on. The plan drew the right conclusion from
  it (`task_plan.md:196-197`, both rows' first cells stay) and the branch edits no other line
  of that table, so nothing in the tree rests on the count. It is a count that stands for a
  set and was held to the two members in mind, in the part of `findings.md` round 3's
  enumeration did not reach (it began at the resume).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

One member that does not hold is not raised as a finding: E34, the pattern's row `gof_refit`
and its "BDA3 ch. 4, p. 96 names the bootstrap only". It was filed as #182 before this branch
was resumed, is open, is carried by #198, and the branch changed that row's line number alone.

## Checked and found as written

- **Every other member of D**, the text the review's fixes wrote, holds against its source:
  the two headings against their parts' citations, the word counts at each commit named, the
  record of what was left and why, the pull request's list against every place that feeds it.
- **The sets the check closes** (pages cited against pages listed, rows against choices, the
  three pins) hold at `590a659` for all four models, and the baseline table holds at the
  merge-base.
- **Every sentence about what the books do not have** was searched again over both whole texts
  by printed page: the words false positive are on Rethinking pp. 8, 49, 51, 554 and 581 and on
  no page of BDA3; occupancy is on Rethinking pp. 249 and 499, then the references and the
  index, and on no page of BDA3; c-hat and "parametric bootstrap" are on no page of either.
- **Private text**: the `+` lines of the fixes' diff and this file were read for home paths,
  scratch paths, host names, account names and private repository names: none.

## Not checked

The test suite, `R CMD check`, `pkgdown::check_pkgdown()`, the planted defects,
`data-raw/references_check.R`, `data-raw/recovery_run.R` and `data-raw/public_scan.py` (none
run); the sentences of the 23 renumbered rows beyond E53 (E55); the two hit counts and the two
seeded statistics listed as not measured; the shell lines of the resume block in `progress.md`
beyond their list of files; `review-plan.md` and the three earlier round files, which are each
reader's statements at the commit it read.
