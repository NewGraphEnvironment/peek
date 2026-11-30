# Code-check round 4 (#26)

Reviewed at a493d5a, the branch against its merge-base 101d1b7.

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: every H3 under `## Mechanisms`, its prose read (the 14 mechanisms, table rows and evidence blocks skipped). 24 other headings not read.
- code-check-r.md: read 11 headings ("CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "as.POSIXct on character infers ONE format for the whole vector"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`data.frame()` recycles a scalar against a zero-length column"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`sprintf(\"%g\", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names"; "Tests that silently do not run"; "A `data-raw/` script must load the source tree, not the installed package"). 121 not read.
- code-check-shell.md: none read (the diff has no shell; the R script's two `system("git ...")` calls take no data). 75 not read.
- code-check-spatial.md: none read (UTM numbers are only pasted into a site name). 98 not read.

## Findings

- **[severity: fragile]** data-raw/records_fdis_compare.R:226-229 — section 5's cut is
  `x$visit %in% unique(x$visit[x$replicate == "3"]) & x$method_number %in% 1`, and the log line
  reads it as "site visits with a third pass of method 1". `replicate` is `pass_index`, which
  numbers a visit's passes across methods, so a visit whose third pass belongs to method 2 or 3
  enters the cut with fewer than three method-1 passes, and `complete.cases(h[, 1:3])` then counts
  it as a visit whose catch is not known on every pass. Reproduced on the first-user repo's
  `passes.parquet` (ELKR), which the log shows agrees with the reader on every pass's replicate:
  the same cut gives exactly the log's 381 visits, of which 369 have three or more method-1
  passes and 12 have one (each of their passes recorded under its own method number, e.g.
  `119759_3_1`: methods 1, 2, 3, 4, one haul each). So the committed log
  (`data-raw/logs/records_fdis_compare/20261125_i26_records_fdis_compare_elkr.txt`, "site visits
  with a third pass of method 1: 381 ; with a catch known on every pass: 369") overstates the
  first number by 12 and misattributes the 12 incomplete rows to unknown catches: every visit
  with a third method-1 pass has its catch known. No figure in research/records.md, NEWS or the
  help page quotes these two numbers, so the defect is confined to the script and its log.
  Selecting on the property ("method 1 has at least three passes": count method-1 rows per
  visit) and re-running the comparison fixes both.
  - **Rule:** code-check.md "A proxy is not the property"

Not a finding, recorded so the next round need not re-derive it:

- The round-3 mechanism (a vectorised step written as if each element has one known value) was
  walked again over R/pk_records_fdis.R, tests/testthat/helper-fdis.R and
  data-raw/records_fdis_compare.R. The one remaining spill is R/pk_records_fdis.R:261,
  `p$pass_index[o] != want`: an NA `pass_index` makes the subscript NA and adds a second line
  "... for example NA" to the refusal. It reaches only a file already refused by line 245, so it
  changes a message, never a verdict (probed: `pass_index = "Inf"`). An NA `method_number` is not
  refused, but the reader orders it as knowledge does (radix, NA last), so it is numbered
  consistently. Every other `==` / `!=` reads a column refused or typed non-NA first (flags,
  `pass_status`, `KEY`, `site_visit`) or is guarded (`differ()`, section 2's `held`, section 3's
  `cause`).
- Probed in a scratch worktree, all refused or read correctly: an impossible date
  ("2010-02-30"), an infinite fishing time or count (refused by `pk_records_check()`), a negative
  catch, an NA species code, an infinite pass index. The reader's tests pass (12 of 12) and
  `roxygenise()` leaves `man/` unchanged.
- knowledge's writer (`scripts/0240`) writes all three files with `write_csv(na = "")`, its
  effort sentinels become NA before the flag is written, and its `pass_catch` holds fish codes
  only, so the reader's `na.strings = ""`, effort and stray-catch rules match what it reads.
- Section 4's "the first-user repo's own reading" runs `knw_fdis_species()`; so does the first-user repo's
  `fdis_detect()` at 9f3efd3, so the port is faithful and records.md's claim holds.
- Numbers in research/records.md checked against the log: 2,930 passes, 143 areas in the last
  binary digit, two `unknown` passes, 15 EB/MW rows (7 + 8), one visit outside the group with one
  pass and one catch, and 61,388 passes in 51,587 visits at 41,691 sites. All match. The help
  page states no number.
- For the owner, outside the review's scope: the 12 visits above look like depletions recorded
  with a new method number for each pass. The help page's recipe ("the passes of a second method
  are left out first") drops all but the first pass of each.

## Triage (session, 2026-11-25)

Real. Section 5 now selects a visit by its count of method-1 passes, the property, not by a pass
numbered 3, a proxy that passes numbered across methods break: 369 visits with three or more
method-1 passes, all with a BT catch known on their first three, and 12 visits with three or more
passes, each under its own method number (the reviewer's 12, reached from the first-user repo's table). The
help page's removal paragraph, which said to leave out the passes of a second method, is reworded
so it does not cut those 12 to one pass. Not inside a previous fix: the line round 3 changed, a
defect that line already had. The NA example in the numbering refusal's message is left as is
(the KEY/pass_index refusal at line 245 already stops such a file).
