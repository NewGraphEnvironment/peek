# Task: Backlog move 16: what the Wildlife Insights reader drops and corrects (#155)

**If we do it:** a caller of `pk_records_wi()` can see which detections the read dropped and why,
and can put back the pictures of a camera whose clock reset by a correction with a stated reason.
**If we never do:** the checks count the drops and name none, and the only correction for a camera
whose clock reset is to lose its pictures and its effort.

Members, both in batch 20: #126 (keep what the read drops, with the reason) and #153 (a fix that
shifts the picture times of a camera whose clock reset). One pull request: one reader, one set of
made-up bundles, one help page, one article, one run of the reader's mutation rows, no new export.

## Decided at the gate

No plan gate in this pane: parked for the coordinator's plan gate. The mechanism below was decided
while planning (2026-12-25 UTC); the two forks the issue names for the gate are under
`## Open decisions`.

What the read drops (#126):

1. **The attribute is `attr(x, "dropped")`**, a data frame with one row per row of the image table
   the read dropped, before the rows of one second are merged, since that is what the checks count.
   Always there, with no rows and typed columns where nothing was dropped. Pictures of a
   deployment a `drop` fix removes are not in it: they leave with their deployment, before the
   read's own drops (review 4).
2. **Its columns:** `deployment_id`, `image_id`, `filename`, `time`, `taxon`, `count`,
   `utc_offset`, `reason`, `side`, `gap_days`. `filename` is there because bundles leave
   `image_id` empty on thousands of rows. `taxon` follows the table's own rule (genus and species,
   else the label), so it is `NA` for `no_name`. `count` is the row's own `number_of_objects`.
3. **`reason` is the check's id less its `rec_`:** `orphan`, `no_timestamp`, `no_name`, `outside`,
   `model_only`. A row has the first that applies, in that order, which is the order the read
   drops in now, so no count moves.
4. **`side` is `before` or `after`, and `gap_days` the days to that end of the deployment**,
   positive; both `NA` for every other reason. Measured on the camera's clock.
5. **`time` is moved to UTC as the table's is**, by the deployment's offset, and `utc_offset`
   says by how much. An `orphan` row has no deployment, so its `utc_offset` is `NA` and its time is
   as written. A picture a `timestamp` fix moved and the read still dropped has its moved time
   (review 2).
6. **The counts stay as they are taken now**, each from its own test, and are not derived from the
   table: a test then holds one to the other, as #126 asks.
7. **Putting a record back is the caller's**, by a fix (the deployment's date, the picture's time)
   and a second read, or by hand. The help says that `pk_records_check()` refuses a `time` outside
   its unit's `start` and `end`, so a row added by hand needs its unit's times widened too, and
   refuses two rows of one taxon at one second, which the dropped rows, taken before the merge, can
   hold (review 3).

The shift (#153), as the recommended answer to open decision 2 has it:

8. **A new field, `timestamp`.** `from` is the time a named picture carries in the bundle, `to`
   the true time of that picture on the same clock, and the difference moves every picture in the
   window. `from` must be the time of a picture of that deployment inside the window, so a fix
   stops on a bundle that has changed, as every other fix does.
9. **The window is two optional columns of `fixes`, `window_from` and `window_to`**, times as the
   camera wrote them, both ends included; an empty one is open, and both empty is the whole
   deployment. A fixes table without the columns reads as before. A window on any other field is
   refused. Empty is `""`, `NA` or white space alone by `wi_strip()`, turned to `NA` before
   `wi_time()`, which stops on `""`; an absent column is filled with `""`. A window end is text as
   `YYYY-MM-DD HH:MM:SS`, like `from` and `to`: anything else is refused by `wi_time()`, the text
   `NA` that `write.csv()` writes and a date-time column's midnight included (review 5).
10. **One deployment may have several windows**, so the rule "one field of one deployment once"
    does not hold for `timestamp`; two windows that share a picture are refused instead. Every
    window is matched against the times as written, before any is moved, so one shift cannot carry
    pictures into another's window. Measured: of 22 deployments of the season survey with pictures
    more than 30 days outside their dates, one has a stray run on each side of its dates. What no
    window can tell apart is two resets to one factory date, whose pictures carry the same written
    times: both runs move by one amount. The help says so (review 11).
11. **It is applied after the deployments are fixed and typed, before anything is dropped or
    checked, on the camera's clock**: the dates it is held to are the corrected ones, and the move
    to UTC stays the read's last step.
12. **Refused where any moved picture, blank or not, falls on a date outside its deployment's
    start and end dates**, naming how many and the first. By date, not time: a set-up shot half
    an hour before the start is still dropped as `outside`, as it is without a fix.
13. **Checks:** a new row, `read_fixes_timestamp`, counts the pictures moved and says in how many
    deployments. `read_fixes` keeps its label and its meaning (a deployment changed or dropped),
    so a `timestamp` fix is not in it: `changed` in `wi_fixes_apply()` leaves those rows out. The
    new row is always present, `info`, and 0 with no shift. The time checks read the moved times
    (review 7).
14. A `timestamp` fix on a deployment another fix drops is refused.

If the owner answers (b) (review 1):

- **1(b):** no `orphan` rows and no such reason; the made-up bundle's four rows are three, and
  `rec_orphan` is left out of the test that holds each count to its rows.
- **2(b):** `from` is empty and `to` is the time to add, `[-]D HH:MM:SS`. The refusal of a `from`
  that is no picture's time becomes a refusal of a window that holds no picture. Decisions 9 to 14
  stand.

## Open decisions

1. **Should the dropped table also list pictures whose deployment the download lacks?** The checks count these today, blank pictures included, and #126's own list of reasons leaves them out. Neither of the two surveys measured has any. Either answer can be changed later: nobody's files depend on it.
   - (a) Recommended: list them, blank ones too, with the reason `orphan`. Every count of dropped pictures then has its rows, and you can see which deployment is missing from a download. Nothing in the records or the counts changes.
   - (b) leave them out. The table holds only pictures of a known deployment, and a missing deployment shows as a count with no list behind it. Nothing in the records or the counts changes.
   If not answered: the build lists them, as (a).
2. **How should a clock correction be written in the fixes file: the true time of one picture, or days and hours to add?** This is the format people will keep in their own fixes files, so changing it later breaks those files. Either way the row's field is `timestamp`, and two optional columns, `window_from` and `window_to`, say which pictures to move (leave them out to move all of that camera's); those names are as hard to change later, so say if you want others.
   - (a) Recommended: the true time of one picture. You give the time the camera wrote on a picture and the time it was really taken, and the rest move by the same amount. Nobody counts days across leap years, and the read stops if that camera has no picture with that time. The download itself is never edited.
   - (b) days and hours to add, such as `1461 02:30:00`. It is shorter when the shift is already known, but you work out the difference yourself, and nothing in the fix shows that it was written for this download. The download itself is never edited.
   If not answered: the build takes the true time of one picture, as (a).

## Phase 1: Keep what the read drops (#126)

- [ ] Before building: the backlog's members re-check for batch 20, as /planning-init step 4 gives it
- [ ] If pull request #157 (move 13) has merged, merge `main` first: it edits this reader's help,
      `R/records-wi.R`, the article, `research/records.md`, `data-raw/recovery_mutate.R` and NEWS
- [ ] Tests first, red, in `tests/testthat/test-pk_records_wi.R` (answers written by hand):
      the made-up bundle's four dropped rows in full (the person before d1's start: `before`, half
      an hour; the puma after d2's end: `after`; the orphan; the picture with no time); a row
      that names nothing; the model's rows under `model_only = "drop"` and none under `"keep"`;
      each `rec_` count equal to its rows (first that `dropped` is a data frame of the ten named
      columns, or a count of 0 passes with no attribute at all; review 13), on those bundles, on a blank orphan and on the example
      bundle; an offset moving `time` and not `gap_days`, the orphan's left as written; a row that
      meets two reasons under the first; a deployment's two images of one second as two rows;
      nothing dropped, and no images at all, as a typed table of no rows
- [ ] `R/pk_records_wi.R`: name the taxon before the first drop, keep each step's dropped rows with
      the reason, build the attribute beside `checks` and `deployments`. Rows in the order of
      `deployments.csv`, as the table's are, then by time, missing last, then in the bundle's order;
      orphans after them all, in the bundle's order and not by time (review 9). Name the taxon on the
      local `img`, as `as.character(ifelse(...))`: with no images `ifelse()` returns a logical. Leave the source lines the mutation rows name as
      they are where possible (`wi-outside-kept`, `wi-no-name-kept`, `wi-orphan-blank`, `wi-model-*`)
- [ ] `wi_plain()` in `tests/testthat/helper-wi.R` sets the new attribute aside
- [ ] Help: the section "What is dropped, and counted", the paragraph that says both attributes are
      lost when columns are taken (now three), `@return`, one example; `devtools::document()`

## Phase 2: A fix that shifts picture times (#153)

- [ ] Before building: the backlog's members re-check for batch 20, as /planning-init step 4 gives it
- [ ] Tests first, red: a whole-run reset of d1 put back, its table identical to the bundle with the
      right times (checks of the fixes aside). Its person at 07:30, before the 08:00 start, is moved
      and not refused, and is listed as `outside`, `before`: the case that tells a check by date from
      one by time (review 12; d2 would be refused, its last puma falling five days past the end). Also
      a reset part way through, the pictures outside the window
      untouched; two windows, the first of which lands where the second begins; a picture on each
      edge of a window; a moved picture absent from `dropped`; a date fix and a shift on one
      deployment, held to the new dates; the shift with `utc_offset`, moved once by each; the
      count of pictures moved, blank ones in it, with `read_fixes` 0 for a lone shift; a picture with no time left alone; a fixes CSV with
      the window columns, some cells empty, and one without them reading as before (a guard: it
      passes today, review 13)
- [ ] Refusals, each by its message: a deployment the bundle lacks; `from` no picture's time, or
      one outside the window; `from`, `to` or a window end that is not a time, or an empty `from` or
      `to`; two windows sharing a picture; a window on another field; a moved picture on a date
      outside the deployment; a deployment another fix drops
- [ ] `R/records-wi.R`: `timestamp` in `wi_fix_fields`, the two optional columns in
      `wi_fixes_read()`, `timestamp` rows passed over in `wi_fixes_apply()` after the deployment is
      checked, and a `wi_shift_apply()` called from `pk_records_wi()` after `wi_deployments_type()`.
      Keep the source of the rows `wi-fix-twice`, `wi-fix-unknown`, `wi-fix-from`, `wi-fix-empty-to`
      and `wi-fixes-utf8` once each: the mutation script stops on one it does not find exactly once.
      So exempt `timestamp` from the twice rule on the line above it, where `ch` is made, and do not
      repeat the "a deployment the bundle lacks" line in the new function (review 6)
- [ ] `R/records-wi-checks.R`: `read_fixes_timestamp`
- [ ] Help, "Fixes": the field, the window, what is refused, that both times are on the camera's
      clock and in the zone `utc_offset` gives; that a dropped row's `time` is as the camera wrote
      it only without an offset (add `utc_offset` hours otherwise) and without a shift on it;
      that two resets to one factory date move together; "What stops the read" still holds

## Phase 3: The article, the research file and NEWS

- [ ] `vignettes/wildlife-insights.Rmd`: under "What does the reader decide?", the dropped rows of the
      example, printed; a short section on a camera whose clock reset, on a copy of the example
      bundle in a temporary directory with one deployment's times set back, read before and after
      the fix; each number held by a `stopifnot()`, and each new one shown red by hand. The shipped
      bundle does not change
- [ ] `research/records.md`: "Not corrected: a camera whose own clock was wrong" becomes what a fix
      does; the dropped table in one sentence; the header's verified dates. No net length: the
      research check's word count (the conventions repo's `research_check.sh`, not `wc`) is no higher
      than on the `main` it is merged with
- [ ] `NEWS.md`: two bullets under the development heading, no version changed
- [ ] `pkgdown::check_pkgdown()`; render the article from an install of the branch in a scratch
      library

## Phase 4: Proof

- [ ] On the two Wildlife Insights surveys measured before, `main` and the branch side by side: the
      table and the checks less the new row, row names reset, `identical()`, and each count equal to
      its dropped rows (review 15). The bundles are found by the sha256 lines of
      `data-raw/logs/history_units_measure/20261215_i79_*`, each read with no fixes; where they are not
      on the machine, stop this step and report it. One deployment of the season survey read with a
      trial shift, whose true time nobody has looked up, so it proves the mechanism only: the count
      moved equals the pictures in the window, and those rows leave `dropped` (review 8). By
      aggregates only. Nothing of either
      survey goes in the repository beyond counts
- [ ] Merge `main` again if it moved, before the rows and the review's last round, and count the
      words of `research/records.md` again after it (review 10)
- [ ] Mutation rows in `data-raw/recovery_mutate.R`, after the cameras' clock's: a dropped kind
      left out of the table (one a kind), a reason swapped, the side swapped, the gap taken from the
      other end, the time not moved, an orphan's time moved, the table built after the merge; the
      shift's sign, the window ignored, each edge of the window left out, windows matched after a
      move, the overlap let through, the dates check dropped, the dates check by time, `from`
      unchecked, the shift applied before the deployments' own fixes, the moved pictures uncounted.
      And one each for: the order of two reasons, the types of the empty table, a window on another
      field let through, a shift on a dropped deployment let through, an empty `from` or `to` and a
      window end that is no time, an absent window column, a picture with no time under a shift, and
      `read_fixes` counting a shift (review 14)
- [ ] Run by id every row whose id starts `wi-` and the new ones, at 8 workers, with the code committed;
      log to `data-raw/logs/recovery_run/<yyyymmdd>_i155_recovery_mutate_rows.txt` and its row in that
      directory's README; every row noticed, every new test red under at least one
- [ ] At one time, as separate processes: the test suite one process a file, `lintr` against a scratch
      install and compared with `main`'s, and `R CMD check`
- [ ] Lessons to `research/lessons.md`, "Readers", if the work taught any

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: #126 by hand-written rows and by each count held to its rows, on made-up
bundles, the example and two real surveys; #153 by a reset bundle that reads back identical to the
one with the right times, and by each refusal's message; both by mutation rows. No model's digest
reads the reader's files (`records_readers`), so no logged run is owed.
