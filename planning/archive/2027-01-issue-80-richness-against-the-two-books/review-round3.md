# Review round 3 of #80: the mechanism, round 2's fixes, and the list

Read at `295c07c`, in a clone of the branch; base `d7df1aa`. The research files and `CLAUDE.md` at
the head are those of `c88eb14` (`git diff c88eb14 HEAD -- research CLAUDE.md` prints nothing).
`Rscript data-raw/bayesian_alignment_check.R` ends PASS on the five models (60, 36, 36, 33 and 36
rows; richness aligned 15, differs 9, differs by design 3, no bearing 8, should change 1; 17
settings, 5 quotes, 77 citations, 21 numbers), and `devtools::test(filter = "^references$")` with
`NOT_CRAN=true` gives 295 passes, no failure, error or skip. The two scripts of the list, run in the
clone once its `origin/main` named the base (last finding), write a file identical byte for byte to
`planning/active/review-enumeration.md`: 190 units, 161, 24 and 5.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`: 5 headings read, 139 not: "Numeric routines that err at their edge, and
  `round()`"; "Rscript reads a script as it runs, so never edit a script while a run of it is in
  flight"; "A `data-raw/` script must load the source tree, not the installed package"; "`$` on a
  list partial-matches, so a longer sibling key answers for a missing one"; "`tolerance` in
  testthat is RELATIVE, so it pins a published figure far more loosely than it looks".
- `code-check-shell.md`: 2 headings read, 79 not: "`git diff a..b` compares TIPS; a change on `a`
  shows up as the branch's"; "Git plumbing calls whose default answers a different question".
- `code-check-spatial.md`: none read, 103 not (the diff uses nothing spatial).
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and 2
  more: "An assertion that matches an interpolated value cannot see the claim around it";
  "Documentation Staleness". 23 not read.
- The index read whole from its file. The diff file is the clone's
  `git diff d7df1aa...HEAD` byte for byte (`cmp`); of it and of the changed files I read whole, from
  the clone's copies: the six research and project files' changes, the five scripts under
  `planning/active/enumeration/`, `review-enumeration.md`, the three earlier round files, and the
  two `data-raw/` files' changes. Read in part: `planning/active/findings.md` (the sorting of the
  pattern's rows, and the two sections on the review's rounds), `task_plan.md` (decisions 8 to 10
  and Phase 6). Not read: `progress.md` beyond a search, `review-plan.md`.
- index, diff and changed files read from file.

## The mechanism

A sentence about what the estimate, the wrapped package or a run does was written from a probe (a
few surveys, one column of a bundle, one design's row, a comment or another file's prose that had
already compressed its source) and then given the reach of the whole population: every survey,
every level, "the papers", "the list". Each fix then edited the words round the same probe, by
adding the condition the reader's counter-example showed or by swapping a gloss, and did not go
back to what defines the thing (iNEXT's branches in its source, the bundle's other columns, the
test's own assertion), so the repaired sentence was again a compression of a sample; and the list
repeats it one level up, pinning a number to its producer and a quantifier to a count of surveys
run, and then saying "held", "every copy" and "read again" of the population. Places it reaches in
`research/bayesian_alignment_richness.md` and the lines added to the other research files, each
walked to its source here:

- "wherever the estimate adds any, before iNEXT rounds it" (section, line 110; row
  `interval_from_observed`): **holds**, by iNEXT's source in both branches that add (below, Checked).
- Row `interval_from_observed`, "Its lower end is a whole number where the estimate and the upper
  end ... are not": **does not hold** (finding 3).
- Row `interval_none_added`, "It is short, and says nothing was missed whether or not anything
  was", "a count a little above the species observed": **does not hold** in general (finding 2);
  "iNEXT's own lower end is at the species observed or above them": **holds** (`max(D, ...)` in the
  source; above them in 1,090 of 4,921 swept cases with none added).
- Row `wrapped_package`, "the first form's standard error and upper end ... from the papers'
  formulas", and the section's "a second derivation, written out in the tests from the papers":
  **does not hold** as worded (finding 1).
- Limits, "the review's list holds those" (numbers of fewer than three decimals): **does not hold**
  (finding 4).
- Row `interval_missing`, "It happens where iNEXT's variance for a survey with no species added
  comes out below zero": **holds** (no missing lower end in 26,768 swept cases where the estimate
  adds; the 16 of 4,000 made again by the list's script, none with a species in exactly one unit).
- Row `unseen_counted`, the three forms and their conditions: **holds** (source, and a fit of each).
- Row `interval_level`, "at every level", "every interval that missed the truth ended below it":
  **holds** (the fit's line 203; `cover + upper_below` is 1 and `no_interval` 0 in all 32 cells).
- Brief, "The one assumption a design breaks": **holds** (13 designs in the code, two with
  `visits = 10`, every other with one visit and one chance a species in every unit).
- Brief, "where the book would model each", and row `unit_is_visit`, "the book would model both
  levels": **holds** (BDA3 p. 211).
- Row `unit_is_visit` and the section, "holds the truth more often", "further apart", the eight
  numbers: **holds** at both designs (the bundle's `cover` and `sd`).
- Rows `sample_checks` and `hard_designs`, "the only checks a fit can fail", "breaks nothing it
  takes as given", and the section's "neither is where the estimate is far off": **holds** on the
  designs named, with the exception the section itself gives (the fits `seen_twice` flags inside
  the range).
- Numbers with a population (0.6105 to 0.913, 0.865 to 0.9735, 0.700 to 0.780, 0.884 to 0.962,
  0.013, 0.1042, 0.7715, 0.076, 0.5895, 0.8845, 0.028 to 0.057, 0.290, 15.1, 15.7, 24.2, 17.9 and
  14.3, 0.2 to 3.5%, 5.9, 1.7, 1.3, 0.9, 0.5, 0.02, half an error, 3.5 errors, four times, the
  bundle's eight): each **holds** of the design, size, spread and column its sentence names.
- Sentences with a verb of stance about a page (grants, prefers, finds, declines, holds, calls,
  warns, asks, would): **hold** on Rethinking pp. 2, 8, 56, 58, 61, 97, 107, 161, 213, 319, 499, 555
  and BDA3 pp. 84, 89, 91, 92, 95, 96, 115, 145, 201, 202, 211, 270, 301, 349, 350 (BDA3 pp. 84 and 96
  read whole, the others at the passage with the lines round it).
- The pattern file's rows `backend_version`, `bar_point` and the sentences added to `bar`,
  `bar_coverage` and `recovery_logged`; the overlap file's 11, 14, 7 and 28; the paragraph of
  `research/references.md`: **hold** (`R/utils.R:90` to 104, `R/recovery.R:39` to 62,
  `data-raw/recovery_run.R:67`, 268 and 269; `check_backend(` is called by two fits, with a version
  by one).

## Findings

- **[severity: fragile]** `research/bayesian_alignment_richness.md:197` (row `wrapped_package`:
   "Each form of the estimate, the first form's standard error and upper end, and both forms of
   coverage are written out again from the papers' formulas; what no paper read gives ... is written
   out from iNEXT's source"), with line 68 ("a second derivation, written out in the tests from the
   papers") — (finding 1) the first form's standard error in the tests is not a paper's formula as the tests
   themselves have it. `tests/testthat/test-pk_fit_richness.R:25` writes the variance as
   `n$twice * (k * r^2 / 2 + k^2 * r^3 + k^2 * r^4 / 4)`, which is iNEXT's expression term for term
   (`iNEXT::ChaoRichness`, the branch `f1 > 0 & f2 > 0`), and lines 127 to 131 assert that the
   fit's variance is neither the paper's nor the paper's by one factor: "Chao's (1987) variance has
   no factor for the units: iNEXT's is between it by the factor and by the factor squared". Run
   from the package root on that test's survey (4 species in one unit, 2 in two, 20 units): the
   fit's `se^2` is 25.462; the variance with no factor is 28, by the factor on every term 26.6, by
   its square on every term 25.27, and by the factor on the first term and its square on the other
   two 25.46. Which power goes on which term is in iNEXT's source and in no paper the record names
   (`research/references.csv` has rows for the two forms of the estimate, the coverage and the
   log-normal interval, and none for a variance with the units' factor; issue 14's archived
   findings say of iNEXT's source that "the variance carries the `(T - 1) / T` factor through Chao
   (1987)'s"). So for the standard error, and the upper end computed from it, the second
   derivation the row sets beside BDA3 p. 301 is the package's own arrangement written out again.
   The test's header comment (lines 4 to 5, "with the same factor on each term") and
   `research/recovery.md:2139` say it the way the row does; rounds 1 and 2 held the row to those
   comments ("which of them their comments give to a paper"), and the list's entries for units 13,
   35 and 110 rest on the same comments, against its own first paragraph ("No unit rests on a
   comment in the code or on the prose of `research/recovery.md` alone"). I did not read the two
   papers; the finding is what the repository's files say of them.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Verification that reads its own output"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:204` (row
   `interval_none_added`) — (finding 2) "a normal interval about a count a little above the species observed
   ... It is short, and says nothing was missed whether or not anything was" is true of the surveys
   run and not of the package in general: the centre is the species observed over 1 less the mean
   of `exp(-k)`, so it and the width grow with the species detected in two or three units. Run
   from the package root, each survey a matrix with the given numbers of units per species:
   30 species in exactly two of 200 units and 5 in twenty gives 35 observed, an estimate of 35 and
   an interval of 35 to 43.547, with both checks passing; 100 species in exactly two of 1,000 units
   gives 100 to 123.159 (iNEXT's own lower end 108.144, above its estimate); one species in one
   unit and 60 in three of 300 gives 61 to 68.009. Where the sentence does hold: 400 surveys of the
   camera spread at 2,000 units (`set.seed(11)`), 303 fits that add no species, their intervals
   0.413 to 2.084 species wide, the upper end below the truth in 14. The help says it the same way
   (`R/pk_fit_richness.R:50` to 51), which is where the row's words are from.
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:203` (row
   `interval_from_observed`; the row was rewritten at round 2, this sentence stood before it) — (finding 3)
   "Its lower end is a whole number where the estimate and the upper end, which iNEXT rounds to 3
   decimals, are not." The estimate is a whole number wherever it adds no species, which the next
   row says ("the estimate is the species observed").
   `Rscript -e 'pkgload::load_all(quiet = TRUE); y <- t(sapply(c(2, 3, 3, 8, 9), function(k) as.integer(seq_len(10) <= k))); print(pk_fit_richness(y)$estimates[1, ])'`
   prints an estimate of 5, a lower end of 5 and an upper end of 6.118. In
   `research/recovery_range.csv` the spread `even` at 600, 1,000 and 2,000 units has `observed`
   30.0000, `mean` 30.00000 and `off_mcse` 0: every estimate of those 6,000 surveys is 30.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:252` to 253 ("The check holds
   no number of fewer than three decimals; the review's list holds those"),
   `planning/active/review-enumeration.md:6` to 7 ("A number is computed here and held at every
   copy of it in the file, inside a phrase that says what it is of"), and the entries that end
   "computed here from the cells and held to these words" — (finding 4) the list holds some of them, and for
   those it holds the value and not always the words that say what it is of. Shown red and green
   with one replacement at a time in a fresh checkout of the head, the two scripts run after each.
   In the working file, not committed (the number holds read the working file):

   | changed in the working file | the run |
   |---|---|
   | section, `0.6105` to `0.6106`; row `hard_designs`, `0.5895` to `0.5995`; `24.2 of 30` at "with 25"; `15.1 of 62 species`; `16 of 2,000`; `within 0.003`; a standard deviation `6.1`; `from 400 to 2,000 units`; "fail the second check" beside 0.8845 | stops, naming the phrase |
   | row `range_rule`: "a run of 1,000 surveys at each of eight sizes"; "of three spreads"; "3 Monte Carlo errors to spare"; "a floor of about 250 units" | passes |
   | row `units_not_independent`: "visit each site five times"; "With 600 sites"; "the design misses the bar's numbers" | passes |
   | row `hard_designs`: "Nine hard designs. Seven change" | passes |
   | rows `spread_published` and `spreads_reported`: "for the last five"; "62 species" to 60; "for the last 10" | passes |
   | row `unit_is_visit`: "the same 1,500 surveys"; "the estimates lie closer together" | passes |
   | row `recovery_false_alarm`: "fewer than 0.15 of fits"; "On a hard design no fit may be under the coverage floor" before the held 0.028 to 0.057 | passes |
   | row `wrapped_package`: "rounds it to 3 decimals" | passes |
   | section, "Over the six sizes of the range run" before the held 0.6105 to 0.913; row `interval_from_observed`, "eight sizes of the second camera survey's spread" before the same numbers | passes |
   | row `lower_bound`: "on each design; in the logged run it is 0.2 to 3.5% above" | passes |
   | row `designs_on_chosen_cells`: "the second camera survey's is outside"; row `standard_rule`: "on the second camera survey's spread"; row `range_rule`: "the second camera spread, named before the run" | passes |
   | "Of the pattern's 60 rows, 13"; "Sixteen are made in code every model shares"; the brief's "a third of the community" | passes |
   | the pattern file, "Sixty-one choices"; the index, "61 choices"; the overlap file, "Six are shared" | passes |

   Several of the passes are of things the script does compute (`range.reps`, `range.sizes`, the
   four spreads and their species, the ten hard designs and the two that visit again,
   `repeat_visits` meeting the bar, `camera_62` inside at 600, the 2,000 surveys of the bundle) and
   holds to no words. What each hold is computed from against what its sentence claims:

   | token | computed from | what the held phrase does not carry |
   |---|---|---|
   | 0.6105, 0.913 | the least and most of `cover_inext` over the eight `camera` rows | "eight sizes" (both copies); the spread, in the row's copy |
   | 0.865, 0.9735 | the same of `cover` | the spread and the sizes |
   | 0.700 to 0.962, 500, 50 | the three rows of the smaller file | the spread and which three sizes (neither is in the sentence) |
   | 0.2, 3.5% | `bias` over `truth`, the three standard designs | "on each standard design", which is outside the phrase |
   | 0.028, 0.057 | `seen_twice`'s share, the three standard designs | which designs and which check ("fail it") |
   | 24.2, 0.7715, 0.076 | `repeat_few` | the sentence before it on 60 sites, though `meets_bar` is read |
   | 0.956, 0.905, 0.9215, 0.775; 6.0, 11.3, 4.7, 6.7 | the bundle's `cover` and `sd` | "the same 2,000 surveys"; "further apart" |
   | 15.1, 15.7, 0.5895, 0.8845, 17.9, 14.3, 0.290, 0.013, 0.1042, 3.5, 16, 5.9 to 0.02 | their cells, or the run | nothing found: the phrase has the design, the size or the count |

   With a commit, a sentence changed after the words its entry opens with still passes: "a thing
   that takes a model to measure" made "a thing no model can measure" and committed gives 190 units
   and exit 0, the unit marked as read by no one (finding 6 has what its entry then says).
   - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:63` to 69 (`stage()`),
   and the list's column "read as it stands" — (finding 5) a row of the richness file is probed by its third
   cell alone, so its verdict and its `file:line` are not part of what a round is said to have
   read. Committed in a fresh checkout: row `unit_is_visit`, `| differs |` made `| aligned |` and
   nothing else. The run exits 0 with 190 units, no unit marked unread, the tally printed as
   "aligned 16, differs 8", and the row listed as "row `unit_is_visit` (aligned)", "written in round
   2's fixes and read as it stands by round 3's reader at `c88eb14`", beside an entry that still
   says "the verdict changed at round 1 from aligned to differs". The alignment check does not pin
   a verdict either, so no script sees this change; it is the change round 1b's first finding was
   about. As committed the column is right: the three commits' tables differ only in the third
   cell of nine rows and in that one verdict, each with its text changed in the same commit.
   - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:144` to 154
   (`prov()`), and 15 entries of the list — (finding 6) "the page printed whole and read again by me for this
   wording" is written for every page of every unit whose text is not at `16f6129`, as a function
   of the unit's stage and of nothing that records a read. Shown on the committed change of
   finding 4: the unit "Rethinking names the number of species in a place as a thing no model can
   measure" gets "Rethinking p. 2, Rethinking p. 499: ... the page printed whole and read again by
   me for this wording" in the same line as "no reader has read it as it stands". In the list as
   committed the phrase stands on units 19, 22, 41, 42, 43, 47, 58, 108, 114, 115, 116, 117, 120,
   132 and 185, for BDA3 pp. 59, 80, 84, 89, 91, 95, 96, 115, 145, 211, 233, 349, 350 and Rethinking
   p. 56. `planning/active/findings.md` records a read at the fixes of BDA3 pp. 211, 349 and 350
   ("the pages by reading BDA3 pp. 211, 349 and 350") and of no other; several of those units
   changed in words that are not about their page (row `interval_level` gained a clause on the
   range run; row `sample_checks` gained "at 60 units"). Each of those pages does carry its
   sentence as it stands (read here, above).
   - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `planning/active/review-enumeration.md`, units 58 and 116, inside round
   2's fix — (finding 7) what "wherever the estimate adds any, before iNEXT rounds it" is said to rest on does
   not carry a "wherever". The entry gives three counts of surveys (102 of 102, 1,295 of 1,295,
   1,569 of 1,569), each of iNEXT's lower end as returned, after its rounding, on draws that round
   2 showed could not reach the case; one survey where it adds a species; and one survey held
   "above them by the paper's formula", which `enumeration_facts.R` computes by hand for the first
   form only, from iNEXT's rounded standard error. No part of it reads the second form (two or
   more species in exactly one unit and none in exactly two) or iNEXT's own arithmetic. The
   sentence itself holds, and what carries it is iNEXT's source: in both branches that add, the
   lower end is `D + t/K` with `t` the species added and `K` the exponential of a finite number
   (Checked, below).
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `planning/active/enumeration/sentences_list.py:49`, and unit 58 of the
   list — (finding 8) the splitter ends a sentence only before a capital, a backtick, an asterisk, a quote
   mark or `#`, and one sentence of the set opens in lower case: "Richness's interval is its
   package's above and peek's below. iNEXT takes the species not observed as log-normal ..." is
   one unit holding two sentences, so the 190 units are 191 sentences' worth, and the first of the
   two, which stood at `16f6129`, has no line and no entry of its own (the unit's entry speaks for
   it only by naming the row). The comment at lines 45 to 47 says no sentence of this set opens in
   lower case. A search of all 132 sentence units for a full stop, question mark or closing quote
   followed by a character the splitter does not take finds this one and no other. A sentence added
   after a full stop and opening in lower case joins the unit before it the same way: committed,
   "Sample coverage has no interval. iNEXT's own is exact." stays 190 units and exits 0, marked
   unread, under the entry of "Sample coverage has no interval."
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/pk_fit_richness.R:39` to 41 (and `man/pk_fit_richness.Rd:64`; the
   comment at lines 185 to 186), against `research/bayesian_alignment_richness.md:11` and 45
   ("one row should change") — (finding 9) a copy round 2's fix left, in a file the branch does not change and
   the read is of. The help still says "so a survey that has found every species gets an interval
   that is wholly above the truth", and the comment "so it cannot hold a truth the survey has
   reached": the sentence round 1 narrowed and round 2 found short again, by the survey in
   `review-round2.md` (28 observed, an estimate of 28.02, a lower end returned as 28). The research
   file cut its own copy; nothing in the branch (a row, "What should change", an issue, the
   findings) records that the help's copy is known to be short, and #187's body does not have it
   (a search of it for "wholly": 0). The article has the modal form ("it can sit wholly above the
   truth", `vignettes/richness.Rmd:307` to 309).
   - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `planning/active/review-enumeration.md`, unit 90 — (finding 10) the entry rests the
    three things the estimate takes as given on "`vignettes/richness.Rmd` (quoted in #189's body,
    which round 1's reader held to it)". The article does say them (lines 314 to 321). Round 1's
    file does not say its reader held #189's quotation to the article: its line is "#189's designs
    and its sentence of `research/recovery.md`".
    - **Rule:** none

- **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:326` to 329 — (finding 11) under
    the comment "the pattern's rows, sorted for richness: made again here, shared and read on a
    fit, shared with nothing to read" stands a list, `SHARED_HOLD`, that nothing reads, of 12
    names where the file says seventeen, three of them (`bias_rest`, `checks_returned`,
    `no_design`) no row of the pattern. The hold after it checks 60 and 12 alone. So the 17, 4 and
    27 are counted by no script; they do come out by hand (the 15 of
    `planning/active/findings.md`'s sorting and the two rows added, then `optimiser_code`,
    `hessian_limit`, `se_finite` and `boundary_limit`, then the 27 it lists), and the entries for
    units 99 to 103 say "round 1's reader" and not "counted here" for them.
    - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `planning/active/enumeration/sentences_list.py:20` — (finding 12) the base of the
    diff is `git merge-base origin/main HEAD`, read from whatever `origin/main` is in the
    repository the script runs in. In the review's clone, made from a checkout whose own `main` is
    382 commits behind `d7df1aa`, that ref is the old commit: the script prints 505 units, and the
    second script stops on them ("no entry for unit 166"). With the ref set to `d7df1aa` it prints
    the 190. The header of the list says "the branch's diff against its base" and the docstring
    `git diff origin/main...HEAD`; neither the script nor the list records the base it used.
    - **Rule:** none

## Checked and holding

Listed so a later round need not redo them; each was walked to its source, run or read.

- **Round 2's five fixes, each against its own source.** (1) "before iNEXT rounds it" and "before
  that rounding": `iNEXT::ChaoRichness` (iNEXT 3.0.2) has three branches for incidence data. With
  species in one unit and in two, and with two or more in one and none in two, the lower end is
  `D + t/K`, `t` the species the estimate adds and `K = exp(z * sqrt(log(1 + var / t^2)))`; in the
  third (none in one unit, or one and none in two) the estimate is `D` and the lower end
  `max(D, ...)`. A copy of the function with its one line `out[-1] <- round(out[-1], 3)` taken out,
  evaluated in iNEXT's namespace and held to the package's own output on round 2's survey (28,
  28.0195, a lower end of 28.00038 that iNEXT returns as 28), over 31,689 cases (2 to 400 units, 0
  to 6 species in one unit, 0 to 8 in two, 0 to 3 in three, 0 to 2 in all, levels 0.01 to
  1 - 1e-12): the estimate adds in 26,768, the lower end is above the species observed in all of
  them and missing in none. The fit refuses a level of 0 or 1 (`chk_range(..., inclusive = FALSE)`).
  The one limit met is double arithmetic and not iNEXT's rounding: with one species in one unit and
  3,000,000 in two, the estimate is above the count and the lower end equals it. (2) The brief's
  "The one assumption a design breaks, units drawn on their own, is measured": the two designs with
  `visits = 10`, rows `units_not_independent` and `hard_designs`. (3) "Sites visited again are
  fitted at one level, where the book would model each": BDA3 p. 211, "include a parameter for
  each level of clustering", and its example models students, classes and schools. (4) Row
  `unit_is_visit`: the bundle's `cover` 0.956, 0.905, 0.9215, 0.775 and `sd` 5.985, 11.342, 4.733,
  6.748, 2,000 surveys fitted both ways from one seed (`data-raw/richness_units.R`); no root mean
  square error is left in the file. (5) The two sections of `planning/active/findings.md` on the
  rounds: 10 and 3 findings, 8, 1, 2, 1 and 1 by kind, 4 at round 2, and the five sentences it says
  round 2 reworded are the five the commit changed (`git diff f6f42de c88eb14 -- research`).
- **The set of the list.** 190 units from the diff of the six files against `d7df1aa`; every
  heading, row and list item of the richness file is one; the two lists of pages and the tables'
  header rows are left out by the script's rule; the header under the title is one unit of five
  statements; units 166, 169, 170, 178, 181 and 183 are the changed halves of sentences that open
  on an unchanged line, and their entries say so. The index's two changed rows and the four
  sentences of `research/references.md` are in it. No other row of the index and no other file
  under `research/` is changed by the branch. One sentence is merged (finding 8).
- **The guard, red.** Stops: a held number changed in a sentence or a row (nine cases, finding 4's
  first row); a unit deleted and committed ("entries no unit matched"); a sentence added and
  committed ("no entry for unit 63"); an entry deleted from the script ("no entry for unit 39"); a
  row's note deleted; the index's count made 61 and committed; a page citation changed (the pages
  listed are then not the pages cited). A second copy of a held number outside its phrase stops
  too (the count of copies is compared with the count inside phrases).
- **The entries.** All 190 read; walked to what they name: every entry that rests on a round's
  reader (rounds 1, 1b and 2: each says it, but for finding 10), every count (102 of 102, 1,295 of
  1,295, 1,569 of 1,569; 12, 17, 4 and 27; 11, 14, 7 and 28; 21 numbers; 31 quotations of the two
  other files, 25 and 6; 5 constants, 24 lines, 1 not cited; 16 of 4,000; 32 cells; 13 designs),
  every decision of issue 14's archived plan (6, 7, 14, 18, 19, 20, 25, 27, the designs' table and
  "Added after the first recovery run"; the prototype's 0.848, 0.896 and 0.489 in its findings),
  every entry that ends a sentence's history (each "cut at round 2", "written at round 1", "added
  at round 1" and "restored at round 1" matches that round's finding and the commit's diff), the
  order of issue 14's commits (`28c52ed`, then `155998a`, then `e5f3483`, each an ancestor of the
  next; `repeat_few` added in the commit after the designs'), the five issues' states and titles
  (#83, #187, #188 and #189 open, #83 with no comment; #14's body has the sentence "counting
  species never seen is outside both books"), `R/records-columns.R:140`, the overlap fit's zero
  calls of `check_backend(`, the 13 `point` rows with a coverage of 0.
- **The column.** Each unit's round is the first of the three commits that holds its text: the 5
  of round 2's fixes are the five the commit changed, read here; the 24 of round 1's fixes are the
  16 sentences, 7 rows and the index's row whose text `f6f42de` first has; spot checks of units 17,
  26, 56, 58, 74, 101, 118, 132 and 147 against `git show 16f6129:` and `git show f6f42de:` agree.
- **The summary and the settings.** Each line of "What was counted and computed from the files"
  against the CSVs and the bundle: 0.46 of an error short at 400 and 3.53 inside at 600; 0.21%,
  1.91% and 3.46%; 5.896, 1.725, 1.270 and 0.899, 0.502, 0.024; 0.01299; 5.99, 11.34, 4.73, 6.75
  and 6.14, 11.38, 4.74, 8.94. The 17 settings are the 17 names of the entry's `owners`, each
  phrase in its owner's row. `numbers_pools.R` prints the 21 numbers, four only in the range file,
  one only in the smaller file, two in no pool.
- **Private text.** The diff's 3,699 added lines searched for home and scratch paths, host names,
  remote access and port text, addresses, links, logins, file names of local settings, `name#N`
  to other repositories and bare names of private repositories as words. Nothing found but the
  conventions repository's bare name once, in `planning/`, where it may stand, and a machine's
  model as the label of where a session ran.
