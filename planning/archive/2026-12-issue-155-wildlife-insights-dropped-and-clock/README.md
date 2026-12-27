## Outcome
`pk_records_wi()` now returns the pictures it dropped as `attr(x, "dropped")`, one row each with its
reason (#126), and takes a `timestamp` fix that puts back the pictures of a camera whose clock reset
(#153). The owner settled both open questions at the plan gate: a picture of a deployment the download
lacks is listed, as `orphan`, and a shift is written as the true time of one picture, with an optional
window. The shift is held to the deployment's dates and not its times, so a set-up shot half an hour
early is still dropped rather than refused. What was learned is in `research/lessons.md`, "Readers":
prove a correction by undoing a planted error, and try a fix on a one-deployment cut of a large
bundle.

## Measurement
On the two published surveys measured before, `main` and the branch give identical records, deployments
and checks less the new row, and each count equals its dropped rows: 5,958 rows of 63,837 pictures in
one, 14,663 of 2,638,420 in the other. The larger reads in 84 seconds against `main`'s 86, so the table
costs no time that shows. A trial shift on three deployments moved 128, 40 and 3 pictures, as many as
lay in its windows, and the 40 and 3 that were not blank all left the dropped table; the 128 were blank,
which showed that a stray run of blank pictures appears in the checks and not in the table. The first
trial script was stopped after two minutes: it searched every image file once for each candidate, and
one pass for all of them took 7 seconds. All 116 mutation rows of the reader were noticed, 40 of them
new.

## Evidence
`data-raw/logs/recovery_run/20261225_i155_*`; `findings.md` here for the two surveys, by aggregates only.

Closed by: the pull request for branch 155-backlog-move-16-what-the-wildlife-insigh
