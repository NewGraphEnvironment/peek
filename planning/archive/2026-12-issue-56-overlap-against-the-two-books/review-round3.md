# Review round 3: the enumeration, and what round 2's fixes wrote (#56)

One reviewer, on 2026-12-31 (19:45Z to 20:05Z), on the branch at `8aa9257`, in a clone of its
own named `peek` and two more clones for cells, words and lines changed. Nothing in the checkout
was edited but this file. The three earlier findings files, the list
(`planning/active/review-enumeration.md`), its three scripts and the diff of round 2's fixes were
read first. This round's job was to break the list, so it is laid out in the order asked: the
mechanism, the 12 units no reviewer had read, the entries as claims, the scripts, the check and
its runner. The findings are numbered where they fall and gathered under "Findings".

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see the
  claim around it" and "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns
  them into wrong numbers". 22 of 39 headings not read past the index.
- `code-check-r.md`: 4 headings read in full: "A `data-raw/` script must load the source tree, not
  the installed package", "Rscript reads a script as it runs, so never edit a script while a run
  of it is in flight", "`paste()` with a zero-length argument returns length ONE, not zero",
  "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)`
  around it never fires". 138 of 142 not read past the index.
- `code-check-shell.md`: 3 headings read in full: "`git diff a..b` compares TIPS; a change on `a`
  shows up as the branch's", "Git plumbing calls whose default answers a different question", "A
  failed `git fetch` leaves the comparison you make next reading stale refs". 76 of 79 not read
  past the index.
- `code-check-spatial.md`: none of 103 read past the index (the diff has no spatial code).
- The index and the diff were read whole. Of the changed files, the research files, the list and
  its three scripts were read whole, and the check's two scripts and the runner at their hunks and
  where a run here needed them, not top to bottom.
- index, diff and changed files read from file.

## What was run

| what | result |
|---|---|
| `Rscript data-raw/bayesian_alignment_check.R <model>`, each of the four, one at a time, tree as committed | PASS each: 58, 36, 36 and 33 rows; 24, 30, 21 and 18 settings; overlap 12 numbers; aligned 11, differs 12, differs by design 1, no bearing 8, should change 1 |
| `python3 data-raw/bayesian_alignment_mutate.py`, tree as committed (19:46:19Z to 19:49:09Z) | 131 runs; `125 defects, 125 failed as expected; ALL AS EXPECTED`; 70 failures the check can report, 68 seen red, the 2 excused; the five `csvs_own` cases 7, 7, 7, 7 and 6 FAIL lines. The author's counts, at the later commit |
| the three enumeration scripts, in a clone whose `origin/main` names the branch's base | 172 units; `172 units written; {1: 136, 2: 24, 3: 12}`; the output is the committed list byte for byte; `9 constants; 29 lines that hold a value; 0 not cited` |
| the same in a clone whose `origin/main` is behind the base | 416 units, and the writer stops ("no entry for unit 155"): it fails loudly, not toward a shorter list |
| the list's last column, made again by my own code over all 12 commits of the branch, on the whole unit (every cell of a row, where the writer probes one cell) | 172 of 172 agree |
| the units set against the overlap file's whole text, in order | nothing between two units but the table's header rows, and nothing after the last but the two page lists |
| 18 cells and words changed, one a run, then the writer | findings 4 and 2 |
| `constants_anchored.R` on the settings at `b4050e3` and at `22b0168`; and with a value changed, a line added, a constant added three ways | below, under "The scripts" |
| both books' whole text by page (`pdftotext -layout`; printed page the PDF's less 16 and 10), searched by word family, each known hit found first (`frequency properties`: BDA3 pp. 92, 96, 98, 176, 535; `pre-plan`: Rethinking p. 555; `bootstrap`: Rethinking p. 478, BDA3 pp. 93, 96, 100, 379, 548, 571 and the references and index) | finding 1 |
| BDA3 pp. 94, 96, 505, 506 and 508 and Rethinking pp. 97, 114 and 555 read whole | below |
| `recovery_smoothing.csv`: the spread and the furthest pair, at every size and value, over the 25 pairs in range and over all 45 | finding 2 |
| the smoothing run's bundle: the margin and the spread from its unrounded values | 0.594 of a Monte Carlo error; spread 0.02768, 0.02778, 0.02786, 0.02796: "0.59", "2.77", "2.79" and "0.02 of a point" hold |
| a fit of 400 and 400 detections at the default; `recovery_smoothing_choose()` on the bundle's table of worst pairs with its `mcse` column times 1, 1.5, 2 and 4; `recovery_interval_choose()`; the nine designs against the rule | 999 resamples; `se` is their standard deviation; the interval is their quantiles moved and held; one seed gives the same resamples; the kernel's concentration differs between the data (21.4, 31.6) and one resample (20.5, 27.5); refused at 39 and fitted at 40; 1.5 and 400, then 1.25, 1.25 and `NULL`; `moved`, 0.908; five hard designs outside the rule as the row says |
| the pool's share of the 1,001 three-decimal values, the check's rounding | 0.1578, 0.1758, 0.4995, 0.5165 |
| the overlap package's help for `overlapEst()` | "Dhat4 is best when the smallest sample has at least 50 observations": the row `two_estimators`' "50 is the overlap package's" holds |
| the order of the earlier issue's commits the entries name (`061330fe`, `f6ccbd15`, `a40b262f`, `391d72a5`, `b0acc341`, `728c7324`, `d683bad4`), and the body of `recovery_smoothing_choose()` at the first against now | as the entries say; the body differs only in what it returns |
| issues #179 to #182, #83 and #177 read | finding 3 |
| the branch's 3,234 added lines searched for private text | none found of these kinds: home paths, absolute paths of a machine, host names, addresses and ports, credential words, mail addresses, words for a course or a client. Bare names of private repositories were not checked: this reviewer does not hold the list |

Not done: the package's test suite and its logged runs; the placing of the pattern's 58 rows
(11, 14, 5 and 28), which rests on round 1b's reader; the paper the estimator is from; the
earlier issue's archived plan.

## 1. The mechanism

The list's head says: a fix written from the finding's account of one case, and stated of the
whole. That is right of all six of round 2's findings, the two its paragraph leaves out included
(a page number taken from the finding's list of pages; "bias alone" carried from the row's
earlier wording). It is not the whole of it. What this round finds has the same root one step
further back: **the thing a sentence is checked against is another account of the fact (a
finding, a search's printed snippet, a reviewer's suggested wording, a script's own filter) and
not the fact, and a fact that stands in several places is corrected in the place the account
names.** Three parts the head does not name:

- **A reviewer's suggested wording is adopted as written.** Round 2's reader wrote, of
  Rethinking's blossom dates, that "a sentence that neither book treats a time as circular would
  stand". The fix wrote that sentence of both books (finding 1).
- **One fact, several copies.** A count stands in a title, a lead and a list (finding 3); a
  number stands in a section and in a row, and the hold reads whichever copy it meets
  (finding 4).
- **A number and the claim beside it come from two populations** (finding 2). This one is in no
  fix: it stood at `b4050e3` and passed two readers.

And the list is itself made of such sentences. Its "what it rests on" column is typed prose,
keyed by a unit's first words; where it says "computed here ... and held to these words" the
hold is on one phrase anywhere in the file; where it credits a reader, the credit is typed
from the reader's summary (findings 4 and 5).

Every place the mechanism reaches in this branch, with what this round did there:

| place | in the list? | read here |
|---|---|---|
| the 12 units written in round 2's fixes or while the list was made | yes | each, section 2 |
| the sentences inside the 37 row units (33 of the overlap file hold 92 sentences and 2,593 of its 5,854 words; each row has one entry) | as rows | the rows of the 12, whole; the others where an entry rested on prose (section 3) |
| the copies of one fact: the 45 pairs (section, row, #180); the spread (In brief, section, row, limit); the bootstrap's pages (section, row, limit, #182); 0.043 and 0.024 (section, row, #181); the counts 58, 33, 11 and 22 (three files) | each copy a unit, but not as copies | findings 2, 3 and 4; the counts hold |
| the check's header: its sentence on a constant that is not a setting (`data-raw/bayesian_alignment_check.R:73-76`), rewritten in round 2's fixes | no: the list takes five files, and this is none of them | read and run: it holds (section 4) |
| the 19 anchors round 2's fixes added to overlap's entry, and `n_pages` 58 | no | section 5; finding 6 |
| the four issue bodies, two of them edited in rounds 1 and 2 | no | finding 3 |
| the list's own 172 entries, its head, and its scripts' comments | — | findings 4 and 5 |

So the list is whole for the five files it names (nothing dropped, section 4), and round 2's
fixes also wrote three things outside them. One of the three is finding 3.

## 2. The 12 units

| # | unit | how it was checked | result |
|---|---|---|---|
| 14 | In brief: the spread, "which the smoothing's rule read only as the Monte Carlo error of a mean, grew by 0.02 of a point" | the rule's code (`worst + 2 * mcse` and the tie); the CSV and the bundle | holds. The growth is of the mean over the 25 pairs in range: 0.018 of a point at 400 detections, 0.021 at 200, 0.013 at 100. What the rule itself read, the worst pair's error, fell from 2.91 to 2.81 points between the two values at 400, the worst pair being another pair; the sentence does not say otherwise |
| 51 | "It did not weigh the spread of the estimates: it chose on bias, and read the spread only as the Monte Carlo error of a mean" | the same; the rule run with `mcse` scaled | holds |
| 58 | the heading of the interval's part, BDA3 ch. 4 and 10 | its part's citations | holds: pp. 96 and 95 are ch. 4, p. 267 ch. 10, Rethinking p. 54 ch. 3 |
| 60 | "BDA3 puts the bootstrap among the methods with no probability model" | BDA3 p. 96 read whole | holds: the heading names the bootstrap and the paragraph opens "Many non-Bayesian methods have been developed that avoid complete probability models" |
| 104 | row `kernel_rule` | `overlap_kernels()` and `overlap_nu()` read and run; BDA3 pp. 505 and 506 read whole | holds as a row: the weekly pattern is the third term, on p. 505, and the yearly the fourth, on p. 506, each "a product of periodic and squared exponential covariance function". What p. 506 also says is finding 1 |
| 105 | row `smoothing_constant` | the code; the CSV; Rethinking p. 97 read whole | holds. Its 2.77 and 2.79 are right and held by nothing: finding 4 |
| 109 | row `bootstrap` | the fit run; BDA3 p. 96; the word in both books | holds: 999 by default, each species drawn apart with replacement, the kernel set again, `se` the standard deviation; Rethinking has the word once (p. 478, "helps bootstrap your understanding") |
| 117 | row `hard_designs` | the nine designs against the rule; `recovery.csv` and `recovery_flags.csv` | holds: three change the number of detections, one the sharpness, one gives a pattern twice; `few` 0.01833 high, 0.9145, every fit flagged; `sharp_peaks` 0.0084 and 0.921 |
| 141 | "No passage that treats a time as circular was found in either book." | each search of the next sentence made again, and one family more | **finding 1** |
| 142 | the seven families searched | made again: no hit for a von Mises or a wrapped distribution or an activity pattern in either book; `circular` and `directional` find Rethinking pp. 174 and 264 and BDA3 p. 256, none of data; a time of day is a two-level indicator in Rethinking (pp. 435, 441) and a factor in BDA3 (p. 397); `periodic` finds BDA3 pp. 502 and 505 to 509; a day of the year finds Rethinking pp. 114 to 122 and 378 and BDA3 pp. 506 to 510 | the searches reproduce |
| 143 | what the searches found, at pp. 505, 506 and 114 | the three pages read whole | holds: p. 114 has "the historical record of first day of blossom, doy ... ranges from 86 (late March) to 124 (early May)" |
| 150 | the limit on constants | `constants_anchored.R` run and broken (section 4) | holds as written, at this commit |

## Findings

1. **[severity: fragile]** `research/bayesian_alignment_overlap.md:236` — inside round 2's fix,
   and the third wording of this sentence. "No passage that treats a time as circular was found
   in either book." BDA3 p. 506, which the same bullet cites two lines down, treats one so: the
   yearly pattern's covariance is a function of sin²(π(s − s′)/365.25), "where s = s(t) = t mod
   365.25, thus aligning itself with the calendar every four years". The date is taken modulo
   the year and two dates are compared by their distance round it. P. 505 does the same for the
   day of the week (sin²(π(t − t′)/7)), and p. 508 has a day-of-year effect whose whole
   covariance is that periodic function, with the year made 365 days long "making easier
   implementation of yearly periodicity". The family that finds the sentence is none of the
   seven named: `mod|modulo` finds this and, in the two books, nothing else but a hyphenated
   "mod-els" in BDA3's index. What the searches support
   is narrower: no passage has the times of events as data on a circle, or a density estimated
   on one; BDA3's is a regression of counts on a time it wraps. The row `kernel_rule` says as
   much ("a covariance function with a periodic part") and does not say the flat thing. How it
   came about: round 2's reader offered the wording after reading Rethinking p. 114, where the
   day is a number on a line, and the fix wrote it of both books; and the list's entry for
   p. 506 says the author read "the passage ... in my own search's output", where the words
   `t mod 365.25` sit one line past the snippet a search for `periodic` prints. The plan's own
   rule (its decision 5, and `research/lessons.md`) is that a sentence found short of a page
   twice is cut and its passages go in an issue; this is the third time for this one.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: fragile]** `research/bayesian_alignment_overlap.md:104-106` and `:192`
   (`tuned_on_patterns`), issue #180's first bullet,
   `planning/active/enumeration/enumeration_write.py:165` and `:261` — not inside a fix: these
   stood at `b4050e3`. "four of the 45 pairs of patterns the constant was chosen on, among them
   ... the pair furthest from its truth at 1.25 and the pair furthest at 1.5." The number and
   the superlative are from two populations. The run made 45 pairs and chose on 25: the rule
   reads the worst pair "over the pairs in range", and the code's comment says of the other 20
   that they "are run and reported, and choose nothing" (`R/recovery-overlap.R:18-19`,
   `data-raw/overlap_smoothing.R:96`). Over the 45 the sentence names, the pair furthest from
   its truth at 400 detections is `dusk_even` with `dusk_uneven`, at 1.25 (0.0180 against
   0.0155) and at 1.5 (0.0215 against 0.0131), and at 100 and 200 detections too. That pair is
   outside the range and is no design. The sentence is true of the 25 pairs in range, at every
   size (`night_2` with `dusk_uneven`, and `dusk_even` with `dusk_wide`, both designs). The list
   did not catch it because its script computes the furthest pair on rows filtered to the range
   and writes the entry without the words ("the pair furthest from its truth at 400 detections
   is ..."), and holds 45 as a count of pairs apart from the sentence: with the row's 45 made
   44 in a clone, the writer wrote its 172 units. Round 2's fixes anchored the line that makes
   the two populations, `range = c(0.4, 0.8),`, to this row, which says nothing of a range
   (finding 6).
   - **Rule:** code-check.md "One fact derived twice" ; code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

3. **[severity: fragile]** issue #182, its title and its first paragraph — inside round 2's
   fix. Round 2's reader named a page the body's list lacked, BDA3 p. 571, and the fix added its
   bullet. The body now lists six pages of BDA3 with the word (93, 96, 100, 379, 548, 571), five
   besides p. 96, under a title that ends "four more have it" and a lead that says the row "is
   short of four more pages". The count stood in two places beside the list and the fix went to
   the list. The issue is in no file the list takes its units from.
   - **Rule:** code-check.md "Documentation Staleness"

4. **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:135-136` (`said()`),
   `:200` (`NUM`), `:366-367`, and `planning/active/enumeration/head.md:26-28`. `said()` passes
   when its phrase is anywhere in the file, and `NUM` ("computed here from the CSV and held to
   these words") is written into entries whose words no `said()` reads. Changed in a clone, one
   a run, the writer still wrote 172 units for each of:
   - the row `smoothing_constant`'s "2.77 points ... and 2.79" made 2.87 and 2.99. The phrase
     held is the section's, "the spread was 2.77", and the row has "the spread itself was 2.77".
     This row is one of the 12, and neither the writer nor the check (two decimals) holds its
     two numbers;
   - the row `sample_checks`' "ran 0.043 and 0.024 low" made "high", and the section's the same
     in a second run: either copy satisfies the one phrase;
   - "by 0.59 of a Monte Carlo error" made 0.69: the head says each number of a form the check
     does not read, "a count of Monte Carlo errors" among them, is computed from the CSV and
     held; this one is typed from the bundle and held by nothing (it is right: 0.594);
   - the row `tuned_on_patterns`' "45 pairs" made 44 (finding 2).
   Where a phrase is the only copy the hold works: a cell of `recovery.csv` changed, "grew by
   0.02" made 0.03, "1.2 Monte Carlo errors" made 1.3 and a cell of `recovery_smoothing.csv`
   changed each stopped the writer with the line that names it. So the entries' numbers are
   right as they stand, and "held to these words" is true of one copy of each phrase and of none
   of the four above. The plan asked the closing list for "every number of any form" with "its
   cells or bundle and the expression, evaluated", and the read's findings say the script
   "computes every number of a form the check does not read from its CSV and holds it to the
   file's words".
   - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A proxy is not the property"

5. **[severity: fragile]** `planning/active/review-enumeration.md`, entries that credit a reader
   with what the reader's file does not say, or state a number the script does not compute:
   - unit 172: "the body's guard, each arm of which round 2's reader took out in turn and saw
     its planted case turn". Round 2's file: with the arm `!is.na(f)` taken out, "ALL AS
     EXPECTED, 125 of 125. No case shows this arm red". True of four arms of five. (The arm is
     accepted; the entry's "each" is not what was found.)
   - `planning/active/enumeration/sentences_list.py:42`: "the word peek, which opens two
     sentences in lower case (round 3 found them merged)". No round 3 had read when this was
     committed, and this file does not find it: with that alternative taken out of the pattern,
     the script lists the same 172 units, so no sentence of the set opens with the word.
   - the last column of 12 units, and the summary line "12 at round 3": "read by round 3's
     reader", in the past, in a list committed before the read. It is true from this file on,
     of the 12 as they stand at `8aa9257`.
   - units 32, 33, 44, 60 and six rows (97, 104, 105, 109, 117, 125), each written after round
     1b read, carry "read whole by round 1b's reader, who found it carries its sentence": the
     credit is looked up by page, and the sentence that reader found on the page was the one
     before the rewrite. The four sentences were read here against pp. 96, 94 and 555 and hold.
   - unit 169: "the pool shares measured (0.158, 0.176, 0.517)". Both readers, and this one,
     get 517 of 1,001 values with both files, 0.516; 0.517 is typed (the read's findings have
     it too).
   - unit 150: "shown red on round 1's commit, where 19 were not". 19 is the count at `22b0168`,
     the commit of round 1's fixes; at `b4050e3`, which the same script names `ROUND1`, it is
     22. The number is typed, and right of one of the two commits the words could mean.
   - the head: "two more pages use the classical one". Round 2's file has three pages besides
     p. 96 with the classical bootstrap (93, 100, 379); two of them are exercises that use it.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

6. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:466-467` — inside round 2's fix.
   Round 2's fixes added 19 anchors to overlap's entry, on six rows: 2, 12, 1, 1, 1 and 2,
   counted between the two commits. The read's findings have "19 were not cited ... none now (17
   anchors more on four rows)" in one sentence, and the prompt for this round says 17; 19 lines
   that each needed a whole-line anchor are 19 anchors. Each is one whole line of its file, there once (counted
   here, and the check). Sixteen sit on a row that says something of the line: the ten patterns
   and their list's opening line (`tuned_on_patterns`, "45 pairs"), the sizes (`standard_rule`,
   "the largest number that run held"), the interval run's seed (`interval_rule`, "on a seed of
   its own") and its design at 999 (`resamples_in_designs`), the table's two lines
   (`arithmetic`, "started from a table of concentrations"). Three sit on a row that says nothing
   of them: `reps = 1000L,` and `seed = 20261122L` on `smoothing_rule`, whose text has no number
   of surveys and no seed, and `range = c(0.4, 0.8),` on `tuned_on_patterns`, whose text has no
   range and whose count is of the pairs before the range is applied (finding 2). The check then
   fails when one of the three changes, at a row with no word to correct, while the sentences
   that do rest on them are held by nothing: "its 1,000 surveys" in the file's limits, and the
   `sqrt(1000)` typed at `planning/active/enumeration/enumeration_write.py:172`. The file's
   sentence "every line of each that holds a value is a line a row cites" is true; "cites" is
   all it says.
   - **Rule:** code-check.md "A proxy is not the property"

## 3. The entries as claims

Entries whose "what it rests on" is prose about the thing, with what was run or read here:

| entry | rests on | here |
|---|---|---|
| units 14, 51, row `smoothing_constant` | "the rule's code reads `mcse`" | the code read and run: both steps read it |
| unit 21 | "`recovery_interval_choose()` reads `coverage` and its `mcse` and nothing else" | the code read and run: so (with the interval's name and their order); it also drops an interval under the bar on any design before it ranks, which the row's "highest lowest coverage" leaves unsaid and which changes no answer here |
| unit 41 | the paper's constant outside the bar at every size | the CSV: the worst pair in range is 0.0292, 0.0253 and 0.0206 from its truth |
| unit 48, limit | 0.59 from the bundle, 0.58 from the CSV | the bundle: 0.594; the CSV: 0.576 |
| unit 49 | the rule's body then and now | the two bodies compared: they differ in the returned list alone |
| units 46, 63, 66 | the order of the earlier issue's commits | `git merge-base --is-ancestor` on each pair, and the commits that added the two CSVs: as said |
| unit 55 | "the seeds differ" | 20261122 in `recovery_smoothing_overlap`, 20261115 in overlap's rows of `recovery.csv` |
| unit 57, row `hard_designs` | `sharp_peaks` meets the bar's numbers | `recovery.csv`: 0.0084, 0.921 |
| units 68, 69, row `nboot_floor` | refused at 39, fitted at 40; the error at the floor | run: so; 4, 10, 20, 40, 80, 200 at six levels; 0.0247 |
| units 59, 109 | "run by round 1b's reader": `se`, one generator, the kernel set again | run again: so |
| row `two_estimators` | "50 is the overlap package's" (no basis in its entry) | the package's help: so |
| unit 143 | who read pp. 505, 506 and 114, and how | round 2's file says so; the pages read whole here |
| unit 146 | the question issue held no answer | read: open, the question open in its body |
| units 162, 163 | "round 1's reader: 36 rows ..." | the check: 36 and 36 |
| unit 172, unit 169, unit 150, units with a round 1b page credit | — | finding 5 |
| units 54, 107 | "computed here ... both designs" | finding 2 |

Could not be run or read here: "the paper gives the direction and no count" (`two_estimators`);
"taken at #13's gate" and what the earlier issue's plan held at its baseline (`estimator_no_model`,
`standard_rule`, `interval_rule`, units 63 and 137); the placing of the 58 rows (units 91 to 93);
the oracle tests' 23 and 175 (`peek_own_code`), which round 1b's file has.

## 4. The scripts

**`sentences_list.py`.** In a clone with the branch's base at `origin/main` it lists 172 units,
by file as the diff's added lines have them (overlap 13 headings, 33 rows, 106 sentences; pattern
4 and 4; README 4; lessons 5; CLAUDE.md 3). Set against the overlap file in order, the units
leave nothing out but what its docstring names. No unit holds two sentences: the only full stops
inside a unit that a lower-case letter, a digit or a bracket follows are the abbreviations and
the lessons' dates. It reads `git diff <base> HEAD`, the commits, where the writer reads the
research file from the working tree: on a tree with an uncommitted edit the units and the words
held are from two states. A row is one unit (section 1).

**`enumeration_write.py`.** It stops unless every unit has an entry and every entry is used, and
stops on a count or a number it computes (four of the changes made here). What it does not hold
is finding 4. Its last column is git's (172 of 172 by another route). Its tables of who opened
which page are typed, and agree with round 1b's and round 2's files: the 17 pages round 1b found
to carry their sentences, the four of its six short pages still cited, and the four later pages.

**`constants_anchored.R`.** The three files have nine top-level expressions that are not
functions, and all nine are `name <- value`: the script takes every one, and its 29 lines are
each a whole line an anchor names. In a clone: a value changed on a cited line (999 made 500):
the script names the line and exits 1, and the check fails at the anchor; a line added to a
constant, and a constant added with `<-`: the script names the line and exits 1; a value added
on a constant's closing line: the script names it, and the check passes. Three forms it does not
see, each reported as `9 constants ... 0 not cited`: a constant added with `=`, an element set
again at the top level (`overlap_smooth[["delta4"]] <- 2`), and `assign()`. None is in the tree,
so the count is right for this read, which is all the file's limit says of it.

**The limit's sentence** is true of what was found, with two things it does not say. A line
added to a constant, or a constant added above a cited line, does fail the check, at every row
below it, for a line that moved ("cites `:50` but its anchor is at `:51`"); it asks for no row,
as the sentence has it, and once the cells are renumbered it passes. And of the eight constants
its brackets gloss, the table Newton's method starts from is none of the five things named,
unless a starting grid is a limit of the arithmetic. The header's sentence in
`data-raw/bayesian_alignment_check.R:73-76` says the same and holds the same way.

## 5. The check and the runner

At `8aa9257` the four models pass one at a time and the runner's counts are the author's (above).
Overlap's entry has 66 anchors, 19 of them round 2's; each of the 19 is one whole line of its
file once. Which rows say something of them is finding 6. `n_pages` 58 is the check's count and
the writer's.

## Read and found sound

- The three sentences on what the smoothing's rule read, against the rule's code and run.
- The rows `kernel_rule`, `bootstrap` and `hard_designs` as rows, and the interval part's prose
  and heading after the cut.
- The pages: BDA3 p. 94 (the quote, and unbiasedness "reasonable in the limit of large samples
  (see page 92) but otherwise ... potentially misleading"); p. 96 (both quotes, the bootstrap in the heading, "tools for data summary and
  description"); pp. 505 and 506 (each pattern on its page); Rethinking p. 97 (the model
  "adjusted in light of the observed data", and priors chosen "conditional on pre-data
  knowledge"); p. 114; p. 555 ("If you must change the plan, that's fine. But document the
  changes and justify them.").
- The numbers of the list's "What was counted and computed" block, each made again: 33, 11 and
  22 and the verdict tallies; 58; the rows of `recovery.csv` and `recovery_flags.csv`; 1.24, 1.90
  and 1.63; 45 and 25; 0.02770, 0.02778, 0.02788, 0.02797; 0.576; 0.0247; 136, 24 and 12.
- Issues #179, #180's second bullet and #181 (its table is `recovery.csv`'s: 0.751, 0.770,
  0.779; 0.8645, 0.8985, 0.9145).
- The header's sentence on constants, and the limit on constants, as written.
