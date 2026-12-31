# Task: Read eDNA PCR replicates into detection records (#27)

Published eDNA surveys come as one row per PCR (long) or one row per water sample with one column
per PCR (wide). Each is read today inside the script that fits it. This builds one reader per
shape, in the `records` family, and makes `pk_history_build(replicate = TRUE)` number samples
within their site and replicates within their sample, so a reader keeps the ids its source wrote.

## Decided at the gate

By the owner, in the issue body (2026-11-16, 2026-11-24, 2026-11-27):

- One reader per shape, not per dataset; columns are named by argument.
- Goby: `site` the water body, `visit` the water sample, `replicate` the PCR, no dates. Pike: `site`
  the station, `visit` the date, `replicate` the PCR, and the help says a station's dates are not
  repeat samples of one closed state.
- A species not assayed in a unit gets an `NA` row.
- `pk_history_build(replicate = TRUE)` indexes by position and returns the labels as an attribute.
- A laboratory's per-well export, with its reruns, blanks and droplet counts, is #104, not this issue.

Mechanism, decided in this plan (2026-12-31):

- **One pull request,** at the upper edge of what one review holds. Two exports on one shared file, one change to an existing function. The long
  reader is built before the wide one, since #104 is built on it.
- **Three new files under `R/`,** all listed in `records_readers`: one per reader, and
  `R/records-pcr.R` for what they share (reading a file to text, checking the arguments, turning
  units and results into the table). No model's recovery sources change, so no logged run.
- **The species is a column or one name.** `taxon` names a column; `species` gives one name for every
  row, for a sheet with no such column (goby). Exactly one of the two.
- **A result is 0, 1 or a missing-value code.** `na` lists the codes, default `c("", "NA")`. Anything
  else is refused with an example, "Undetermined" included, which in qPCR can mean a negative.
- **A blank result gives no row, in both shapes:** "a PCR not run has no row" (`research/records.md`).
  *Changed by the review:* the draft gave the long shape an `NA` row, and one failed PCR then made a
  sample of negatives unknown in the default history, where the wide shape read 0.
- **`NA` rows for a species not assayed** go to every unit in the file (site, visit, replicate) for
  every species in the file that has no row there. Without one the table reads a 0. *Added by the
  review:* `pk_history_build()`'s default reads a sample with an unknown PCR and no positive as
  `NA`, so where a species ran in some of a sample's PCRs and not others, only its positive samples
  would survive. So the reader refuses a file in which two species of one sample share no replicate
  label (each species in its own wells), saying to number the replicates within the sample and
  species, and warns with the count of samples where labels are shared in part.
- **Wide replicates are numbered by their place in the columns named,** "1" to "6" for `pcr1` to
  `pcr6`, as `research/records.md` says, so a tenth column does not sort before the second.
- **A repeated site, visit, replicate and species is refused,** saying that a rerun needs a replicate
  label of its own. In the wide shape a repeated site, visit and species is refused before blanks are
  dropped, so two half-filled rows never merge. Marking what a rerun was is #104's.
- **One column may be named by two arguments** where both are meant: the pike file's `date` is its visit
  and its date. A header that occurs twice in the file is refused.
- **`na` applies to the result, taxon and date columns.** A blank site, visit, replicate or species is
  refused with its row; a site named "NA" is a name. A blank date is `NA` for that unit, and a unit
  with two dates is refused by the reader, naming the unit and the column.
- **A workbook is `.xls` or `.xlsx`,** each cell read as its own type (`col_types = "list"`,
  `.name_repair = "minimal"`): a number is written in full (`100000`, never `1e+05`), a date cell as
  `YYYY-MM-DD` whether it is the visit or the date, and a row with nothing in it is left out. A
  workbook of several sheets with no `sheet` is refused, listing them.
- **Dates are `YYYY-MM-DD`,** or a date cell of a workbook; `start` and `end` are both that date at
  midnight UTC, as for electrofishing.
- **CSV files go through `wi_csv_read()`,** which already refuses a file whose rows cannot all be
  accounted for, given a word for whose file it is, and made to drop a byte-order mark.
- **The survey's other columns are not carried** (habitat, days since treatment): the caller joins them,
  by site and visit, or by all four of site, visit, replicate and taxon where they differ by PCR. The
  function in `R/records-pcr.R` that makes the table takes a data frame and any extra columns, `NA` on
  the added rows, since #104 computes its result and must keep columns by well.
- **Site names are a documented step:** the caller renames `x$site` after the read, shown in the help.
- **No new article.** "The article" in decision 2 is `vignettes/peek.Rmd`, which says today that
  eDNA has no reader. An article fitting the goby survey is not part of this issue.
- **`visit = "visit"` and `visit = "replicate"` keep their labels as columns:** the owner's decision is
  about `replicate = TRUE`. With an id unique to each sample they are still wide (30 x 120), and the
  help says so.

## Open decisions

1. **What are the two new functions called?** The name is what a user types and finds in the reference, and changing it after a release breaks their scripts.
   - (a) Recommended: `pk_records_pcr_long()` and `pk_records_pcr_wide()`. The name says the file holds PCR results, so nobody reaches for it with a camera or fishing table.
   - (b) `pk_records_long()` and `pk_records_wide()`. Shorter, and the name says only the shape, so a user learns from the help that they read PCR results.
   If not answered: the build uses the names in (a).
2. **Can a user point the reader at an Excel workbook, or only at a CSV file?** The goby survey was published as an Excel file. The fish camera readers (#28) and the digital PCR laboratory reader (#104) follow the same answer.
   - (a) Recommended: both. The user names the workbook and its sheet, and installs one more package, readxl, only if they use workbooks. Dropping workbooks after a release would break the scripts that use them.
   - (b) CSV only. A user with a workbook saves the sheet as CSV first, and there is nothing more to install. Workbooks can be added later without breaking anyone.
   - (c) Neither: the user reads the file into R themselves and hands over the table. Any file works, but peek can no longer tell them that rows of the file were lost. Changing this after a release breaks scripts.
   If not answered: the build reads both, as (a).

## Phase 1: histories number samples and replicates by position

- [ ] Tests first in `tests/testthat/test-pk_history_build.R`, red against today's code:
  - 30 sites of 4 samples and 3 PCRs, every id unique, give 30 x 4 x 3 (today 30 x 120 x 360)
  - a survey with cells not run, put back by the two label attributes, is `identical()` to the array it was drawn from
  - samples in date order within a site; replicate 10 after 2; a sample whose replicates are 4, 5 and 6 fills places 1 to 3 and its labels say 4, 5, 6
  - the fit from the array and from the array it was drawn from agree in estimates and log-likelihood to 1e-8 (not `identical()`: a sum in another order moves the last digit)
- [ ] Change the tests that pick a cell by label (the ones at "with the replicates kept apart", and the two on labels beyond ASCII) to read the labels from the attributes. The round trip compares after putting back by label, since `bare()` keeps the new attributes; the fit test compares to the tolerance, on a survey with no gap where it reads `states` by number
- [ ] `R/pk_history_build.R`: places from `history_order()` within each site and each visit; dimension names `"1"`, `"2"`, ...; attributes `visits` (sites x samples) and `replicates` (the array's shape), text, `NA` where there is no unit. An empty table still gives a 0 x 0 x 0 array
- [ ] Help: `replicate`, the return value, "Order", and an example that lines a `sample` covariate up by the `visits` attribute. Say that gaps are closed, so place 1 is a sample's first replicate run and not the same well across samples, and that a subset of the array drops the attributes, as a fit does when it leaves out a site, so labels are kept from the history and read by `fit$data$rows`. An example each: a replicate covariate built from `replicates` (a PCR and a seine haul, where one built by column is now wrong with no error), and `fit$states$sample`'s number turned back into a label
- [ ] Re-point the mutation rows whose source text moved (`history-array-order`, `history-array-rows`, `history-array-no-replicate`, and any `history-*` row on `key()`), and add rows: places counted across sites, places counted across visits, a label attribute out of step
- [ ] Committed and `/code-check`ed on its own: it is the one part that changes what a user's script returns
- [ ] `NEWS.md`: the array's names change from labels to positions, how to find a sample by its label, and that a sample or replicate covariate built by the old columns must be rebuilt from the attributes

## Phase 2: the long reader

- [ ] (decision 2 (a)) Measure readxl alone, as `data-raw/logs/dependencies_measure/README.md` says for one candidate: a row in `data-raw/dependencies_candidates.csv`, `DEPENDENCIES_ONLY=readxl` with `DEPENDENCIES_OUT` outside the repo, the log committed as `<date>_i27_dependencies_measure_readxl.txt`, and the verdict in the prose of `research/dependencies.md`. `research/dependencies.csv` and the tables wait for the next full survey, and the log's README says that survey adds `readxl` to `VERDICT` in `data-raw/dependencies_tables.py`. If a clause of the rule bars it, stop and add it to the open decisions
- [ ] (decision 2 (a)) `readxl` in `Suggests`; without it a workbook is refused with the install line
- [ ] Tests first, on a few rows written to a temporary CSV: every column mapped; a species not assayed at a site and date gets `NA` rows; a listed PCR with no result has no row; `visit` and the date from one column; one species given by name; dates; ids kept as written (`007`, `1e5`); surrounding white space trimmed, two labels that become one refused as a repeat; a site left with no PCR is said in a warning
- [ ] Tests on `pk_history_build()`'s default as well as the array, for a sample of negatives with a blank PCR (0), a species not assayed (`NA`), species in their own wells (refused) and labels shared in part (warned)
- [ ] Tests of what is refused, each with its message: a missing file, a column named that is absent, a header the file repeats, both or neither of `taxon` and `species`, a result that is not 0 or 1, a blank site, visit, replicate or species, a unit with two dates, a repeated PCR, a date in another form, `sheet` with a CSV
- [ ] Tests of the file itself: no rows, no final newline, CRLF line ends, a byte-order mark before a quoted header (before an unquoted one it already reads), text that is not UTF-8
- [ ] (decision 2 (a)) A small workbook under `tests/testthat/fixtures/`, written by a script in `data-raw/`, with numeric, text `NA` and date cells, a date as the visit, a blank row and two sheets; its read is `identical()` to the same rows as CSV. The `.xls` route is tested on the workbook readxl ships
- [ ] `R/records-pcr.R` and the reader; `wi_csv_read()` takes whose file it is and drops a byte-order mark, by an argument with a default, so its callers and messages stay as they are; a Wildlife Insights file with a mark, refused today, then reads
- [ ] `records_readers` and its mutation row (`records-readers-missing`) take `R/records-pcr.R` and the long reader (a file listed before it exists fails `test-recovery-bundle.R`)
- [ ] Mutation rows for each rule, with its test
- [ ] Help page with a runnable example from rows to `pk_history_build(replicate = TRUE)`, and the paragraph on a station's dates

## Phase 3: the wide reader

- [ ] Tests first: one row per PCR with a result; a cell not run gives no row; a row with no result at all is no sample; replicates numbered by the columns' order, a sample with only the last three run keeping 4, 5 and 6; a sheet with a species column, with `NA` rows for a species not assayed; a site left with no PCR run is said in a warning
- [ ] Tests of what is refused: a repeated site, visit and species; a PCR column absent, named twice or also named as an id; a result that is not 0 or 1; both or neither of `taxon` and `species`
- [ ] A test that one survey written in both shapes reads to the same table, the long file with its blank PCRs listed and without them
- [ ] The reader, on the shared file, and its help page with a runnable example; its file in `records_readers` and in `records-readers-missing`; its mutation rows

## Phase 4: the published surveys, against the tables read now

- [ ] `data-raw/records_pcr_compare.R`, shaped as `data-raw/records_fdis_compare.R` (paths from environment variables, sha256 of each input, stops on a difference with no cause), its README and its log. It reads both files in seconds
- [ ] Goby: 39 sites, 358 samples (356 of 6 PCRs, 2 of 3), 2,142 PCRs, 740 positive, 160 samples with a positive; the history is 39 x 23 x 6 and, put back by its labels, cell for cell the array rebuilt here from the sheet by the first-user repo's own lines, since that script keeps its array in memory; `pk_fit_multiscale(nsim = 0)` of both agrees
- [ ] Pike: 2,103 PCRs in 701 samples of a species, 958 positive, 10 stations, 18 dates; 537 units at 179 of the 180 station-dates, so 45 `NA` rows; each species' history by `visit = "replicate"`, its all-`NA` rows (species not assayed: 2, 10, 1 and 2 of 179) counted and set aside, agrees with that script's station-dates by 3 PCRs, matched by station and date

## Phase 5: what the documents say

- [ ] `research/records.md`: the two eDNA sections from "on paper" to built, with the reader's names, the blank-cell rule and the comparison's counts; its header
- [ ] `research/boundary.md`, `research/public.md` (the row on readers checked against real tables, and `readxl` in the row on public dependencies)
- [ ] `vignettes/peek.Rmd`: the sources it reads, and that a station's dates are not repeat samples of one closed state; the line on `replicate = TRUE`
- [ ] `CLAUDE.md` above the conventions marker: the readers, and what `replicate = TRUE` returns
- [ ] `NEWS.md` for the readers; `research/lessons.md` under its topic, with no net length
- [ ] `pkgdown::check_pkgdown()` and `python3 data-raw/public_scan.py --only tree`

## Phase 6: guards shown red, and the whole suite

- [ ] `/code-check branch` and a merge of `main` before the long runs, since a fix after them repeats them
- [ ] The whole suite with `TESTTHAT_CPUS=4`; then `data-raw/recovery_mutate.R` by the ids of the rows added or moved and of the seven on `wi_csv_read()` (`wi-csv-literal-na`, `-shape`, `-nul`, `-utf8`, `-fields`, `-dup-name`, `wi-fixes-csv`), its log committed. The table is not started beside the suite: both use every core they are given
- [ ] `data-raw/bayesian_alignment_check.R` only if a file one of its rows cites changed (none is planned to)

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: positions by the round trip through the labels; the readers by one survey
in two shapes giving one table, and by the counts and cells of the two published surveys; each guard
by a mutation row that turns its test red. While building, run only the touched test files, side by
side; the pull request carries `Bump: minor`.
