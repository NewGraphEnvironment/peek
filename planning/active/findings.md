# Findings — Read a digital PCR laboratory's per-well results into detection records (#104)

## Issue context

**If we do it:** a digital PCR laboratory's per-well results become detection records directly, reruns included and marked, so the multi-scale model can be fitted to surveys as the laboratory reports them. **If we never do:** each season's results are reshaped by hand before a fit, and a rerun chosen by a first result is silently treated as an ordinary replicate.

## Problem

Laboratories running digital PCR report one row per well: the sample, the target, the well's accepted, positive and negative droplets, and whether it was a first run, a retest of an ambiguous well, or a rerun after the sample was cleaned of inhibitors. Field blanks sit in the same file. #27 reads two published datasets; neither has this shape's reruns or blanks.

## Proposed Solution

A reader in the `records` family, built on #27's long reader once that exists:

- one row per well; `replicate` the well within its sample and target;
- a retest or a cleaned rerun kept, with what it was in a column, so a fit can be told (the goodness-of-fit check cannot simulate a rerun chosen by the first result until #38 names that rule);
- a field blank never a field sample, whichever of its flags is set;
- a well's call (positive, negative, ambiguous) from its droplet counts by a threshold the user states, with the laboratory's own call kept beside it.

Tested on synthetic rows written to the export's shape. The comparison against a real season is made outside the repository, and its counts are reported here without the data.

Relates to #27, #11, #38

Move 27 of `planning/backlog.md`: read batch 32 there before planning. After move 22 (#27), whose long reader it is built on.


## What the plan was drawn from (2026-12-31, at `0821878`)

**The shape of a real export**, read outside this repository, for its structure only:

- A row is a well and a target. Most wells hold two targets, so a well has two rows.
- A well is named by plate position, which repeats from plate to plate. Plate and position name a well
  and target for nearly every row; the few left need a further column (a run date).
- What a rerun was is in the name of the run, and for a cleaned sample in a second column too.
- Accepted droplets equal positives plus negatives on every row, so one of the three is spare.
- The laboratory's controls (no-template and extraction blanks) sit among the samples, told only by
  their sample name. Its two inhibition controls sit among the targets.
- It has no site and no field-blank flag: both are in the sample list the field crew sent.
- Wells for one sample and target run from one to nine, two being usual.

**Probes** on the shared code (`pcr_records()`, `pcr_table()`), one site and one sample:

- One unit holding a first well of pike and a retest of char, char positive in the retest: after
  `x[x$run == "first", ]` the array reads 0 for char in that unit. A false not-detected, so a unit
  must hold one run.
- The retest in a unit of its own: the default history is `NA` for pike, whose two wells were negative,
  and 1 for char. Keeping the first runs gives 0 and 0, and the array 0 0 for char.
- A species with only a first well and another with only a retest: `pcr_table()` refuses the file
  ("share no replicate label").
- `pcr_records()` leaves columns beyond the table's `NA` on the rows it adds, so `run` has to be filled
  from the unit after it.
- `history_order()` puts replicate 10 after 2, so a plain number as the label keeps runs in order, which
  the goodness-of-fit check's pattern of stopping at a positive reads.

**Code this rests on:** `pcr_read()`, `pcr_table()`, `pcr_records()`, `pcr_apart()` and
`pcr_partial_said()` in `R/records-pcr.R`; `history_array()` and `history_state()` in
`R/pk_history_build.R`; `records_readers` in `R/records-columns.R`, whose text the mutation row
`records-readers-missing` quotes.

**#38** names two rules the goodness-of-fit check cannot read: replicates stopped at a first positive,
and replicates run in batches chosen by what the first batch showed. A retest of an ambiguous well is of
the second kind. It rejected 20 of 20 sound surveys on a batched design.

**Open work beside this:** the pull request that splits `research/recovery.md` (#192, for #65) is open.
This branch does not edit that file; both may edit `CLAUDE.md` and `NEWS.md`.

**Probes after the review** (same day, same commit), one sample:

- `pcr_table()` on a negative and an ambiguous well returns one row, and the default history reads 0.
- Two targets, each with one good well left, numbered 2 and 1: `NA` and `NA` in the default history.
  Numbered 1 and 1: 0 and 0.
- Pike with two first wells and char with three, all negative and no rerun: `NA` for pike, 0 for char.
- An attribute set on the table survives a filter by row and not `pk_records_check()`.
