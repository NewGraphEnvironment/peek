# Review round 4: round 3's fixes, each tested on the thing, and the enumeration as repaired (#52)

Reviewed at `1321759` against `origin/main` `2858c0e`, 2026-11-27, 00:08Z to 00:26Z. Everything
that ran, ran in two clones named `peek` under the session's scratch directory, at the same
commit, each tree clean before and after; nothing in the repo was touched but this file.

## Checklist read

- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms", table rows and the
  `<!-- evidence -->` blocks skipped; of the 24 headings after them, in full "An assertion that
  matches an interpolated value cannot see the claim around it" and "Documentation Staleness";
  22 not read beyond their index lines.
- `code-check-r.md`: 2 of 132 in full ("A `data-raw/` script must load the source tree, not the
  installed package"; "Numeric routines that err at their edge, and `round()`"); 130 not read
  beyond their index lines.
- `code-check-shell.md`: 1 of 75 in full ("A verification command can be shadowed by a shell
  function or alias"); 74 not read beyond their index lines.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff); index lines only.
- The diff at `/tmp/codecheck.ozWEhN/diff` is byte-identical to `git diff origin/main...HEAD`
  (`/usr/bin/diff`). Read whole, in the repo at `1321759`: `research/bayesian_alignment_removal.md`,
  the hunks of the pattern file, the README and `CLAUDE.md`, the three files under
  `planning/active/enumeration/`, `review-round1.md`, `review-round1b.md`, `review-round2.md`,
  `review-round3.md`, `findings.md` from "Phase 2" on, `R/pk_fit_removal.R`, and the bodies of
  #95, #98 and #99. `review-enumeration.md` was regenerated from its two scripts to a file of
  mine and is byte-identical to the committed one (`cmp`), so its entries were read in
  `enumeration_write.py`. `task_plan.md`, `progress.md`, `review-plan.md` and
  `bayesian_alignment_mutate.py` (unchanged by the last four commits) were not read again
  beyond the runner's docstring. Index, diff and changed files read from file.

## The mechanism, and where it reaches now

Round 3's mechanism (a sentence written from another sentence about the fact; then evidence that
is itself such a sentence) has a third generation in round 3's fixes: **a sentence written from
the reviewer's run, which carries a setting of that run the sentence does not state.** Round 3
reported "the row gives the two-pass reason on every one of the 2,000". That was true of the
reviewer's fits, made with `nsim` above 0. The fix wrote "every two-pass fit is told", and the
only fits it then ran were the reviewer's survey at the reviewer's `nsim` (19). The design the
2,000 are drawn for fits with `nsim = 0`, and so does this file's own other fit; there the row
says something else (finding 1). It is the shape round 2 found inside round 1's fix (one
example, re-run and not varied), one argument over.

The second place is the enumeration: the fix repaired the half of a template round 3's finding
pointed at (the pages) and left the other half of the same string, which now credits round 1's
reader with a row written an hour after round 1 (finding 2); and its head says of itself that
one class is left resting on prose, without listing the entries that do (finding 3).

## Findings

Four. One is a statement of the research file (and of #98) untrue of the code at a setting the
file itself uses; two are in the enumeration's own text; one is an "each" one page fails. None
changes a verdict, and no row's verdict is wrong.

- **[severity: fragile]** `research/bayesian_alignment_removal.md:250` (row
  `gof_reason_two_passes`: "so every two-pass fit is told that the model fits the catch on each
  pass exactly"), `:53-55` ("at two passes the goodness-of-fit row says the fit matches the
  catch exactly, also where the catch rose"), `:276-277` ("at two passes the goodness-of-fit row
  says the fit is exact"), and #98's body ("so every two-pass fit gets the reason"; "a two-pass
  survey whose catch rose is told its fit is exact") — **INSIDE a round-3 fix**, all of them.
  `pk_diag_gof()` tests `nsim` before it asks `gof_skip()` (`R/pk_diag_gof.R:75-78`), so with
  `nsim = 0` the row of a fit at any number of passes reads "not run (nsim = 0)" and gives no
  reason about the passes or the catch. Reproduced with `pk_fit_removal(y, nsim = )` on 50 sites
  of each catch:

  | catch | `nsim = 0` | `nsim = 19` | what the fit expects |
  |---|---|---|---|
  | (6, 4) fell | not run (nsim = 0) | the two-pass reason | 300, 200 to 2e-06 |
  | (4, 6) rose | not run (nsim = 0) | the two-pass reason | 250, 250 against 200, 300 |
  | (5, 5) tie | not run (nsim = 0) | the two-pass reason | 250, 250 (it matches; no maximum inside) |
  | (0, 0) none | not run (nsim = 0) | the two-pass reason | 0, 0 |

  The fits it is untrue of are not far to seek. The row `recovery_gof_off` of the same table
  says every recovery fit runs with the check off: the two-pass design from the logged seed
  (`set.seed(20261115)`, 2,000 surveys, which gives the CSV's 259 fits whose catch did not fall,
  216 of them risen and 43 ties) gives "not run (nsim = 0)" on 2,000 of 2,000. And the first of
  the two fits "Limits of this read" gives is made with `nsim = 0`. So "every two-pass fit" is
  every two-pass fit whose check was asked for (`nsim` above 0, the default 199). Round 3's
  "on every one of the 2,000" was its reader's run at an `nsim` above 0, not the design's fit.
  What holds at any `nsim`, and was run: `gof_skip.pk_removal()` returns the two-pass reason for
  every two-pass fit (fell, rose, tie, no catch); "the reason that is true there, that the catch
  did not fall, is one no two-pass fit is given"; the fit of 50 sites of (4, 6) expects 250 and
  250 against 200 and 300; and #98's code block prints what its comments say. A wording that
  holds: "every two-pass fit whose check is asked for is told ...", or name `nsim` once in the
  row. #98's title and its "If we never do" want the same four words.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:86` (the string
  `ROW`), as written into `planning/active/review-enumeration.md` for all 35 rows — **INSIDE the
  enumeration's own text, and inside round 3's finding 4**, which named both halves of the
  template ("the one string `P2`" for pages, and "the same template gives all 34 rows 'read
  against the function around the line by round 1's reader'"). The fix credited pages page by
  page and left `ROW` as it was, so:
  - unit 129, row `gof_reason_two_passes`, reads "read against the function around the line by
    round 1's reader; what it takes from a comment or the help page was run by round 3's reader
    (the table in `review-round3.md`); added at round 3". Round 1's reader read 34 rows at
    `8265083` (its file: "the other 32 rows", with the two it found); this row was written at
    `e0e3987`. Round 3's reader ran the survey the row names and never saw the row. The entry
    contradicts itself in one cell.
  - the same two clauses are said of `gof_not_run` (unit 128), whose anchor and text were
    rewritten after both readers, and of `gof_statistic`; their notes say "scoped at round 3",
    which is the author's edit and no reader's.
  - "what it takes from a comment or the help page was run by round 3's reader (the table)" is
    said of all 35 rows. Round 3's table has seven rows' claims run (`log_scale`, `one_start`,
    `abundance_interval`, `catch_did_not_fall`, `sample_checks`, `gof_statistic`,
    `gof_not_run`), one read in an archive (`standard_rule`) and the papers "not testable
    here". It has nothing for `whole_fish` ("the estimator for a single site that the help page
    names", which the tests hold: `tests/testthat/test-pk_fit_removal.R:188-195`, FSA's
    `Seber2` and `Seber3` to 1e-6, and at two passes it is algebra, the first catch squared
    over the fall), `visits_independent` or `hard_case_measured` ("limits were set from the
    first run", the test's own comment).
  The rows themselves hold where I ran or read them (below). The entry for each row should say
  who read that row as it now stands; for three rows that is the author and this round.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/enumeration/head.md:46-48` ("the entries that rested
  on a comment name the run that tested them ... what the file takes from a paper it did not
  read is said in its Limits and is the one class left resting on prose"), `:36-37` and
  `planning/active/findings.md:400` ("listed every such unit and ran each"), `:50-52` ("Not in
  the set ... the bodies of #95, #96 and #97") — **INSIDE the enumeration's own text**, each a
  sentence the last four commits wrote. Not so, entry by entry (question 2b, below): six
  entries besides the rows and the papers still name prose about the code or the check as what
  the sentence rests on, two of them units round 3's own table listed and tested, whose entries
  were not changed to say so:

  | unit | the sentence | its entry still rests on | run or read here |
  |---|---|---|---|
  | 8 | `pk_fit_removal()` estimates ... one value for every site and pass, and from it the fish each site held | "`?pk_fit_removal`, its first paragraph" | holds: `removal_design()` is `~1`; `n_hat <- total / caught` |
  | 37 | The fish at a site are a parameter for every site | "the model as `?pk_fit_removal` states it" | cannot be run: it is said of the model, and the papers that state it were not read; the simulator draws one `n_fish` a site |
  | 41 | the tests hold peek's p to that package's | "`research/recovery.md`, Removal" | holds: `tests/testthat/test-pk_fit_removal.R:219`, the logit of p within 1e-5 of `multinomPois()`'s |
  | 54 | one p ... is what lets a site whose own catch did not fall be read at all | "`removal_design()`; `?pk_fit_removal`, its third paragraph" | holds: a site of (5, 9, 14) among 29 of (30, 18, 9) is given N 34.3, 30 to 43, all six checks that run passing; round 3 ran the same and the entry does not say so |
  | 105 | The rule was written before any result of this code | "`R/recovery-removal.R`'s header" | cannot be run; #12's archive has the floor written "before any fit runs" in Phase 1 and the fit in Phase 3. The header's own words are "before any recovery result", which is narrower than the sentence |
  | 161 | A page cited without a quote is checked to exist, to be in the chapter ..., and to be listed below | "the check's header, PAGES" | holds: the runner's cases "a page the book does not have", "a page cited and not listed as read" and "a page listed as read and cited nowhere" each went red in my run |

  "Ran each" is said of a table whose last row is "not testable here" and whose row for unit 99
  is "holds by #12's archive ... git cannot show it". And "Not in the set" names the bodies of
  #95, #96 and #97 with who read them; #98 and #99, written by the same fix, are outside the
  set too and no reader had read them before this round (both hold, apart from finding 1).
  Smaller, in the same script: unit 162's entry (`enumeration_write.py:225`) says of the 29
  pages "each by whom is said in the rows that cite it", and Rethinking p. 365 is cited by no
  row; its by-whom is in unit 41's entry.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:291-292` ("Each page listed
  was read for this file's rows, the ones the pattern file also cites among them") — **OUTSIDE
  the round-3 fixes** (the sentence is `8e06150`'s; round 1's fix made it untrue of one page).
  Of the 29 pages listed, 28 are cited by a row. Rethinking p. 365 is cited once, in the prose
  of "What becomes of a parameter for every site?" (line 93), and by no row of the table. It was
  read (by the author, and opened by rounds 1b, 2 and 3), so what the sentence is for stands;
  "for this file" is true of all 29. Small, and the kind the enumeration is meant to end on: its
  entry for this unit counts the pages and repeats "the rows that cite it".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## 1. The fixes, each on the thing

**The rows `gof_reason_two_passes`, `gof_not_run`, `gof_statistic`, and the prose.** 22 fits by
hand (11 surveys at `nsim` 0 and 19: two passes fell, rose, tie, none; three passes fell, rose,
tie, none, mean pass equal to the middle with unequal catches, a catch of three million that
barely fell; four passes fell), 3,000 random surveys (2 to 6 passes, 1 to 60 sites, falling,
flat or rising; 2,037 with a maximum inside 0 and 1, 963 whose pooled catch did not fall), and
the two-pass design from the logged seed.

| sentence | held? | on what |
|---|---|---|
| "the number of passes is tested first" | yes | `gof_skip.pk_removal()` returns the two-pass reason for every two-pass fit, a tie and no catch included |
| "every two-pass fit is told ..." | **only at `nsim` above 0** | finding 1 |
| "untrue of a survey whose catch rose: ... 200 and 300, the fit expects 250 and 250, and the row says the fit is exact" | yes | 250.0000003 and 249.9999997; the note at `nsim = 19` |
| "the reason that is true there ... is one no two-pass fit is given" | yes | at either `nsim` |
| "at two passes a fit whose likelihood has a maximum inside 0 and 1 matches the catch on each pass" | yes | 376 random two-pass surveys with a maximum inside: the largest gap 6e-05 of a fish (1.5e-08 of the catch); 1,741 of the design's 2,000 and its 43 ties, 3e-06 |
| "where the catch rose the fit expects the same catch on each pass" | yes | of 189 random two-pass surveys whose catch did not fall, 184 are half a fish or more from the fit on a pass and 5, the ties, within 1e-03; 216 of the design's rose, up to 11.5 fish off |
| "Where the likelihood has a maximum inside 0 and 1 the fit reproduces the mean pass of capture" | yes | 2,037 random surveys: within 5.4e-08 |
| "so one comparison is left at three passes and none at two" | yes | three pooled catches, their total and one parameter |
| "not run with two passes, nor at more where the catch did not fall or a fitted abundance is beyond the whole numbers" | yes | at `nsim = 19`: every one of the three-pass surveys whose mean pass is not below the middle, and the one with no catch, get the catch's reason; three sites of (1000001, 1000000, 1000000) get the third (the catch having fallen, p 4.8e-07, so N about 2e12); each other three- to six-pass survey runs. Not said, and not untrue: with `nsim = 0` it is not run at all |
| "A two-pass survey then has no check of the model at all" | yes | the other six rows are of the search and the sample |
| In brief: "two checks fail on every such fit", with no interval | yes | 963 of 963, `se`, `lower` and `upper` `NA` for p and every N |

Not said by any sentence, for the author: a two-pass survey with no catch is given the two-pass
reason too, and there it is true of nothing and false of nothing (0 expected, 0 caught); with
the catch tested first, as #98 proposes, it and a tie would get the catch's reason, which is
true of both.

**The two lines of "Limits of this read"**, each run as written:
`pk_fit_removal(matrix(c(20, 25, 30), 50, 3, byrow = TRUE), nsim = 0)`: `hessian` 1.0306e-06
against 1e-06, passes (`optimiser` and `standard_errors` pass, `boundary` and `catch_declines`
fail, p and every N with no interval; 48 sites fail `hessian`, 49 pass).
`pk_fit_removal(matrix(c(4, 6), 50, 2, byrow = TRUE), nsim = 19)`: the `gof` note is "not run:
with two passes the model fits the catch on each pass exactly". Both as the bullet says.

**"Produced by", "Issues", and the one number from neither.** Every number of the file, walked:
the coverages 0.966, 1.000, 0.973, the shares 0.130 (four places), +4.474 of 10, 0.680, 0.586,
0.045, 0.115, 0.180 and "on none of the fits" are cells of removal's rows of the three CSVs
(round 1b's table; the check passes its 11 numbers); 50 sites of 20, 25, 30 and 4, 6, 200, 300,
250, 250 are the two fits'; 0.447 of 0.4 is the prototype's. The rest are settings read from
the code (30 sites, 30 fish, 3 or 4 passes, 0.4 to 0.7; 0.6, 0.45, 0.3; 0.2 and 10; 1,000, 200,
99, 199; 0.05; -20, 20, `1e-10`, `1e-8`) or counts of the file (35, 17, 18, two, three). So the
sentence holds: no other measured number is from neither. #38, #52, #95 to #99 are open and
#12, #18 closed; #99 is about a sentence of the article and its copy in `research/recovery.md`.

**"What should change" and the counts.** Two rows, each named with its issue (the check: "2
rows, 2 named"); 35 rows, 17 under names of the entry's `pattern` and 18 not (the script's
count and the check's "35 rows for 35"); the README row says the same three numbers, two rows
that should change and two questions (#96, #97).

**#98.** Its code block prints what its comments give. `gof_skip.pk_removal()` tests the passes
first; the search runs to the lower edge where the catch rose (-19.99998) and the fitted shares
are equal; 216 of 2,000 from the logged seed rose (reproduced: 259 did not fall, 216 rose, 43
ties, 23 fail `standard_errors`); `R/pk_fit_removal.R` is in removal's recovery sources. The
four quotations are in their files: `R/pk_fit_removal.R:48-49` (and the `.Rd`),
`vignettes/removal.Rmd:373`, `research/recovery.md:1383-1384` (across a line break), and the
comment above the function. With the catch tested first, "where the catch fell" is true of each
of the four sentences. One sentence wants `nsim` (finding 1). "Each written from the code's
comment" is the author's account of four sentences' history and cannot be run.

**#99.** Its code block gives 30 of 30, with all six checks that run passing (p 0.952, each N
40, lower 40, upper 40). The ends are the two lines of `removal_core()` it quotes. Round 3's
510 of 600 and none at four passes are in round 3's file as stated. "True of the designs
measured": 300 surveys of each of the five recovery designs from the logged seed, 46,733
intervals, the narrowest 4 fish wide, none of width 0. The two quotations are at
`vignettes/removal.Rmd:469` and `research/recovery.md:1354`.

## 2. The enumeration as repaired

**(a) Is the set whole?** Yes. `sentences_list.py`, run to a file of mine, gives 177 units, and
`enumeration_write.py` the committed list byte for byte. Of the 265 lines the branch adds to
the four files that are not blank, every one is inside a unit but the four the docstring leaves
out by name (the table's two header rows, the two lists of pages). No unit holds a full stop or
question mark before a lower-case word but the eight headings' "ch.". The two sentences that
open with "peek" are units 39 and 82, each with its own entry. One line is filed under the
wrong kind and loses nothing: unit 169 ("#52) · **Issues:** #18 ...") is a line of the pattern
file's header that begins with `#`, so it is counted a heading and cut from unit 168's
sentence; each half has an entry.

**(b) Entries whose evidence is still prose about the code.** The table under finding 3, and
the template of finding 2. Beyond those, the class the author names: units 105 (its second
half) and 164, and the rows `likelihood_no_prior`, `abundance_interval` and `standard_rule`,
for what three papers say; none can be run here and the file's Limits say so. So the author's
statement is not so as written: six entries and the rows' template rest on prose about the
code besides the papers. Each of the six holds, or cannot be run, as its row of the table says.

**(c) What is credited to a reviewer's reader**, each found in that reviewer's file:

| the entry says | in the file? |
|---|---|
| round 3: among 1,222 random surveys of 2 to 6 passes with a maximum inside, the fitted mean pass is the observed one to 5e-08 | yes, in those words |
| round 3: at most one maximum on 3,000 random surveys | as its table says; its "What was tested" has the grid on one draw of 1,500 (1,258 one basin, 232 to the lower edge, 10 to the upper, never two) and, on the other 1,500, `optimize()` within 8e-11 of the grid's best. Run again here: 1,999 random surveys with a catch on a grid of 0.01, one peak on 1,043, none on 956, never two and no trough (a first count without a tolerance read rounding noise in the flat part as peaks: the probe's fault) |
| round 3: 232 of 232 such surveys fall all the way to the lower edge on a grid, and by algebra at two passes | yes |
| round 3: three pooled catches, one total, one parameter | yes |
| round 3: no lower end below its catch in any fit run | yes |
| round 2: 3,600 surveys whose pooled catch did not fall, `catch_declines` and `boundary` failing on each, no standard error or interval | yes (6,000 random, 3,600 of them such, 224 ties) |
| ten sites of 5, 5 and 5 stop at a logit of -16.3 | yes (round 1 found it, round 2 reproduced -16.34) |
| 50 sites of 20, 25, 30 fail `boundary` and `catch_declines` only, "run by me and by both later readers" | yes, rounds 2 and 3 |
| round 2 ran sites with no catch; the absence re-run with a positive control; `interval_follows_parameter` true of all five models' fits | yes, each |
| round 1b: each number the cell of the design and quantity its sentence names; 0.447 at line 141 of #12's archive; about 25 word families; white space removed | yes (23 families listed) |
| round 1: no row anchored in a file every model shares; the ten settings; the note's count reproduced on two sites of four passes | yes |
| round 3's reader ran both surveys of the Limits | yes (50 of (20, 25, 30) and 50 of (4, 6), the second at `nsim = 19`) |
| the five entries "reworded while this list was first made" | the five sentences `eff0df6` changed, each |

Not as stated: the row template's two credits (finding 2).

**(d) The page credits.** Each holds. The 27 pages credited to Phase 2 and round 1b (Rethinking
44, 56, 61, 161, 219, 408; BDA3's 21) are each in `findings.md`'s Phase 2 with what the page
says, and each in round 1b's list of pages opened. Rethinking p. 365: named and opened by round
1b as a neighbour, read by the author after, opened by rounds 2 and 3, as the entry says. P.
546: cited at `ebe38f4`, after Phase 2 and round 1b; quoted by round 2's file and opened by
round 3, as the entry says. The script holds the two sets to the file's lists both ways. The
one slip is finding 3's last sentence.

## 3. The rest of the last four commits

`findings.md`, "The branch review, round 3": its table and counts are what the files show (35
rows, 17 and 18, the tally, 68 citations, 177 units; 30 of 30 intervals of width 0 at 20 passes
and 0.95, reproduced), apart from "ran each" (finding 3). `data-raw/bayesian_alignment_check.R`:
the entry's two anchors are lines 290 and 289 of `R/pk_fit_removal.R`, each once.

**The check and the runner.** `Rscript data-raw/bayesian_alignment_check.R` for `removal`,
`occupancy` and `multiscale` in a clone at `1321759`, tree as committed: PASS each, its own
exit 0 for removal read apart from `tail` (removal: 4 quotes, 68 citations, Rethinking 8 cited
and 8 listed, BDA3 21 and 21, 11 numbers, 35 rows for 35 with aligned 21, differs 3, differs by
design 4, no bearing 4, outside the books 1, should change 2, `settings: 20`, "2 rows, 2
named"). `python3 data-raw/bayesian_alignment_mutate.py` in a second clone, tree as committed,
00:09:12Z to 00:14:53Z (5 minutes 41 seconds, the machine at a load of 20), its own exit 0: 123
`as expected` case lines and no `NOT AS EXPECTED`, "118 defects, 118 failed as expected; ALL AS
EXPECTED", 68 failures the check can report and 66 seen red, the two unseen the two excused;
"removal's own file" passes and each of its two pins goes red alone; the clone's tree clean and
no worktree left after.

## Not findings, for the author

- **The date.** The file's "Verified: 2026-11-26" is the local day. The fixes and the two fits
  were made after 00:00Z on 2026-11-27 (commits at 00:05Z to 00:07Z; the check's own line in my
  run reads `2026-11-27T00:11:05Z`). If the logs written last carry the UTC date, the header
  and the log will differ by a day; say which clock the header keeps, or use the log's.
- **A fit with a maximum inside 0 and 1 can still fail `boundary`.** 106 of the 2,037 random
  surveys whose catch fell have a fitted p within 0.01 of 0 or 1 and so no interval, with
  `catch_declines` passing (three sites of a million fish a pass that barely fell: p 4.8e-07).
  No sentence says otherwise; "where the catch did not fall" is sufficient for the two failed
  checks, and nothing says necessary.
- **`fit$coefficients` keeps a standard error** where `fit$estimates` has none (985 on the logit
  for 50 sites of (20, 25, 30)). The file's "reports no standard error and no interval for p"
  is of the estimates, as the boundary check's help page says; it is the pattern's, not this
  diff's.
- **Round 3's "from about 15 passes"**, which the enumeration's head repeats, is a threshold in
  passes and p together: the ends meet once the fish missed fall below about 5e-21 for a catch
  of 40, which is 15 passes at a p of 0.97 and about 12 at 0.989, the highest p the boundary
  check lets by. The research file no longer says it, and #99 words it as "many passes at a
  high capture probability", which holds.
