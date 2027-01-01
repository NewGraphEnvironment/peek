# Task: Read an underwater camera trap's workbook into detection records (#194)

A published dataset from an underwater camera trap (six devices in one pond, 2019) is one Excel
workbook of three sheets: 21,789 video rows in 81 working windows of 3 to 137 hours. The first-user
repo turns it into camera-trap tables to read it, which hold neither the hours a device worked nor the
videos nobody looked at. This builds one reader, in the `records` family, from the workbook to the
detection-record table.

## Decided at the gate

By the owner, in the issue body (2026-11-16, 2026-11-27, 2027-01-01): the table is fixed; times are
UTC; the dataset is published; the underwater camera traps get a reader of their own; a reader opens a
workbook, with readxl as an optional package.

Mechanism, decided in this plan (2026-12-31; each count is in `findings.md`). *(R1)* and the like mark what
the plan review changed, by its finding in `review-plan.md`:

1. **One sheet is read,** the one with a row for each annotation (`sheet = "UCT_Full_Dataset"`). The
   operating-day sheet adds nothing: its 165 device-days are exactly the whole calendar days inside the
   windows, so the 323 the issue compares it with are those plus the part days at each end. The
   sheet of individuals caught again is not detection records.
2. **Arguments:** `(path, survey, sheet = "UCT_Full_Dataset", min_annotated = 0, utc_offset = NULL)`.
   `min_annotated` is decision 2 below.
3. **`site` is the device and `visit` its working window,** named by the window's start as
   `YYYY-MM-DD HH:MM`, which is unique within a device (81 of 81). Two windows of a device with one
   start and two ends stop the read. Devices share starts (69 names for 81 windows), so a window is told
   from another by `site / visit`, never by its visit alone *(R1)*. `replicate` is `NA`.
4. **`start` and `end` are the working window's,** not the survey session's. The window is written to
   the minute, so `end` runs to the last second of its minute, as `pk_records_wi()` runs a date to its
   last second; 19 of the 34 rows after their window are inside that minute. `effort` is the hours
   between them, in `hour`. Where two windows touch, `pk_effort_tally(by = "day")` counts the shared
   minute twice; the help says so *(R11)*.
5. **Both date forms are read by one rule:** a cell that is a date arrives from `pcr_workbook_read()`
   as `YYYY-MM-DD HH:MM:SS` (4,582 rows, each the second the serial day gives), a text cell as
   `dd/mm/yyyy hh:mm:ss`, and a date cell at midnight as `YYYY-MM-DD` alone *(R10)*. Cells are trimmed and a
   row with nothing in it is left out, as `pcr_read()` does after the same call *(R9)*. Anything else stops the read with its row. The sheet's own day of the year
   must agree on every row, or the read stops: a day and month swapped by Excel shows nowhere else.
6. **A video is a device and a second,** since the sheet has no video id. A video is annotated where any
   of its rows is (19 videos have both kinds), and `False triggering` is an annotated video with no animal.
7. **A row outside its window is dropped and counted,** as in `pk_records_wi()`: 44 of 21,789, 24 of them
   animals. The dropped rows come back as an attribute, each with the side and the gap.
8. **One row per taxon and second,** the repeats merged and counted (4,577). `count` takes the largest
   `Number` in each sex and stage, then adds those up: a male and a female are two animals, and 86
   identical rows in one second are not 86. It is this reader's own rule, not the cameras', which add
   within a picture and keep the largest picture *(R8)*. An animal of no known sex is counted beside a
   sexed one, which may be the same animal (278 of the 557 counts above 1); the help says so. No history
   reads these counts, since `count = TRUE` needs replicates.
9. **`taxon` is the most exact name the row gives,** as written: species, else genus, family, order,
   subclass, class, `Und.` being no name. What a newt named only to its family says of each newt
   species is decision 3 below *(R5)*. `pk_records_pool()` joins names.
10. **A window in which no video was annotated is unknown for every species:** one no-taxon row, `NA`.
    Six of the 81. A window with annotated videos and no animal is a no-taxon row of 0. The share is of
    the videos inside the window, after the drops; a window left with none is unknown too *(R9)*.
    **A window under `min_annotated` becomes the same one unknown row** *(R2, R3)*: its detections go to
    `dropped` with that reason. The draft took the window out of the table, which turned an unknown day
    into a 0 where another window shared it, and lost a device at 75% (five of six left), putting a site
    covariate table out of step. `min_share` keeps its row for the same reason.
11. **`utc_offset` is `pk_records_wi()`'s:** hours ahead of UTC, one number, or one a window named
    `site / visit` *(R1)*; a column of the table, `NA` where not given. The windows run across a change to
    summer time and nothing in the workbook names the clock. `wi_offset_read()` is shared: what its
    messages call a name is a new argument with a default, so its call in `pk_records_wi()` and the
    mutation row that quotes it stay.
12. **Four attributes:** `checks` (as the other readers', one row a check), `windows` (one row a
    window: site, visit, start, end, hours, offset, videos, videos annotated, their share, whether it was
    under `min_annotated`), `dropped`, and `videos` (one row a video: site, visit, time, annotated)
    *(R4)*. The share in `windows` is a detection covariate for `visit = "visit"`; for a history cut by
    days it must be by day, and only `videos` can give that: 16 of the smooth newt's 261 daily zeros are
    on a day with no annotated video.
13. **No article.** `vignettes/peek.Rmd` names the reader; the help page has a runnable example on a
    small made-up workbook under `inst/extdata/`, skipped where readxl is missing.
14. **No logged run:** new files go in `records_readers`, outside every model's digest.

## Open decisions

1. **What is the function called?** It is what a user types and finds in the reference; changing it after a release breaks their scripts.
   - (a) Recommended: `pk_records_uct()`. UCT is the dataset's own short name for an underwater camera trap and begins its sheet names, as `wi` and `fdis` are their sources'. Nobody reaches for it with another underwater camera's file, which it cannot read.
   - (b) `pk_records_underwater()`. Easier to guess, but it sounds as if it reads any underwater video, and baited video has a reader of its own (#28).
   If not answered: the build uses `pk_records_uct()`, as (a).
2. **What does a video nobody annotated mean for a species not seen?** Two thirds of the videos were never annotated, unevenly: from 5% to all of a window. Nothing in the dataset says whether anyone watched them. The article may (doi 10.1111/2041-210X.70097, free to read in a browser; a script was refused), so it is worth opening first: if they were watched and held nothing, every "not seen" below is a true one. The same file gives a different answer under each rule; for one newt, the smooth newt, it is found in 32%, 48% or 62% of windows. Nothing is deleted from the file under any of them, and a user can switch between the first two by an argument; changing the default after a release changes users' results.
   - (a) Recommended: not seen counts as not detected in any window with an annotated video (24 of 75 windows, 32%), and the share annotated comes back beside the table. This is too low unless the analysis allows for how much of each window was annotated, which the share makes possible. Six windows nobody annotated are unknown. It matches peek's camera reader, where a picture nobody reviewed counts as nothing seen.
   - (b) a window less than half annotated is unknown, its sightings set aside too: 14 of 29 windows, 48%. Fairer with no further work, but 52 of the 81 windows and two thirds of the hours go unused unless the user asks for them.
   - (c) a window less than half annotated is unknown, but its sightings stay (close to the backlog's suggestion): 24 of 39 windows, 62%. Too high, because it keeps the sightings and drops the misses.
   If not answered: the build counts not seen as not detected in any window with an annotated video, as (a).
3. **When a newt was named only to its family, were the newt species not seen, or unknown?** 1,588 rows say "a newt" and no more. Of the 51 windows where the smooth newt was not seen, 19 hold such a newt, which could have been one. No sighting is lost under either, and a user can change it afterwards in the table; changing the default after a release changes users' results.
   - (a) Recommended: not seen. The sighting stays under its family's name, the checks say how many windows it touches, and a user can count all newts together. The smooth newt is at 32%, which is too low if some of those newts were smooth newts. peek's camera reader does this.
   - (b) unknown for each newt species not otherwise seen in that window. The smooth newt is at 24 of 56 windows, 43%, which is too high, since only windows without a sighting are set aside. peek's electrofishing reader does this for a fish nobody identified.
   If not answered: the build reads them as not seen, as (a).

## Phase 1: the mapping, written first

- [ ] Read the owner's answers in the issue body, record them above, and take the answered items out of "Open decisions". The names below are decision 1 (a)'s
- [ ] Merge `origin/main`. The Darwin Core reader (#28) and the weir's (#193) edit the same lines of `R/records-columns.R`, `R/pk_history_times.R`, `research/`, `CLAUDE.md`, `NEWS.md`, `vignettes/peek.Rmd` and the `records-readers-missing` mutation row: keep each reader that has landed. The digital PCR reader (#104), parked, also changes `R/records-pcr.R` and that row *(R14)*
- [ ] `research/records.md`: a section "An underwater camera trap's workbook", its column table and the rules above with their counts

## Phase 2: the reader, tests first

- [ ] `data-raw/fixtures_uct.R` writes two made-up workbooks with openxlsx, cell by cell: `tests/testthat/fixtures/uct.xlsx` and a smaller `inst/extdata/uct_example.xlsx`. Between them: two devices, windows that touch, both date forms in one column (one date cell at midnight, which reads back with no time), a day above 12 and one that could be a month, a window wholly unannotated, one with only false triggers, one part annotated, a video with both kinds of row, whole rows repeated, a male and a female in one second, a name at each rank, and rows before the window, in its last minute and after it
- [ ] Tests in `tests/testthat/test-pk_records_uct.R`, red first, expected values typed from the fixture script:
  - each column mapped; the table passes `pk_records_check()`; effort in hours; rows in the same order whatever the file's order
  - both date forms give one instant; a text date in another form, a missing one, and a day of the year that disagrees each stop with the row
  - repeats merged, and the count of each case; `Number` that is not a whole number stops; a missing one gives a missing count
  - a row in the window's last minute kept, one a second past it dropped, with side and gap in `dropped`
  - unknown, not detected and detected windows, each read through `pk_history_build()` by `"visit"` and by days
  - `min_annotated` at 0, at a share a window holds exactly (kept), just above it (unknown, its detections in `dropped`, said in the checks), and at 1; the history keeps its sites and columns at each, and a day shared by an unknown window and a known one is unknown *(R2, R3)*; missing, text and outside 0 to 1 each stop *(R9)*
  - `windows` and `videos`, every column, and a share by day built from `videos`; a window whose every row is outside it; one device start with two ends stops *(R9)*
  - `utc_offset` none, one, one a window with two devices that share a start *(R1)*, a name that is no window, one missing; the days of a history are the cameras'
  - two windows that touch: the day's effort and the history's days *(R11)*; cells with spaces around them and an empty row *(R9)*
  - a sheet that is absent, a column that is absent, an empty sheet, a path that is no workbook, readxl missing
- [ ] `R/pk_records_uct.R` (help and the function) and `R/records-uct.R` (its steps), both in `records_readers`; `wi_offset_read()` takes what its names are, its messages for a bundle unchanged; `pcr_workbook_read()` used as it is but for its hint about a CSV, which this reader cannot take
- [ ] Help: what a row is, which videos were looked at and what that does to a zero, by window and by day, the clock, what comes back beside the table; the example builds a history and the share annotated as a `visit` covariate in step with it, and fits nothing
- [ ] `R/pk_history_times.R`: where #28 has landed its message already names no one reader, so only the help gains this one; where it has not, take its wording ("Read the source again with its reader's `utc_offset`") in the message, the help and the test
- [ ] `devtools::document()`: `NAMESPACE` and `man/` in the reader's commit *(R13)*
- [ ] Mutation rows for each rule, and `records-readers-missing` re-pointed

## Phase 3: the published workbook, against the tables read now

- [ ] `data-raw/records_uct_compare.R`, shaped as `data-raw/records_pcr_compare.R` (paths from environment variables, sha256 of each input, an error on a difference with no cause), its README and log. It reads in seconds
- [ ] Held: 81 windows, 227.6 days of them before the last minutes are added; 16,797 videos, 5,874 annotated; 44 rows dropped, 24 of them animals; 6,069 detections and 4,577 merged; 6 windows unknown; 74 windows with the great crested newt; the operating-day sheet's 165 device-days equal to the whole days inside the windows
- [ ] Against the camera-trap tables the first-user repo writes: the same 81 windows, devices and dates; the same taxa at the same seconds in each, where the causes of a difference are a name above species, which those tables write differently, and a row outside its window on a date inside it, which they keep. Each cause is counted

## Phase 4: what the documents say

- [ ] `research/records.md`'s header and comparison paragraph; `research/boundary.md`; `research/public.md` (the row on readers checked against real tables); `research/dependencies.md` (readxl has a third user)
- [ ] `vignettes/peek.Rmd`, the sources it reads; `CLAUDE.md` above the conventions marker; `NEWS.md`; `research/lessons.md` under "Readers", with no net length
- [ ] `pkgdown::check_pkgdown()` and the public scan of the tree

## Phase 5: guards shown red, and the whole suite

- [ ] `/code-check branch`, then merge `main`, before the long runs
- [ ] The whole suite with `TESTTHAT_CPUS=4` and a current knowledge on `R_LIBS` (the installed one is older than the electrofishing tests need, so they would skip); then `data-raw/recovery_mutate.R` by the ids of the rows added or moved and those on `wi_offset_read()` and `pcr_workbook_read()`, side by side, its log committed. `data-raw/records_uct_compare.R` again on the last fix, that log replacing the first *(R12)*. Not both long runs at once: each uses every core it is given
- [ ] `data-raw/bayesian_alignment_check.R` if a file its rows cite changed

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the rules by typed values on a made-up workbook and by a mutation row that
turns each test red; the reading by the published file's counts, taken before the reader existed, and
by agreement with the tables read now. While building, run only the touched test files, side by side.
The pull request carries `Bump: minor`.
