# Findings — pk_records_wi(): a fix that leaves out a run of pictures filed under the wrong deployment (#162)

## Issue context

**If we do it:** a survey where pictures of one camera were also filed under another can be read with one correction, and those pictures stop counting twice. **If we never do:** each user prunes the bundle's image files by hand before the reader sees them, or leaves the duplicates in.

## Problem

`pk_records_wi()` takes corrections for a deployment's dates, place, coordinates, feature type, or the whole deployment (`drop`). It has none for part of a deployment's pictures.

The case: a run of files from camera A's card is copied into camera B's folder before upload. The bundle then holds each of those pictures twice, under two image ids, once at each place. Where the run falls inside B's own dates, no check sees it: the pictures are not outside their deployment, and B still has pictures of its own, so dropping B whole is wrong. The species in the run are recorded at a place they were not photographed at.

## Proposed solution

A fix field that leaves out a run of files from one deployment, by its first and last file name:

- `deployment_id`, the field, `from` and `to` as the two file names, and a reason, as every fix has.
- Stop when either end is not in the deployment, when the run is written backwards, when it is all the deployment holds (that is `drop`), and when the file names have no order to go by.
- Names all of digits are compared as numbers, not as text.
- The records then equal those of a bundle that never held the run, and the checks say how many pictures were left out.

A check that finds the case is worth considering beside it: two deployments that share many picture times.


## Measured while planning, 2026-12-27

Two real Wildlife Insights bundles, the place-year survey (63,837 rows, 582 deployments) and the season
survey (2,638,420 rows, 620 deployments), read for the columns `deployment_id`, `image_id`, `filename`,
`timestamp` and `common_name` only, no fixes applied. Aggregates only.

| | place-year | season |
|---|---:|---:|
| rows with no file name | 0 | 0 |
| deployments whose names are all of one series (digits blanked) | 582 | 615 |
| deployments where a name stands at two times | 0 | 56 |
| series whose times never go back in name order | 580 of 582 | 521 of 625 |
| series that go back once / more than once | 2 / 0 | 27 / 77 |
| pairs of deployments that share a picture time | 14 | 45,278 |
| pairs that share a name and a time | 0 | 457 |
| the same, off the whole minute | 0 | 1 |

- Name forms: `IMG_#.JPG`, `RCNX#.JPG`, `#.JPG`, and 971,393 names that are digits alone with no
  extension, of up to 8 digits; 1,033 names hold two numbers (`#-IMG_#.JPG`); 7 end ` - Copy.JPG`,
  which is what a file copied beside its own name is called.
- The one pair is the issue's case: every one of a deployment's 543 rows (519 pictures) also stands in
  another deployment that has 3,934 rows, under other image ids, 324 of them not blank there. In
  the larger deployment the run is 544 rows in one series, with no name at two times and no step back:
  the rule of decision 3 accepts it. One row of the 544 is not in the smaller deployment.
- The check in base R: 7.5 s on the season survey with whole minutes in, 5.8 s without; a full read of
  that survey takes about 85 s (measured for #126).

## What the code holds now

- `wi_fixes_read()` refuses two changes to one field of one deployment but for `timestamp`; a window
  on any field but `timestamp` is refused already.
- `wi_fixes_apply()` makes the drops; `wi_shift_apply()` runs after the deployments are typed.
- `rows`, `is_blank_given`, `padded` and `labels_new` are counted by `wi_bundle_read()`, before any fix, so a
  fixed bundle's checks differ from a clean one's there. `read_is_blank` counts after the fixes.
- 116 mutation rows have an id that starts `wi-`. The made-up bundle's file names are all missing.
