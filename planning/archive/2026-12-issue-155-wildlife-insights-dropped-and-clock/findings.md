# Findings — Backlog move 16: what the Wildlife Insights reader drops and corrects (#155)

## Issue context

**If we do it:** a caller of `pk_records_wi()` can see which detections the read dropped and why,
and can put back the pictures of a camera whose clock reset by a correction with a stated reason.
**If we never do:** the checks count the drops and name none, and the only correction for a camera
whose clock reset is to lose its pictures and its effort.

Move 16 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
the first piece and files each other piece as its own issue naming move 16, and places it
nowhere in `planning/backlog.md`.

Follows pull request #128 (#121), merged on 2026-12-24 (peek 0.6.0), which gave `pk_records_wi()`
the cameras' offset from UTC and made the move to UTC the read's last step. Move 13 (#130) edits
some of the same files, and neither move needs the other: whichever merges second brings `main` in.

## Batch 20: What the Wildlife Insights reader drops and corrects

**Why here:** both edit one reader, its made-up bundles, its help page and its article section, and
one run of the reader's mutation rows serves both. #126's table of what was dropped shows
which deployments need a shift and how far out their pictures are; a picture put back leaves it. No logged run: the reader's files are in `records_readers`, outside every model's digest.
`research/records.md` says a camera whose own clock was wrong is not corrected, which #153 changes;
it is over the research check's 3,000 words (3,270), so this move adds no net length to it.

**Touches:** `R/pk_records_wi.R`, `R/records-wi.R`, `R/records-wi-checks.R`,
`man/pk_records_wi.Rd`, `tests/testthat/test-pk_records_wi.R`, `tests/testthat/helper-wi.R`,
`data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`,
`vignettes/wildlife-insights.Rmd`, `NEWS.md`

**At the gate:** whether #126 keeps the pictures of a deployment the bundle lacks, which the checks
count and its list of reasons leaves out; and how #153's shift is written in the fixes, days and
hours or the true time of a named picture.

**For the plan to decide:** suggested, a dropped row's time is moved to UTC as the table's `time` is,
and a picture with no deployment has a `utc_offset` of `NA`; one deployment may have more than one
window. A shift that lands outside the deployment's dates is refused, as #153's body has it.

| issue | title |
|---|---|
| #126 | Keep the detections pk_records_wi() drops, with the reason, beside its checks |
| #153 | pk_records_wi(): a fix that shifts the picture times of a camera whose clock reset |


## What the code does now (read at 42c6487)

- `pk_records_wi()` drops in five steps, in this order: orphan (blank or not), then of the
  pictures not blank, no timestamp, no name, outside, and the model's alone when asked. Each step
  counts its rows in `rec` and discards them; `wi_checks()` writes the counts as `rec_*` rows.
- The counts are of image rows before the merge of one second, so the dropped table is too.
- `time_outside_dates` and `time_outside_times` count blank pictures as well, so they are not
  `rec_outside`, and the dropped table is not held to them.
- `wi_bundle_read()` types the images' times before the fixes are applied; the deployments' dates
  are typed after (`wi_deployments_type()`), so a shift held to the corrected dates comes after that.
- `wi_fixes_read()` keeps five columns and ignores the rest, and refuses one field of one
  deployment twice.
- `pk_records_check()` refuses a `time` outside its unit's `start` and `end`: a dropped row pasted
  back as it is stops the next step.
- An existing test compares a read with its table less the attributes through `wi_plain()`, which
  must set the new attribute aside.

## What two real surveys drop (2026-12-25 UTC, aggregates only)

| | place-year survey | season survey |
|---|---|---|
| pictures | 63,837 | 2,638,420 |
| of a deployment the bundle lacks | 0 | 0 |
| with no time, not blank | 0 | 26 |
| outside their deployment, not blank | 5,958 | 14,637 |
| in deployments | 535 | 53 |
| deployments with a picture over 30 days outside | 1 | 22 |

These are the bundles as downloaded, with no fixes. Of the 22, split into runs at gaps of more than
20 days: some have a separate stray run years or months before the rest, which one shift of one
window would move; one has a stray run on each side of its dates; and some have one unbroken run
that goes on past the recorded end, which looks like a wrong end date, not a clock. A shift is not
the fix for those, and the dates check refuses it. No cause was looked up for any of them.

## The two surveys, `main` against the branch (2026-12-25 UTC, aggregates only)

The bundles are the ones `data-raw/logs/history_units_measure/20261215_i79_*` names, by the sha256 of
their deployments and images, each read with no fixes, by `main` at `42c6487` and by the branch at
`a8216c2` plus the article. On both, the records, the deployments and the checks less the new row are
`identical()`, and every count equals its rows of the dropped table:

| | place-year survey | season survey |
|---|---|---|
| dropped rows | 5,958 | 14,663 |
| before the start / after the end | 3,259 / 2,699 | 11,886 / 2,751 |
| no time | 0 | 26 |
| deployments with a dropped row over 30 days outside | 0 | 18 |
| seconds to read, `main` / branch | 3 / 3 | 86 / 84 |

The 0 and 18 are of pictures not blank, where the 1 and 22 above count blank ones too: the dropped
table lists a blank picture only as an `orphan`, so a stray run of blanks shows in the checks alone.

A trial shift (its true time looked up by nobody, so it shows the mechanism only) on three deployments
of the season survey, each cut to a bundle of its own whose dropped rows are `identical()` to the whole
survey's: 128, 40 and 3 pictures in the window and as many moved; none of the 40 and 3 not blank was
still dropped (the 128 are all blank); detections 1,308 to 1,308, 826 to 866 and 1,934 to 1,937.

## The neighbouring move

Pull request #157 (move 13, #130) is open, its checks green on 2026-12-25 UTC. It edits the help's
sentence on days, one refusal in `R/records-wi.R`, the article's history section,
`research/records.md`, the mutation table and NEWS. None of it is in the drops or the fixes.

## Installed packages

The installed peek is a release behind `main`. The article is rendered from an install of the
branch in a scratch library, so nothing in the user library is changed. No other stale package is
used by this work.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The trial shift ran past two minutes: it searched all six image files again for each candidate | One pass of each file for every candidate, the files side by side: 7 s |
| The same script then tried no deployment: two `difftime` values in different units compared | `as.numeric(..., units = "days")` on both |
