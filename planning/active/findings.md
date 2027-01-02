# Findings — Backlog move 33: the alignment read's passages, and a row for a model's constants (#198)

## Issue context

**If we do it:** two rows of the read of peek's models against *Statistical Rethinking* and *Bayesian Data Analysis* (BDA3) rest on every page found, and a constant a model sets in its own file cannot change without a row that says what it is. **If we never do:** one row stays short of five pages, and 15 lines of the constants in three models' files are cited by no row.

Move 33 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 33.

**Waits on:** move 29, ticked in `planning/backlog.md` first.

## Batch 39: The alignment read's passages, and a row for a model's constants

**Why here:** all three edit the alignment files or their check, and one run of the check and its planted defects serves them

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/bayesian_alignment_removal.md`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment_richness.md`, `research/references.md`, `research/references.csv`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `data-raw/bayesian_alignment_mutate.py`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`

#182: the pattern file's row `gof_refit` says BDA3 names the bootstrap on one page, and #182 lists five more. #183: what
the two books have on a time that wraps round a cycle, read whole (BDA3 pp. 502 to 510) against overlap's row
`kernel_rule`. Each passage is read on its printed page before a sentence is written from it, so the work runs on a
machine that has the two PDFs, and a page or a quote added changes the counts the check pins for that file. The overlap
file is at the research check's line of 3,000 words, so a sentence added there is paid for by one cut. #186: the check
asks for no row for a constant a model's own file sets at its top level. Counted on 2026-12-31 by #186's script, which
counts the line that opens a constant too, the value lines no row cites are 1 of 2 in occupancy, 12 of 15 in multi-scale
occupancy, 2 of 3 in removal and none of 29 in overlap. #80's read leaves 1 of richness's 24, a `list(` that opens a
call. Of the 15 uncited across the three models 8 hold a number, most
of them in the four constants behind the rules that chose multi-scale's floors and range. Anchors alone cannot cover
them: an anchor must be a whole line that is in its file once, and `margin = 2` is twice in `R/recovery-multiscale.R`, so the
walk holds a repeated line by its constant's name. The script reads a model's own three files. Of the files every model
shares, `R/recovery.R` sets six more at its top level and `R/utils.R` one, some of which have a row, and the plan says whether the walk
reads those. Where it joins the check, the check's header and the limits of the overlap and richness files, which say such a
constant asks for no row, are corrected. `research/README.md` counts each file's rows, `CLAUDE.md` says what the check
asks, and `research/references.md`, with the rows of `research/references.csv` anchored in it, counts the verdicts
outside the books, if that of `gof_refit` changes. #80 writes richness's file and its entry in the check, which is why this waits on
move 29. Nothing under `R/` changes, so no logged run. Once the walk is in, a constant that a later design adds needs a row.

**Gate:** for #186, the walk joins the check for every model (suggested), so that a constant added or changed fails until a
row says what it is, or the check stays as it is, at no cost, with the limit in its header. If it joins: whether a line
that only opens a constant or a call needs a row, or only the lines that hold a value (suggested). The verdict of a row read again goes to
the owner only if it changes.

**Done when:** the check passes on all five models, each new failure it can report is seen red by a planted defect, a line
excused from the walk is named with its reason, and each page #182 lists has been read, and BDA3 pp. 502 to 510.

Members: #182, #183, #186.

| issue | title |
|---|---|
| #182 | The alignment read's row gof_refit says BDA3 names the bootstrap on one page; five more have it |
| #183 | Overlap's read: what the two books have on a time that wraps round a cycle |
| #186 | The alignment check asks no row for a constant a model's file sets at its top level |

## Exploration, 2027-01-01, at `cb34b47`

What the plan's "What exploration found" rests on. Each was a read-only run from the package
root; nothing in the tree was changed.

### The constants

The script in #80's archive (`planning/archive/2027-01-issue-80-richness-against-the-two-books/enumeration/constants_anchored.R`)
reads one model. A copy made to read each of the five entries, and the files every model
shares against the anchors of all five, printed:

```
occupancy : 2 constants; 2 value lines; 1 uncited
   R/recovery-occupancy.R:242 [recovery_gof_sim_occupancy]  recovery_gof_sim_occupancy <- recovery_gof_simulate
multiscale : 6 constants; 15 value lines; 12 uncited; 7 uncited with a digit; 2 uncited and repeated in file
   R/recovery-multiscale.R:23  [recovery_rule_multiscale]      recovery_rule_multiscale <- c(
   R/recovery-multiscale.R:49  [recovery_floor_multiscale]     recovery_floor_multiscale <- list(
   R/recovery-multiscale.R:50  [recovery_floor_multiscale]     detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), samples = 3, margin = 2,
   R/recovery-multiscale.R:51  [recovery_floor_multiscale]     fallback = 0.96, context = 2
   R/recovery-multiscale.R:90  [recovery_form_multiscale]      recovery_form_multiscale <- list(
   R/recovery-multiscale.R:91  [recovery_form_multiscale]      samples = 3, share = 0.5, detection = c(0.93, 0.96), sites = c(35, 40, 60), rest = c(2, 1), p = c(0.6, 0.9),
   R/recovery-multiscale.R:92  [recovery_form_multiscale]      margin = 2            (a whole line of the file twice)
   R/recovery-multiscale.R:144 [recovery_psi_range_multiscale] recovery_psi_range_multiscale <- list(
   R/recovery-multiscale.R:145 [recovery_psi_range_multiscale] psi = c(0.3, 0.4, 0.5, 0.6, 0.7), centre = 0.5, samples = c(3, 5), sites = c(35, 40, 60), detection = 0.93,
   R/recovery-multiscale.R:146 [recovery_psi_range_multiscale] margin = 2            (a whole line of the file twice)
   R/recovery-multiscale.R:187 [recovery_psi_floor_multiscale] recovery_psi_floor_multiscale <- list(
   R/recovery-multiscale.R:188 [recovery_psi_floor_multiscale] psi = c(0.6, 0.7), detection = c(0.93, 0.96, 0.98), samples = c(3, 5), sites = c(35, 40, 60), margin = 2
removal : 2 constants; 3 value lines; 2 uncited; 1 uncited with a digit
   R/recovery-removal.R:164 [recovery_gof_rule_removal] recovery_gof_rule_removal <- list(
   R/recovery-removal.R:165 [recovery_gof_rule_removal] candidates = c("chisq_sites", "mean_pass"), level = 0.05, margin = 2, prefer = "chisq_sites"
overlap : 9 constants; 29 value lines; 0 uncited
richness : 5 constants; 24 value lines; 1 uncited
   R/recovery-richness.R:20 [recovery_spread_richness]  list(                 (a whole line of the file five times)
```

"Value lines" there is #186's count, which takes in a line that only opens a constant or a
call. The totals are the issue's: 1 of 2, 12 of 15, 2 of 3, none of 29, 1 of 24, and 8 of the
15 uncited in the three models hold a number.

The files under `R/` that are no model's own three set 25 constants at top level. Those in a
file a model lists as its source: in `R/recovery.R`, `recovery_bar`, `recovery_bar_count`,
`recovery_no_gof` and `recovery_scales` (one line each, each an anchor of a row already),
`recovery_sources` (lines 273 to 297) and `recovery_sources_none` (300 to 302); in `R/utils.R`,
`interval_cols` (line 20). `R/fit-object.R` and the four `R/pk_diag_*.R` files set none. The
rest are the readers' (`R/records-*.R`) and `pk_families`, in files no model lists.

Every top-level expression of every file under `R/` was listed by a ten-line parse: each is
`name <- value` but a `NULL` in `R/fit-object.R`, and `"_PACKAGE"` and a `NULL` in
`R/peek-package.R`.

### The word counts

The research files' word count check, on the tree: multi-scale 2,759, overlap 3,000, removal
3,221 (flagged), richness 3,000, the pattern file 4,921 (flagged). It counts words on lines
outside fences that do not open with `|`.

### The pages

`pdftotext -layout -f <page + offset> -l <the same>` on the two PDFs the check names, offset 10
for BDA3 and 16 for Rethinking, counting lines with "bootstrap": BDA3 p. 93 one, p. 96 two,
p. 100 one, p. 379 two, p. 548 four, p. 571 one; Rethinking p. 478 one. Over BDA3's whole text
split on form feeds, the pages with the word are 93, 96, 100, 379, 548, 571, 617, 635 and 655
as printed numbers by the offset. The running heads of pp. 502, 506, 508 and 510 read
"21. GAUSSIAN PROCESS MODELS", and p. 505's "21.2. EXAMPLE: BIRTHDAYS AND BIRTHDATES". No page
was read for its meaning here: that is Phase 3's.

### The two open pull requests

Read on 2027-01-01 from their diffs. Move 25's (#177) changes `research/bayesian_alignment.md`,
`_multiscale.md` and `_overlap.md`, `data-raw/bayesian_alignment_check.R` (the pattern's
`n_quotes` and `n_pages` and multi-scale's `n_pages`), `research/README.md`,
`research/references.md` and its CSV, and two files under `R/`; its review kept `gof_refit`
among the pattern's rows outside the books, and it reads a rule written before its results
against Rethinking p. 555. #65's changes `R/recovery-multiscale.R`, `R/recovery.R`, `CLAUDE.md`,
`research/README.md` and four of the alignment files. GitHub showed the first as conflicting
with the default branch that day.

### The check and its runner, as read

- An anchor must be a whole line of its file, there once (`bayesian_alignment_check-model.R`,
  the loop over `choices`); a row of the check has one file.
- The body already tells a model's own files from the pattern's (`own_files`, for the
  tripwires of a model beside the pattern); `r_files` is a model's files under `R/`.
- The runner sets an entry's settings between its two marker lines, plants code in a detached
  worktree of HEAD, and at its end holds every `bad()` call of both files to a case; with
  `expect=` every FAIL line of a case must hold the text, so a case that gains a second true
  failure from the walk needs that text in its `expect`. Two cases are likely to: the model the
  package's list of sources does not name, and code that will not load.
- The runner took 4 minutes 18 seconds for 125 defects on move 25's branch, by that branch's record.

## Probes made for the Plan review, 2027-01-01

- **The rule for a line, by token.** `enumeration/constants_count.R` reads each line of a constant
  by the tokens of `getParseData()`. It printed, for lines that hold a value and lines that only
  open: occupancy 2 and 0, multi-scale 10 and 5, removal 2 and 1, overlap 25 and 4, richness 19
  and 5, which sum to #186's 2, 15, 3, 29 and 24; and for the files every model shares, against
  the pattern's anchors, 7 constants, 22 lines that hold a value (18 cited by no row) and 7 that
  open (none cited).
- **The prose word count** is reproduced by
  `awk '/^```/{fence=!fence; next} !fence && $0 !~ /^\|/ {n+=NF} END{print n}' <file>`: 4,921,
  2,759, 3,221, 3,000 and 3,000 for the pattern's, multi-scale's, removal's, overlap's and
  richness's files.
- **Three cases of the planted-defects runner plant a top-level constant** (read at its lines 442
  to 452 and 491 to 497): an export built from text appended to `R/pk_diag_sample.R`, a second
  `recovery_rule_occupancy` appended to `R/recovery-occupancy.R`, and that rule renamed.
- **The runner writes no log.** It prints, and its first lines say whether the tree is as
  committed; nothing in it opens a file under `data-raw/logs/`.
- **`interval_cols` is read by a fit:** `R/utils.R` line 25 and `R/fit-object.R` line 85 empty
  those columns. The pattern's row `interval_missing` is on `R/utils.R`.
- **BDA3's chapter 21 after p. 510:** the running heads of pp. 513 and 515 read "21.5. DENSITY
  ESTIMATION AND REGRESSION", and p. 514 has the word kernel. Not read for meaning.
- **The owner's answer on a rule written before its results** is recorded by move 25's pull
  request in the overlap file's limits ("2027-01-01: the same").

## Phase 1, 2027-01-02

- **The owner's second answer** is the last subsection of #198's body, "Answered at the plan gate,
  2027-01-02": only the lines that hold a value. It is decision 13 of the plan.
- **The members re-check** for batch 39 printed `FREE` for #182, #183 and #186.
- **What moved on the default branch since the park:** `CLAUDE.md` alone, and only below the marker
  (the synced conventions), which no phase edits. The plan stands.
- **The counting script** (`enumeration/constants_count.R`) printed the plan's table again at
  `ae50610`: 2 and 0, 10 and 5, 2 and 1, 25 and 4, 19 and 5 lines that hold a value and that only
  open; cited by no row 1, 7, 1, 0, 0 and 0, 5, 1, 0, 1; the shared files 22 (18) and 7 (7).
- **The baseline, at `ae50610`, the tree as committed:** each of the five models PASS, one model a
  call. The planted defects: 134 runs, 127 defects, each as expected; 68 of the check's 70 failures
  seen red, the other two the ones `UNREACHED` names. The first baseline run overlapped the first
  edit of the check's body in this tree, so it was made again in a detached worktree of `ae50610`,
  and that run is the one recorded.
- **Two open pull requests, not one issue number each.** The plan calls move 25's pull request
  "#177"; #177 is its issue, and the pull request is #202. #65's is #192. Both were open on
  2027-01-02, so the owner's answer on a rule written before its results is read on #202 and #83.
- **The walk, as built, differs from the counting script in two ways, and the script was brought in
  step:** a comment is left out before a line is read, so a trailing comment on an opening line does
  not make it hold a value; and a token is on each line it spans, so a string over several lines
  holds a value on every one of them. No line in the tree is read differently: the script prints
  the same table after the change.
- **An item of `constants` holds a line that holds a value,** not one that only opens: decision 13
  asks no row of an opening line, so an item for one would hold nothing the walk asks.
- **A failed item does not cascade.** An item of `constants` that fails is not counted as holding a
  line; an item of `constants_excused` with no reason, or for a constant a row cites, fails once and
  its constant is still passed, so one defect gives one failure.
- **What the check fails on with the walk in and no entry changed** (one model a call):
  the pattern's run 19 lines (`R/recovery-occupancy.R:242`; `R/recovery.R` lines 275 to 277, 280
  to 282, 285 to 287, 290 to 292, 295 to 297, 301 and 302; `R/utils.R:20`), multi-scale's 7 (50,
  51, 91, 92, 145, 146, 188), removal's 1 (165), overlap's and richness's none. They are the 9 of
  the plan's table and the shared files' three constants, and no other line.

## Phase 2, 2027-01-02

- **The owner's answer on a rule written before its results** was read on #83 and on the open pull
  request #202 (move 25's), neither merged: such a rule is `aligned`, on Rethinking p. 555, and
  `standard_rule` cites the page. The two new rows say when nothing was written: each points to the
  row that does (`standard_rule`, `gof_sites_statistic`).
- **BDA3 p. 267 was read on its printed page** (section 10.5, "How many simulation draws are
  needed?") for both new rows: "Monte Carlo error, the uncertainty contributed by having only a
  finite number of simulation draws", and a probability estimated "to a standard deviation of"
  the square root of p(1 - p)/S. The second is the formula `recovery_gof_choose_removal()` uses
  for its level line and `data-raw/multiscale_samples.R` for the coverage of an estimate.
- **Each sentence of `rule_grids` against the code:** a cell is inside by `meets` and a margin of
  at least `margin` in all four `*_choose()` functions; the margin is the least of twelve
  distances, each over its own Monte Carlo error (`data-raw/multiscale_samples.R`, `distances`);
  `recovery_meets_bar()` and `recovery_states_meet()` hold no line that reads an error; the
  package's floor is held to the answer on the grid line and the context line is held only to its
  own answer (`tests/testthat/test-recovery-bundle.R`); `recovery_form_cells()` returns nine
  cells, six with two samples at the rest (0.93 and 0.96) and three with one (0.93 only).
- **Each sentence of `gof_sites_rule` against `recovery_gof_choose_removal()`:** eligible on
  `holds` and `holds_two` at `level + margin * sqrt(level * (1 - level) / surveys)`; then
  `p_differs`, then `differs_two`, a candidate within `margin` errors of the best staying in, the
  error that of a difference of two independent shares; then `prefer`; `NA` with none eligible.
- **`interval_cols`** is read on two lines, `no_interval()` (`R/utils.R:25`) and `fit_checked()`
  (`R/fit-object.R:85`); the pattern's row `interval_missing` now says so and anchors its line.
- **The three excuses,** each read against what reads the constant: the bundle's test holds every
  file under `R/` to a place in `recovery_sources`, `recovery_sources_none` or the readers' two
  lists, and a model's digest is taken over its list; `data-raw/recovery_run.R` gets
  `recovery_gof_sim_<model>` by name.
- **Counts after the rows:** the pattern 60 rows and 125 citations, as before; multi-scale 37 rows
  (24 and 13) and 58 citations; removal 37 rows (17 and 20) and 72 citations. Prose words: the
  pattern 4,927 (4,921), multi-scale 2,766 (2,759), removal 3,220 (3,221, its six added words
  paid for by seven cut), overlap and richness 3,000 each.
- **Shown red by hand** in a detached worktree of `59a71bb`: `margin = 2` of
  `recovery_form_multiscale` changed to 3, and multi-scale's run failed with four lines, each the
  walk's (the item holds no line of its constant; the other item's line is now in its file once;
  lines 92 and 146 cited by no row); the line restored, PASS.

## Phase 3, 2027-01-02

Both books were extracted once (`pdftotext -layout`, split on form feeds, the ligatures spelled
out, a printed page the PDF's page less 10 for BDA3 and 16 for Rethinking) and each family below
was searched over the whole text of both, its lines joined across a line-end hyphen. Every hit
was read in its sentence; the pages named as read whole were read whole.

### The families, and what each found

| family | BDA3 | Rethinking |
|---|---|---|
| `bootstrap` (tested on BDA3 p. 96) | 93, 96, 100, 379, 548, 571; 617, 635 and 655 are the references and the index | 478 |
| `jackkni` | 93, 96, 100, 176; 660 is the index | none |
| `parametric bootstrap` | none | none |
| `resampl` | 176 (the jackknife); importance resampling on the rest (266, 270 to 273, 319, 326, 330, 337, 349, 424, 436, 439 to 442, 446, 524, 528, and the references and index) | 11 (an imagined resampling of data) |
| a refit of simulated data (`refit`, `re-fit`, a fit to simulated, replicated or fake data, `fake data`) | 270, 272, 350, 433 (fake data fitted to test a computation); 157 and 176 refit real data | 360, 367, 411 (a model fitted to simulated data); 121, 122, 217, 230, 366 refit real data |
| `von Mises` | none | none |
| `circular`, `directional` | 256 (circular reasoning) | 174 (of a graph), 264 (a ring of islands) |
| a time of day (`time of day`, `hour of day`, `hour`, `clock`) | 397 (the hour as a factor); 81, 136, 137, 220, 240, 477, 570, 571 are an hour as a span | 435, 441 (morning or afternoon, an indicator); 398, 450, 525 are a span |
| `wrapped`, `wraps round`; `activity pattern`, `diel`, `circadian` | none | none |
| night and day (`midnight`, `dawn`, `dusk`, `sunrise`, `sunset`, `nocturnal`, `diurnal`, `night`) | 22 ("overnight", of a computer) | 11, 34, 71, 72, 503, none a time of an event |
| `periodic`, `seasonal` | 502, 505 to 509, 517 (an exercise on the births model); 279, 281, 300 are of a Markov chain; 613 a reference | 71, 191 (a Fourier series); 554, 575 the periodic table |
| a day of the year (`day of the year`, `day of year`, `doy`, `day in year`, `blossom`) | 506 to 510, 517 | 114 to 122 (the blossom record: the first words are not on these pages, `doy` and "Day in year" are); 203, 378 |
| `modulo`, `mod` | 506; 658 is the index | none |
| `density estimat`, `kernel`, `bandwidth` | 513 to 516 and chapters 22 and 23 for the first; `bandwidth` on 535, 562, 564, 569, 570 | `density estimat` 53, 283; `kernel` 482 to 485 (a covariance kernel) |

A family was tested on a page known to hold one of its words. The day-of-the-year family failed
that test at first: Rethinking pp. 114 to 122 have "first day of blossom", `doy` and "Day in
year", and not "day of the year", so those words were added.

### #182, the row `gof_refit`

Read on the printed page for the bootstrap: BDA3 p. 93 (the section's list of concepts, "and the
jackknife and bootstrap", whose "relation to Bayesian methods" it discusses), p. 96 (the paragraph
headed "Nonparametric methods, permutation tests, jackknife, bootstrap", read whole), p. 100
(exercise: intervals "using the jackknife or bootstrap"), p. 379 (exercise: "bootstrapping the
data 100 times"), p. 548 (the limit of a Dirichlet process posterior as its precision goes to 0,
"sometimes known as the Bayesian bootstrap"), p. 571 (chapter 23's bibliographic note: "introduced
by Rubin (1981b)"); Rethinking p. 478 ("helps bootstrap your understanding"). The words
"parametric bootstrap" are in neither text. The row's sentence is written from these, and its
verdict, `outside the books`, stands: no page found teaches a refit of each simulated survey for
a statistic's reference distribution, and the row does not say the books lack one, only that
neither has the name. Decision 8 does not arise.

The copies, each read against the same pages: the pattern file's lines 68, 234 and 479 say the
parametric bootstrap is not taught by, or not in, the two books, which holds as written and was
left; `research/references.md`'s row is of the detection literature and was left; the overlap
file's prose said "Rethinking has no bootstrap" where its limit said the word is there once, and
now says the word is there only as an idiom, and its row `bootstrap` cites the page.

### #183, the row `kernel_rule`

Read whole: BDA3 pp. 502 to 516, chapter 21 to the end of its bibliographic note (the exercises
run on to p. 518, read to p. 517 for the one on the births model). Read on the printed page, each
for the words #183 gives it: Rethinking pp. 71 and 191 (a Fourier series, "periodic functions"),
114 to 122 (the blossom record), 174 ("directional", of a graph), 203 and 378 ("each day of the
year", a forecaster's record and a count of manuscripts), 435 and 441 (morning or afternoon, an
indicator); BDA3 p. 397 (the hour as a factor in an analysis of variance).

What the chapter has that the row did not say: periodicity as something a covariance function
can express (p. 502); a day-of-year effect with a covariance that is periodic alone (p. 508); the
births model's hyperparameters held at the mode of their marginal posterior, "fine in practice"
with a twenty-year record, central composite design integration giving "visually
indistinguishable plots" (p. 506); a density estimated by a logistic Gaussian process (p. 513),
its example with "90% pointwise posterior intervals" and "the marginal posterior mode for the
hyperparameters" (p. 514). The density estimates of section 21.5 are of values on the line
(galaxy speeds, lake acidity) with a squared exponential or Matérn covariance; no page of the
chapter puts a periodic covariance on a density. The row's verdict, `differs`, stands.

**The limit on times on a circle stays as it is.** It lists the families searched and what they
found, and says a search of words cannot rule out what it does not find. Each of its statements
was read again on its page today (BDA3 pp. 505 and 506; Rethinking p. 114: "first day of blossom",
86 to 124), each family it lists was searched again with the result above, and it makes no
statement of what the books lack. What the whole reading of the chapter added is an argument
about the row, and is in the row.

### Counts

The pattern file: 131 page citations (125), Rethinking 17 pages and BDA3 30; prose words 4,942.
The overlap file: 64 citations (58), Rethinking 11 pages and BDA3 19; prose words 2,949, from
3,000: its header and one sentence gained 14 words and five page numbers, and its last limit,
which said a constant asks for no row, became a clause that is true of the check now.

## Phase 4, 2027-01-02

**Expected, written before the run.** The baseline is 134 runs, 127 defects, 70 failures the check
can report (66 `bad()` calls and 4 reasons a quote fails), 68 seen red. The walk added 12 `bad()`
calls, and this phase adds 17 runs, 16 of them defects and one that must stay clean (a constant
added to a shared file, on a run of a model beside the pattern). So: **151 runs, 143 defects, 82
failures the check can report (78 `bad()` calls and 4 reasons), 80 seen red,** the two not seen
the ones `UNREACHED` names already. Five existing cases gain the walk's text: three that plant a
top-level constant, and the two that leave the walk no file to read.

## Phase 5, 2027-01-02

- **The places that say what the check asks,** each reworded for the walk: the check's header (a
  paragraph headed THE CONSTANTS in place of the sentence that said such a constant asks for no
  row; the walk among the guards held to a count; what it still cannot see), the header of the
  body (the four optional settings of an entry), the last limit of the overlap file and of the
  richness file, `research/README.md` (multi-scale 37 choices, 24 and 13; removal 37, 17 and 20;
  the pattern's 60, overlap's 33 and richness's 36 as they were) and `CLAUDE.md` above the marker.
- **The logs' README is not changed:** this branch's two logs take the names the README already
  describes, with no segment for a question.
- **Prose words, as the plan defines them:** the pattern file 4,942 (4,921 at the park),
  multi-scale 2,766 (2,759), removal 3,220 (3,221), overlap 2,949 (3,000), richness 2,969 (3,000).
  The pattern file and removal's were over the line of 3,000 before this branch; removal's is one
  word shorter and the pattern's 21 longer (its header's dates, and six page numbers in its lists).
- **`lintr` on the check's two files,** by file, linter and line, on `origin/main` (`73ab066`) and
  on the branch: one lint on `origin/main` (a line of the header over 120 characters, which this
  branch rewrapped) and none on the branch.

## Phase 6, the merge of the default branch, 2027-01-02

Move 25's pull request (#202) merged into the default branch while Phases 1 to 5 were built
(`e41a57f`, with v0.12.1), so it was merged in (`938737b`). #65's (#192) was still open.

- **Five files conflicted,** the three the plan expected and two more: the check's pins (the
  pattern's and multi-scale's), `research/README.md` (the multi-scale and removal rows), the
  pattern file (its header, four goodness-of-fit rows and its lists of pages), multi-scale's file
  (its header, the rows at `standard_rule` and its lists of pages) and the overlap file's header.
  Each was resolved by taking the default branch's text and making this branch's change to it
  again, by a script that stops unless each text it changes is there once; the three
  goodness-of-fit rows beside `gof_refit` were held equal to this branch's but for their line
  numbers before the default branch's were taken.
- **After it,** each model PASS, one a call: the pattern 60 rows, 27 quotes and 147 citations (141
  on the default branch, and the six `gof_refit` gained); multi-scale 37 rows and 62 citations (61
  and one); removal 37 and 72; overlap 33 and 64; richness 36 and 77. `gof_refit` is at
  `R/pk_diag_gof.R:119`, the line the default branch's renumbering gave it. The counting script
  prints the table of Phase 1 again but for the lines this branch gave a row.
- **The new rows against what move 25 wrote of the same rules.** Multi-scale's `standard_rule` now
  ends on Rethinking p. 555 for a rule written before its results; `rule_grids` says when nothing
  was written and points there. The pattern's count of rows is 60 on both sides. No verdict of a
  row this branch wrote or changed moved in the merge.
- **Prose words after the merge,** beside the default branch's: the pattern 5,445 (5,423),
  multi-scale 2,855 (2,848), removal 3,220 (3,221), overlap 2,952 (3,003), richness 2,971 (3,002).
- **A bug of this branch's in the planted-defects runner, found by its first whole run:** a loop
  variable of the new cases took the name of the list item a later case reads, and the run stopped
  there with an error. Its ten entry cases had each failed as expected by then. Renamed, in the commit
  `git log -1 -- data-raw/bayesian_alignment_mutate.py` names.
- **The planted defects on the merged tree,** from a detached worktree of `8885ede`, the
  tree as committed: 151 runs, 143 defects, each as expected; 82 failures the
  check can report (78 `bad()` calls and 4 reasons a quote fails), 80 seen red, the two not seen
  the ones `UNREACHED` names. They are the counts written before the run (Phase 4). This run was
  made to prove the cases; the run that is logged is made after the review's last fix.
- **The public scan** (`data-raw/public_scan.py --only tree`, the terms rebuilt outside the tree
  from the first-user repository's issue as the script's header says): the branch's tree at
  `af1886f` and the default branch's at `e41a57f` give the same counts for every kind, and no hit
  is on the branch alone. It reads the committed tree, so it is run again after the archive.
