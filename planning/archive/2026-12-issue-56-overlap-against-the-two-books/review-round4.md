# Review round 4: round 3's fixes (#56)

One reviewer, on 2026-12-31 (20:10Z to 20:26Z), on the branch at `fed9570`, in a clone of its
own named `peek`. Nothing in the checkout was edited but this file. A narrow round: the five
units round 3's fixes rewrote in `research/bayesian_alignment_overlap.md`, the three issue
bodies, the list's writer as it now stands, and the check on the four models. Five findings,
all fragile; none is in code a fit runs, and no number the research file gives is wrong.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped); in
  full "Documentation Staleness" and "An assertion that matches an interpolated value cannot
  see the claim around it"; the prose of "Extracted PDF text carries corrupted glyphs, and a
  tolerant parser turns them into wrong numbers" (its table and evidence block skipped). 22 of
  39 headings not read past the index.
- `code-check-r.md`: 2 headings: "Rscript reads a script as it runs, so never edit a script
  while a run of it is in flight" in full, and the first 30 lines of "A `data-raw/` script must
  load the source tree, not the installed package". 140 of 142 not read past the index.
- `code-check-shell.md`: 3 headings, the first in full and the first 25 to 30 lines of the
  other two: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A
  failed `git fetch` leaves the comparison you make next reading stale refs", "Git plumbing
  calls whose default answers a different question". 76 of 79 not read past the index.
- `code-check-spatial.md`: none of 103 read past the index (the diff has no spatial code).
- The index was read whole. Of the diff: the hunks of `CLAUDE.md`, the check's two scripts, the
  runner, `research/README.md`, `research/bayesian_alignment.md` and `research/lessons.md`, and
  the whole of the three enumeration scripts, `head.md` and `outside.md`. Of the changed
  files: the overlap research file whole; the list's head, its two sections and the 38 units
  written after round 1, with the entries of the other 133 read in the script that writes them.
  Of the planning notes: `review-round3.md` whole; the read's findings at its sections on the
  enumeration, on round 3 and on the word families and the smoothing; the finding lines of
  rounds 1, 1b and 2 and the lines of them a check here needed. Not read: the plan, the
  progress file, the Plan review, the rest of the read's findings, and the check's scripts and
  the runner outside their hunks.
- index, diff and changed files read from file.

## What was run

| what | result |
|---|---|
| `Rscript data-raw/bayesian_alignment_check.R <model>`, each of the four, one at a time, tree as committed | PASS each: 58, 36, 36 and 33 rows; 24, 30, 21 and 18 settings; overlap 6 quotes, 58 citations, 25 pages cited and listed, 12 numbers; aligned 11, differs 12, differs by design 1, no bearing 8, should change 1 |
| `python3 data-raw/bayesian_alignment_mutate.py`, tree as committed (20:19:05Z to 20:22:20Z), run because the one file round 3's fixes changed is a file its cases read | 131 runs as expected; `125 defects, 125 failed as expected; ALL AS EXPECTED`; 70 failures the check can report, 68 seen red, the 2 excused; the five `csvs_own` cases 7, 7, 7, 7 and 6 FAIL lines. Round 3's counts, at the later commit. The clone was clean after it |
| the two list scripts, in the clone with `origin/main` at the branch's base (the merge base read back: the base) | 171 units; `171 units written; {1: 133, 2: 24, 3: 9, 4: 5}`; the output is the committed list byte for byte. The five units at stage 4 are the five round 3's fixes rewrote |
| 25 changes to the research file in the clone, one a run, then the writer | 22 stop it, each with the phrase it names: a copy of 2.77, 0.043, "low", 0.59 (each of its two copies), 45 (each of its two), 25, "two of the four", the row `tuned_on_patterns`' "at 400 detections", 1,000 (each of its two), "one seed", 0.0035, 1.9, 1.2, 0.018 with "high", 0.930, 0.02 of a point, 0.934, 0.58, and a third copy of 0.59 added. 3 do not: finding 1 |
| `research/recovery_smoothing.csv` and the smoothing bundle: pairs, range, the furthest pair of the 25 and of the 45 at every size and value, the spread at every size | 540 rows; 45 pairs, 25 with `in_range`, which is a truth from 0.4 to 0.8 for every pair; each design's pair among the 25; the bundle's `reps` 1000, `seed` 20261122, floor 400, value 1.5; its rows, rounded to five decimals, are the CSV's; finding 1 |
| `data-raw/overlap_smoothing.R` read whole | `set.seed()` once, before the loop over sizes; 1,000 surveys a pair and size, each estimated at the four values; the worst pair is taken over `in_range` rows alone |
| `recovery_designs_overlap()` against `recovery_in_rule_overlap()`, and overlap's rows of `research/recovery.csv` | the four standard designs inside the rule; `sharp_peaks` outside it on two parts (overlap, concentration); `hundred` and `two_hundred` truth 0.79411; 2,000 surveys a design from another seed |
| both books' whole text by page (`pdftotext -layout`; printed page the PDF's less 16 and 10), line-end hyphens joined, searched for each family the limit names and five more | below, under "The limit's searches" |
| BDA3 pp. 397, 502, 505, 506 and 508 and Rethinking p. 114 read whole; Rethinking pp. 71, 174, 191, 203, 378, 435 and 441 and BDA3 pp. 93, 100, 379, 548 and 571 at their passages | below; findings 2 |
| `constants_anchored.R` on the settings file at four commits | 22 not cited at `b4050e3`, 19 at `22b0168`, 0 at `8aa9257` and `fed9570`; 9 constants and 29 lines each time |
| overlap's anchors counted at `22b0168` and `8aa9257` | 19 added, on six rows: 2, 12, 1, 1, 1 and 2. The settings file is the same at `8aa9257` and `fed9570` |
| issues #180, #182 and #183 read | finding 2; #182 holds |
| the lines round 3's fixes added, searched for private text | none found of these kinds: home paths, absolute paths of a machine, host names, addresses and ports, credential words, mail addresses, words for a course or a client. Bare names of private repositories were not checked: this reviewer does not hold the list. The three issue bodies read: none of those kinds |

Not done: the package's test suite and its logged runs; the paper the estimator is from; the
earlier issue's archived plan; issues #179 and #181.

## The mechanism

It is the same mechanism, in four of the five findings: a sentence checked against another
account of the fact, and a fact with several copies fixed where that account points. Every
place it reaches in round 3's fixes:

| place | the account it was written from | here |
|---|---|---|
| the section's sentence on the designs (`research/bayesian_alignment_overlap.md:104-107`) | round 3's finding, which said the old sentence "is true of the 25 pairs in range, at every size"; the fix then changed "among them" to "two of the four", which is true at one size | finding 1 |
| the row `tuned_on_patterns` and #180's first bullet | the same finding, and each was given "at 400 detections" | hold |
| the writer's holds for the two copies of 45, 25 and "two of the four" | the script's own filter, rows at 400 detections | finding 1 |
| #183's bullets | round 3's reader's list of what each search found | finding 2 |
| #183's lead, on what the research file says | not read against the limit the same fix wrote | finding 2 |
| the research file's own list of the issues the read filed | not revisited: the fix filed an issue and recorded it in the planning files | finding 3 |
| the head's "seven of its entries" | the number of bullets in round 3's finding 5 | finding 4 |
| the entry of the row `smoothing_rule` | the phrase the script gives every computed number | finding 5 |
| the rows `smoothing_rule` and the limit's two sentences; #182's title and lead; `said()`; units 149, 168 and 171 (150, 169 and 172 before); the page credits; the section on what the fixes wrote outside the five files | — | hold, below |

Finding 5's first part is not the mechanism: it is a typed number that stood before round 3.

## Findings

1. **[severity: fragile]** `research/bayesian_alignment_overlap.md:104-107`, and
   `planning/active/enumeration/enumeration_write.py:188-189`, `:229-230` and `:302` — inside
   round 3's fix (the sentence is one of the five units of item 1; `said()` and this entry were
   rebuilt at round 3). "of those 25, two of the four are the pair furthest from its truth at
   the chosen value and the pair furthest at the next value down." The run has three sizes and
   the sentence names none. Of the 25 pairs in range, from the CSV and the same from the
   bundle's unrounded values:

   | detections | furthest at 1.25 | furthest at 1.5 |
   |---|---|---|
   | 100 | `dusk_even` with `dusk_wide` (0.0365) | `dusk_even` with `dusk_wide` (0.0423) |
   | 200 | `dusk_even` with `dusk_wide` (0.0229) | `dusk_even` with `dusk_wide` (0.0270) |
   | 400 | `night_2` with `dusk_uneven` (0.0155) | `dusk_even` with `dusk_wide` (0.0131) |

   At 100 and 200 detections the two are one pair, so one of the four designs, not two. The
   sentence is true at 400, the size the rule's floor left it to choose at, and the row
   `tuned_on_patterns` and #180's first bullet both say "at 400 detections". How it came
   about: round 3's reader wrote that the sentence then standing ("among them the pair
   furthest ... and the pair furthest ...") was true of the 25 at every size, which it was,
   since both are designs at every size; the fix made it a count, and the count holds at one
   size. The list does not see it: the phrase it holds for this copy has no size in it, the
   two pairs are computed on the rows at 400 detections and held to be two there, and the
   unit's entry says "at 400 detections" of a sentence that does not.
   - What the rebuilt `said()` holds is each copy of a number, and not what the number is of.
     Three changes in the clone left the writer writing its 171 units: this sentence's "at the
     chosen value and ... at the next value down" made "at every value and ... at every size";
     the row `tuned_on_patterns`' "at 1.25 and the pair furthest at 1.5" made "at 1 and ... at
     2"; the row `smoothing_constant`'s "2.79 at the one chosen, at 400 detections" made "at
     100 detections". The head's sentence on the holds is true as written (it speaks of the
     number); the entries' "held to these words" reaches no further than the phrase.
   - The same shape in sentences round 3 did not rewrite (changed at rounds 1 and 2, "the
     spread and what the rule read", and read by rounds 2 and 3): "the spread was 2.77 points
     of overlap at the paper's value and 2.79 at the one chosen" (`:102-103`) and "grew by
     0.02 of a point" (`:38-39`) are of 400 detections and name no size; the limit that says
     how the spread is computed (`:232-233`) names none either. The spread is 5.35 and 5.37
     points at 100 detections and 3.88 and 3.90 at 200; its growth is 0.013, 0.022 and 0.018
     of a point at the three sizes. Only the row `smoothing_constant` has "at 400 detections".
     The phrases the writer now holds 2.77 and 2.79 to are these, and the script computes
     both at 400.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

2. **[severity: fragile]** issue #183 (filed at round 3), and #180's title — three things, the
   first two inside round 3's work:
   - #183's lead: "**If we never do:** `research/bayesian_alignment_overlap.md` gives the
     searches it made and what they found, and says nothing of whether either book treats a
     time as circular." The file's limit, as round 3's fixes wrote it, says the searches found
     in BDA3 "a model of counts whose covariance wraps the date round the week
     (BDA3 ch. 21, p. 505) and round the year (BDA3 ch. 21, p. 506)", and the row `kernel_rule`
     calls it "BDA3's own pattern over a cycle". That is the file saying of one book that it
     treats a time as circular. The issue and the limit were written in one fix, and the
     issue's sentence about the file is not true of the limit.
   - #183's list is "What the searches found, by the word family that found it", over "the
     whole text of both books", and unlike #182 it does not say the list is not whole. Made
     again here, two families find pages of Rethinking the list leaves out. `periodic`:
     Rethinking pp. 71 and 191, each of a Fourier series as a way to approximate "a periodic
     function (like an orbit)" in sines and cosines (pp. 554 and 575 are the periodic table),
     where the bullet for a periodic pattern has BDA3 alone and p. 71 stands under another
     family for another phrase. A day of the year: Rethinking p. 378 (counts of manuscripts,
     "one count for each day of the year", which round 2's and round 3's files both name) and
     p. 203 (a forecast "on each day of the year"), where the bullet has pp. 114 to 122. None
     treats a time as wrapping, and none contradicts a sentence of the issue or of the file;
     the list is short of them. It was written from round 3's reader's account of each search,
     which has BDA3 alone for `periodic`. Each sentence the issue does make of a page holds:
     BDA3 p. 502 ("smoothness, nonstationarity, periodicity"), p. 505, p. 506, p. 508 (the
     day-of-year effect "using a periodic covariance function"), p. 397 (the hour as a factor
     of a five-way analysis of variance); Rethinking p. 71, pp. 114 to 122 ("a thousand years
     of blossom dates", 86 to 124, the spline's outcome), p. 174, pp. 435 and 441.
   - #180's title, not changed at round 3 and standing since the issue was filed: "Activity
     overlap is measured only on the patterns its smoothing was chosen on". Of the nine
     designs in `research/recovery.csv`, eight are pairs of the ten patterns; `sharp_peaks`
     holds a pattern of concentration 30 the run did not, as the body's first bullet and the
     row `tuned_on_patterns` both say. Round 3's fix went to the bullet. The bullet as edited
     holds in every clause: 45 run, 25 chosen on, the four designs among the 25, the two
     furthest of the 25 at 400 detections, another seed and 2,000 a design, `sharp_peaks`
     outside the rule on two parts.
   - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** `research/bayesian_alignment_overlap.md:3-7` and `:237-244` —
   inside round 3's fix. The file's header lists the issues of the read by what each is
   (#179 the row, #180 and #181 the questions, #182 the pattern file's sentence, #83), and
   round 3's fixes filed a fifth, #183, to keep the passages of the sentence they cut. No
   tracked file outside `planning/` names it: not the header, not the limit that now stands
   where the sentence stood, not `research/README.md`. #183 points at the file and the file
   does not point back, so once the planning files are archived the only record that the cut
   sentence's passages exist is the issue itself. The list's entry for the header counts the
   issues named as #179 to #182. (The file is 4 words under the line another tool holds,
   which is accepted; the pointer costs one.)
   - **Rule:** code-check.md "Documentation Staleness"

4. **[severity: fragile]** `planning/active/enumeration/head.md:27` (and the same line of
   `planning/active/review-enumeration.md`; the read's findings have "Seven entries of the
   list") — inside round 3's fix. "seven of its entries credited a reader, or typed a number,
   wrongly". Seven is the number of bullets in round 3's finding 5. Those bullets are: one
   entry (unit 172); a comment in `sentences_list.py`; the last column of 12 units and a
   summary line; the page credits of ten units; one entry (unit 169); one entry (unit 150);
   and a sentence of the head. By entries that is thirteen, with twelve last columns, a
   comment and a sentence of the head beside them. The fixes themselves reach all of it (each
   checked below); the count is the finding's layout, written as a count of the list's
   entries.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** `planning/active/enumeration/enumeration_write.py:328` and `:413`
   (with `:240`, the words "computed here from the CSV and held to these words") — an entry
   that carries those words and names something the script does not compute:
   - `:328`, the entry of "Between them, near the top of the range" (not changed at round 3;
     it stood at `8aa9257`): "`hundred` and `two_hundred`, truth 0.794 where the range ends at
     0.8". The script reads one truth, `identical`'s; 0.794 is typed, and nothing holds it. It
     is right: 0.79411 in both rows of `research/recovery.csv`. The two numbers of the
     sentence itself, 0.043 and 0.024, are computed and held at both copies.
   - `:413`, the entry of the row `smoothing_rule`, written at round 3: "1,000 surveys and one
     seed are the two lines of the run's facts this row cites (computed here from the CSV and
     held to these words ...)". The 1,000 is read from `R/recovery-overlap.R`, not from a CSV,
     and held. The seed is read from nothing: the script's pattern takes `reps` and `range`
     from the run's facts and never the `seed` line or the run's script, and "one seed" is
     held as two words of a phrase. The sentence beside it, that `set.seed()` is called once
     in the run's script, is true (read here: once, before the loop over sizes).
   - Every other number an entry calls computed was walked to its `hold()` and its `said()`:
     0.933, 0.0035, 0.043, 0.024, 0.018, 0.9145, 0.908, 0.930, 1.2, 0.8865, 0.8885, 1.9, 1.6,
     0.934, 0.9155, 45, 25, 0.4 to 0.8, 1,000 (two tokens), 2.77, 2.79, 0.02 of a point, 0.58,
     and 0.59 (from the bundle, by a call to R, where the head says "from the CSV"). Each is
     computed, and each copy stops the writer when changed.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The five units, as read

| unit | how it was checked | result |
|---|---|---|
| 54, the section's sentence on the designs | the CSV, the bundle, the designs' code | "four of the run's 45 pairs", "each among the 25 with a true overlap in the run's range" and "on which alone the rule chose" hold: the run's script takes the worst pair over `in_range` rows only, and the rule reads that table. "two of the four are ..." holds at 400 detections: **finding 1** |
| 106, row `smoothing_rule` | the run's facts, the run's script, the bundle | holds: 1,000 surveys a pair and size, one seed, four values; its two anchors `reps = 1000L,` and `seed = 20261122L` now sit on a row that says something of each |
| 107, row `tuned_on_patterns` | the same | holds in every clause, with its size; its anchor `range = c(0.4, 0.8),` now sits on a row that gives the range; "Only `sharp_peaks` holds a pattern the run did not" holds of the nine designs |
| 141, the families searched | each of the eight searched again | the searches reproduce (below) |
| 142, what the searches found | BDA3 pp. 505 and 506 and Rethinking p. 114 read whole | holds. P. 505: the weekly pattern is "a product of periodic and squared exponential covariance function", in sin²(π(t − t′)/7), so two dates are compared by how far apart they are round the week (the page has no "mod"; "wraps" is the limit's word for the periodic factor). P. 506: the yearly one, "where s = s(t) = t mod 365.25". The data are "the number of daily births", normalised. P. 114: "the historical record of first day of blossom ... ranges from 86 (late March) to 124 (early May)". The sentence lists two things the searches found and does not say "only"; what else they found is under finding 2 |

Other copies of what these five state: In brief's "the standard designs that then meet the bar
are pairs of the patterns it was set on"; the section's "with the patterns, the sizes and the
four values it would try"; `standard_rule`'s "the largest number that run held"; the limit's
"its 1,000 surveys"; `kernel_rule`'s births sentence; `research/README.md`'s row for the two
CSVs ("45 pairs of patterns"). Each agrees. The pattern file, `research/lessons.md` and
`CLAUDE.md` state none of them.

## The limit's searches

Hits by printed page, the whole text of each book, case ignored:

| family | Rethinking | BDA3 |
|---|---|---|
| a von Mises distribution | none | none |
| circular, directional | 264 (an archipelago), 174 (a graph) | 256 (reasoning) |
| a time of day | 435, 441 (morning or afternoon, an indicator) | 397 (the hour, a factor) |
| a wrapped distribution (`wrap`, `wraps`, `wrapped`, `wrapping`) | none | none |
| an activity pattern | none | none |
| periodic | 71, 191 (a periodic function, of orbits); 554, 575 (the periodic table) | 502, 505 to 509; 279, 281, 300 (aperiodic, periodically) |
| a day of the year (with `doy`) | 114, 115, 117, 119, 120, 122; 203; 378 | 506 to 510, 517 |
| modulo (`mod`, `modulo`) | none | 506; 658 (a word broken at a line end in the index) |
| parametric bootstrap | none | none |
| bootstrap | 478 | 93, 96, 100, 379, 548, 571; 617, 635 (references); 655 (index) |
| also tried: circadian, diurnal, nocturnal; a clock; a Fourier series, a sine, a cosine | Fourier, sine and cosine: 71, 191, with 561 (a note) and 590 (the index); a clock: 273 (a sampler's) | none |

"Neither has the words parametric bootstrap, and Rethinking has the word bootstrap once, as a
figure of speech" holds (p. 478, "helps bootstrap your understanding").

## The issues

- **#182**: holds. Six pages of BDA3 in its list (93, 96, 100, 379, 548, 571), five besides
  p. 96, under a title that ends "five more have it" and a lead that says "short of five more
  pages"; each bullet read against its page, and each chapter is the page's (4, 4, 4, 14, 23,
  23). The word is also on three pages of the references and index, which the body does not
  count and need not.
- **#180's first bullet**: holds (finding 2, last part, is of its title).
- **#183**: finding 2. Its account of the row `kernel_rule` holds: the row sets the kernel
  estimate against the mixture models of BDA3 p. 535 and gives the births model one sentence.

## The list as it now stands

- **`said()`**: finding 1's first sub-bullet says what it does not reach; for the numbers
  themselves it does what the head says. Changed in the clone, each of 22 copies or words
  stops the writer and the message names the phrase.
- **Unit 149** (150 before): "shown red on the settings file of round 1's fixes (`22b0168`),
  where 19 were not" holds (19 there, 22 at `b4050e3`); what it says round 3's reader did is
  in that reader's file.
- **Unit 168** (169 before): 0.16, 0.18 and 0.52 to two decimals are what rounds 1, 2 and 3
  each measured (0.158, 0.176 and 0.516).
- **Unit 171** (172 before): four arms of five turned a case, and the fifth none, as round 2's
  file has it.
- **The page credits**: a unit written after round 1b's read now says the page was read
  "against the sentence that stood then". The five units of stage 4 carry it where they cite a
  page of Phase 2.
- **The head**: "two more pages are exercises that use the classical one" holds (BDA3 pp. 100
  and 379); the paragraph on round 3 holds but for finding 4; "Round 3's reader read the list
  at its first commit" holds (`8aa9257`).
- **The section on what the fixes wrote outside the five files**: holds against the round
  files and the commits: the header's sentence as round 3's reader found it; 19 anchors on six
  rows, 2, 12, 1, 1, 1 and 2, with no anchor and no file of the check changed in round 3's
  fixes (the settings file is the same at both commits); the three rows now say something of
  their three lines; #182's title and lead; #183's sentence on BDA3 p. 508, read here on the
  page.
- **The counts block**: 33, 11 and 22; 6 and 58; 25 pages; 58 rows; 133, 24, 9 and 5.

## Read and found sound

- The rows `smoothing_rule` and `tuned_on_patterns`, and the limit's two sentences, as
  written.
- #182 whole, and #180's first bullet.
- The check on the four models and the runner's 125 of 125, at `fed9570`.
- The rebuilt `said()`, for every number an entry calls computed but the one finding 5 names.
- The corrected entries, the head's corrected sentences and the new section, but for the
  count in finding 4.
