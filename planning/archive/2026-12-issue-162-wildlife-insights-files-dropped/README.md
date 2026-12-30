# pk_records_wi(): a fix that leaves out a run of pictures filed under the wrong deployment (#162)

## Outcome

`pk_records_wi()` takes a fix, `drop_files`, that leaves a run of pictures, named by its first and last
file name, out of the deployment they were wrongly filed under, and a check, `time_shared_pictures`, that
finds such pictures: two deployments holding a picture of one file name at one second, whole minutes left
out. File names are put in the order of their numbers, and the read stops where that is not the order the
pictures were taken in, so a run between two names is a run between two pictures. The article has a section
on it. The owner chose the field's name, more than one run for a deployment, and the check beside the fix.

What went wrong on the way is worth keeping. The review found that a file name of digits given as a number
became `1e+05`; writing the number in digits cured that and left names of 17 digits silently wrong, the
worse case, so a number is now refused. The lessons are in `research/lessons.md`, "Readers", and what
the reader does is in `research/records.md`.

## Measurement

- **The rule for names fits real surveys.** Times never go back in name order in 580 of 582 name series of
  one survey and 521 of 625 of another; no name stands at two times in the first, and in the second one
  does in 56 deployments. Hence the refusals, and more than one run for a deployment.
- **The check needs the name, the time and the seconds.** By time alone 45,278 pairs of deployments of the
  larger survey share a picture; by name and time 457; off the whole minute one, which is the real case.
- **The real case:** the fix leaves out 520 pictures in 544 rows. The larger deployment goes from 2,244
  detections to 1,944, and the check then passes. 439 of the pictures it shares are off the whole minute.
- **Nothing else moved:** with no fixes, both surveys (63,837 and 2,638,420 rows) read `identical()` to
  `main`: records, deployments, dropped rows and the 47 older checks.
- **Tests:** 161 of 161 mutation rows of the reader noticed, 45 of them new; the suite, 714 tests, none
  failed; `R CMD check` with no error, warning or note.
- **Review:** six rounds, closed by enumeration (`review-verdict.md`).

## Evidence

`data-raw/logs/recovery_run/20261229_i162_*`

Closed by: the pull request for branch 162-pk-records-wi-a-fix-that-leaves-out-a-ru
