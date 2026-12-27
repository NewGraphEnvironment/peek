## Checklist read
- code-check-python.md: in full.
- code-check.md: the prose of the 14 H3s under Mechanisms (table rows skipped, evidence blocks out, lines cut at 900 characters), plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A pluralisation marker takes the quantity of whatever was substituted last" and "A stored value is not wrong just because the raw number looks wrong" (asked for; the last part of that print was cut off by the output limit). The other H3s were not read.
- code-check-r.md: 25 or so sections were printed (the ones on `ifelse()`, `match()`, `nzchar(NA)`, `as.POSIXct`, `sort()`/`order()`, `data.frame()` recycling, `identical()`, read-back shape, chunks and `kable()`), but the output was cut and only the first few were read in full; the rest were checked against their index lines only. The remaining headings: index lines only.
- code-check-shell.md and code-check-spatial.md: no section read; the diff has no shell and no spatial code.

index, diff and changed files read from file (the index partly as this session's own copy of it; the changed code, tests, article, help and planning files read in the repo at 85e0112).

## Clean
No issues found.

## What was run, in a detached worktree of HEAD (since removed)
- `devtools::test(filter = "^pk_records_wi$")`: 452 pass, 0 fail, 0 skip.
- Fuzz with `timestamp` fixes, against a reimplementation written from the help text: 2,950 seeds over four runs (a seed that drew no fix was skipped). Each bundle had 2 to 5 deployments, 20 to 70 images, 1 to 3 windows a deployment, open and closed ends, offsets of the clock from an hour to 900 days either way, end-date fixes, dropped deployments, `utc_offset` absent or mixed (-9.5 to 14), both `model_only` values, and fixes as a data frame or a CSV. Compared on a read: every column and the row order of `dropped`, the records with their counts, `start`, `end`, `effort`, the `rec_*` counts, `read_fixes`, `read_fixes_timestamp` and its number of deployments. Compared on a stop: that the message is one the help calls for. 0 mismatches; 19,598 pictures moved in reads that completed, 436 of those reads with several windows on one deployment.
- The fuzz can fail: with the window's last picture left out it gave 53 mismatches in 150 seeds, and with dropped times left unmoved, 29.
- Its limits: one row per image, so summing one image's rows was not in it (the package's tests cover that); no placename, coordinate or feature fixes.
- `devtools::document()` leaves the tree unchanged. The article renders from the source tree (`load_all()`, not an install), every `stopifnot()` passing.
- The mutation rows were not run, as instructed.

## Sentence by sentence
- **Help, "What is dropped, and counted":** the columns, the five reasons and the first that applies, `side` and `gap_days`, `time` in UTC but an orphan's as written, the order with orphans last, and a dropped deployment's pictures not listed: each held in the fuzz. "To put a picture back, correct what dropped it with a fix" is true of `outside` rows, the two cases it names; no fix reaches an `orphan`, `no_timestamp` or `no_name` row, and the text does not say one does. The `pk_records_check()` refusals were run in round 1, not again.
- **Help, "Fixes":** the move by the difference, both window ends included, empty ends open, absent columns, windows matched on the times as written, each stop listed, the dates as other fixes leave them, a time on the date but outside the times dropped as `outside`, and the two check counts: held in the fuzz or in the package's tests. "Add `utc_offset` hours" to get back the written time: follows from the code, and the fuzz's times agree.
- **Article:** the dropped table, 785 pictures not blank, 3 dropped, 253 merged; the reset section's 0 and 108 detections, 200 pictures moved, more than 1,000 days (1,157 printed): each agrees with the rendered output. "The offset changes no count in the tables above" still holds with the dropped rows printed there.
- **NEWS, both bullets:** true. The first does not list `utc_offset` among the columns, and does not claim to list all.
- **R/pk_history_times.R:33** (changed by round 1): true; its man page matches, and its reference rows' anchors are unmoved.

## Numbers and scripts
- planning/active/findings.md: 14,637 + 26 = 14,663; 11,886 + 2,751 = 14,637; 3,259 + 2,699 = 5,958; 826 + 40 = 866; 1,934 + 3 = 1,937; the 1 and 22 against 0 and 18 are explained by blank pictures. research/records.md gives the same 5,958 and 14,637. The surveys themselves were not read, so these are checked against each other only.
- Nine tests each for Phases 1 and 2, as progress.md says. The 3,262 and 3,270 words were not re-counted by the research check; a plain word count also has the branch lower (4,471 against 4,479).
- data-raw/recovery_mutate.R's header: the order it gives for the new rows is where they sit.
- data-raw/history_units_measure.R and data-raw/records_wi_compare.R: read, not run. Both pass whole fixes rows on, so the optional columns go through, and both read checks by id, so the new row moves nothing. The comparison reads the report's own picture times, so a `timestamp` fix would show there as a difference with no cause, a stop and not a wrong answer; no logged run used one, the field being new.
- Private text in the diff's added lines: home paths, host names, port numbers, private repository names and survey names searched, by a short list of patterns, not the repo's own scan. Nothing found.
