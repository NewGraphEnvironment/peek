# Review round 4 of #80: round 3's fixes, and the rebuilt guard

Read at `2b52f48`, in a clone of the branch; base `d7df1aa`. The research files and `CLAUDE.md` at
the head are those of `4e16a37` (`git diff 4e16a37 HEAD -- research CLAUDE.md` prints nothing).
`Rscript data-raw/bayesian_alignment_check.R richness` ends PASS (36 rows; aligned 15, differs 9,
differs by design 3, no bearing 8, should change 1; 17 settings; 21 numbers). The two scripts of the
list, run with `BASE=d7df1aa...`, write a file identical byte for byte (`cmp`) to
`planning/active/review-enumeration.md`: 191 units, 159, 22, 4 and 6. The run takes 11 seconds.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`: 5 headings read, 139 not: "Numeric routines that err at their edge, and
  `round()`"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely
  than it looks"; "Rscript reads a script as it runs, so never edit a script while a run of it is in
  flight"; "A `data-raw/` script must load the source tree, not the installed package"; "`$` on a
  list partial-matches, so a longer sibling key answers for a missing one".
- `code-check-shell.md`: 3 headings read, 78 not: "`git diff a..b` compares TIPS; a change on `a`
  shows up as the branch's"; "Git plumbing calls whose default answers a different question"; "A
  verification command can be shadowed by a shell function or alias".
- `code-check-spatial.md`: none read, 103 not (the diff uses nothing spatial).
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and 2
  more: "An assertion that matches an interpolated value cannot see the claim around it";
  "Documentation Staleness". 23 not read.
- Of the diff and the changed files, read whole from the clone's copies:
  `research/bayesian_alignment_richness.md`, the three scripts round 3 rebuilt
  (`sentences_list.py`, `enumeration_write.py`, `enumeration_facts.R`), `review-round3.md`, the
  list's head, summary and the entries named in the brief, `R/pk_fit_richness.R`, and
  `tests/testthat/test-pk_fit_richness.R` to line 220. Read in part: `planning/active/findings.md`
  (the sorting of the pattern's rows and the three sections on the rounds), `review-round2.md` (its
  second finding), the 21 shared rows of `research/bayesian_alignment.md`, the overlap file's
  paragraph on the pattern's rows. Not read: `task_plan.md`, `progress.md`, `review-plan.md`,
  `constants_anchored.R`, `numbers_pools.R`, the two `data-raw/` files' changes.
- index, diff and changed files read from file.

## Findings

Nine, none a bug. Findings 1 to 5 are Job 1 (the sentences round 3 wrote, and issue 187's new
section), 6 to 8 the guard, 9 the findings file's account. No private text was found (Job 4, under
Checked).

- **[severity: fragile]** `research/bayesian_alignment_richness.md:197` (row `wrapped_package`:
  "Both forms of the estimate, the log-normal form of its interval and both forms of coverage are
  written out again from the papers' formulas"), line 68 to 69 ("a second derivation in the tests,
  of the estimates from the papers' formulas and of their variance as iNEXT has it"), and the
  list's entries for units 13 and 111 ("each a formula with a row of `research/references.csv`",
  "the papers' formulas are the rows of `research/references.csv`") — (finding 1) inside round 3's
  fix (the clause on coverage stood before it and was kept when the sentences were written again).
  The second form of coverage in the tests is no formula the record gives to a paper. It is iNEXT's
  arrangement, term for term.
  `tests/testthat/test-pk_fit_richness.R:41` to 44 computes, where no species is in exactly two
  units, `1 - once / incidences * units * unseen / (units * unseen + once)` with `unseen` by the
  second form of the estimate; `iNEXT:::Chat.Sam` has
  `Q0.hat <- ifelse(Q2 == 0, (nT - 1)/nT * Q1 * (Q1 - 1)/2, ...)` and
  `A <- ifelse(Q1 > 0, nT * Q0.hat/(nT * Q0.hat + Q1), 1)`, then `1 - Q1/U * A`.
  `research/references.csv` has one row with a coverage formula (its line 104, Chao et al. 2014,
  p. 56): `1 - (Q1/U){[(T - 1)Q1]/[(T - 1)Q1 + 2Q2]}`, and no row with a form for no species in
  exactly two units. The two do not give one number there. Run from the package root on the test's
  own survey (3 species in one unit, none in two, 23 detections, 20 units):
  `Rscript -e 'pkgload::load_all(quiet = TRUE); y <- t(sapply(c(1, 1, 1, 4, 6, 10), function(k) as.integer(seq_len(20) <= k))); cat(pk_fit_richness(y)$estimates$estimate[2], 1 - 3 / 23, 1 - 3 / 23 * (19 * 2) / (19 * 2 + 2), "\n")'`
  prints `0.876087 0.8695652 0.876087`: the fit and the tests' form, 0.8761; the row's formula with
  no species in two units, 0.8696. What gives the tests' form to "the paper" is the test's name
  ("coverage is the paper's estimator, with and without a species seen twice") and its comment
  ("with none seen twice, the unseen species are counted by eq. 22"), which is what the list's head
  says no unit rests on. I read the group library's copy of Chao et al. (2014) for the form: its
  Table 2 and text give the one with `2Q2` and no other (its Appendix C is not in the copy, as the
  row of the record says). Two smaller things in the same sentences: in the section, "the
  estimates" are richness and coverage (the row opens "Both estimates are iNEXT's") and coverage
  has no variance in the tests or the fit, so "their variance" is richness's alone; and the record's
  row for the log-normal interval (its line 102) has the interval's two ends in its note and not
  the formula of the spread the tests write (`exp(z * sqrt(log(1 + variance / unseen^2)))`), which
  is on the paper's p. 787 as I read it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Verification that reads its own output"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:204` (row
  `interval_none_added`: "The fit's help calls it short and its centre a little above the species
  observed, which that formula gives where each species was detected in many units and not
  otherwise") — (finding 2) inside round 3's fix. "Not otherwise" does not hold of the formula. The
  centre is the species observed over 1 less the **mean** of `exp(-k)`, so what makes it a little
  above is a small mean, which a few species in few units among many leave small. Run from the
  package root:
  `Rscript -e 'pkgload::load_all(quiet = TRUE); f <- function(k, n) pk_fit_richness(t(sapply(k, function(i) as.integer(seq_len(n) <= i))))$estimates[1, ]; print(f(c(rep(50, 99), 2), 200)); print(f(c(2, 3, 3, 8, 12), 20))'`
  prints an estimate of 100, a standard error of 0.342 and an interval of 100 to 100.806 for 99
  species in fifty of 200 units and one in two (the centre is 100.14); and 5, 0.442 and 5 to 6.157
  for the tests' own survey, where three of five species were detected in two or three of 20 units
  and the test's comment calls the centre "a count a little above the species observed" and asserts
  an upper end under 7. So the condition is again the probe's (every species in two units, or
  every species in many) and not what defines the thing. The list's entry for the row rests the
  clause on the tests' code for the centre and on the one survey of 35 species; changed in the
  working file to "detected in few units and not otherwise", the run passes (finding 6).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:197` ("a test holds the first
  form's between Chao's (1987) by the units' factor and by its square"), and the list's entries for
  units 35 and 111 ("held here to the test's line") — (finding 3) inside round 3's fix. The sentence
  is true, and what it rests on in the repository is a comment. The script holds the phrase to the
  line `expect_true(est$se^2 < plain * 19 / 20 && est$se^2 > plain * (19 / 20)^2)`; that `plain`
  (`2 * (r^2 / 2 + r^3 + r^4 / 4)`) is Chao's (1987) variance is said by the comment above it
  (`tests/testthat/test-pk_fit_richness.R:127` to 128) and by no row of
  `research/references.csv` (`grep -i varian research/references.csv` finds no row of that paper),
  where the file's own limit says "What a paper says rests on its rows of
  `research/references.csv`" and the list's head says "No unit rests on a comment in the code".
  Read on the group library's copy of the paper: the variance is printed just before the normal
  interval 11 (pp. 786 to 787), `f2[0.25 (f1/f2)^4 + (f1/f2)^3 + 0.5 (f1/f2)^2]`, which is `plain`
  (28 on the test's survey; the fit's is 25.462, between 26.6 and 25.27).
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** issue 187's body, the section "Two more sentences of the same help,
  found by the review of #80" — (finding 4) inside round 3's fix. Its quotations of the help and of
  the comment above `richness_core()` are word for word, and both runs come out as it says (28,
  28.02 and a lower end of 28; 35 and 35 to 43.547 with both checks passing). Three things in it
  say more than their source.
  (a) "The article has it as 'it can sit wholly above the truth'", and the proposed solution's "the
  first as the article has it". That is `vignettes/richness.Rmd:308` to 309. The same article has
  the help's form at lines 698 to 701: "Wherever the estimate adds species, the interval's lower
  end is above the species observed. ... For one that has found them all, the estimate is then
  above the truth and so is the whole interval", and line 308 itself opens "Wherever its estimate
  adds species, `iNEXT`'s interval starts above them", which is the clause the issue's own survey
  breaks (an estimate of 28.02, a lower end returned as 28).
  (b) The second sentence is given as the help's alone. The article has it too, at line 295: "the
  estimate is the count observed, and its interval, where `iNEXT` can compute one, is short".
  (c) "so it and the width grow with the species detected in only two or three units". The section
  opens "Both are about iNEXT's own interval", and that interval's width does not grow so:
  `Rscript -e 'for (m in c(10, 20, 30, 31, 32)) print(suppressWarnings(iNEXT::ChaoRichness(c(20, rep(2, m), rep(20, 5)), datatype = "incidence_freq")))'`
  prints, for 10, 20, 30, 31 and 32 species in two of 20 units beside five in all twenty, a
  standard error of 0.897, 0.935, 0.462, 0.328 and `NaN`, and an interval of 15 to 18.419, 25.979
  to 30.091, 38.568 to 40.618, 40.022 to 41.476 and none. The centre grows throughout; the interval
  a fit reports (the species observed to the upper end) widens until it is gone.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** copies of the sentences rounds 2 and 3 found short, in files the branch
  does not change, that no issue and no file of the branch records — (finding 5) round 3's ninth
  finding was one such copy (the help), and its fix recorded the help and the comment above
  `richness_core()` in #187 and looked no further. Found by
  `git grep -n -i "wholly above\|starts above\|above the species observed\|is short\|short normal" -- ':(exclude)planning'`
  and by reading each place:
  - iNEXT's interval starting above the species observed wherever the estimate adds, and so wholly
    above the truth of a survey that found every species: `vignettes/richness.Rmd:308` and 698 to
    701 (finding 4); `research/recovery.md:2176` to 2179 ("a survey that has found every species
    gets an estimate above the truth and an interval that is wholly above it"); `CLAUDE.md:26` to
    27 ("iNEXT's starts above them wherever its estimate adds species"); the comment at
    `data-raw/richness_range.R:19` to 21.
  - the interval where no species is added being short: `vignettes/richness.Rmd:295`;
    `research/recovery.md:2181` ("the interval a short normal one").
  - the first form's standard error as the paper's: the tests' header comment
    (`tests/testthat/test-pk_fit_richness.R:4` to 5, "the variance of the first form, with the same
    factor on each term", against its own line 25, which has the factor on the first term and its
    square on the other two) and `research/recovery.md:2138` to 2139 ("and so are the first form's
    standard error and upper end, from Chao's (1987) variance with the units' factor on each
    term"), with line 2119 ("The standard error is Chao's (1987) variance with the units' factor
    carried through its terms"). Round 3's first finding named the first two places; the fix wrote
    the row again and `planning/active/findings.md` has no line on either (`grep -c` of it for "same factor" and for
    "recovery.md:21": 0 and 0).
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `planning/active/review-enumeration.md:8` to 11 (the head: "The numbers
  the summary below names are computed by the script and held at every copy in the file, inside a
  phrase that says what each is of; the counts in words it names are held the same way. A number or
  a count it does not name is held by its unit's entry alone"), the docstring of
  `enumeration_write.py` (lines 11 to 12), and the entries that end "computed here from the cells
  and held to these words" — (finding 6) inside round 3's fix. The ten changes the brief names,
  which round 3 found passing, all stop the run now (under Checked). The head says more than the script does in three
  ways, each shown with one replacement at a time in the working file of a clean checkout of the
  head, both scripts run after each, the file restored (47 changes tried beside the brief's ten; 13
  stop, 34 pass, and the ones below are those a reader would call a wrong sentence).

  (i) A count in words the summary names is held in one phrase, not at every copy. `said()` counts
  copies of a number; a phrase of `WORDS` is held to be in the file once, and other copies of the
  same count are not looked for.

  | changed in the working file | unit | the run | what the entry says |
  |---|---|---|---|
  | "Two break the independence of units" to "Three break" | row `hard_designs` (134) | passes | "counted here in the code: ten hard designs, two with sites visited again": counted, and held to the row's first words only |
  | "the two designs that visit sites again are read at this one" to "the three designs" | row `share_split` (129) | passes | "the anchor's two square roots": does not carry it |
  | "Two designs break this on purpose" to "Three designs break" | unit 56 | passes | "`repeat_visits` and `repeat_few` (counted here in the code)": counted, held to no words |
  | "The range run holds three other spreads" to "two other spreads" | row `designs_on_chosen_cells` (126) | passes | names the three sizes and two spreads; does not carry the count of spreads |
  | "Three more spreads are run and choose nothing" to "Two more" | row `spreads_reported` (128) | passes | carries it ("the three spreads") |
  | "a whole line of its file five times" to "four times" | unit 164 | passes | carries it: the script's own count is printed in the entry and in the summary, and held to no words |

  (ii) "computed here from the cells and held to these words" stands on three units whose words
  nothing holds: the numbers are held in a row's phrase, and the unit has none of them.

  | changed in the working file | unit | the run |
  |---|---|---|
  | "Inside the range the fits the second check flags do run higher than the rest" to "lower" | 88 | passes |
  | "With 15 units the fits that pass both checks are further from the truth" to "closer to" | 87 | passes |
  | "the cells of the range run that set the range, on one community's spread" to "on two communities' spreads" | 21 | passes |

  (iii) "held by its unit's entry alone": for these the entry does not carry what changed.

  | changed in the working file | unit | the run | what the entry says |
  |---|---|---|---|
  | "None has units of two kinds, a detection recorded as the wrong species, or a community that changes" to "One has" | row `hard_designs` (134) | passes | the count of hard designs and the two that visit again; nothing on the other eight |
  | "The second row was two at first" to "three at first" | row `check_changed` (122) | passes | "the anchor's condition; the change is the order of #14's commits": that it changed, not from what (decision 27 of #14's archived plan has it; the only other place is the comment at `R/pk_fit_richness.R:216`) |
  | "where each species was detected in many units and not otherwise" to "in few units" | row `interval_none_added` (118) | passes | the tests' code for the centre and one survey (finding 2) |
  | "Fewer than two units, or no detection at all, is refused too" to "Fewer than three" | row `incidence_only` (141) | passes | "one unit ... refused", which both wordings fit; no run fits two units |

  Passing with an entry that does carry the change, by an anchor, a run, a decision of #14's
  archived plan or an earlier round's reader: "a floor of about 150 units" (unit 77 and row
  `range_rule`), "A floor of 150 was named", "the spreads of four hard designs", "with 15 sites
  visited ten times" (the line above the anchor), "1,000 surveys a design", "0.90 of fits", "from
  about 150 units", "from three of its functions", the positions read from iNEXT, "two or more in
  exactly one", "with every larger one", "the second row of the sample check", "The two sizes are
  the range run's", "three truths", "two things of three", "names two with their producer", "at
  every level", "the three convergence checks", "and two more", "Both forms of the estimate". A
  change that is committed marks its unit as read by no one, as the head says (or stops the run
  for want of an entry, where it is in the words the unit opens with, as unit 56's is), so none of
  these would be recorded as read; what the tables show is that for these words the script's "held" and
  "computed here" are the entry's words and no hold.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:139` to 185 (`AGAIN`,
  `clauses()`, `prov()`; the comment "A changed clause on a page not read again stops the run") —
  (finding 7) inside round 3's fix. Both required cases stop the run (under Checked). Two ways past
  it remain, each shown by a commit on a throwaway branch of the clone, both scripts run, exit 0:
  - A page in `AGAIN` is credited whenever its words change, by the page and not by the words.
    Row `unit_is_visit`, "which has a parameter for each level of clustering (BDA3 ch. 8, p. 211)"
    made "a parameter for the lowest level of clustering alone" and committed: the entry reads
    "BDA3 p. 211: the words that cite it written since; printed whole and read again by me for
    round 1's fixes", for words written in that commit. (The row is marked as read by no one.)
  - A clause is cut at the last ". ", "; " or ": " before the citation, so what a sentence says of
    a page before a colon is outside it. Unit 40, "and says what a species with no detection is:
    not there, or there and not seen (Rethinking ch. 15, p. 499)" made "with one detection is" and
    committed: the entry reads "Rethinking p. 2, Rethinking p. 499: read on the page in Phase 2 and
    read whole by round 1b's reader, the words that cite it unchanged since".
  As committed the credits are right: each of the eight credits from `AGAIN` (a clause and a page;
  units 43, 47, 109, 115 and 133) is of a clause first in its file at the commit of the round
  `AGAIN` names or before it.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `planning/active/review-enumeration.md:24` (the summary: "Words beside a
  number and counts in words, each held to what is computed: 19 phrases, among them ... the sorting
  of the pattern's 60 rows for a richness fit (12, 17, 4 and 27) and for an overlap fit (11, 14, 7
  and 28)"), and `enumeration_write.py:390` to 391 — (finding 8) inside round 3's fix. The 19 are
  the tuples of `WORDS` (lines 406 to 434), and none of them is about the sorting: its phrases are
  ten more, held in two other loops (lines 378 to 381 and 392 to 394), with two of the pattern
  file's after them. And the overlap file's 28 is held by the term `60 - 11 - 14 - 7 == 28`, which
  is arithmetic on numbers typed in that line and cannot be false; nothing in the script holds the
  overlap entry's 11 names to be rows of the pattern, as line 98 does for richness's 12. They are:
  counted by hand from the check's entry and the pattern's table, the 11 are rows, apart from the
  14 and the 7, and 28 rows are left.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `planning/active/findings.md:824` ("In the list and its scripts (7):") —
  (finding 9) eight items follow it, and with the four and the one before it the section lists 13
  things for round 3's 12 findings. Round 3's fourth finding is told twice (the limit, under the
  research file; "Numbers the script computed and held to no words", under the scripts), and its
  seven findings on the list and scripts are there as the other seven items, the tenth folded into
  the first finding's entries. Round 2 found the same of this file's account of round 1 (12 for 13).
  The rest of the section holds (under Checked).
  - **Rule:** code-check.md "One fact derived twice"

## Checked and holding

Listed so a later round need not redo them; each was run or read at its source.

- **Round 3's six sentences, but for findings 1 to 3.** Row `wrapped_package` against the tests'
  code: both forms of the estimate (`chao2_by_hand()`, held at a relative 1e-4, with the literals
  `9 + 19 / 20 * 16 / 4` and `6 + 19 / 20 * 3`) are equations 21 and 22 of Colwell et al. (2012),
  which the record's row has and the paper's p. 10 prints; the log-normal form of the interval is
  Chao's (1987) interval 12; the variance of each form and the standard error and upper end where
  no species is added are iNEXT's source term for term (`ChaoRichness`, its three branches, printed
  and read beside lines 25, 29 to 30 and 54 to 56 of the tests); the assertion is the one the row
  says; and "The fit's numbers are held to iNEXT's own" is the block at lines 170 to 192. Row
  `interval_from_observed`: the fit's lower end is iNEXT's first value, the count observed; the
  estimate and upper end are its second and fifth, which it rounds to 3 decimals
  (`out[-1] <- round(out[-1], 3)`); what the row says of the help is what the help says, with its
  condition (`R/pk_fit_richness.R:39` to 41); the survey of 28 species gives 28.02 and a lower end
  of 28 from the fit and from iNEXT. Row `interval_none_added`: the centre is iNEXT's `D/(1 - P)`
  with `P` the mean of `exp(-k)`, and the tests' `observed / (1 - sum(exp(-seen)) / observed)`; the
  help's words are at lines 49 to 50; the survey of 35 species gives 35, 35 to 43.547, and both
  checks pass. The limit ("the review's list computes those it names") and "What this is not" say
  no more than their sources: nothing under `R/` or `tests/` is in the branch's diff.
- **The guard, red on what round 3 found.** Each stops the run, naming its phrase: 2,000 surveys
  made 1,000; four spreads made three; "Ten hard designs. Eight" made Nine and Seven; "for the last
  six" made five; "the estimates lie further apart" made closer together, in the row and in the
  section; "eight sizes" made six, in the section and in the row; "on each standard design" made
  "on each design"; "Seventeen are made in code" made Sixteen; the pattern file's "Sixty choices"
  made Sixty-one; the overlap file's "Seven are shared" made Six. Thirteen changes of my own stop
  too, among them the two numbers round 3's fixes wrote (200 units made 100; 28 species made 30).
- **`stage()`.** Committed on a throwaway branch: row `unit_is_visit`'s verdict alone made
  `aligned`, and row `aic`'s `file:line` alone made `:141`. Each row comes out "written after the
  last round's reader read; no reader has read it as it stands".
- **`prov()`.** Committed: "was not seen (Rethinking ch. 15, p. 499)" made "was not counted", and
  "is not enough alone to judge an interval by (BDA3 ch. 4, p. 95)" made "is never enough". Each
  stops the run, naming the page. The four pages of `AGAIN` are each recorded as read again in
  `planning/active/findings.md` under the round it names: BDA3 pp. 211, 349 and 350 under round 1,
  BDA3 p. 233 under round 3, and p. 233 is the exercise the sentence gives it (a population from a
  capture and a recapture, with a prior).
- **The sorting.** The four lists are the pattern's 60 rows, each once (12, 17, 4 and 27). Each of
  the 17 `SHARED_READ` rows, read in `research/bayesian_alignment.md` and held to a richness fit
  and its rows of `research/recovery.csv`: six checks with value, limit and pass; three
  convergence rows and `gof` not run, each with the fit's reason; no boundary row
  (`pk_diag_boundary()` gives none); `predict()` refuses with "no parameter with a design"; 13
  `count` rows and 13 `point` rows, every `point` row with a coverage of 0 and meeting the bar; the
  columns for the Monte Carlo error, the errors left out and the fits with no failed check;
  `check_backend()` called by two fits, with a version by the richness fit. The four `SHARED_NONE`
  have nothing to read: three rows not run and no boundary row. The first 15 of `SHARED_READ` are
  the 15 of the findings' Phase 2, in its order. The overlap paragraph's 11, 14, 7 and 28 come out
  by hand (finding 8 is about how the script holds the 28).
- **The sweep.** Made again with its skips counted: 3,000 draws, 2,716 where the estimate adds, none
  skipped for a lower end that is not a number, 2,716 above the species observed, 2,716 within
  0.00051 of iNEXT's, 2,387 in the first form and 329 in the second. The entry's account of iNEXT's
  source holds: in both branches that add, the lower end is `D + t/K`, `t` the species added and
  `K` the exponential of a finite number (the variance is above 0 in each, and the fit refuses a
  level of 0 or 1).
- **The head and the summary, but for findings 6 and 8.** Every number of the summary is the
  script's; 19 is the length of `WORDS`; the seven parts are the eight sections less the one with
  no page. The six units the last column gives to this round are the six round 3's fix changed, and
  were read here at that commit's text; three of them carry findings above.
- **The other entries named in the brief.** Unit 58 (the anchor's first and fifth values), 59
  (above), 91 (`vignettes/richness.Rmd:314` to 321 has the three things), 100 and 101 (the sorting,
  and the 15 and two), 26 and 158, and row `interval_from_observed`'s: each rests on what it names.
- **`planning/active/findings.md`, round 3, but for finding 9.** 12 findings, none a bug; four in
  the research file and one in a file the branch does not change; the six sentences reworded are
  the six `git show 4e16a37 -- research` changes; 2,716 and 329 are the sweep's; 26,768 is round
  3's; 19 phrases; 191 units; the three entries and the one are units 13, 35, 110 and 90 of round
  3's list.
- **Private text.** Searched: what `git diff 295c07c HEAD` adds (863 lines), the four round files
  whole, and issue 187's body, for home and scratch paths, host names, remote access and port text,
  addresses, links, logins, file names of local settings, and private repositories by link,
  `name#N` and bare name as a word (the list read from GitHub); and the tree at the head and at the
  base with the repository's own scan (`data-raw/public_scan.py --only tree`), whose hits are the
  same 36 at both, none in a file the branch adds or changes. Nothing found.
