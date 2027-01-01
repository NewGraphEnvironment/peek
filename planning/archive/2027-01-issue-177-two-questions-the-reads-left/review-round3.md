# Review round 3 (enumeration): branch `177-backlog-move-25-two-questions-the-reads`

Read at commit `0ad4a4b`, 2027-01-01 UTC. The default branch's tip, asked of GitHub, was still
the branch's merge-base (`96e2553`). Nothing in the checkout was changed but this file. Probes
that write (regenerating `man/`, a test file, the check at the merge-base) were run on copies of
the tree at `0ad4a4b` and at `96e2553` made outside the checkout with `git archive`.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "Do not edit files a long test run is reading", "A link to a
  repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an
  interpolated value cannot see the claim around it" and "Extracted PDF text carries corrupted
  glyphs, and a tolerant parser turns them into wrong numbers"; 20 headings not read.
- `code-check-r.md`: 6 headings read in full ("Inserting a helper between a roxygen block and its
  function rebinds `@export`", "A `data-raw/` script must load the source tree, not the installed
  package", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests",
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight",
  "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "testthat counts an
  uncaught error under `error`, not `failed`"); 138 not read.
- `code-check-shell.md`: 5 headings read, for the shell lines committed in
  `planning/active/progress.md` and for this round's own probes ("`git diff a..b` compares TIPS;
  a change on `a` shows up as the branch's", "`gh api` prints an HTTP error's body on stdout and
  exits 1, ignoring `--jq`", "A failed `git fetch` leaves the comparison you make next reading
  stale refs", "`a && b || c` runs `c` when any step before the `||` fails", "A verification
  command can be shadowed by a shell function or alias", the last to the fourth entry of its
  evidence); 76 not read.
- `code-check-spatial.md`: no heading read (the diff uses no spatial tool); 103 not read.
- index, diff and changed files read from file

## Mechanism

Every earlier finding is one shape: **a sentence that stands for a set, held to its own
members and never to the set.** What is open about a file, the chapters a part cites, the words
in a file at a commit, what the pull request's body must carry: each is a list or a count whose
source of truth lives somewhere else (GitHub, the part's own citations, the tree at HEAD, the
plan's other lines). Each was checked by asking whether what it names is true (is issue 38
open?), which cannot show a member that is missing, and each was written once and then outlived
an event that changed the set: the default branch merged during the park, a round's own fix
added words or reworded a clause, an issue was filed elsewhere. The misplaced heading in
`progress.md` is the same thing from the edit's side: the edit was held to its own success, not
to a read of what it left.

The alignment check closes the sets it can enumerate, both ways (pages cited against pages
listed, rows against choices, citations against a pinned count). What it cannot close is a set
written in prose, and five of the seven findings of rounds 1 and 2 were in one (the other two
were the misplaced edit and a verdict's label read beside its legend). So the candidate set is: every
sentence, row, heading, list and pin the diff wrote outside `planning/` (A); every other place
that states a fact the diff changed (B); and every statement in the planning files, made at the
resume, that something was measured or is true of the tree (C). Each member below was measured
against its source, not against itself.

## Enumeration

Sizes: **A 96, B 32, C 122.** Holds: A 96 of 96, B 31 of 32, C 114 of 122. Does not hold: B 1
(B17) and C 5 (C64, C82, C86, C121, C122), which are three findings: B17, C82, C121 and C122
are one. Not measured: C 3 (C17, C54, C97), each with its reason.

**Outside `planning/` the enumeration shows nothing above its source of truth:** every sentence
about a page is borne by the page, every sentence about the code by the code, every count by
the check, every issue named by GitHub, and `man/` is what the roxygen text generates. The
three findings are all in `planning/active/`, two of them in sentences written by round 2's
fix.

How each kind was measured:

- **check**: `Rscript data-raw/bayesian_alignment_check.R <model>`, one model a call, at
  `0ad4a4b`: occupancy PASS (27 quotes, 140 page citations, 58 rows: aligned 35, differs 10,
  differs by design 4, no bearing 5, outside the books 4); multiscale PASS (4, 61, 36 rows:
  aligned 24, differs 6, differs by design 3, no bearing 2, outside the books 1); removal PASS
  (4, 71, 36 rows); overlap PASS (6, 58, 33 rows). No log written, tree left as committed.
- **page**: the printed page read from the books' PDFs (`pdftotext -layout`, the printed page
  the PDF's less 16 and less 10). Read whole: Rethinking pp. 8, 9, 49, 51, 97, 249, 319, 520,
  521 and 555. Read at the passage and the lines around it: Rethinking pp. 499 and 554; BDA3
  pp. 16 to 19, 150 and 245.
- **search**: both books' whole text split by printed page and searched by word family.
- **code**: the code read, or run with the package loaded from the source tree.
- **GitHub**: the REST API, read-only, 2027-01-01.

### A: what the diff wrote or changed outside `planning/`

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| A1 | `NEWS.md:1` | a development heading above 0.11.2 | `DESCRIPTION` is 0.11.2, released on the default branch; the bullet sits above it | holds |
| A2 | `NEWS.md:2-4` | both help pages say what a multi-scale fit's check does not see, where the fit gives every site one value | the two help pages (A5, A8) | holds |
| A3 | `NEWS.md:4-5` | the statistic counts samples by positive replicates over all the sites together | code: `multiscale_chisq()` tabulates over every sample in a group of replicates run | holds |
| A4 | `NEWS.md:5-7` | the article has how often such surveys failed; the link | `vignettes/multiscale.Rmd`, the table after "What does the goodness-of-fit check see?"; the link answers 200 after one redirect and the page has the section | holds |
| A5 | `R/pk_diag_gof.R:37-38` | a multi-scale fit's check does not see DNA likelier in some sites' samples, where the fit gives every site one value | code, and A7's rates | holds |
| A6 | `R/pk_diag_gof.R:39-40` | counted over all sites together, so which site a sample came from is not in it | code run: statistic 6.129249, and 6.129249 with the 200 samples dealt to other sites; the same with a site covariate on psi or on theta and the fitted values held | holds |
| A7 | `R/pk_diag_gof.R:40-42` | measured on surveys with equal samples and replicates, which failed no more often than surveys the model fits | `research/recovery_gof.csv`: `theta_differs` 0.02, `holds` 0.045, 200 surveys each of 40 sites, 5 samples, 6 replicates; `recovery_gof_multiscale()` has no replicate left out | holds |
| A8 | `R/pk_fit_multiscale.R:44-45` | as A5, "one `theta`" | as A5 | holds |
| A9 | `R/pk_fit_multiscale.R:45-47` | as A6 | as A6 | holds |
| A10 | `R/pk_fit_multiscale.R:47-49` | as A7, with the link to `pk_diag_gof()` | as A7; the link resolves in the generated page | holds |
| A11 | `man/pk_diag_gof.Rd:60-65` | the page is the roxygen text | both pages deleted in a copy and regenerated: byte-identical to the committed ones, all 28 pages and `NAMESPACE` equal | holds |
| A12 | `man/pk_fit_multiscale.Rd:96-101` | the same | the same | holds |
| A13 | `data-raw/bayesian_alignment_check.R:132` | `n_quotes` 27 | check | holds |
| A14 | `data-raw/bayesian_alignment_check.R:133` | `n_pages` 140 | check | holds |
| A15 | `data-raw/bayesian_alignment_check.R:248` | `n_pages` 61 | check | holds |
| A16 | `research/README.md:22` | the question multi-scale's read filed is answered: one statistic, as now (#81) | GitHub: issue 177's body, answer 1 | holds |
| A17 | `research/bayesian_alignment.md:10-11` | three rows read again on 2027-01-01, each page open | the three rows' text changed in this diff; their pages (below) | holds |
| A18 | `research/bayesian_alignment.md:13-14` | #83 asked two verdicts again, and the owner answered both that day | GitHub: issue 83; issue 177's answers 2 and 3, dated 2027-01-01, author the owner | holds |
| A19 | `research/bayesian_alignment.md:51-54` | ten more rows differ, five named; none a decision on the record; missing visits open as #38 | check: differs 10; the five named rows are `differs`; issue 38 open. The owner's decision on `no_false_positive` is of its verdict, not of the difference | holds |
| A20 | `research/bayesian_alignment.md:134` | the heading's chapters | a script over each part: chapters named equal chapters cited | holds |
| A21 | `research/bayesian_alignment.md:151-153` | said of a sighting of a bird thought extinct and of a measurement in physics; the quote | page 9 (and 8); the check holds the quote | holds |
| A22 | `research/bayesian_alignment.md:154` | those pages are about falsification and fit no model | pages 8, 9 | holds |
| A23 | `research/bayesian_alignment.md:154-156` | a presence recorded with error gets a probability a record and is averaged over; the section does not say false positive | page 521, "Discrete error"; search: the words are on Rethinking pp. 8, 49, 51, 554 and 581 only | holds |
| A24 | `research/bayesian_alignment.md:156-158` | where it first names occupancy models, what cannot be trusted is a value of the outcome, usually zero | page 249; search: the word is on pp. 249, 499, then the references and the index | holds |
| A25 | `research/bayesian_alignment.md:158-161` | a blood test and a significance test; a test that falsely finds cancer; false matches, by a mixture model | pages 49, 51; BDA3 pp. 245, 16 to 19 | holds |
| A26 | `research/bayesian_alignment.md:172-174` | independence of visits is outside the books | the row's verdict | holds |
| A27 | `research/bayesian_alignment.md:174-176` | no false detection differs: the book calls one plausible and shows an error in a recorded presence entering a model | pages 9, 521; the row's verdict; the owner's answer 2 | holds |
| A28 | `research/bayesian_alignment.md:176-178` | neither passage is about a model of detection; the verdict is the owner's; before it, outside the books by #18 | pages 9, 521; issue 177; the row at the merge-base | holds |
| A29 | `research/bayesian_alignment.md:264` | the heading's chapters | the script, as A20 | holds |
| A30 | `research/bayesian_alignment.md:285-286` | a test is set before its results are seen; the quote | page 555; the check holds the quote | holds |
| A31 | `research/bayesian_alignment.md:287-288` | the page asks that the data be analysed as planned and allows a documented, justified change | page 555 | holds |
| A32 | `research/bayesian_alignment.md:288-290` | a model adjusted in light of the data to a wanted result; many analyses tried, one reported | pages 97, 319 | holds |
| A33 | `research/bayesian_alignment.md:294-295` | six rows aligned | the six rows' verdicts | holds |
| A34 | `research/bayesian_alignment.md:295-298` | the logged run writes nothing where a standard design misses, by a stop in the code | code: `data-raw/recovery_run.R` lines 116 to 121, above both writes (242, 272) | holds |
| A35 | `research/bayesian_alignment.md:298-300` | the page is about a study, and allows a change where the run allows none; the owner's verdict; before it, outside the books | page 555; the code; issue 177; the row at the merge-base | holds |
| A36 | `research/bayesian_alignment.md:417` | `gof_refit` at `R/pk_diag_gof.R:119` | check | holds |
| A37 | `research/bayesian_alignment.md:418` | `gof_p_value` at `:128` | check | holds |
| A38 | `research/bayesian_alignment.md:419` | `gof_alpha` at `:87` | check | holds |
| A39 | `research/bayesian_alignment.md:420` | `gof_chat` at `:130` | check | holds |
| A40 | `research/bayesian_alignment.md:430` | `bar_refuses`: a bar set first and held is what the book asks of a study, against a model adjusted to a wanted result | pages 555, 97 | holds |
| A41 | `research/bayesian_alignment.md:430` | the book allows a documented change and the run allows none: it stops | page 555; the code, as A34 | holds |
| A42 | `research/bayesian_alignment.md:430` | the page is about a study and its data | page 555 | holds |
| A43 | `research/bayesian_alignment.md:430` | aligned; owner, 2027-01-01, #83 | issue 177, answer 3 | holds |
| A44 | `research/bayesian_alignment.md:436` | `standard_rule`: written before the results, as the book asks of an analysis | page 555 | holds |
| A45 | `research/bayesian_alignment.md:448` | `no_false_positive`: plausible on pages that fit no model; an error in a recorded presence as a probability a record, without the words | pages 9, 521; search, as A23 | holds |
| A46 | `research/bayesian_alignment.md:448` | peek's models assume none | code: the anchored line multiplies detections by the state; both fits' help | holds |
| A47 | `research/bayesian_alignment.md:448` | neither page is about a model of detection | pages 9, 521 | holds |
| A48 | `research/bayesian_alignment.md:448` | differs; owner, 2027-01-01, #83 | issue 177, answer 2 | holds |
| A49 | `research/bayesian_alignment.md:505-508` | both rows had the verdict until 2027-01-01; now differs and aligned, on pages about a claim falsified and a study planned | the rows at the merge-base and at HEAD; pages 9, 555 | holds |
| A50 | `research/bayesian_alignment.md:530` | Rethinking's pages read | check: 25 cited, 25 listed | holds |
| A51 | `research/bayesian_alignment.md:531` | BDA3's pages read | check: 30 cited, 30 listed | holds |
| A52 | `research/bayesian_alignment_multiscale.md:3` | three rows read on 2027-01-01 | the three rows whose text changed | holds |
| A53 | `research/bayesian_alignment_multiscale.md:7-8` | #81 and #83 both answered by the owner that day; #38 open | GitHub | holds |
| A54 | `research/bayesian_alignment_multiscale.md:51-52` | the help pages say so; one statistic, owner | A5 to A10; issue 177, answer 1 | holds |
| A55 | `research/bayesian_alignment_multiscale.md:91-92` | the article says so, and since #81 both help pages | the article's section; A5, A8 | holds |
| A56 | `research/bayesian_alignment_multiscale.md:94-95` | none is added; a second can be asked for in its own issue, measured first | issue 177, answer 1; issue 81's last line of "Options" | holds |
| A57 | `research/bayesian_alignment_multiscale.md:167` | the heading's chapters | the script, as A20 | holds |
| A58 | `research/bayesian_alignment_multiscale.md:169-171` | an analysis designed before its data, a change documented and justified | page 555 | holds |
| A59 | `research/bayesian_alignment_multiscale.md:183-184` | a choice made on results and recorded is the change the page allows | page 555; the sentence before it in the file | holds |
| A60 | `research/bayesian_alignment_multiscale.md:207` | `interval_level` at `R/pk_fit_multiscale.R:193` | check | holds |
| A61 | `:208` | `estimate_at_mean` at `:556` | check | holds |
| A62 | `:209` | `likelihood_no_prior` at `:516` | check | holds |
| A63 | `:210` | `likelihood_product` at `:428` | check | holds |
| A64 | `:211` | `log_scale` at `:402` | check | holds |
| A65 | `:212` | `gradient_analytic` at `:456` | check | holds |
| A66 | `:213` | `optimiser_limits` at `:517` | check | holds |
| A67 | `:214` | `two_starts` at `:487` | check | holds |
| A68 | `:215` | `start_from_data` at `:477` | check | holds |
| A69 | `:216` | `covariance_from_hessian` at `:542` | check | holds |
| A70 | `:217` | `sample_checks` at `:700` | check | holds |
| A71 | `:218` | `state_summed_out` at `:430` | check | holds |
| A72 | `:219` | `no_site_state` at `:629` | check | holds |
| A73 | `:220` | `sample_state` at `:648` | check | holds |
| A74 | `:221` | `state_reads_by_row` at `:682` | check | holds |
| A75 | `:222` | `gof_statistic` at `:738` | check | holds |
| A76 | `:223` | `gof_simulate_plugin` at `:787` | check | holds |
| A77 | `:224` | `gof_keeps_missing` at `:789` | check | holds |
| A78 | `:225` | `aic` at `:569` | check | holds |
| A79 | `:226` | `covariate_place` at `:295` | check | holds |
| A80 | `:227` | `design_from_kept_data` at `:224` | check | holds |
| A81 | `:228` | `missing_visit` at `:422` | check | holds |
| A82 | `:229` | `missing_covariate` at `:317` | check | holds |
| A83 | `research/bayesian_alignment_multiscale.md:222` | `gof_statistic`: the help pages say what it does not see; one statistic, owner, #81 | A5 to A10; issue 177 | holds |
| A84 | `research/bayesian_alignment_multiscale.md:231` | `no_false_positive`: plausible on pages that fit no model; an error in a recorded presence entering one | pages 9, 521 | holds |
| A85 | `research/bayesian_alignment_multiscale.md:231` | neither page is about a model of detection | pages 9, 521 | holds |
| A86 | `research/bayesian_alignment_multiscale.md:231` | differs; the pattern's row's verdict; owner | issue 177, answer 2 ("in the pattern's file and in multi-scale's") | holds |
| A87 | `research/bayesian_alignment_multiscale.md:233` | `standard_rule`: what the book asks, a documented change allowed; the floor's line chosen after both were seen, and the row says so | page 555; the row | holds |
| A88 | `research/bayesian_alignment_multiscale.md:271` | Rethinking's pages read | check: 15 cited, 15 listed | holds |
| A89 | `research/bayesian_alignment_overlap.md:7` | #83 asked | issue 83 answered, not yet closed | holds |
| A90 | `research/bayesian_alignment_overlap.md:246-247` | the owner's answer was the same | `bar_refuses` aligned; overlap's two rules aligned | holds |
| A91 | `research/references.csv:66` | the entry is at lines 77 to 79 | `R/pk_diag_gof.R` 77 to 79 | holds |
| A92 | `research/references.csv:70` | lines 146 to 149 | `R/pk_fit_multiscale.R` 146 to 149 | holds |
| A93 | `research/references.csv:72` | lines 151 to 154 | `R/pk_fit_multiscale.R` 151 to 154 | holds |
| A94 | `research/references.md:140-141` | six rows had the verdict when this was read | the pattern's file at the park commit: six | holds |
| A95 | `research/references.md:142-144` | two of the six now read on the books' pages, as differs and aligned; four keep the verdict | check: outside the books 4; the two rows | holds |
| A96 | `research/references.md:144-145` | the verdicts stay in that file | the table's last column reads the literature, not the books | holds |

### B: other places that state a fact the diff changed

| id | where | the fact | measured against | verdict |
|---|---|---|---|---|
| B1 | `man/` against `R/` | what the help says | regenerated, as A11 | holds |
| B2 | `NEWS.md` against both help pages | the same three statements | read side by side | holds |
| B3 | `vignettes/multiscale.Rmd:1400-1401`, and its table | what the check does not see, and the rate | the help's sentence; `recovery_gof.csv` | holds |
| B4 | `research/recovery.md`, multi-scale's "Goodness of fit" | the same, as algebra | the help; no sentence there says the help is silent | holds |
| B5 | `research/bayesian_alignment_multiscale.md` lines 51, 91, 222 and header | four statements that the help says it | each read; no "the help pages do not" left in the tree (searched by the claim) | holds |
| B6 | `research/README.md:21-24` | 58, 36, 36 and 33 choices | check | holds |
| B7 | pattern, "In brief" | "Four differences are decisions", "Ten more rows", "Fifty-eight choices" | check: differs by design 4, differs 10, 58 rows | holds |
| B8 | pattern, the two parts' "Where it stands" | which rows are aligned, differ, outside | each row's verdict cell | holds |
| B9 | pattern, "Limits of this review", first sentences | what is not in the books; "those rows" | the four rows left outside the books | holds |
| B10 | pattern, "What this is not" | neither book teaches occupancy models, closure, the parametric bootstrap or c-hat | search: occupancy as in A24 and on no page of BDA3; "parametric bootstrap", c-hat or a variance inflation factor, and a closure assumption or closed population on no page of either | holds |
| B11 | `research/references.md:16-17`, `:162` | "the six rows #18 left", "one of the nine", "Two of the nine" | counts of #18's read and of sources, not of verdicts today | holds |
| B12 | `research/references.md:154`, `:157` | the two rows read against the literature as aligned | a different reference than the books; no conflict with the new verdicts | holds |
| B13 | `research/references.csv:141`, `:143` | rows anchored on those two table lines | `tests/testthat/test-references.R` on a copy: 295 passed, 0 failed, 0 errors, 0 skipped | holds |
| B14 | `research/public.md:22` | "each row #18 left `outside the books`" | what #18 did | holds |
| B15 | `research/bayesian_alignment_overlap.md`, "Which of the pattern's rows hold here?" | 58 rows as 11, 14, 5 and 28 | sums to 58; sorted by kind of code, not by verdict | holds |
| B16 | `research/bayesian_alignment_overlap.md:7`, `:245-247` | #83, and the owner's answer | A89, A90 | holds |
| B17 | `research/bayesian_alignment_overlap.md:193` | overlap's `standard_rule` says its range and limits were "written at #13's gate, before the results" and cites no p. 555 | the row is true as written; the plan's record of the rows left without the page names removal's only | **does not hold** (finding 3) |
| B18 | `research/bayesian_alignment_removal.md:265`, `:222` | removal's `standard_rule`, "Written before any result of this code", no p. 555 | left by decision; the record names it | holds |
| B19 | `research/bayesian_alignment_removal.md` | any statement of the pattern's two rows or #83 | searched by row name and by claim: none | holds |
| B20 | `research/bayesian_alignment_multiscale.md:46` | differs "in the same rows and for the same reasons" as the pattern | `no_false_positive` differs in both; `gof_statistic` differs in both | holds |
| B21 | part headings, four alignment files | the chapters each part cites | the script: every heading names each chapter its part cites (the three the branch changed name exactly those), but the pattern's "Is the optimiser believed?", short of two, as accepted | holds |
| B22 | "## The pages read", both files | pages cited | check, both ways | holds |
| B23 | `data-raw/bayesian_alignment_mutate.py` | the pins | it reads each model's pins from the check; it holds no second copy | holds |
| B24 | any prose that cites a line of the two edited files | line numbers | searched: the 27 table rows (check) and five mentions in `references.csv` (A91 to A93; "line 12" and "line 10" printed and right); none elsewhere | holds |
| B25 | `planning/backlog.md` | both issues await an answer | not edited by this branch, by its rule | holds |
| B26 | `CLAUDE.md`, project part | verdicts or counts of the reads | none stated | holds |
| B27 | issue states named in the changed files | #38, #80, #107, #179 to #183 open; #81, #83 answered | GitHub: all open; 81 and 83 open until the pull request closes them, and the files say answered, not closed | holds |
| B28 | tests and scripts | text keyed on the help paragraphs | searched `tests/`, `data-raw/`: none; the two references anchors in each file are still on one line | holds |
| B29 | lints of the two files | none added | `lintr::lint()` on each, at the merge-base and at HEAD: 0 and 0 both times | holds |
| B30 | recovery digests | no digest moved | code run: `recovery_code_digest()` equals the bundle's digest for each of the five models | holds |
| B31 | `.Rbuildignore` | `planning/` and `research/` stay out of the build | `^planning$`, `^research$` listed | holds |
| B32 | private text in the added lines | none | searched for home paths, scratch paths, host names, network addresses, email addresses, account names, credential words and private repository names: none but the conventions repo's bare name in `planning/active/`, which the project's rule allows | holds |

### C: what the planning files say was measured or is true, written at the resume

`f` is `planning/active/findings.md`, `p` is `progress.md`, `t` is `task_plan.md`.

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| C1 | `f:150-151` | the owner's three answers: 1 (a), 2 (a), 3 (a) | GitHub: issue 177, "Answered at the plan gate, 2027-01-01", author the owner | holds |
| C2 | `f:151-152` | each recorded in the plan, none left open | `t:74-84`; no `## Open decisions` heading | holds |
| C3 | `f:156` | move 28 and #47 merged, 0.11.2 released | `git log` from the park commit to the merge-base | holds |
| C4 | `f:156-159` | the plan's files that moved | `git diff --name-only` over the plan's files: the ten named | holds |
| C5 | `f:159-160` | a fourth model; 58 rows | the check at the merge-base | holds |
| C6 | `f:160` | the README gives the check's counts | B6 | holds |
| C7 | `f:160-162` | overlap aligned on p. 555 for its two rules | overlap's rows `smoothing_rule`, `interval_rule` | holds |
| C8 | `f:162-163` | move 26 open as a pull request, not merged | GitHub: pull request 192 open | holds |
| C9 | `f:169` | occupancy: 25, 124, 58; aligned 34, differs 9, by design 4, no bearing 5, outside 6 | the check run on a copy of the merge-base | holds |
| C10 | `f:170` | multiscale: 4, 57, 36; 24, 5, 3, 2, 2 | the same | holds |
| C11 | `f:171` | removal: 4, 71, 36; 23, 3, 4, 4, 2 | the same | holds |
| C12 | `f:172` | overlap: 6, 58, 33; 11, 12, 1, 8, 1 | the same | holds |
| C13 | `f:174` | all four PASS | the same | holds |
| C14 | `f:174` | lints before: 0 and 0 | B29 | holds |
| C15 | `f:175-176` | words before: 4,865 (27 more than 4,838), 2,759, 2,995 | counted at the park commit and the merge-base | holds |
| C16 | `f:180-182` | what `multiscale_chisq()` tabulates; no site in the table | code | holds |
| C17 | `f:182-185` | the statistics 1.982111 and 3.510723 | **not measured**: no seed is recorded. The property was reproduced on another survey (A6), and dealing within each number of replicates run follows from the grouping in the code | not measured |
| C18 | `f:186-189` | the scope, and 0.045, 0.02, 1 | `recovery_gof.csv` | holds |
| C19 | `f:190` | `document()` wrote two pages and nothing else | the diff changes two files under `man/`; A11 | holds |
| C20 | `f:194-195` | 5 lines and 7 lines added, at lines 36 and 42 | the diff's hunks | holds |
| C21 | `f:195-197` | four rows: 82 to 87, 114 to 119, 123 to 128, 125 to 130 | the diff; check | holds |
| C22 | `f:197` | 23 rows, each by 7 | the diff: 23 rows, each old line plus 7 | holds |
| C23 | `f:198` | `visits_independent`, line 11, did not move | the row; check | holds |
| C24 | `f:198` | removal's and overlap's files cite neither | searched: 0 and 0 | holds |
| C25 | `f:198-200` | no prose outside the tables cites a line of either | B24 | holds |
| C26 | `f:206` | references row: 72 to 74, now 77 to 79 | A91 | holds |
| C27 | `f:207` | "line 12" holds the c-hat sentence | `R/pk_diag_gof.R:12` | holds |
| C28 | `f:208` | 139 to 142, now 146 to 149 | A92 | holds |
| C29 | `f:209` | "line 10" holds "fitted by maximum likelihood" | `R/pk_fit_multiscale.R:10` | holds |
| C30 | `f:210` | 144 to 147, now 151 to 154 | A93 | holds |
| C31 | `f:211` | the simulator's entry, 41 to 44, unchanged | file not in the diff | holds |
| C32 | `f:213-214` | the references test: 295 passed, none failed, errored or skipped | B13 | holds |
| C33 | `f:223` | Rethinking p. 8: the sentence, and what the passage is | page | holds |
| C34 | `f:224` | p. 9 | page | holds |
| C35 | `f:225` | p. 49 | page | holds |
| C36 | `f:226` | p. 51 | page | holds |
| C37 | `f:227` | p. 97 | page | holds |
| C38 | `f:228` | p. 249 | page | holds |
| C39 | `f:229` | p. 319 | page | holds |
| C40 | `f:230` | p. 499 | page | holds |
| C41 | `f:231` | p. 521 | page | holds |
| C42 | `f:232` | p. 554 | page | holds |
| C43 | `f:233` | p. 555, both sentences | page | holds |
| C44 | `f:234` | BDA3 pp. 16 to 19 | pages | holds |
| C45 | `f:235` | BDA3 p. 150 | page | holds |
| C46 | `f:236` | BDA3 p. 245 | page | holds |
| C47 | `f:240-246` | the false-detection family's pages beyond those cited | search with the family as written: exactly the pages named, in both books. The count of 52 hits depends on how a hit is counted and was not reproduced | holds |
| C48 | `f:246-248` | occupancy models named on Rethinking pp. 249 and 499 only; BDA3's hits | search: also the references (p. 578) and the index (p. 591), which name no model in the text; BDA3's hits each read | holds |
| C49 | `f:248-250` | no hit puts a false detection in a model of detection, and the rows do not say so | the hits; the rows (A45 to A47, A84, A85) | holds |
| C50 | `f:251-258` | the plan family's pages beyond those cited | search: each page named is a hit. The count of 77 was not reproduced | holds |
| C51 | `f:258-259` | no sentence about what neither book has was written from it | the changed sentences (A30 to A35, A40 to A44) | holds |
| C52 | `f:263-264` | `recovery_run.R` lines 116 to 121 stop above every write | code | holds |
| C53 | `f:265-267` | `recovery_refused()`: FALSE, TRUE, TRUE, FALSE | run on four made-up summaries: the same | holds |
| C54 | `f:267-268` | the script was not run | **not measured**: nothing in the tree can show a run that was not made; no output of one is in the diff | not measured |
| C55 | `f:268-269` | the bar was set at #3's plan gate | `R/recovery.R`, the comment above `recovery_bar` | holds |
| C56 | `f:275` | quotes: 2 added, 27 | check; the two new quotes | holds |
| C57 | `f:276` | page citations: 16 added, as listed, 140 | counted in the diff: 16; check | holds |
| C58 | `f:277` | multi-scale's quotes unchanged, 4 | check | holds |
| C59 | `f:278` | multi-scale's citations: 4 added, 61 | counted in the diff: 4; check | holds |
| C60 | `f:280-282` | the verdicts after | check | holds |
| C61 | `f:292` | the help and NEWS claim, checked against the code and the CSV | A2 to A10 | holds |
| C62 | `f:293` | the pattern's header | A17, A18 | holds |
| C63 | `f:294` | the cut clause: #33 closed since 2026-11-29; #182 open; the issues GitHub lists | GitHub: the open issues whose body names the file are 182, 177, 83, 80, 38 and 9; 107 open, its body does not name it | holds |
| C64 | `f:294` | "the file's own sentences name #38, #107 and each row's issue where they bear" | the pattern's file names 38, 107, 80 and 83; it does not name 182, which is open and is about its row `gof_refit` | **does not hold** (finding 1) |
| C65 | `f:295` | the two headings, by a script over three files | B21 | holds |
| C66 | `f:296` | "Ten more rows differ" | B7 | holds |
| C67 | `f:297` | "Six rows did", "Six rows were": kept | what #18 found should change | holds |
| C68 | `f:298` | "nine checks", "Five of the nine": kept | checks, not rows | holds |
| C69 | `f:299` | the part on detection | A21 to A28 | holds |
| C70 | `f:300` | the part on the bar | A30 to A35 | holds |
| C71 | `f:301` | the three rows | A40 to A48 | holds |
| C72 | `f:302` | "Limits of this review" | A49 | holds |
| C73 | `f:303` | four rows still outside the books | check | holds |
| C74 | `f:304` | multi-scale's four places | A53 to A56, A83 | holds |
| C75 | `f:305` | multi-scale's rule | A58, A59, A87 | holds |
| C76 | `f:306` | multi-scale's `no_false_positive` | A84 to A86 | holds |
| C77 | `f:307` | "Nine outside it meet too", "Thirty-six choices": kept | counts of surveys and rows | holds |
| C78 | `f:308` | overlap: two phrases, 2,995 words to 2,998 | counted | holds |
| C79 | `f:309` | `references.md` | A94 to A96 | holds |
| C80 | `f:310` | `references.md`'s three kept counts | B11 | holds |
| C81 | `f:311`, `f:312` | the README row; `public.md` kept | A16; B14 | holds |
| C82 | `f:313` | removal's `standard_rule` is the row left without the page | two rows are: removal's and overlap's (B17) | **does not hold** (finding 3) |
| C83 | `f:315-318` | words at commits: 4,865, 5,344 at `4f6ae4c`; 2,848; 2,998, not moved by the fixes | counted at `96e2553`, `4f6ae4c`, `be51a28` and `0ad4a4b`: as written. The pattern's is 5,345 at `0ad4a4b`, for the section still to be written | holds |
| C84 | `f:322-326` | round 2's note; #81's second option says "the read's row stays `differs`, as occupancy's does" | GitHub: issue 81, option 2, those words | holds |
| C85 | `f:326-328` | the legend does not say a row that records a decision must be `differs by design` | the legend, multi-scale's line 203 | holds |
| C86 | `f:328-329` | "Changing it is one word in the row and one in the part above it" | multi-scale's lines 46 and 85 would each become untrue beside the changed row, and `review-round2.md` lists four places | **does not hold** (finding 2) |
| C87 | `f:330-332` | the optimiser heading names ch. 2 and ch. 4, 13; its part also cites ch. 4 and ch. 14, since #93 | the script; `git log -S` finds BDA3 ch. 14, p. 356 added on 2026-11-27 by the commit that moved `search_form` to the pattern's file | holds |
| C88 | `p:102-103` | merged at the resume; the three answers read and recorded | C1 to C3 | holds |
| C89 | `p:104-108` | 27 lines renumbered, three references rows corrected, the verdicts, the pins | C21, C22, A91 to A93, check | holds |
| C90 | `p:108` | all four PASS | check | holds |
| C91 | `t:72-73` | #177 has one comment, the claim notice; #81 and #83 have none | GitHub: 1, 0, 0 | holds |
| C92 | `t:74-84` | the three answers and what each means | issue 177's answers, word for word in substance | holds |
| C93 | `t:85-90` | four models; 58 rows, two new; overlap's two rules aligned on p. 555 | C5, C7; the two rows are in the pattern's file | holds |
| C94 | `t:90-92` | the README's counts are the check's, so the earlier line no longer holds | B6 | holds |
| C95 | `t:92-93` | NEWS opens at 0.11.2, released | A1 | holds |
| C96 | `t:93-94` | move 26 has not merged | C8 | holds |
| C97 | `t:102` | the backlog's members were re-checked | **not measured**: a step of a skill, with no record in the tree to read it against | not measured |
| C98 | `t:103-105` | answers read and recorded | C2 | holds |
| C99 | `t:106-107` | origin fetched and merged | the merge commit `c57d47c`; GitHub's tip is the merge-base | holds |
| C100 | `t:108-110` | the baseline recorded; at the park PASS with 25, 4, 4 and 124, 57, 71 and 56, 36, 36 | `f:165-176`; the park commit's pins and rows | holds |
| C101 | `t:111-112` | the lint baseline recorded | `f:174` | holds |
| C102 | `t:119-124` | the help sentence in `pk_diag_gof.R`, no number, the anchored line not reflowed | the paragraph; the anchor on one line (B13) | holds |
| C103 | `t:125-127` | the same in `pk_fit_multiscale.R`, two anchors not reflowed | the paragraph; both anchors on one line each | holds |
| C104 | `t:128-131` | each sentence held to the code and the rates | C16, C18 | holds |
| C105 | `t:132-133` | two pages changed and no other | C19 | holds |
| C106 | `t:134` | the heading and one bullet | A1 to A4 | holds |
| C107 | `t:135-138` | renumbered from the check; no prose cites a line | C21, C22, C25 | holds |
| C108 | `t:139-142` | the references rows printed, three corrected, the test run | C26 to C32 | holds |
| C109 | `t:143-147` | multi-scale's row, part, "In brief" and header, and the README row | B5, A16 | holds |
| C110 | `t:148` | the drop was not needed | answer 1 was (a) | holds |
| C111 | `t:162-166` | each passage recorded with page, sentence and subject | `f:223-236`: the 14 the step lists | holds |
| C112 | `t:167-169` | a search for each sentence about what the books lack | C47 to C51; the two such sentences written are A23 and A24 | holds |
| C113 | `t:170-172` | `no_false_positive`, both rows | A45 to A48, A84 to A86 | holds |
| C114 | `t:173-177` | `bar_refuses`, held to the code two ways | C52, C53 | holds |
| C115 | `t:178-180` | `standard_rule` in the pattern's file and multi-scale's | A44, A87 | holds |
| C116 | `t:181-185` | each place in the prose brought to the verdicts | B7 to B9, A19, A26 to A28, A49, A52 to A54 | holds |
| C117 | `t:186-188` | the lists of pages and the pins | B22, A13 to A15 | holds |
| C118 | `t:189-194` | `references.md`: one sentence moved, two counts kept | A94 to A96, B11 | holds |
| C119 | `t:195-198` | a list of every claim, each with what it was checked against | the list is there; two of its cells are findings 1 and 3 | holds |
| C120 | `t:199-202` | words counted before and after; multi-scale's under 3,000 | 2,848 | holds |
| C121 | `t:42-44` | removal's row is left, and the pull request's body says so "for the two reads still to come (#56, #80)" | GitHub: issue 56 closed on 2026-12-31, before the resume; its read is in the tree | **does not hold** (finding 3) |
| C122 | `t:230-236` | what the pull request's body carries: of rows left without the page, removal's | B17 | **does not hold** (finding 3) |

## Findings

- **[severity: fragile]** `planning/active/findings.md:294` — the reason given for cutting the
  header's clause is itself short of the issue that made round 2 cut it. (This is the row round
  2's fix wrote.) The cell says "the file's own sentences name #38, #107 and each row's issue
  where they bear". `research/bayesian_alignment.md` names issues 38, 107, 80 and 83; it does
  not name 182 anywhere, and 182 is open and is about one of its rows (`gof_refit`: the
  bootstrap named on one page where five more have it). The next cell of the same row lists 182
  first among the open issues whose body names the file. So the sentence is the clause's third
  form with the same gap: it was written from the two issues the file does name and not held to
  the list beside it. Nothing in the research file is wrong, since the clause is gone and
  overlap's header carries the pointer to 182; what is false is this record, which the archive
  keeps as the account of what was checked.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `planning/active/findings.md:328-329` — "Changing it is one word in
  the row and one in the part above it" undercounts what a change of multi-scale's
  `gof_statistic` to `differs by design` would touch, and is contradicted in the same folder.
  (Also written by round 2's fix.) Beside the verdict cell, the part's sentence reads "The
  statistic **differs** (`gof_statistic`), as occupancy's does"
  (`research/bayesian_alignment_multiscale.md:85`), which would then be untrue of occupancy's
  row, and "In brief" says the file differs "in the same rows and for the same reasons" as the
  pattern, "one statistic" among them (`:46`), which would no longer hold of this row.
  `planning/active/review-round2.md` lists these and the counts in this file. The pull
  request's body is to name this choice as the owner's; a reader who takes the cost from this
  sentence changes two places and leaves two stale.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `planning/active/findings.md:313`, `planning/active/task_plan.md:42-44`
  and `:230-236` — the record of `standard_rule` rows left without p. 555 names one row where
  the tree has two. The plan was written when three alignment files existed; the default branch
  merged a fourth during the park, and `research/bayesian_alignment_overlap.md:193` has a
  `standard_rule` row that says its range and limits were "written at #13's gate, before the
  results", is `aligned`, and cites only Rethinking p. 61. That row is true and is outside the
  two files issue 83 names, exactly as removal's is. But the claims table gives "removal's
  `standard_rule`" as what was left, the step still to run has the pull request's body say
  "that removal's `standard_rule` row was left without the page", and line 44 of the plan has
  the body say so "for the two reads still to come (#56, #80)", where issue 56 closed before
  the resume. The paragraph on what moved since the park (`task_plan.md:85-94`) reads overlap's
  two rule rows and not its `standard_rule`. Followed as written, the body tells the owner one
  row was left, and calls a merged read one still to come.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "Documentation Staleness"

## Checked and found as written

The enumeration above is the record. Three things it does not show by itself:

- **Every sentence the diff wrote about what the books do not have** rests on a search of the
  whole text by page, made again here: the words false positive are on Rethinking pp. 8, 49,
  51, 554 and 581 and on no page of BDA3; occupancy is on Rethinking pp. 249 and 499, then the
  references and the index, and on no page of BDA3.
- **The three verdicts the owner gave** were not reopened; each sentence written for them is
  borne by its page and, for `bar_refuses`, by the code.
- **The accepted items** (the pattern's "Is the optimiser believed?" heading; multi-scale's
  `gof_statistic` keeping `differs`; removal's `standard_rule`; the pattern's length) were read
  and are as the plan describes them. What the tree says about the second is true of issue 81,
  whose option 2 has the words quoted, apart from the sentence in finding 2.

## Not checked

The test suite, `R CMD check`, `pkgdown::check_pkgdown()`, the planted defects,
`data-raw/references_check.R`, `data-raw/recovery_run.R` and `data-raw/public_scan.py` (none
run); the two hit counts the searches in `findings.md` report (52 and 77), though the pages
they name were reproduced; the two seeded statistics there, whose seed is not recorded; the
shell lines of the resume block in `progress.md`, which earlier rounds read and no commit since
has changed.
