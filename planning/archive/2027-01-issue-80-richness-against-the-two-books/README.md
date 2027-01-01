# Issue #80: richness and sample coverage read against the two books

## Outcome

The fifth model's read against *Statistical Rethinking* and *Bayesian Data Analysis*:
`research/bayesian_alignment_richness.md`, 36 choices of `pk_fit_richness()` and
`pk_sim_richness()`, each tied to the line that makes it, with a verdict and, where the verdict
is about the books, a printed page. Twelve are the pattern's choices made again in this
estimate's own code and 24 are its own; 15 are aligned, 9 differ, 3 differ by design, 8 have no
bearing and 1 should change (#187). The check and its planted defects cover five models. The
pattern file gained two rows for what richness put into code every model shares. No file under
`R/`, `tests/` or `vignettes/` changed. What was learned is mostly about reading: the first
read's "outside both books" for counting species never seen was the reach of its search, and a
search of both books by page found the exercise; and a sentence about what an estimate or a
wrapped package does has to be written from what defines it (the package's source, a test's own
assertion), which is what four rounds of review kept finding. The lessons are in #185's body
(8 to 20), since `research/lessons.md` is over its line and was not edited here.

## Measurement

What the read measured, and what changed because of it. Every number is a cell of the files the
research file names, or a run recorded in `findings.md`.

- **The check.** `Rscript data-raw/bayesian_alignment_check.R` passes on each of the five models.
  Richness: 36 rows (12 under the pattern's names, 24 its own), 5 quotes, 77 page citations over
  34 pages, 21 numbers to three or more decimals, 17 settings each owned by a row. The pattern
  file went from 58 rows to 60 and from 124 citations to 125.
- **The planted defects.** 134 runs, 127 defects, each failing as expected; 68 of the check's 70
  failures seen red (131, 125 and 68 of 70 before the branch). The counts were written before the
  run and were the run's.
- **The number pool.** Richness's pool covers 0.19 of the three-decimal values between 0 and 1 with
  the recovery CSVs alone and 0.28 with the range run's two files, each of which holds a number
  of the file that no other cell does (four in `recovery_range.csv`, one in
  `recovery_range_theirs.csv`), shown red with the file taken out. Two numbers from a bundle are in
  no pool and are named in the entry; two more of the same bundle are in the pool by another cell's
  chance, which the closing list holds and the check cannot.
- **The constants.** 24 lines hold a value in the 5 constants the estimate's files set at their
  top level; 23 are a line a row cites and one, a whole line of its file five times, is excused by
  name. Shown red with an anchor removed (2 not cited, exit 1).
- **Length.** The research file's first whole draft ran 3,577 prose words against the research
  check's 3,000; it is at or under the line since, through four rounds of fixes.
- **Measured for a sentence of the read**, each in `findings.md`: the three forms of the estimate
  at three levels; 16 of 4,000 small surveys with no interval, from a recorded seed, none with a
  species detected in exactly one unit; a fit leaves the random seed as it was; in each of the
  range run's 32 cells every interval that missed the truth ended below it; the fits the second
  check flags inside the standard range average 5.9, 1.7 and 1.3 species above the truth of 30
  where the rest average 0.9, 0.5 and 0.02; the floor of 600 units is 3.5 Monte Carlo errors
  inside the bar on the mean, and 400 units 0.46 of an error short of two to spare; the papers'
  log-normal form puts the lower end above the species observed in 2,716 of 2,716 random small
  surveys where the estimate adds a species, 329 of them in its second form, each iNEXT's own to
  3 decimals; a survey of 30 species each detected in two of 200 units and five in twenty gives an
  interval of 35 to 43.5 where no species is added.
- **The review.** Four rounds by five readers, 38 findings (10 and 3, 4, 12, 9), none a bug in
  code: each a sentence, an entry or a guard that said more than its source. Round 2 found two
  defects inside round 1's fixes, so the loop ended on a list of the 191 units the branch wrote
  and not on a clean round.

### What changed because of it

- **A verdict of the first read was overturned.** #18 said counting species never seen is outside
  both books. A search of both books' text by page found BDA3's exercise on it (ch. 13, pp.
  349-350). The row is `differs`, and `research/references.md` and the pattern file say where.
- **Two rows were added to the pattern file**, for choices richness put into code every model
  shares and no row held: the bar for an estimate reported with no interval, and the version
  asked of a wrapped package. Two of its rows said something a richness fit made untrue and each
  gained a sentence.
- **One row should change** (#187: the help states two of the three things the estimate takes as
  given), and two questions were filed (#188, #189). The review added to #187 two sentences of
  the same help on iNEXT's interval that hold of some surveys and not of all, with their copies.

### Wrong turns

- The parked plan said a first rule was "replaced before any fit", from `research/recovery.md`'s
  prose. #14's archived plan shows it was replaced after a prototype's fits.
- The plan put an anchor in a second file on one row; a row of the check has one file. The lines
  went to the pattern's row for that file.
- Of four passages the plan named to test its searches, none of its word families found one; a
  family was added.
- The first whole draft was 577 words over its line, and the cuts made to fit it dropped two
  measured facts a reviewer then found missing from where a note said they were.
- Round 1's fixes kept a number and a clause under new words, and round 2 found both short again.
  Each was cut at its second finding; a third clause went the same way at round 4.
- The closing list first pinned numbers to their producers and said "held" of the words beside
  them. Round 3 changed a count in words, a quantifier, a row's verdict and a sentence's first
  letter, and each passed. The scripts were rebuilt: phrases held to what is computed, a row read
  by its whole line, a page credited only to a recorded read, the sorting of the pattern's rows
  typed where the script counts it, the base named.
- Rows said the tests write the first form's variance and both forms of coverage out "from the
  papers", from the tests' header comment. The tests' code has the variance and one form of
  coverage as iNEXT arranges them.

## Evidence

- `review-round1.md`, `review-round1b.md`, `review-round2.md`, `review-round3.md`, `review-round4.md`: the readers'
  findings, each with the command, cell, page or archive line that shows it.
- `review-enumeration.md`: every unit the branch wrote, with what it rests on; made by
  `enumeration/sentences_list.py` and `enumeration/enumeration_write.py`, with
  `enumeration/enumeration_facts.R` for what is run again.
- `data-raw/logs/bayesian_alignment/20270101_i80_*`: the full check and the planted defects, each
  from a tree as committed.

## Owed

- The next backlog sweep places the issues this read files
- If move 25 has not merged: its plan reads this read's verdict on a rule written before
  its results beside #56's, as the backlog has it

Closed by: the pull request for branch 80-read-richness-and-sample-coverage-agains
