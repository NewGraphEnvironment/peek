# Code review, round 5 (branch, at 3cf30e6)

## Checklist read

- `code-check.md`: the prose of "A guard's scope, escape hatches, and remedies", "One fact derived twice" and
  "Documentation Staleness", table rows skipped.
- The other 363 of the index's 366 headings were not read: the commit changes help text, prose and one example comment,
  and no line of code.
- index, diff and changed files read from file

## Clean

No issues found.

The claim round 4 found false is gone from every published copy, and what replaces it holds on every case tried.
Nothing is wrong inside this fix or an earlier one, as far as this round looked: the sentences the commit changed, the
two that stand beside the cut, and the copies of the cut claim.

## Enumeration

The package was loaded from the repository, which only read it. The article, the help, the tests and the examples were
run in a copy. "Cases" are one site at `visit = 7`: one camera; two swapped part way; overlapping; a gap shorter and
longer than a period; two clocks (-7 then -6 swapped at one instant, and -6 then -7); `NA` beside -6; no column; a unit
of one instant. "Random" is 1,500 sites of 1 to 3 cameras with no offset, one, two or three, or `NA` mixed in, at
visits of 1, 7 and 10 days.

| # | sentence | verdict | evidence |
|---|---|---|---|
| 1 | help, "Where periods begin": `"site"` "counts from each site's own first `start`, to the second" | holds | random: the origin was the least start on the cameras' clocks in 1,500 of 1,500 |
| 2 | same: "so its first period begins as one of its cameras goes out" | holds | random: the origin was always a camera's own start, and period 1 never `NA`. Holds where the camera first on the wall is second in UTC: "one of", not "the first" |
| 3 | same: columns `"1"`, `"2"`, "the site's first period, its second, not a date" | holds | printed names in every case |
| 4 | same: column 2 is the site's own second period, begun `visit` days after its first `start` | holds | by hand in the cases; random, days in each period against intervals laid out by the second (the tables of 1 and 7 days among the first 400): 0 differ |
| 5 | same: "as wide as the longest site, gaps between its units included" | holds | a gap of three weeks gives `7 2.000012 NA NA 5 4.000012`, 6 columns |
| 6 | same: several years are better made one unit a year first | holds | follows from 5 |
| 7 | help, `"survey"`: "a site has a short visit in any period it had a camera out for only part of, so often at both ends" | holds | the same second-by-second count: 0 periods out in part and not short, 0 short and not out in part. A period is read on each camera's clock, as "Whose days" says: from -6 to -7 with an hour between them in UTC and none on the clocks, the week holds 7 days out and is not short |
| 8 | help, "Short visits": "With `min_share = 0`, the default, every visit is kept" | holds | the history's `NA` cells were those of the days in every case |
| 9 | same: "and `pk_history_days()` gives each visit's days out, so a fit can keep the short ones and let detection depend on them" | holds, reads whole | days in every cell with a visit; the example's fit with `p = ~ log(days)` runs |
| 10 | NEWS.md: "so its first period begins as one of its cameras goes out" | holds | copy of 2 |
| 11 | NEWS.md: "The columns are then the site's first period, its second and so on" | holds | 3 |
| 12 | article: "a site can have a short week at each end" | holds | F01_a: 3 days and 4 |
| 13 | article: "here only a site's last week is then short" | holds | rendered: 5 short weeks of 88, each its site's last; P01 and F01_a have none. The chunk's `stopifnot()` holds the same set |
| 14 | article: "The columns are the site's first week, its second and so on, not dates" | holds | rendered: 1 to 13 |
| 15 | article: "`pk_history_days()` gives the days a site had a camera out in each visit" | holds | rendered table; 9 |
| 16 | R/pk_history_days.R:48, example comment: "here only a site's last week is short" | holds | the example's output, the same 5 weeks |
| 17 | research/lessons.md: the claim stood in the help, NEWS, the article and the research file, and three rounds each found a condition it lacked | holds | the branch's log for the four files; the findings of rounds 1, 2 and 4 |
| 18 | same: "cut for what holds by construction (a site's first period begins as one of its cameras goes out)" | holds | 2 |
| 19 | same: try such a claim on a swap, a gap and two clocks | holds | the cut claim fails on these cases: `6 7 7 7 5.000012` with a gap, `7 6.958345 7 7` on two clocks |
| 20 | man/ against the roxygen | holds | roxygen2 in a copy: 25 help files, NAMESPACE and DESCRIPTION, no byte changed |
| 21 | copies of the cut claim in R/, man/, NEWS.md, vignettes/, research/records.md, README.md, CLAUDE.md above its conventions, data-raw/ | none left | searched for short visits, weeks and periods, last, first period, break, both ends, and each use of `from = "site"` |
| 22 | tests/testthat/test-pk_history_build.R:712: "the visits short of a full week are each site's last alone" | holds | said of its fixture: `a` third, `b` second, `c` none, `d` its only one |
| 23 | tests/testthat/test-pk_history_days.R:38: "one full week, then a short one" | holds | said of its second site; asserted beside it |
| 24 | research/records.md:354: "from the second 582 are, one a unit" | holds | said of one survey, read with one offset: 582 units, 582 weeks not whole in its table. The survey was not run again |

Total: 24 rows, 24 hold.

The article renders against the installed copy with every `stopifnot()` passing. The history, days and names test
files: 493 expectations, none failed, errored or skipped. Neither R file the commit touches is in a model's recovery
sources, so no logged bundle is out of date.
