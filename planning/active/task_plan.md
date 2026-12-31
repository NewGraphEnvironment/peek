# Task: Read the fish camera sets into detection records (#28)

`andreafsky_to_wi.R`, `bruv_to_wi.R` and `lhoste_to_wi.R` in the first-user repo convert three published fish datasets into Wildlife Insights tables, so the course's chapter can run on them. The detour loses what those tables cannot say: an hour the video feed was down, and a species nobody counted that season.

## Context

The four datasets come in three unrelated forms: two Darwin Core archives (baited video), one long
CSV of hourly counts (a weir) and one Excel workbook (an underwater camera trap). Every published
file was read for this plan; the counts are in `findings.md`, "What the sources hold". Four of them
shape the reader below:

- **An archive's `eventID` does not always name an event.** One archive leaves it empty and holds the
  drop inside `occurrenceID`; the other uses one `eventID` in up to three campaigns, so 514 ids are
  567 drops.
- **Its core event file has lost rows.** 74 of those 567 drops have no event row at their own date,
  and 21 event rows carry an id some other campaign's drop used. The current converter reads an
  event as empty only where its id is in no occurrence, so it misses those 21 empty drops.
- **`eventDate` means two things.** In one archive it is the event's; in the other each record has
  its own instant, so one drop has many.
- **Clock times are not all placed in UTC.** 4,839 of 33,851 records in one archive carry no offset,
  and the other writes `Z` on what are local clock times (hours 06 to 15 in Western Australia).

## Decided at the gate

Owner, 2026-11-16 (#2's gate) and 2026-11-27 (this issue's), as the issue body holds them: the table
is fixed; times are UTC; all the datasets are published; one Darwin Core archive reader and one
reader each for the weir and the underwater camera traps; the 2,520 weir rows dated 2021-02-21 to
02-27 are left out, named in the checks, and never moved.

Mechanism, decided in this plan (one line of why each):

1. **Arguments:** `pk_records_dwca(dir, survey, event = "eventID", site = NULL, dates = c("event",
   "record"), empty = c("none", "unknown"), drop = NULL, utc_offset = NULL)`. `dir` is the archive as
   unzipped, as `pk_records_wi()` takes its bundle.
2. **`visit` is the event**, named by the terms in `event`, their values joined by `:`, or by a
   function of the occurrence table that returns one name a row. *(Review B1:)* with an Event core
   every term must be in the event file too, since an empty event is named from there, and a function
   is refused; the function form is for an Occurrence core. The calls on the two archives:
   `event = function(o) sub("_[^_]+$", "", o$occurrenceID), dates = "record"` for the first;
   `event = c("eventID", "eventDate"), utc_offset = 8, drop = c("08 - failed:2020-06-02T11:36:36Z",
   "11 - failed:2020-06-02T11:55:55Z")` for the second, where the pair names 567 drops with fish and
   146 event rows without. The campaign (`collectionCode`) cannot be a key: the event file lacks it.
3. **An event holds one date, one site and one offset, or the read stops** *(B1, G2, G3)*, naming the
   event and the argument that settles it: two `eventDate`s under `dates = "event"`, two sites, or
   two offsets, a missing one beside a number included. `pk_records_check()` sees none of the last two.
   *(G1:)* an occurrence links to its event row by `coreid`. Its own value is used where filled,
   otherwise the event row's; where both hold a date and they differ, that event row is used for
   nothing, and the checks count it.
4. **`site` is the event's coordinates, written in full**, as `pk_records_fdis()` writes a UTM point;
   `site` names other terms (`locality`, `locationID`) instead. *(G2:)* an event with no coordinates,
   or none of its `site` term, is its own site, and the text `NA` is no value: 154 of the second
   archive's 639 event rows have it for a locality. Grouping nearby drops stays with
   `pk_history_units()`.
5. **`start`, `end` and `time`:** with `dates = "event"` the event's date or interval is `start` and
   `end`, and `time` is `NA`. With `"record"` each record's instant is its `time`; `start` and `end`
   are the event row's interval where it has one, and a record outside it stops the read, otherwise
   the first and last of the event's records, absent ones included, which the help page calls a floor
   on its length *(G9)*. A date with no clock time runs from its first second to its last, and a
   record so dated has `time` `NA`; a record dated by an interval under `"record"` stops the read.
   *(G4:)* the forms read are `YYYY-MM-DD`, `YYYY-MM-DDThh:mm`, with `:ss` and a fraction or without,
   each time with no offset, `Z`, or `+h`, `+hh`, `+hhmm`, `+h:mm`, `+hh:mm` (the first archive writes
   `+9:30`), and two of these joined by `/`. Any other filled value stops the read, a year, a month or a
   shortened interval end (`2020-01-01/03`) by name. A filled `eventTime` is not read, and the checks say so.
6. **`taxon` is `scientificName` as written.** Taking the authorship off by its own column was
   measured and makes things worse: one archive fills that column on 23,713 of 43,049 rows, so 154
   names became 217. `pk_records_pool()` joins spellings. *(G5:)* a record with no name is dropped and
   counted, and an event left with only such records gets a no-taxon row of `NA`, never 0.
7. **`detected`**, settled for each event and taxon before rows are added *(B2)*: a record is absent where
   `occurrenceStatus` is `absent`, in any case, or its quantity is 0, and present otherwise; another
   status word stops the read, and so does `absent` with a count above 0 *(G5)*. Where any record is
   present, the present ones are kept with their times and the absent ones counted in the checks;
   where all are absent, one row with `detected` 0 and `time` `NA`.
8. **`count`** is `individualCount` where filled, else `organismQuantity` where its type is
   `individuals`, else `NA`; the zero test of 7 reads the same field. Rows of one taxon in one event
   (and one instant, with `"record"`) are added: each Darwin Core record is a different set of
   animals. One unknown count makes the sum `NA`.
9. **An event row with no occurrence is a visit that found nothing** (open decision 4). The match is
   on the event's id **and** its date where both files hold one. An event that is another's
   `parentEventID` and has no occurrence of its own is not a visit; one with occurrences is *(G1)*.
10. **`drop` names visits to leave out** (one archive has two called "failed"); each must exist, and
    the checks count them.
11. **`effort`** is `sampleSizeValue` in `sampleSizeUnit` where filled; both archives leave it empty.
12. **`utc_offset`, given, is the clock the digits were written on**, whatever the file says: one
    number for all, or numbers named by visit for those alone, from -12 to 14. Otherwise the file's own
    offset is used, and a time with none keeps its clock, marked `NA`, as in `pk_records_wi()`. It is a
    column of the result. *(G7:)* `pk_history_times()` stops on such times and tells the reader to use
    `pk_records_wi()`: its message changes to name no single reader.
13. **What comes back beside the table** *(G6)*, as attributes. `events`: one row a visit with `visit`,
    `site`, `eventID`, `longitude`, `latitude`, `depth_min_m`, `depth_max_m`, `locality`,
    `sampling_protocol`, `start`, `end`, `utc_offset`, `n_records`. `dropped`: one row a record left
    out, with `visit`, `occurrenceID`, `taxon`, `count`, `reason` (`no_name`, `drop`). `checks`: the
    columns `pk_records_wi()`'s has, and these rows:

    | id | verdict |
    |---|---|
    | `read_rows`, `read_extensions` (files not read) | info |
    | `read_event_time` (filled and not read) | found if any |
    | `rec_event_other_date` (records whose event row has another date) | found if any |
    | `rec_event_missing` (records whose event has no row at its date) | found if any |
    | `rec_event_empty` (events with no occurrence, and what `empty` made them) | found if any |
    | `rec_event_parent` (empty parents left out), `rec_drop` (visits left out by `drop`) | info |
    | `rec_no_name`, `rec_absent_merged`, `rec_count_unknown` | found if any |
    | `rec_added` (records added into another's row) | info |
    | `time_utc_offset` (times with no offset) | found if any |
    | `time_offset_longitude` (offset more than 4 hours from the longitude's) | found if any |

    *(A1:)* the last is what catches a `Z` that is not true, as on the whole second archive.
14. **`meta.xml` is followed, not guessed at:** the file names, separator, quote, encoding, header
    lines, column order and constant values (`default`) are its. An archive without one, or whose
    core is neither Event nor Occurrence, stops the read. Extensions other than Occurrence are not
    read, and the checks name them.

## Open decisions

1. **Build all three readers in one pull request, or one each?** They share no code: one reads an archive, one a CSV, one a workbook.
   - (a) Recommended: one each. This issue keeps the archive reader, which covers both baited video sets; the weir and the underwater camera become two new issues with your 2026-11-27 decisions copied in. You review three small pull requests instead of one large one.
   - (b) all three here. One review, about three times the size, and the archive reader waits for the other two.
   If not answered: the build does one each, as (a).
2. **What is the archive reader called?** The name is what people type, and changing it later breaks their scripts.
   - (a) Recommended: `pk_records_dwca()`. It is the short name the format's own files and tools use.
   - (b) `pk_records_darwin()`. Easier to say, but the format is not known by that word alone.
   If not answered: it is `pk_records_dwca()`, as (a).
3. **May the archive reader ask users to install the xml2 package?** An archive describes its own columns in an XML file, and nothing peek uses reads XML.
   - (a) Recommended: yes, as an optional package. Only people reading these archives need it; it is on CRAN and brings two small packages with it. Any archive in the format then reads correctly.
   - (b) no, go by each file's header line. Nothing to install, but an archive with unusual file names, or with values kept only in the XML file, is refused or misread.
   If not answered: xml2 is optional, as (a).
4. **When an archive lists a camera drop with no fish recorded, does that count as "no fish seen"?** One baited video set has 144 such drops beside 567 with fish, and its event list is known to have lost rows, so a few may be missing data and not empty water.
   - (a) Recommended: yes, as peek already treats a camera with no pictures. The read reports how many there are, and one argument turns them to "unknown". Occupancy estimates come out lower than without them.
   - (b) no, "unknown" unless the user says otherwise. No absence is ever assumed, but these drops add nothing to an estimate until the user decides.
   If not answered: they count as no fish seen, as (a).

## Phase 1: Settle the scope and write the mapping

- [ ] Read the answers in the issue body; record them above and take them out of `## Open decisions`
- [ ] With (a) on decision 1: file the weir issue and the underwater camera issue from the drafts in `findings.md`, label them as #28 is, and edit #28's title and body to the archive reader, linking both
- [ ] `planning/backlog.md`: name both new issues in a `**Verified:**` paragraph only, so the next sweep places them
- [ ] With (a) on decision 3: measure xml2 alone, with `DEPENDENCIES_ONLY=xml2` **and** `DEPENDENCIES_OUT` set to a scratch directory, since without the second the script replaces the whole survey with one row *(review G8)*. Add its row (role `reading`) to `data-raw/dependencies_candidates.csv` and `research/dependencies.csv`, its verdict ("wrap", as it is in Suggests) to `data-raw/dependencies_tables.py`, rebuild the tables, correct the counts in `research/dependencies.md`'s prose, commit the log. Then `Suggests` in `DESCRIPTION`
- [ ] `research/records.md`: "A Darwin Core archive (baited video)", the column table by the decisions above

## Phase 2: Tests first

- [ ] `tests/testthat/helper-dwca.R`: archives written by hand to a temporary directory, one with an Event core and one with an Occurrence core, `meta.xml` included, each value's answer known
- [ ] `tests/testthat/test-pk_records_dwca.R`, red before the reader exists: a case per rule of "Decided at the gate" 2 to 14, each check's `n` and verdict and the columns of `events` and `dropped` included *(review G6)*
- [ ] The cases the real archives hold: an id reused by two campaigns, an occurrence whose event row is another campaign's, an empty event whose id is used elsewhere, a failed drop, records with and without an offset in one archive, `Z` overridden by `utc_offset`
- [ ] `+9:30`, and `Z` at a longitude it cannot be true at
- [ ] The cases they do not: `absent` and zero quantities under both `dates`, a taxon present at one instant and absent at another, an occurrence with only its `coreid`, a site term that reads `NA`, a record with no name, a parent event, a date interval, a date with no time, a quantity that is not individuals, an offset west of Greenwich, a constant in `meta.xml`, quoted fields, a comma separator, a file in Latin-1
- [ ] What stops the read: no `meta.xml`, a core of another type, a missing file or term, a row with too many or too few fields, a filled date or number that does not parse, two dates, sites or offsets in one event, a status word that is neither, `absent` with a count, a date form not read, a function with an Event core, a `drop` or `utc_offset` naming no visit, `event` returning the wrong length
- [ ] Empty input: an archive with no occurrences, and one with neither events nor occurrences; and without xml2 the message says what to install

## Phase 3: The reader

- [ ] `R/pk_records_dwca.R` (the function, its help page and a runnable example that writes a small archive) and `R/records-dwca.R` (reading `meta.xml` and its files, dates, checks)
- [ ] Files are held to their shape on the bytes, as `wi_csv_read()` does: every line has the fields `meta.xml` counts, and rows read equal records
- [ ] Both files in `records_readers` (`R/records-columns.R`), so no model's digest moves; `devtools::document()`; `NAMESPACE`
- [ ] The output passes `pk_records_check()`, and one test holds the matrix `pk_history_build()` makes of it to typed values: an empty visit's 0, an `empty = "unknown"` `NA`, and a visit whose local date is not its UTC date *(review C2)*
- [ ] `R/pk_history_times.R`'s message names no single reader *(review G7)*, with its test

## Phase 4: Compare with the tables read now

- [ ] `data-raw/records_dwca_compare.R`, its paths by environment variable as `records_wi_compare.R` takes them, ending in an error on a difference with no cause
- [ ] Compared by key, not by totals *(review C1)*: drop, taxon, clock time and count for the first archive, drop, taxon and count for the second, and each visit's coordinates and date for both; empty drops matched by id and date; the UTC times of a few records typed by hand
- [ ] First archive: 2,922 visits at 2,888 places, 33,850 rows from 33,851 records (one pair at one second), the same total count, 4,839 records with no offset
- [ ] Second archive: 567 visits with fish and 4,002 taxon rows on both sides, the same total count; 144 empty visits here against 123, the 21 listed by id, being those whose id another campaign used
- [ ] Logs in `data-raw/logs/records_dwca_compare/`; `research/records.md` says what differed and why

## Phase 5: The documents that name the readers

- [ ] `vignettes/peek.Rmd` ("It reads two sources so far"), `research/boundary.md` (the converters' row and the count of what is not built), `research/public.md` (the reader row and the dependency row), `CLAUDE.md`, `NEWS.md` under a development heading
- [ ] `research/lessons.md` is one word under its limit: a lesson goes in only by replacing or tightening another
- [ ] `pkgdown::check_pkgdown()`; the article builds

## Phase 6: Guards shown red

- [ ] A row in `data-raw/recovery_mutate.R` for each rule and each refusal, and the `records-readers-missing` row updated for the new files
- [ ] Run the new rows by id and commit their log; no test of the reader is left that no row turned red, or `research/recovery.md` says why

## Owed at the end (reported, done after merge)

- [ ] The weir and underwater camera readers, each in its own issue (with decision 1 answered (a))

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the rules by hand-written archives whose answers are typed, not computed;
the reader on real data by Phase 4's comparison, with no difference left without a cause; the guards
by Phase 6. The whole suite runs with `TESTTHAT_CPUS=4` against a current install of knowledge, since
an older one skips the fish readers' tests. `data-raw/bayesian_alignment_check.R` and
`data-raw/public_scan.py --only tree` run before the archive. No logged recovery run: no file in a
model's sources changes. The eDNA readers (#27) are being planned at the same time and edit
`DESCRIPTION`, `R/records-columns.R`, `NEWS.md`, `vignettes/peek.Rmd` and the same research files, so
whichever merges second merges `main` first and rereads each of those lines.
