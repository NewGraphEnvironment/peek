# Task: Read a digital PCR laboratory's per-well results into detection records (#104)

Laboratories running digital PCR report one row per well: the sample, the target, the well's
accepted, positive and negative droplets, and whether it was a first run, a retest of an ambiguous
well, or a rerun after the sample was cleaned of inhibitors. Field blanks sit in the same file. #27
reads two published datasets; neither has this shape's reruns or blanks. This builds one reader in
the `records` family, on the code #27's readers share (`R/records-pcr.R`).

## Decided at the gate

In the issue body, and by the owner at #27's gate (2027-01-01), which this issue follows:

- One row per well. A retest or a cleaned rerun is kept, with what it was in a column. A field blank
  is never a field sample, whichever of its flags is set. A well's call comes from its droplet counts
  by a threshold the user states, the laboratory's own call kept beside it.
- The reader takes a path to a CSV or a workbook, with its columns named by argument.
- Tested on rows made up in the export's shape. The comparison with a real season is made outside
  this repository and reported in the issue as counts.

Mechanism, decided in this plan (2026-12-31) and corrected by its review (`review-plan.md`). What
waits for the owner is under "Open decisions"; where the text below uses a name or form asked about
there, it is the recommended one.

**The signature** (an argument with no default must be given):

```r
pk_records_pcr_digital(path, survey, site, visit, well, accepted, positive,
                       accepted_min, negative_max, positive_min, blank, retest, cleaned,
                       taxon = NULL, species = NULL, taxa = NULL, call_lab = NULL, date = NULL,
                       na = c("", "NA"), sheet = NULL)
```

- `path`, `survey`, `site`, `visit`, `taxon`, `species`, `date`, `na`, `sheet`: as in
  `pk_records_pcr_long()`, one of `taxon` and `species`. `na` is read in the counts, the species, the
  date and `call_lab`.
- `well`: one or more column names that together name a well in the whole file, such as its plate and
  its position. A well with an empty cell in any of them is refused.
- `accepted`, `positive`: the columns of the two droplet counts. The negatives are not asked for: they
  are what is left.
- `accepted_min`, `negative_max`, `positive_min`: one whole number each, `negative_max` below
  `positive_min`, `accepted_min` at least 1.
- `blank`, `retest`, `cleaned`: each a named list, a column and the values in it that say so, for
  example `blank = list(field_blank = "Yes", sample = c("NTC", "extraction control"))`, or `NULL` where
  the file holds none. None has a default: a blank or a rerun the user was not asked about would be
  read as an ordinary field well. Values are compared as text, with case and surrounding space ignored.
- `taxa`: the targets to read, as `taxon` holds them. `NULL` reads every one. Refused with `species`.
- `call_lab`: the column of the laboratory's own call.

**The columns beyond the table's:** `run` (text: `first`, `retest`, `cleaned`; a row marked as both is
`cleaned`), `call` (text: `positive`, `negative`, `ambiguous`), `call_lab` (text, as written; only where
the argument is given), `accepted` and `positive` (integer), `well` (text, its columns pasted with
`" / "`). All but `run` are `NA` on a row added for a species not run in a unit.

**The steps, in this order.** Each message names the file's row, as the shared code does.

1. Arguments checked, the file opened, its columns found.
2. Rows marked as blanks, on every row of the file, before `taxa` is applied: a flag can sit on any of
   a sample's rows. A flagged row that has a site marks every row of that site and sample; one with no
   site marks every row of that sample id at any site.
3. Every row asked for its sample, species, well and counts. Refused: one count without the other, more
   positive than accepted, a count that is not a whole number (`18166.0` is one, `1e+05` is not), a
   value in `taxa` no row holds, and one well listed twice in the file for one target.
4. `taxa` applied. An export lists the laboratory's inhibition controls as targets, and each would make
   every species unknown in its wells.
5. The blanks split off, and only then the rows left asked for a site (a laboratory's control has none)
   and a date. One sample of one site on two dates is refused, saying that `date` is when the sample was
   taken, not run.
6. Each well called, and its run read.
7. Failed wells left out: no counts, or fewer accepted droplets than `accepted_min`, whatever the
   positives. As with a PCR not run (#27), a failed well has no row.
8. The wells that are left numbered (below), and the table made.
9. The attribute `blanks` attached last, since `pk_records_check()` drops attributes (measured).

**The numbering.** An export names a well by plate and position, which says nothing of its place in the
sample, so the reader makes `replicate` itself, a number within the sample:

- Wells are numbered within sample, run and target, in the file's order, after the failed ones are left
  out. Numbered before, two targets listed in different orders lose different numbers to one failed
  well, and each becomes unknown where both were negative (measured).
- Each run takes a block of numbers of its own in the sample, first runs, then retests, then cleaned
  reruns, each block as long as its longest target. **So a survey unit holds one run.** Where one unit
  held a first well of one species and a retest of another, keeping the first runs alone
  (`x[x$run == "first", ]`) turned the second species' retest into a not-detected (measured). A row added for
  a species takes its unit's `run`, so that line never meets an `NA`.
- A unit is not a physical well across species: `well` says which well each row came from.

**What a history reads:**

- An ambiguous well has a row with `detected` `NA` ("looked, and cannot say", `research/records.md`).
- A species with fewer wells in a sample than another has `NA` rows in the units it was not run in.
  Reruns are often of one target, and first wells can differ in number too. Kept apart
  (`replicate = TRUE`) that is a replicate not run. Read together (the default) the sample is unknown
  for a species whose wells were all negative. The reader warns with the count of every such sample,
  reruns or not, and names the way out: read one species at a time with `taxa`. Its own sentence, since
  the shared one tells the user to relabel wells they did not label.
- Keeping the first runs alone suits retests. It is wrong for a cleaned sample, whose first wells may
  have missed DNA the inhibitors hid, so the help shows how to keep a cleaned sample's cleaned wells in
  place of its first ones.
- What reruns do to a fit is said, not solved: the goodness-of-fit check cannot simulate a rerun chosen
  by a first result until #38 names that rule, and the effect on the estimates is not measured.

**What the reader says.** One `message()` with the counts: wells read by run, failed, in blanks, and of
targets left out, so a retest nobody listed shows as a count. Warnings: a value in `blank`, `retest` or
`cleaned` that no row holds; a blank with a positive well among the species read, since contamination is
what a blank is for; species unknown in some of a sample's wells; a site left with no well. The help says
that a blank nobody flagged cannot be told from a field sample.

**`attr(x, "blanks")`:** a data frame with a row for each well of a blank and target read: `site` (`NA`
for a control with none), `visit`, `taxon`, and the extra columns above, `call` `NA` where the well
failed. Read it from the result as returned.

**The shared code.** `pcr_table()` takes three things more, each with today's behaviour as its default:
which rows were run (today `!is.na(detected)`, which would drop every ambiguous well: measured), the
species to hold (so one found only in blanks is unknown, not a 0), and that the reader numbered the
wells. Told that, it neither asks `pcr_apart()`, which refuses a fault of a file's labels and would
refuse a sample whose one species was only rerun, nor writes the shared warning.

**One pull request:** one export, in a file of its own, listed in `records_readers`. No model's recovery
sources change, so no logged run.

## Open decisions

1. **What should the new function be called?** You type this name to read a laboratory's file, and it
   sits in the help beside `pk_records_pcr_long()` and `pk_records_pcr_wide()`. Renaming it after a
   release breaks scripts that use it.
   - (a) Recommended: `pk_records_pcr_digital()`. It lists with the other two PCR readers when you
     type `pk_records_pcr_`, and says which kind of PCR it is for.
   - (b) `pk_records_dpcr()`. Shorter, and the usual abbreviation, but it lists apart from the other two.
   If not answered: the build uses `pk_records_pcr_digital()`, as (a).
2. **How do you tell it which wells count, and which are positive?** Every well's result in your table,
   and so every occupancy estimate, follows from this. Adding a default later harms nobody; taking one
   away later breaks scripts.
   - (a) Recommended: three droplet counts you must state on every read. The fewest accepted droplets a
     well needs to count at all, for example 10,000; the most positives a negative well may have, for
     example 1; and the fewest a positive well must have, for example 4. Wells between the last two, 2
     or 3 here, are ambiguous.
   - (b) The same three counts, and different ones for each species where you want them. More to state,
     and useful only if the laboratory's cutoff differs by assay. It can be added later without
     breaking (a).
   - (c) The same three counts, filled in with those example values if you say nothing. Less typing, but
     a laboratory with another rule is read wrongly with no message.
   If not answered: the build asks for the three counts with no default, as (a).
3. **How should the table say what a rerun was?** This is the column you filter on to fit first runs
   alone, and a later goodness-of-fit check for reruns would read it. Changing it after a release breaks
   those filters.
   - (a) Recommended: one column, `run`, holding `first`, `retest` or `cleaned`. Each season you list
     which of the laboratory's words mean a retest and which a cleaned rerun. Every other well counts as a
     first run, so you do not list each plate, and the read prints how many wells it found of each so
     that a retest you forgot to list shows.
   - (b) The same column and words, but you list the first runs too, and a word you did not list stops
     the read. Nothing can be missed, but where the laboratory names each plate you list every plate.
   - (c) One column, `run`, holding the laboratory's own words. Nothing to list, but each laboratory's
     table reads differently, and the reader cannot put first runs before reruns.
   If not answered: the build writes the three words and counts unlisted wells as first runs, as (a).
4. **Where do the site and the field-blank flag come from?** A laboratory's export often holds only
   the sample's id, while the site and the flag are in your own sample list.
   - (a) Recommended: one file. Each season you join your sample list to the laboratory's results, save
     that as a file, and read it; the help shows the join, and how to keep it from dropping a sample
     your list lacks. The function stays small, and (b) can be added later without breaking this.
   - (b) Two files. You give the laboratory's file as it arrived and your sample list, and the function
     joins them, stopping on a sample the list lacks. Nothing to prepare each season, for a larger
     function with more to state and a pull request that is harder to review.
   If not answered: the build reads one file, as (a).
5. **What does an ambiguous well do to its sample?** With an ambiguous well, a sample with no positive
   well reads as unknown when its wells are read together, even where the laboratory's retests were
   all negative. Leaving such samples unknown could raise an occupancy estimate; that is not measured.
   - (a) Recommended: the well stays in the table as unknown, and the help shows how to drop ambiguous
     wells that were retested. You choose, and nothing the laboratory reported is hidden.
   - (b) The reader drops an ambiguous well when the same sample and species has a retest, so the retest
     stands in its place. Fewer unknown samples, by a rule you did not choose. It can be added later as
     a setting without breaking (a).
   - (c) An ambiguous well counts as negative. No unknown samples, but faint real detections are
     recorded as absences.
   If not answered: the ambiguous well stays as unknown, as (a).
6. **Are these the right names for the extra columns?** They stay in every table you save, and changing
   one after a release breaks scripts that read it.
   - (a) Recommended: `run`, `call` (positive, negative or ambiguous, by your counts), `call_lab` (the
     laboratory's call), `accepted` and `positive` (the droplet counts) and `well`, with the blanks kept
     beside the table as an attribute called `blanks`.
   - (b) The same, with the droplet counts named `droplets_accepted` and `droplets_positive`. Longer, and
     harder to mistake `positive` for the result.
   If not answered: the build uses the names in (a).

## Phase 1: the shared code takes a reader of its own counts

- [ ] Read the owner's answers in the issue body first, and change this plan where one differs from its recommendation
- [ ] Tests first, red against today's code, on `pcr_table()` with each new argument: an ambiguous well keeps its row, and a sample of a negative and an ambiguous one reads unknown; a file of only ambiguous wells is read; failed rows still give the lost-site warning; a species named but in no row is unknown; species that share no number are read, with no shared warning
- [ ] `R/records-pcr.R`: those arguments; `pcr_read()` split into parts a reader can use whose results are counts and whose blanks leave before the site is asked for. `pcr_read()` keeps its signature, its messages and its order of checks, and the two present readers' tests pass unedited
- [ ] Mutation rows for the new arguments. Then run every row that edits `R/records-pcr.R`, not only those whose text moved: the script stops on a row whose source is found twice

## Phase 2: the reader

- [ ] Tests first, in a test file named for the reader, on rows made up in the export's shape (plate and position, two targets to a well, a retest and a cleaned rerun of one target, two kinds of blank flag, a laboratory control with no site, an inhibition target), every answer written by hand:
  - [ ] every column mapped, with the extra columns' values and types; the result less its attribute passes `pk_records_check()` unchanged
  - [ ] the call at each edge of the counts, with no ambiguous wells where the two are next to each other; each of the three missing, negative, not whole, infinite, or the two crossed is refused
  - [ ] an ambiguous well in both histories: `NA` in the array; unknown in the default beside negatives; 1 beside a positive
  - [ ] the numbering: first, retest and cleaned in blocks whatever their order in the file; targets with different numbers of wells; a retest of one target only; two targets listed in different orders with one failed well, both 0
  - [ ] `x[x$run == "first", ]` gives the history of a file that never held the reruns, in both histories; `x[x$run != "retest", ]` gives the same cells (the `replicates` labels differ, since cleaned wells keep their numbers). A species found only in the reruns is `NA` after the filter
  - [ ] a well under `accepted_min`, with 0 accepted, with no counts, and with one count of the two: no row three times, then refused
  - [ ] a blank by each flag alone, by both, by one row of its sample, by a row of a target left out, by case and spaces, by the sample's name, and with no site; a flagged row with no site takes the sample id at every site, and one with a site leaves that id at another site alone; a blank is in no row of the table and in every row of `blanks`
  - [ ] `taxa`: a positive inhibition target left out makes no species unknown and no blank contaminated; a species found only in blanks is unknown
  - [ ] a row marked as a retest and as cleaned is `cleaned`; the message's counts; each warning and the case just short of it, a sample with unequal first wells and no rerun included
  - [ ] each refusal of step 3 and step 5, with its row; `blank`, `retest` or `cleaned` left out, unnamed, or naming a column the file lacks
  - [ ] the same rows as a workbook read `identical()` to the CSV, from a second workbook, `tests/testthat/fixtures/pcr_digital.xlsx`, written by `data-raw/fixtures_pcr.R` without rebuilding `pcr.xlsx`: a test holds that one to its four sheets
- [ ] The reader, in a file of its own, `devtools::document()` in the same commit, and its place in `records_readers` with the change to the `records-readers-missing` mutation row, which quotes that list
- [ ] The marking of blanks, the numbering and the two histories held to a brute-force version written from the help page's words, on 1,000 random files, before the review (`research/lessons.md`, "Readers"); a small seeded run of it stays as a test
- [ ] Help page: what a row is, the three counts, reruns, blanks, what is refused, the join of a sample list (`merge(all.x = TRUE)`, since the default drops a sample the list lacks) and "Before a multi-scale fit" with what #38 leaves open. A runnable example from rows to both histories: first runs alone, a cleaned sample's cleaned wells in place of its first, ambiguous wells that were retested dropped, and `table(x$call, x$call_lab)`. Each of those lines takes out whole units, and a test runs them. The two sibling pages point here for a file with droplet counts
- [ ] Mutation rows for each rule, with its test

## Phase 3: a real season, outside the repository

- [ ] The owner or the coordinator gives the files' place, the three counts and the words for reruns and blanks: none is written in this repository. Without them the branch is built and the pull request waits
- [ ] A script kept outside this repository reads one real export with the reader and, apart from it, by plain R lines that share no code with it, and compares: wells read, left out as other targets, in blanks and failed; wells of each run; calls of each kind against the laboratory's own; samples and sites; both histories cell by cell
- [ ] The counts, with no name of a place, a laboratory, a client or a file, go in the issue's body. A difference with no cause stops the build
- [ ] `research/public.md`'s row on readers checked against real tables says how this one was

## Phase 4: what the documents say

- [ ] `research/records.md`: a section for this export (each column's source, the rules above, the counts), its header, and the line that leaves reruns, blanks and droplets to this issue
- [ ] `vignettes/peek.Rmd`, "What does it not do?": the sentence on eDNA names the new reader; still three sources
- [ ] `research/boundary.md` and `research/dependencies.md` where they count or list the PCR readers; the headers of `R/records-pcr.R` and `data-raw/fixtures_pcr.R`; `CLAUDE.md` above the conventions marker, both places that list the readers; `NEWS.md` under the development heading
- [ ] `research/lessons.md` under "Readers": a unit that mixes runs turns a filter into a false zero; no net length
- [ ] An issue for what was not measured: the estimates of a multi-scale fit where ambiguous wells are unknown and retests are chosen by them
- [ ] `pkgdown::check_pkgdown()` (the section selects by prefix), `lintr` against `origin/main`, `python3 data-raw/public_scan.py --only tree`

## Phase 5: guards shown red, and the whole suite

- [ ] `/code-check branch`, and `main` merged, before the long runs
- [ ] The whole suite with `TESTTHAT_CPUS=4`; then `data-raw/recovery_mutate.R` by the ids of every row on the reader and on `R/records-pcr.R`, its log committed. Never the two at once
- [ ] `data-raw/bayesian_alignment_check.R` only if a file one of its rows cites changed (none names a reader today)

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the shared code by the two present readers' tests, unedited; the reader by
hand-written answers, by a brute-force version on random files and by the counts of a real season read
two ways; each guard by a mutation row that turns its test red. While building, run only the touched
test files, side by side. The pull request carries `Bump: minor`.
