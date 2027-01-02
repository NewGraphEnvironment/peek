# Read eDNA PCR results into the detection-record table (#27)

## Outcome

`pk_records_pcr_long()` and `pk_records_pcr_wide()` read PCR results with a row or a column for each
PCR, from a CSV or a workbook, and `pk_history_build(replicate = TRUE)` numbers a site's visits and a
visit's replicates by position, so samples and PCRs of any label give the array the multi-scale fit
takes. A PCR run for no species has no row, and a species not run in a PCR that another was is `NA`
there, never 0. Two species run in a sample whose labels share nothing are refused.

What was learned: nearly every fault the review found was a sentence or a message written for one
route (one species, one file shape, a file with no gaps) and reached by another, and the one rule that
took four rounds, on species run apart, was settled only when it was held to a brute-force version on
random files.

## Measurement

- **Two published surveys, read and compared with the arrays their own scripts build:** no difference.
  Goby: 39 sites, 358 samples, 2,142 PCRs, 740 positive, and the multi-scale fits of the two arrays
  differ by 3.6e-10 at most. Pike: 2,103 PCRs, 958 positive.
- **Random surveys against a brute-force version:** round 4 found the rule on species run apart refusing
  files it should read (59 of 354 refusals); after the fix, 996 and then 1,491 random surveys agreed.
- **Speed:** 200,000 rows of a CSV in 1.9 seconds, a 60,000-row workbook in 2.9.
- **Review:** 8 reviewer runs, 3 on the staged history change and 5 on the branch. The branch's rounds
  found 8, 5, 6, 5 and 2 faults, the last two in sentences for developers; the last three were
  enumerations, of 277, 143 and 222 members.
- **Guards:** 139 of 139 mutation rows noticed; the whole suite 6,713 pass, 0 fail, 4 skipped.

Two things are left as they are: two PCRs of one sample may carry different dates, and are read with no
word, since the rule is of one PCR's date only; and what a rerun was, blanks and droplet counts are
#104's.

## Evidence

`data-raw/logs/records_pcr_compare/20270101_i27_*`, `data-raw/logs/recovery_run/20270101_i27_*`,
`data-raw/logs/dependencies_measure/20261231_i27_*`. What the readers settled is in
`research/records.md` ("eDNA: PCR results").

Closed by: the pull request for branch 27-read-edna-pcr-replicates-into-detection
