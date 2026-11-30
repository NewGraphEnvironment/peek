# #26: Read electrofishing passes into detection records

## Outcome

peek has its first reader, `pk_records_fdis()`. It reads the four CSV files the knowledge
package writes from the provincial electrofishing export (passes, catch by pass and code, site
visits, the species-code table) and returns the detection-record table: each pass is a
replicate of its site visit, numbered by method then haul; the site is the visit's UTM point,
written in full, or the visit itself where knowledge flags no usable point; each code caught is
a row with its catch as the count; "no fish caught" is a no-taxon 0 and no catch record a
no-taxon `NA`; a species a code could hide gets an `NA` row, by `knw_fdis_species()` run on each
pass. At the gate the owner kept catch per length out of peek and sent the EB/MW blocking
overlay to knowledge's code table, filed there as a public issue. The work found that knowledge's
table blocks absences only for the species it tunes (an unidentified fish hides no brook trout,
mountain whitefish or sucker), and that its bull trout rule is bull trout's alone, both now on
the help page. Four rules were added beyond the plan (junk dates, the flag over the UTM numbers,
full UTM text, `flag_effort_sentinel`), and the `taxa` default widened to every fish code in the
table. A new file under `R/` is listed in `records_readers`, outside every model's code digest,
so no recovery bundle had to be rebuilt. knowledge is suggested, not imported, for its weight.
The research verdict is `research/records.md`'s electrofishing section.

## Measurement

- The Elk River group, 2,930 passes, against the first-user repo's pass tables built from the raw export: no
  difference in any pass's replicate, site, date, fishing time, length or status, any catch by
  pass and code, or any row written for WCT, BT, EB and MW where a code hid them once the first-user repo's
  overlay is applied. Four causes, each counted: one visit knowledge's newer placement leaves
  outside the group; 143 areas one unit apart in their last binary digit; two passes the first-user repo
  calls `unknown`; 15 EB and MW rows the overlay adds.
- The 143 areas were first put down to "two programs multiplying"; round 5 showed both programs
  compute the same double, and that R's `as.numeric()` reads knowledge's 17-digit text one unit
  off (1,323 of the province's 52,672 areas; every one, read correctly rounded, equals length
  times width). The script now measures the unit exactly instead of a 1e-12 tolerance.
- The removal cut first counted 381 visits "with a third pass of method 1", 369 with a catch
  known on every pass; round 4 showed passes are numbered across methods, so 12 of those visits
  give each pass its own method number. On the property: 369 visits with three or more method-1
  passes, every one with a BT catch known on its first three. The help page's removal advice was
  reworded because of those 12.
- The whole province reads with no refusal: 118,333 rows, 61,388 passes, 51,587 visits, 41,691
  sites, about 40 s on the M4 Max.
- CI on PR #77: R-CMD-check passed in 45 min with knowledge installed from `Remotes:`, none of
  the reader's tests skipped; pkgdown passed.
- Suite 452 tests, 0 failed, one known skip, 18 min 8 s; `R CMD check` 0/0/0 in 19 min at
  `a493d5a`; 15 mutation rows run by id, all noticed; the alignment check PASS.
- `/code-check branch`: five rounds, each finding fixed, none inside a previous fix; ended on
  round 5's enumeration of 28 claims with round 3's walk of 16 equality comparisons. Six review
  agents in all with the plan review, one past the usual bound.

## Evidence

- `data-raw/logs/records_fdis_compare/20261125_i26_*`
- `data-raw/logs/recovery_run/20261125_i26_recovery_mutate_fdis.txt`
- `data-raw/logs/bayesian_alignment/20261125_i26_*`
- `data-raw/logs/dependencies_measure/20261124_i26_*`

## Owed

- the first-user repo can drop `fdis_passes.R` for the reader once peek is installable there: report it
  for the first-user repo's own backlog, with no issue filed from here.
- knowledge's row in `research/dependencies.csv` and the tables, at the next full survey (#15,
  whose body now carries it).

Closed by: the pull request for #26.
