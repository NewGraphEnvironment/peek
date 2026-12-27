# Task: pk_records_wi(): a fix that leaves out a run of pictures filed under the wrong deployment (#162)

**If we do it:** a survey where pictures of one camera were also filed under another can be read with
one correction, and those pictures stop counting twice. **If we never do:** each user prunes the
bundle's image files by hand before the reader sees them, or leaves the duplicates in.

`pk_records_wi()` takes corrections for a deployment's dates, place, coordinates, feature type, a
clock that reset, or the whole deployment (`drop`). It has none for part of a deployment's pictures.
The case: a run of files from camera A's card is copied into camera B's folder before upload. The
bundle then holds each of those pictures twice, under two image ids, once at each place. Where the run
falls inside B's own dates no check sees it, and B has pictures of its own, so dropping B is wrong.

One pull request: one reader, one set of made-up bundles, one help page, one article, no new export.
The one comment on the issue that asks for something (batch 22 of `planning/backlog.md`) names five
things to plan for: decisions 3, 4, 5, 7 and 8 below take them.

## Decided at the gate

Mechanism, decided while planning (2026-12-27). What is the owner's is under "Open decisions", and
this plan is written as if each were answered (a). "Review n" is a finding of `review-plan.md`.

1. **A run is named by its first and last file name**, `from` and `to`, each exactly as `images.csv`
   writes it, with a reason. Both ends are in the run. A run of one picture has the same name twice.
2. **The order of names.** A name's *series* is its text with each run of digits blanked
   (`IMG_0412.JPG` is of `IMG_#.JPG`); within a series names are ordered by their numbers, first number
   first, compared as numbers whatever their zeros. `from` and `to` must be of one series with at
   least one number, or be the same name. Compare digit strings padded with zeros to one width, as
   text in the C locale, never through `as.numeric()`: a name can hold a 17-digit date and time. Two
   names with the same numbers and different zeros (`IMG_1`, `IMG_001`) are ordered by the name itself,
   so a run of one name never takes the other (review 6).
3. **"No order to go by" is three refusals, each with its own message:**
   - the two names are of two series, or are two names that hold no number;
   - a name in the run stands at two times, as when a camera starts its names again and reaches the same
     numbers. No choice of ends helps, since a name says nothing of which picture is meant, and the
     message says that this fix cannot leave them out (review 1). Taking the times too, as a
     `timestamp` fix's window does, could be added later and would break no fixes file; not built here;
   - the run's times, read in the order of its names, go back. The message names the picture where they
     do, and the remedy is one fix for each side of it. A camera whose clock reset inside the run is
     this case: the test is on the times as written, and a `timestamp` fix does not cure it, since the
     run goes first (review 8).
   Pictures with no time are left out of the last two and leave with the run. Measured: times never go
   back in 580 of 582 name series of the place-year survey and 521 of 625 of the season survey, where
   77 go back more than once; 56 deployments of the season survey have a name at two times.
4. **The whole picture goes:** every row of `images.csv` with a name in the run, blank or not.
5. **What stays:** a picture of another series, and one with no file name (missing, spaces alone or the
   text "NA", the test `wi_second_merge()` uses; review 11). A video (`.MP4`), an ending in other
   letters (`.jpg`) and a copy renamed on its way (` - Copy`, ` (1)`) are other series, each needing a
   run of its own, and the help says so (review 7). The run takes every picture
   between its ends, one that the other deployment lacks too, and the help says so: in the real case
   found while planning, 1 of the run's 544 rows is not at the other deployment.
6. **Refusals of the fix itself:** an empty `from` or `to`; an end that is not a picture of the
   deployment; `from` after `to`; two runs of one deployment that share a picture; runs that together
   hold every row the deployment has (that is `drop`, and the message says that `drop` takes the
   deployment's days too; review 13); a deployment another fix drops, tested before the drops are
   made, beside the same test for `timestamp`, or the message would be that it has no such picture
   (review 12); a deployment the bundle lacks; a window on it (refused today).
7. **It is made with the drops, before a `timestamp` fix**, on the times as written. So a `timestamp`
   fix that names a picture of the run stops, as naming one of a dropped deployment does, and the
   pictures it moves are those that are left.
8. **The run is not listed in `attr(x, "dropped")`**, as a dropped deployment's pictures are not: they
   leave before the read's own drops, and the result then equals that of a bundle that never held
   them. The checks count them.
9. **Checks:** a new row `read_fixes_files`, always there, `info`: the pictures left out (distinct
   pairs of deployment and file name, its `n`; review 9), their rows and in how many deployments.
   `read_fixes` keeps its meaning, so `changed` leaves these rows out as it leaves out `timestamp`.
10. **The check that finds the case** (open decision 3): a row `time_shared_pictures` in group `time`,
    pairs of deployments that hold a picture of the same file name at the same second, whole minutes
    left out, `found` where there is one. By name and time, since time alone finds 45,278 pairs in the
    season survey; off the whole minute, since cameras that take a picture on a set hour share names
    and times by chance (457 pairs with them in, 1 without, and that one is the case). It reads the
    pictures left after the fixes, so the fix clears it, by their times as written: a `timestamp` fix on
    one of the two would otherwise hide the pair, so `wi_shift_apply()` keeps the written times beside
    the moved ones (review 5). Only deployments in `deployments.csv` are compared, as in the other time
    checks (review 10). Its label says what it cannot see: a file
    renamed when copied, and a camera that writes no seconds.

## Open decisions

1. **What is this correction called in a fixes file?** People keep their fixes in files of their own,
   so once a release has the word, changing it stops every fixes file that uses it.
   - (a) Recommended: `drop_files`. It sits beside `drop`, which leaves out a whole deployment, and its
     two values are file names.
   - (b) `filename`, the name of the column it matches, as `timestamp` is. It reads as if the file were
     being renamed.
   If not answered: the build uses `drop_files`, as (a).
2. **May one deployment have more than one run left out?** A run takes every picture between its first
   and last file names, the deployment's own too if any fall there.
   - (a) Recommended: yes, one row for each run, as long as no two share a picture. A run cannot cross a
     place where the camera's clock reset or its file names started again, so such a survey needs two.
     Where a file name was used twice, no run can tell the two pictures apart, and the read stops.
   - (b) no, one run for each deployment. A second row stops the read, and a survey with a reset inside
     the run is pruned by hand. Allowing it later breaks no fixes file.
   If not answered: more than one run is allowed, as (a).
3. **Does the check that finds this case come with the fix?** Without it, a survey gives no sign that
   pictures were filed twice.
   - (a) Recommended: yes. On the two real surveys measured it named one pair of deployments, the real
     case, and none in the other. It adds about 6 seconds to a read of 2.6 million rows that takes
     about 85. A survey with the case gains a line in its checks; no records change, and the check can be
     taken out later without touching anyone's fixes file.
   - (b) no, the fix alone, and the check becomes an issue of its own. This pull request is smaller, and
     a user must find the pictures some other way. It can be added later.
   If not answered: the check comes with it, as (a).

## Phase 1: The fix (#162)

- [ ] Read the owner's answers in the issue body; where one differs from (a), change this plan first
- [ ] Tests first, red, in `tests/testthat/test-pk_records_wi.R`, answers written by hand. A helper
      that gives the made-up bundle file names, then files a run of d1's pictures under d2 too, inside
      d2's dates, under new image ids. Names are given in the order of the times, since d1's last row
      is its earliest picture (review 4), and the run's times are moved off the whole minute in both,
      since every time in the made-up bundle ends `:00` (review 2). With the fix the records, the
      deployments, the dropped rows and the checks are identical to those of the bundle that never
      held the run, less exactly `read_rows`, `read_is_blank_filled` (counted before any fix) and
      `read_fixes_files`, the list written in the test (review 16); without the fix they differ
- [ ] Tests of the run: both ends in it and the names beside them left; a picture of two rows gone
      whole and counted once; a blank and a picture with no time gone; `9.JPG` to `10.JPG` as numbers
      and not text; `IMG_0009` with `IMG_10`; a name of two numbers (`2-IMG_0003.JPG`) and one of 17
      digits, the run ending at `20200105100000123` with `20200105100000124` left (equal as numbers;
      most other pairs are not, review 18); `IMG_001` alone, with `IMG_1` left; another series and an
      unnamed picture left; one picture with no number in its name, by the same name twice; two runs
      in one deployment, in either order
- [ ] Tests beside other fixes: a `timestamp` fix on the same deployment moves what is left and is
      counted so, and one that names a picture of the run stops; `read_fixes` 0 for a lone run; the
      same read from a CSV; runs in two deployments that share a file name, counted as two; the run
      absent from `dropped`, with a detection of it outside the dates; an offset given
- [ ] Refusals, each by its message: every one of decisions 3 and 6, with two runs that together empty
      the deployment, a name at two times where it is the run's last (no later name goes back), and a
      run whose names are in order and whose times are not
- [ ] `R/records-wi.R`: the field in `wi_fix_fields` and its comment; exempt from the "twice" rule on the
      line that makes `ch`; passed over in the loop of `wi_fixes_apply()` once its deployment is found; a
      `wi_files_drop()` called at the end of `wi_fixes_apply()`, after the drops. Not from
      `pk_records_wi()`: the mutation row `wi-shift-before-fixes` holds its three lines as one string.
      Keep the source the other `wi-` rows name once each, or change the row with it
      Two must change with it: `wi-shift-fix-counted` (`changed = sum(...)`) and `wi-shift-twice`,
      whose source is the whole line that makes `ch` and whose replacement must keep the new field exempt
      (review 14). Do not write a second `if (length(both)) wi_abort(`, the source of `wi-shift-dropped`:
      give the new refusal's variable another name (review 15).
- [ ] `R/records-wi-checks.R`: `read_fixes_files`
- [ ] Help, "Fixes": the field, what a run takes and leaves, what is refused, its order with a
      `timestamp` fix, what to do at a reset, and that `read_rows`, `read_is_blank_filled`,
      `read_padded_label`, `read_initial` and `read_labels_new` count the files as read; "What is
      dropped, and counted": the run is not listed; `devtools::document()`

## Phase 2: The check that finds it

- [ ] Tests first, red: the case found, with the pair named, and passed once the fix is in; found
      still where one of the two deployments has a `timestamp` fix; the same name and time at whole
      minutes only, passed; one of the two missing from `deployments.csv`, passed; the same times
      under other names, passed; one deployment's own repeated rows, passed; three deployments sharing
      one picture as three pairs; no images, no names and no times, passed with no error
- [ ] `R/records-wi-checks.R`: `time_shared_pictures`, on whole numbers from `match()`, not pasted text,
      dropping first every row whose second is 0 and every name and time that stands once
- [ ] Help, "The checks": the row, what it means, what it cannot see, and its two remedies: the new fix
      for part of a deployment, `drop` for a deployment uploaded twice

## Phase 3: The article, the research file and NEWS

- [ ] `vignettes/wildlife-insights.Rmd`: a short section on pictures filed under two cameras, on a
      copy of the example bundle in a temporary directory with a run of one deployment's pictures
      filed under another: the check that shows it, the fix, and the records equal to the first
      read's. Each number held by a `stopifnot()`, each new one shown red by hand. The example's file
      names follow the order it was simulated in, not time: no stretch of names longer than 11 runs
      forward in time. So in the copy, rename the source deployment's pictures in the order of their
      times, then file the run under the other deployment by the same names and new image ids (review
      3; `P04_a`'s dates lie inside `P02_a`'s). Compare the records, since `filename` is in the
      dropped table too. The shipped bundle does not change. The list of what the reader does not do
      gains nothing that the check now does
- [ ] `research/records.md`: the fix and the check in one or two sentences with the counts above, the
      header's date and issue; as many words cut elsewhere, since the move adds no net length by the
      conventions repo's word count, taken before and after on the `main` it is merged with
- [ ] `NEWS.md`: `# peek (development version)` added at the top, there being none now (review 17), with a
      bullet for the fix and one for the check; no version changed
- [ ] `pkgdown::check_pkgdown()`; render the article from an install of the branch in a scratch library

## Phase 4: Proof

- [ ] The two Wildlife Insights surveys measured before, `main` and the branch side by side as separate
      processes, no fixes: records, deployments, dropped rows and the checks less the two new rows
      `identical()`; the time of each read. Then the real case in the season survey, on a cut of its two
      deployments: the check finds the pair, the fix leaves out 544 rows, the check then passes. Counts
      only in the repository, never a deployment's name. Where the bundles are not on the machine, stop
      this step and report it
- [ ] Merge `main` if it moved, before the rows and the review's last round
- [ ] Mutation rows in `data-raw/recovery_mutate.R`, after the clock's: each end of the run left out;
      names compared as text; numbers through `as.numeric()`; another series taken in; the unnamed
      taken in; one row of a picture left; each refusal let through (one a refusal); the fix made after
      the shift; the run listed as dropped or not counted; rows counted for pictures; `read_fixes`
      counting a run; the check by time alone, with whole minutes in, within one deployment, before the
      fixes, on moved times, with orphans in, one pair counted for three deployments, and its verdict
      fixed at pass; names tied by their numbers taken together; a file name shared by two deployments
      counted once
- [ ] Install the current knowledge first: the fish reader's tests skip below 0.22.0, and the mutation
      script stops at a skip
- [ ] Run by id every row whose id starts `wi-`, at 8 workers, with the code committed; log to
      `data-raw/logs/recovery_run/<yyyymmdd>_i162_recovery_mutate_rows.txt` and its row in that
      directory's README; every row noticed, every new test red under at least one,
      but one that shows only that there is no error on empty input, named in the log's README row
      (review 19)
- [ ] At one time, as separate processes: the suite one process a file, `lintr` against a scratch install
      and compared with `main`'s, and `R CMD check`
- [ ] Lessons to `research/lessons.md`, "Readers", if the work taught any

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the fix by planting the run in a bundle and reading back what the bundle
without it reads, and by each refusal's message; the check by the planted case, by three look-alikes
that must pass, and by two real surveys; both by mutation rows. No model's digest reads the reader's
files (`records_readers`), so no logged run is owed.
