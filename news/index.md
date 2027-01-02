# Changelog

## peek (development version)

- [`?pk_diag_gof`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)
  and
  [`?pk_fit_multiscale`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  say what a multi-scale fit’s goodness-of-fit check does not see: DNA
  that is likelier in some sites’ samples than in others’ where the fit
  gives every site one value. Its statistic counts the samples with each
  number of positive replicates over all the sites together. The
  [multi-scale
  article](https://newgraphenvironment.github.io/peek/articles/multiscale.html)
  has how often such surveys failed it
  ([\#81](https://github.com/NewGraphEnvironment/peek/issues/81)).

## peek 0.12.0

- `pk_history_build(replicate = TRUE)` numbers a site’s visits and a
  visit’s replicates by position, so the array is as wide as the site
  with the most visits, not as the number of labels in the survey: 30
  sites of 4 samples and 3 PCRs, each with an id of its own, give 30 x 4
  x 3 where they gave 30 x 120 x 360. **This changes what a script gets
  back:** the array’s columns and slices are named `"1"`, `"2"` and so
  on, no longer by label, and the labels are in two attributes, `visits`
  and `replicates`. Find a sample by its label there, and rebuild from
  them any `sample` or `replicate` covariate that was built by the old
  columns; the help page shows how
  ([\#27](https://github.com/NewGraphEnvironment/peek/issues/27)).
- New
  [`pk_records_pcr_long()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_long.md)
  and
  [`pk_records_pcr_wide()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_wide.md)
  read eDNA results into detection records: a file with a row for each
  PCR, or one with a row for each water sample and a column for each
  PCR. Both read a CSV or an Excel workbook (with readxl installed),
  with the columns named by argument. A PCR run for no species has no
  row, and a species not run in a PCR that another was is unknown there,
  never a zero
  ([\#27](https://github.com/NewGraphEnvironment/peek/issues/27)).
- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  reads a bundle whose files open with a byte-order mark before a quoted
  header, which it refused
  ([\#27](https://github.com/NewGraphEnvironment/peek/issues/27)).

## peek 0.11.2

- [Get
  started](https://newgraphenvironment.github.io/peek/articles/peek.html)
  opens with what it is for: on one simulated survey, the share of sites
  where a species was photographed, the share peek estimates and the
  share it was at. It is built on a survey that ships with the package,
  so every line it shows can be run, and it draws the records beside the
  detection history they become
  ([\#47](https://github.com/NewGraphEnvironment/peek/issues/47)).

## peek 0.11.1

- [`?pk_fit_occupancy`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  and
  [`?pk_fit_multiscale`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  say which sites the fitted values are of where a site was left out for
  having no visit or no sample: those of `fit$states$site$site`, in that
  order, with an example that puts them back beside the sites passed in
  ([\#145](https://github.com/NewGraphEnvironment/peek/issues/145)).
- [`?pk_diag_gof`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)
  says when the c-hat of an occupancy or a multi-scale fit measures
  nothing: with many visits one rare detection history can carry it, and
  with many replicates a sample one rare count of positives can. Read
  the p-value there
  ([\#166](https://github.com/NewGraphEnvironment/peek/issues/166)).

## peek 0.11.0

- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  takes a fix for pictures of one camera that were also filed under
  another: `field` `drop_files`, with the first and last file names of
  the run as `from` and `to`, leaves the run out of the deployment the
  fix names. File names are put in the order of their numbers, and the
  read stops where that is not the order the pictures were taken in. A
  check, `read_fixes_files`, counts the pictures left out
  ([\#162](https://github.com/NewGraphEnvironment/peek/issues/162)).
- A new check, `time_shared_pictures`, finds such pictures: it counts
  the pairs of deployments that hold a picture of one file name at one
  second, whole minutes left out, and names the first five
  ([\#162](https://github.com/NewGraphEnvironment/peek/issues/162)).

## peek 0.10.0

- New
  [`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md):
  a table of detection records with several taxa read as one species,
  for a survey that could not always tell them apart, such as bull trout
  and Dolly Varden. A unit that detected any of the names is a
  detection; otherwise it is unknown where any of them is unknown.
  Counts are added, and histories, catches and the species matrix all
  read the pool
  ([\#161](https://github.com/NewGraphEnvironment/peek/issues/161)).
- The package’s tests run their files side by side, with one thread each
  unless the caller sets the number. No code change
  ([\#151](https://github.com/NewGraphEnvironment/peek/issues/151)).
- The files of the repository’s pre-commit hook are left out of the
  built package.

## peek 0.9.0

- New
  [`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md):
  the species by units matrix
  [`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
  takes, from a table of detection records. A unit is a site with all
  its visits read together; make another unit, such as a site in one
  season, with
  [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
  first. A table in which a site cannot say whether a taxon was detected
  is refused, or those sites are left out with `drop_unknown = TRUE`
  ([\#59](https://github.com/NewGraphEnvironment/peek/issues/59)).
- The article on richness measures what that choice of a unit does where
  the same sites are visited again. With 15 sites visited 10 times each,
  the average of the estimates is much closer to the truth than with
  each visit as a unit, though the estimates vary more from survey to
  survey
  ([\#59](https://github.com/NewGraphEnvironment/peek/issues/59)).

## peek 0.8.0

- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  returns the pictures it dropped as `attr(x, "dropped")`, one row each:
  the deployment, the picture, its time, taxon and count, the reason
  (`orphan`, `no_timestamp`, `no_name`, `outside` or `model_only`), and
  for one outside its deployment, whether it was before the start or
  after the end and by how many days
  ([\#126](https://github.com/NewGraphEnvironment/peek/issues/126)).
- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  takes a fix for a camera whose clock reset: `field` `timestamp`, with
  the time the camera wrote on one picture as `from` and its true time
  as `to`, moves the deployment’s pictures by the difference. Two
  optional columns, `window_from` and `window_to`, limit it to a part of
  them, and a check, `read_fixes_timestamp`, counts the pictures moved
  ([\#153](https://github.com/NewGraphEnvironment/peek/issues/153)).

## peek 0.7.0

- [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  with `visit` a number of days,
  [`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
  by day or week and `pk_history_units(cuts = )` begin a day at midnight
  on the cameras’ clock where the table’s column `utc_offset` gives it,
  as `pk_records_wi(utc_offset = )` writes it. **A table read with an
  offset now gives a different history, tally and cut**: the ones its
  cameras’ own dates give, and the same as a read with no offset. Drop
  the column to have UTC days. An offset that is not a number, lies
  outside -12 to 14 hours or differs within a survey unit is refused. A
  table with no such column is counted as before
  ([\#125](https://github.com/NewGraphEnvironment/peek/issues/125)).
- [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  gains `from`: `"site"` counts periods from each site’s own first
  `start`, so its first period begins as one of its cameras goes out.
  The columns are then the site’s first period, its second and so on.
  The default, `"survey"`, is one calendar for every site, as before
  ([\#123](https://github.com/NewGraphEnvironment/peek/issues/123)).
- New
  [`pk_history_days()`](https://newgraphenvironment.github.io/peek/reference/pk_history_days.md):
  the days each site was out in each visit, a matrix with the rows and
  columns of the history, for detection that depends on them
  (`p = ~ log(days)`)
  ([\#122](https://github.com/NewGraphEnvironment/peek/issues/122)).
- The help page of
  [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  says which species a code hides as knowledge decides it from 0.22.0.
  **With that version and its code table the reader writes more rows
  with `detected` `NA`**: a fish nobody identified hides every species,
  and a char recorded as a hybrid, as either of two species or with no
  species hides Dolly Varden as well as bull trout. The reader’s own
  code is unchanged
  ([\#159](https://github.com/NewGraphEnvironment/peek/issues/159)).

## peek 0.6.0

- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  takes the cameras’ offset from UTC, `utc_offset` (hours, negative
  west: one number, or one for each deployment), and moves the times to
  UTC as the read’s last step. The table gains a column `utc_offset`,
  `NA` where none was given, a check says so, and another flags an
  offset more than 4 hours from its longitude’s. A script that goes from
  this reader to
  [`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
  now stops until it gives the offset, since a camera’s own clock read
  as UTC was moved by longitude twice; moving the times by hand no
  longer lifts the stop, so read the bundle again with `utc_offset`. A
  table bound with [`rbind()`](https://rdrr.io/r/base/cbind.html) to
  another reader’s now needs the column too. Read with the offset,
  histories, units and effort count UTC days
  ([\#125](https://github.com/NewGraphEnvironment/peek/issues/125)).

## peek 0.5.0

- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  gains `model_only`: `"drop"` leaves out the detections only Wildlife
  Insights’ model identified, before the rows of one second become one,
  and the check `rec_model_only` counts them. The default, `"keep"`,
  reads every bundle as before.

## peek 0.4.2

- A visit or replicate label in Latin-1 beyond ASCII builds a history,
  where it stopped
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  with `invalid multibyte string` in a UTF-8 locale. In a C locale one
  name spelled in Latin-1 in some rows and in UTF-8 in others is one
  name in every step after the read: a detection is no longer lost to
  `NA`, a day’s effort is counted at one site, and a survey unit is one
  unit to
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
  and
  [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md),
  which name it once by the characters of its first row. In a Latin-1
  session, text of unknown encoding is sorted as the Latin-1 it is.

## peek 0.4.1

- The steps after the read take names beyond ASCII of unknown encoding,
  as [`read.csv()`](https://rdrr.io/r/utils/read.table.html) returns
  them: a history whose first site is “Rivière”, or an event grouping or
  effort tally whose first survey is, no longer stops at a sort. One
  name spelled in Latin-1 in some rows and in UTF-8 in others is one
  name there, in a UTF-8 locale.

## peek 0.4.0

- [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
  makes a detection history’s rows units larger than a deployment: a
  place in one round of the survey, named by a column such as an event
  name, or a place in one period of each year, cutting deployments at
  days such as 1 April and 1 October.
- [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  gains `min_share`, which leaves out a visit of a number of days that a
  site was out for less than that share of, such as a camera’s first two
  days of a week. It is 0 by default, so every history is built as
  before.

## peek 0.3.0

- A removal fit’s goodness of fit has a second row, `gof_sites`, which
  compares each site’s catch on each pass with the fit. It sees a
  capture probability that differs among sites, which the pooled `gof`
  row sums away, and it runs at two passes, where `gof` cannot.
  [`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)
  returns a row for each statistic a model has.
- The [multi-scale
  article](https://newgraphenvironment.github.io/peek/articles/multiscale.html)’s
  conditions reach occupancy above 50%, where a site holding the species
  gives a positive more often: at least 96% of the time at 60% occupancy
  and 98% at 70%.

## peek 0.2.0

- [`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
  turns detection records into the times of day
  [`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
  takes, from each site’s position: anchored to sunrise and sunset by
  default, or by the mean sun, with no time zone needed. Detections with
  no time, or on a day with no sunrise, are left out and counted.
- `citation("peek")` cites peek by its Zenodo concept DOI,
  10.5281/zenodo.24726219, which resolves to the newest release.

## peek 0.1.0

- The first release: peek turns detection records from any survey into
  what was there and how often it was missed, and each estimate comes
  back with the checks that say whether it can be read.
- Five estimates, each with a simulator that draws surveys from known
  values and an article that shows how close the estimate comes and
  where it breaks: [occupancy from repeat
  visits](https://newgraphenvironment.github.io/peek/articles/occupancy.html)
  ([`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)),
  [occupancy from samples and
  replicates](https://newgraphenvironment.github.io/peek/articles/multiscale.html),
  such as eDNA samples run as several PCR replicates
  ([`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)),
  [abundance from removal
  passes](https://newgraphenvironment.github.io/peek/articles/removal.html)
  ([`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)),
  [activity overlap from detection
  times](https://newgraphenvironment.github.io/peek/articles/overlap.html)
  ([`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)),
  and [species richness and sample
  coverage](https://newgraphenvironment.github.io/peek/articles/richness.html)
  ([`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)).
- Every fit returns its estimates, each with an interval where it has
  one, and a row for each of its checks, such as convergence, an
  estimate stuck at a boundary and goodness of fit. A failed check is a
  row, never an error, and a check that does not apply is a row that
  says why. The two occupancy fits also give the probability that each
  site holds the species, given what was found there.
- Each estimate is tested on every build against simulated surveys. On
  the surveys inside its stated conditions, the average estimate of a
  probability falls within 2 percentage points of the truth (a count
  within 5% of it), and where an estimate has an interval, its 95%
  interval holds the truth in at least 90% of surveys. Each article
  names the surveys outside those conditions and what goes wrong there.
- [From detection records to a
  history](https://newgraphenvironment.github.io/peek/articles/peek.html):
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
  checks the detection-record table,
  [`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md)
  groups detections into independent events,
  [`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
  counts effort, and
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  builds the detection histories, replicates and catches that the
  occupancy, multi-scale and removal fits take.
- Two readers:
  [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  reads electrofishing passes from the files the knowledge package
  writes from the provincial electrofishing export, and
  [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  reads [a Wildlife Insights camera-trap
  download](https://newgraphenvironment.github.io/peek/articles/wildlife-insights.html).
  Each reader’s output was compared with the tables in use before it,
  and every difference has a cause.
