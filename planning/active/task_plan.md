# Task: Backlog move 14: the species by units matrix, for richness (#131)

**If we do it:** the matrix `pk_fit_richness()` takes comes from the detection-record table by
one tested step, with what a unit is stated. **If we never do:** every user builds it by hand,
and two surveys' richness can differ by what each called a unit.

Batch 18 of `planning/backlog.md`: #59, one pull request.

## Decided at the gate

No plan gate in this pane: the coordinator's plan gate, or the owner at the resume, takes this
plan. The three questions #59 left to the gate are answered below, each from the code or a short
probe (`findings.md`). All are mechanism, decided here and reported, and nothing is left open. One
is seen by readers: the published article's definition of a unit becomes a site with all its visits.

**Its columns: one for each `site` in the table, and no argument to choose another.**

- The estimator takes units as independent, and a site's visits are not. The article already
  defines a unit as one station across its whole deployment.
- Any other unit is made first by `pk_history_units()`, as #59's decision 7 has it: `by` for a
  round of the survey, `cuts` for a season. `by = "visit"` makes each visit a unit, since it takes
  any column of the table (run on the example records: `site04 / site04-a`, `site04 / site04-b`).
  The help shows it and says what it costs. Periods of a number of days get no route: they are
  repeat looks at one site. After `cuts` or another `by`, `by = "visit"` is refused (the table
  already has `place`), so a visit within a season cannot be a unit; the help says so.
- Sites visited an unequal number of times become units of unequal effort. The help and the article
  say so, and that no survey here measures it.
- So #59's "three meanings of a unit" are tested through that step: a site, a visit, a season.

**An unknown cell: refused by default; `drop_unknown = TRUE` leaves out the sites that have one.**

- A cell is read as `pk_history_build()` reads one: 1 if any of the site's survey units detected the
  taxon, else unknown if any cannot say, else 0.
- The refusal counts the sites and names the taxa with the number of sites each is unknown at, so
  the caller can choose. Leaving a taxon out needs no argument: it is left out of `taxa`.
- `drop_unknown = TRUE` warns with the number of sites left out, of how many, as
  `pk_fit_occupancy()` does for a site with no visit. The help says a site where a fish could not
  be identified is not a random one to lose.
- With every site unknown somewhere, `drop_unknown = TRUE` refuses: there is no survey left.
- The matrix never holds `NA` (#59's decision 2).

**Its rows: the taxa the caller names, in `taxa`, with no default.**

- The table holds text, not ranks, so no rule here can tell a species from a genus, a code for a
  group, or the label of a set-up picture. The example bundle's taxa include `Setup_Pickup`; a
  default of every taxon would count it as a species.
- A name in no row of the table gives a warning and a row of zeros, and is left out of the count of
  unknown cells. By the history's rule it would be unknown wherever a unit could not say of anything,
  so a misspelt name would refuse the table, or drop sites with `drop_unknown = TRUE` (plan review).
  A name given twice, in either spelling of an accented
  letter, is one row, since two would count a species twice.
- The help says a genus beside its own species counts twice, and shows
  `setdiff(unique(x$taxon), c(NA, "Setup_Pickup"))`.

**What the cell holds is written once.** What a survey unit says of a taxon is lifted out of
`pk_history_build()` into a helper both functions call, and what `pk_history_build()` returns is
unchanged (#59's decision 5). `R/pk_history_build.R` is in no model's
recovery sources, so no logged run follows.

**The measurement is told both ways.** A 400-survey probe at seed 3 averaged, of 30 species:

| design | each visit a unit | each site a unit |
|---|---|---|
| 15 sites, 10 visits | 23.9, interval holds the truth in 74% | 29.0, 89.5% |
| 60 sites, 10 visits | 30.5, 91.5% | 31.6, 95.5% |

On average pooling is much closer with few sites, and a little further above the truth with 60, near
the 5% bar. **One pooled estimate is not more accurate:** over 700 more surveys its root mean square
error was 10.6 species against 8.9 at 15 sites and 5.8 against 4.9 at 60, and its interval was wider
(38 species against 25, and 19 against 14). What pooling buys is an interval that holds the truth
more often and an average that does not lean low where sites are few. The columns rest on that and
on the estimator's assumption, not on accuracy. The article says all of it. No guard or test asserts which side of the bar the 60-site average is
on.

## Phase 1: `pk_history_matrix()`

- [ ] Before building: the backlog's members re-check for batch 18, as /planning-init step 4 gives it
- [ ] Tests first, red (`tests/testthat/test-pk_history_matrix.R`):
  - a small table worked by hand, the only test that can see a defect in the shared helper: a taxon at some sites, a site with no detection as a column of zeros, a taxon with only `detected` 0 rows, a site of two visits and one of two replicates where only one detected it, a taxon in the table and not in `taxa` ignored; integer, 0 and 1, sites in text order, taxa in the order given
  - the unknown cell in its forms: an `NA` row for the taxon; a no-taxon `NA` row; unknown on one visit and detected on another (1); unknown on one and not detected on another (unknown). Refused with the counts and names; dropped with a warning; every site dropped (refused); none unknown and `drop_unknown = TRUE` silent
  - each row against `pk_history_build()` on a copy of the table whose visit and replicate are joined into `replicate` and whose `visit` is one label, so its one column is the site's pooled state: on the example records, the example bundle and a drawn table whose taxa have different rows, with unknown cells and unequal numbers of visits (in the bundle all five species have one row, so swapped rows would pass). Names in no row of the table are left out
  - a name in no row of the table, beside a unit with a no-taxon `NA` row at a site where another taxon was detected: a warning, a row of zeros, nothing refused or dropped
  - the three meanings of a unit: sites, `pk_history_units(by = "visit")`, `pk_history_units(cuts = )`
  - a repeat-visit survey from `pk_sim_richness()` written out as records gives the simulator's matrix with each site's visits pooled, and through `by = "visit"` the simulator's own matrix, rows and columns matched by names the test supplies (text order puts `site01 / 10` before `site01 / 2`). A new helper in `tests/testthat/helper-records.R` writes the many-species survey, a species never detected as rows with `detected` 0
  - `taxa` given twice, and in Latin-1 and UTF-8 in both locales: one row. Refused: `NA`, zero length, `NULL`, a factor, missing, and `""` or white space alone. Refused: two surveys in one table. A table with no rows: a matrix of the taxa by no columns, with no warning
  - the result goes into `pk_fit_richness()`
- [ ] `history_state()` in `R/pk_history_build.R`, lifted out of `pk_history_build()` with its lines kept as they are where they can be; every history of the example records and the example bundle (`visit`, `replicate`, 1, 7 and 14 days, both `from`s, `min_share` 0 and 0.5) `identical()` before and after, against a worktree of `origin/main`. Those tables hold no unknown row, no named row at 0 and no replicate, so drawn tables go through both trees too: one with `NA` and 0 rows, one from `records_from_array()` (`replicate = TRUE`, and `visit = "replicate"`), one from `records_from_catches()` (`count = TRUE`)
- [ ] `R/pk_history_matrix.R`: `pk_history_matrix(x, taxa, drop_unknown = FALSE)`; `pk_records_check()` first, one survey, names keyed by `match()`; help on what a unit is, unknown cells and which taxa are rows; an example on a simulated survey written out as records, and one on the example bundle, ending in `pk_fit_richness()` where iNEXT is installed
- [ ] `records_steps` in `R/records-columns.R` gains the file; `seealso` from `pk_history_build()`, `pk_history_units()`, `pk_fit_richness()` and `pk_sim_richness()` (roxygen only in the last two: no digest moves, and `test-recovery-bundle.R` shows it); `CLAUDE.md`'s list of functions above its marker, with its "All three are listed in `records_steps`"; `devtools::document()`; `pkgdown::check_pkgdown()`

## Phase 2: The two repeat-visit designs, measured both ways

- [ ] Before building: the backlog's members re-check for batch 18, as /planning-init step 4 gives it
- [ ] `data-raw/richness_units.R`, in the form of `data-raw/richness_range.R`: `repeat_visits` and `repeat_few` from `recovery_designs_richness()`, 2,000 surveys each from one seed written before the run, each survey fitted with every visit a unit and with each site's visits pooled by matrix arithmetic, not by `pk_history_matrix()`, which the digest does not hold (Phase 1's simulated survey ties the two). Nothing is added to `R/recovery-richness.R`. For each design and form: units, species observed, mean, bias, its Monte Carlo error, the standard deviation and root mean square error, the share of surveys where the pooled estimate is the closer, how often the interval holds 30 and its median width, the coverage estimate against the survey's own, the share flagged
- [ ] A pooled unit's own sample coverage is worked for a pooled unit: a species is detected at a site with probability `psi * (1 - (1 - p)^visits)`, not the simulator's `psi * p`
- [ ] It stops unless the two forms observe the same species in every survey (shown red by hand). It prints its visits-as-units means beside `recovery_richness.rds`'s rows and does not stop on them: the driver runs both scripts side by side, so after a change to richness's code that bundle is the old one
- [ ] `tests/testthat/test-recovery-bundle.R` holds `inst/vignette-data/units_richness.rds` two ways, as it holds the range bundle: the digest of richness's sources and the script; and, anywhere, its facts against the designs' own, its derived columns, its visits-as-units means within 4 combined Monte Carlo errors of `recovery_richness.rds`'s, and the claims the article makes, each well inside what was measured
- [ ] `data-raw/runs_list.tsv` gains the run and `data-raw/runs_compare.R` the key its table needs; `data-raw/runs_collect-check.sh` still passes
- [ ] Commit the code, then run it on the machine the other bundles name (about half a minute by the probe), logged as `data-raw/logs/richness_units/<yyyymmdd>_i131_richness_units_pooled.txt` with a `README.md` as `richness_range`'s. If the 15-site answer does not hold (the pooled average closer to 30 than the visits', by more than 4 combined errors, and its interval holding 30 more often), stop and read the choice of columns again before writing a word of it

## Phase 3: Article, research, NEWS, mutation rows

- [ ] Before building: the backlog's members re-check for batch 18, as /planning-init step 4 gives it
- [ ] `vignettes/richness.Rmd`, every number computed from the bundle and held by a `stopifnot()`:
  - "A unit" says what `pk_history_matrix()` makes one: a site for as long as it was surveyed, its visits together, and that repeat visits to a site are not units of their own
  - "What does one survey look like?" gains the sentence on where the matrix comes from
  - the answer's bullet on the 15 sites says each visit was counted as a unit, and gives the pooled average beside it, as closer on average
  - "The same sites visited again" is reworded from its first sentence and gains a small table of the two designs both ways: pooled is much closer on average at 15 sites and a little further above the truth at 60; its interval holds the truth more often and is wider; one pooled estimate varies more; and the share of fits flagged. It points to "takes three things as given", which already says why
  - "What was not tried?" loses its fifth thing ("Five things" becomes "Four things"), and the one on units of different sizes adds sites visited an unequal number of times
  - the setup comment that names the bundles' scripts, and "Data", which gives one build date for results that now come from three bundles
- [ ] Render it from an install of the branch in a scratch library, look at each changed passage and table, and run `test-references.R` on the edited lines
- [ ] `research/records.md`: a short section on the matrix (columns, unknown cells, rows, and why) and the header's dates and issues. It is past the research check's length, so it ends no longer than it began
- [ ] `research/recovery.md`, "Repeat visits" in the richness section: the pooled numbers and their log
- [ ] `NEWS.md` under a development heading: `pk_history_matrix()`
- [ ] `data-raw/recovery_mutate.R`:
  - re-point the rows whose source moved: six `history-*` and five `hist-count-*` rows quote the lines around `history_state()`, and three `records-steps-*` rows quote the list. `history-own-row-ignored` still matches after the lift, but its replacement names `silent`, which would be out of scope: it would fail on a missing object and count as noticed. Plant it in the helper instead, and check every replacement names only what is in scope
  - add a row for each new test's defect: visits left as columns, a site with no detection dropped, unknown read as 0, unknown over detected, sites with an unknown kept, taxa dropped in their place, the warning silent, a repeated name kept twice, a name never seen not warned of, a name never seen counted as unknown, every site dropped let through, two surveys let through, the step missing from `records_steps`
  - the header's list of row groups gains this one
  - check every row's source against the tree without running any, before running rows by id
- [ ] `/code-check branch`, its fixes in, `main` merged in (an open pull request also edits `research/records.md`, `data-raw/recovery_mutate.R`, `research/lessons.md` and `NEWS.md`), before the mutation rows run
- [ ] The rows on the touched files run by id with `--workers=8`, logged as `<yyyymmdd>_i131_recovery_mutate_matrix.txt`, all noticed. Not the whole table: no model's source changes. A row that runs the fish-reader tests needs knowledge 0.22.0 or later in the library it tests against (a private one if the shared one is in use)
- [ ] `data-raw/bayesian_alignment_check.R` run once at the end: its rows cite lines of files this branch edits
- [ ] `research/lessons.md`: what the branch learned, under its topic

## Plan review

`review-plan.md`: 13 findings, all folded in above. The one Blocker was the rule for a name the
table never holds.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the matrix by a table worked by hand, by each row's agreement with the
history of the same taxon, and by a simulated survey that comes back as it was drawn; the shared
helper by every history unchanged against `origin/main`; the measurement by its agreement with the
logged recovery run. The suite split by file group and run side by side, never serially, `lintr`
compared with `origin/main` by file and line, `R CMD check`, and `pkgdown::check_pkgdown()`. The
pull request says `Bump: minor`, and closes #59 and #131.
