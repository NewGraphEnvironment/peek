# Code-check round 4 (enumeration), branch for #47

Reviewed at `51e9bab` against `origin/main`. Line numbers are that commit's.

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 142 headings. 16 sections read, without their evidence blocks and each cut at about 2,600
  characters: Moving prose into a code chunk; A `data-raw/` script must load the source tree; Regenerated binaries
  churn git; Tests that silently do not run; A `skip_if_not()` skips only its own block; A duplicate knitr chunk label;
  as.POSIXct on a Date; ggplot2 legends and labels; `paste()` with a zero-length argument; Under `R CMD check`, tests
  run from a temp dir; `sort()` and `order()` collate; `match()` treats NA as a matchable VALUE; `tolerance` in testthat
  is RELATIVE; A `pkg::` call in a test; `c()` dispatches on its first argument; knitr and pandoc rewrite a caption.
  126 not read.
- code-check-shell.md: 81 headings, no section read (the diff adds no shell).
- code-check-spatial.md: 103 headings, no section read (the diff has no spatial code).
- code-check.md: 39 headings. The prose of all 14 mechanisms, without table rows. 25 not read.
- index, diff and changed files read from file. Of the index, long lines were cut, and for part of the R file and all
  of shell, spatial and general only the headings and bulleted first lines were read.

## Clean

No row of the set is false of its source, and no guard was found that lets its sentence be false. None of the places
rounds 1 to 3 changed holds a defect.

Three wordings were weighed and left, since each is loose and true:

- Row 70, "the rest of the pipeline keeps apart": a history writes `NA` for both "not surveyed" and "cannot say", as the
  page itself says at row 92. The steps together do keep the three apart: effort and `pk_history_days()` separate a
  camera that failed from one that was not out, and the history separates `NA` from 0. The sentence is on `main` in the
  same words.
- Row 91, "three sites' last five": `site07` and `site12` had no usable camera in two of the five weeks shown. The page
  defines a history's row as visits "detected, not detected or not made", so the five are still that row's last five.
- Rows 20 and 21, "held to the design it was drawn from": the test holds four of the design's five facts (sites, visits,
  occupancy, detection) and not `turnover`, which round 3 measured. These comments name no wider set, and the rows
  under them are the detection and weeks ones. The script itself stops unless `turnover` is 0.

## The set

"File" is the shipped survey read with the branch's install; "page" is the rendered page; "test run" is
`test-records_start.R` in a scratch export of HEAD (4 tests, 27 expectations, none failed or skipped).

| rows | checked against | verdict |
|---|---|---|
| 1 | `_pkgdown.yml` and the article's file name, as on `main` | true |
| 2 | the script's read of `long_weak`; the script run again | true |
| 3 | unchanged text, re-wrapped; `occupancy.Rmd`'s title and `description:` | true |
| 4 | heading, the form earlier releases were cut from | no claim |
| 5 | page's opening: 42%, 52%, 52% | true |
| 6 | visible chunks run alone by `Rscript` in an empty folder; second figure | true |
| 7 | script, and the article's two reads of the file | true |
| 8 | `recovery_designs_occupancy()$long_weak`: standard; 86% of occupied sites detected in 12 visits, 80% needed; 6 sites missed | true |
| 9 | file: one unit a site, but `site12`, whose second unit follows the first at the same instant | true |
| 10 | script; file: events of 1 to 5 pictures, gaps 0.4 to 15 minutes | true |
| 11 | file: `site07`, `site21`, `site44` end at 10 weeks, `site12`'s first unit too; 56 sites have 12 visits and 4 have 10, which is 5 whole fortnights | true |
| 12 | `set.seed(20261231)` and the plan's record of when it was fixed | true |
| 13 | heading of the usage block | no claim |
| 14 | `str()` of the file's `truth` | true |
| 15 | script's `identical()` of the whole matrix and the site names; run again in a scratch export, same checksum | true |
| 16 | `weekdays()` of the first start | true |
| 17 | script's `runif()` bounds; gaps in the file | true |
| 18 | `site12-b`: weeks 11 and 12, `detected` `NA` | true |
| 19 | the condition above the message | true |
| 20-21 | the three rows and the test's first block | true (see above) |
| 22 | defect planted in the scratch export: 1 match, the first test red | true |
| 23 | the same: 1 match, the first three tests red | true |
| 24 | the same: 1 match, the last test errors | true |
| 25 | `system.file()` evaluated after `load_all()`: source path under `globalenv()`, empty under `baseenv()`; `knitr::purl()` output holds the hidden chunks | true |
| 26 | script | true |
| 27 | first block: table check, psi, p, number of sites, weeks | true |
| 28 | `expect_setequal(truth$z, c(0, 1))`; file: 31 and 29 | true |
| 29 | second block: no site without deer has a 1; 60 by 12 | true |
| 30 | assertion below it; file: 6 such sites | true |
| 31 | third block: each state's assertion reads the 20 drawn sites | true |
| 32 | assertion's own rule; file: 3 sites | true |
| 33 | one row, `site12-b`; `site12-a` has no `NA` | true |
| 34 | assertion, now on the 20 drawn sites | true |
| 35 | file: 10 visits each; 80.3% at 10 visits against the rule's 80% | true |
| 36 | the header pattern, over the article's 17 chunks: 7 are visible | true |
| 37 | `knitr::purl()` run on the article | true |
| 38 | fourth block; row 24's defect turns it red | true |
| 39 | `test_path()` and `system.file("doc", ...)`; the installed half not run here: the progress record has this test run, not skipped, under `R CMD check` | true |
| 40 | as row 25 | true |
| 41 | front matter | no claim |
| 42 | page's title and its index entry agree; the description against the page's steps | true |
| 43 | article's two `readRDS()` calls; script | true |
| 44 | fourth block of the test; visible chunks run alone | true |
| 45 | "fit-check": the estimates, the share seen and the share held are each `identical()` to the opening's; the records and the history are held in "states" and "history-check" | true |
| 46 | guard `all(truth$z[saw] == 1)`; file: 0 sites seen without deer | true |
| 47 | guard; 51.6% against 51.7%, where 41.7% was seen | true |
| 48 | guard; the 6 missed sites have 12 visits each, none of the four cut sites among them | true |
| 49 | guard within 3 points: 34.9% and 67.9% | true |
| 50 | file: 25 of 60 | true |
| 51 | file: 31 of 60; 6 missed, each watched 12 weeks | true |
| 52 | fit run again: 51.6%, 34.9% to 67.9% | true |
| 53 | file's `truth` | true |
| 54 | as row 47 | true |
| 55 | 300 other surveys of the same design: 97% land farther off than this one; mean interval 35% to 65% | true |
| 56 | PNG: filled square, filled dot with a line, open circle, dashed line through three rows | true |
| 57 | PNG: three rows, 0% to 100% | true |
| 58 | fragment of row 59 | judged there |
| 59 | rendered alt text: 42%, 52%, 35% to 68%, 52% | true |
| 60 | example, both kinds the package reads | true |
| 61 | `pk_history_build()`'s 1, 0 and `NA` | true |
| 62 | definition | true |
| 63 | accepted, as on `main` | true |
| 64 | heading | no claim |
| 65 | `pk_records_check()`, run first by every later step | true |
| 66 | the table's definition of a row | true |
| 67 | visible chunks run alone | true |
| 68 | file: 60 sites, 12 weeks at most, psi 0.5, p 0.15, one taxon | true |
| 69 | a table with four faults planted: one error that lists them all | true |
| 70 | `pk_history_build()`, `pk_history_days()`, `pk_effort_tally()` | true (see above) |
| 71 | the chunk's code; file | true |
| 72 | printed rows: `site05` with no picture, then three of `site06` | true |
| 73 | file: nothing after week 10 at the three sites | true |
| 74 | file: `site07`, `site21`, `site44`, 10 weeks | true |
| 75 | file: `site05` is one row, no taxon, `detected` 0 | true |
| 76 | file: one row with `detected` `NA` | true |
| 77 | file: `site12-b`, weeks 11 and 12 | true |
| 78 | heading | no claim |
| 79 | file: 164 | true |
| 80 | `pk_events_group()`: the gap is from the previous detection | true |
| 81 | file: gaps inside a burst at most 15 minutes, the next over 95 hours | true |
| 82 | run: 48 | true |
| 83 | run: 131 | true |
| 84 | heading | no claim |
| 85 | run: 4,998, which is 60 x 84 less 3 x 14, so `site12`'s last 14 days are in it | true |
| 86 | `pk_effort_tally()` and `pk_history_build()` under three machine time zones, identical | true |
| 87 | `records_clock()` as both functions use it; the `utc_offset` column `pk_records_wi()` writes | true |
| 88 | heading | no claim |
| 89 | `pk_fit_occupancy()`'s model | true |
| 90 | `visit` takes any whole number of days | true |
| 91 | printed columns 8 to 12 of 12 | true (see above) |
| 92 | printed rows; file | true |
| 93 | PNG: `site01` to `site20`, both panels | true |
| 94 | PNG: grey and orange bars, points; file: gaps in minutes | true |
| 95 | PNG: 1 dark, 0 grey, `NA` on white, `site07` and `site12` in weeks 11 and 12 | true |
| 96 | PNG: 12 lines, at the start of each week | true |
| 97 | PNG | true |
| 98 | PNG, and the guard that matches weeks with a picture to cells of 1 | true |
| 99 | the `setequal()` below it, on the 20 drawn sites | true |
| 100 | file: `site04`, `site05`, `site18`, `site20` held deer and have no picture | true |
| 101 | file: no 1 at those four nor at any drawn site with no deer, `site12` included | true |
| 102 | heading | no claim |
| 103 | `fit$states$site`: 17% at a site with no detection, adding to 5.9 sites where 6 were missed | true |
| 104 | pooled share of weeks with a detection at the sites that showed deer: 16% | true, as accepted |
| 105 | `DESCRIPTION`: unmarked is suggested; printed output | true |
| 106 | the line below it: 0.417 | true |
| 107 | the line below it: 0.517 | true |
| 108 | guard, as row 104 | true |
| 109 | `pk_fit_occupancy()`'s parameters | true |
| 110 | page and fit: 42%, 52%, 52% | true |
| 111 | fit: 13%; `truth$p`: 15% | true |
| 112 | `occupancy.Rmd`: 2,000 surveys a design; its sections on how close and where it breaks | true |
| 113 | heading | no claim |
| 114 | guard: 2.0 points against a tenth of 33 | true |
| 115 | run: 6 visits; 23% where it was 13% | true |
| 116 | definition of detection | true |
| 117 | fit's parameter; guard of row 114 | true |
| 118 | run: 54% where it was 52% | true |
| 119 | lead-in | no claim |
| 120 | small PCR table run with `visit = "replicate"` | true |
| 121 | the same: one row for each site on each visit | true |
| 122 | the same with `replicate = TRUE`: 2 by 2 by 2; `pk_fit_multiscale()`'s `y` | true |
| 123 | heading | no claim |
| 124 | `NAMESPACE`: two readers; the two readers' documentation | true |
| 125 | `history_state()` | true |
| 126 | `history_state()`: with no such row the unit reads 0 | true |
| 127 | small table with a camera set two days before a week ends: a visit, 2 days | true |
| 128 | the same with `min_share = 0.5`: that visit `NA`; `pk_history_days()`: 2 and 7 | true |
| 129 | `taxon` takes one string | true |
| 130 | `pk_history_matrix()` run; `pk_history_times()`'s documentation | true |
| 131 | small table run with `count = TRUE`; `pk_fit_removal()`'s `y` | true |

Rows walked: 131 of 131.

**What the list script leaves out**, walked too: text in code that a reader sees or a run prints. The first figure's row
labels and axis title, and the second's panel titles, legend and axis title, match the PNGs. The script's two closing
lines, printed again, give 200 rows, 60 sites, 164 pictures, 36 no-taxon rows, 25 seen and 31 held. The test's skip
message matches the two places it looks. No sentence or comment was missed.

**Copies searched for**, in the tracked files outside `planning/`: the article's old title and description; the old
survey (8 weeks, 30% detection, five weeks, last three weeks, its seed, "simulated when the article is built"); "two
history shapes"; "does not build detection times"; "counts any part of a period"; and every mention of the article, its
page or its file. None is stale. The old title stands once, in `NEWS.md`'s section for a released version, which is
history. The seed's other use is `records_example.R`'s own, and 30% detection in `occupancy.Rmd` is that article's own
survey.

**Private text**, searched in the added lines for home paths, local addresses, credentials and email addresses: none.
