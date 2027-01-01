# Code-check round 4: the 15 changed units, V01 to V15

Read 2027-01-01 against the branch at `60f1d97`, the live issue bodies, and move 29's branch (pull request 199) at `a44053f`.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms, and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; the other 23 rules not read.
- `code-check-shell.md`: "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`"; the other 80 not read.
- `code-check-r.md`, `code-check-spatial.md`: none of their 144 and 103 read; no index line names a tool, shape or pattern this diff uses.

Of the diff: the new lines of `planning/backlog.md` and all of `backlog_edits.py`. The planning notes and the earlier review files in it were not read for this round; the brief rules the review files out as sources.

index, diff and changed files read from file

## Clean
No issues found.

## The units

| unit | source opened | verdict |
|---|---|---|
| V01 | #187 live (edited 2027-01-01 04:45 UTC), and both of its examples run with iNEXT 3.0.2 and `pk_fit_richness()`. First: iNEXT gives 28 observed, 28.02, 28 to 28.998, as the body says. Second: the fit gives 35, 35 to 43.547, and iNEXT's interval starts at 35.639 | held |
| V02 | `tests/testthat/test-pk_fit_richness.R:1-11`, the header #187's body names among the copies to correct | held |
| V03 | #187 live, "Two more sentences of the same help" and "Proposed Solution": interval and variance sentences; the copies it names are the help, the article, `research/recovery.md`, `CLAUDE.md`, the header of `data-raw/richness_range.R`, the comment above `richness_core()` and the test's header. Each was opened and holds the sentence, and each is on batch 36's Touches | held |
| V04 | the same body: the two sentences and the "third copy" are additions to the help's missing third thing | held |
| V05 | #188's table, four designs, and `research/recovery.csv` lines 84, 90, 96, 100: distance from the truth, all fits against those that pass both: `sixty` 5.5 and 6.1, `few_units` 14.3 and 17.9, `many_rare` 14.9 and 15.7, `second_survey` 5.97 and 6.20 | held |
| V06 | `research/recovery_smoothing.csv`, counted: 45 pairs, 25 in range; `R/recovery-overlap.R` `recovery_designs_overlap()`: the four standard designs' pairs are each among the 25; #180's first proposal: new patterns, in the standard range, at 400 detections | held |
| V07 | `R/recovery-overlap.R`, nine designs walked: they vary detections, sharpness and likeness, and none breaks an assumption; #180's Problem names the three: a burst, two places pooled, detections thinned at some hours | held |
| V08 | `vignettes/overlap.Rmd:248-256` (three things) and #179's fourth; #180 names no design for times of day. Its second proposal says "each thing the estimate takes as given", so asking at the gate is right | held |
| V09 | a gate question, with a suggested answer; agrees with V08 and with the done-when, which speaks of things measured | no claim |
| V10 | `vignettes/overlap.Rmd:741-753`: the list names bursts, and places or seasons pooled; its other two (three or more peaks; the interval's range of truths) are not in the done-when, rightly | held |
| V11 | `vignettes/richness.Rmd:918-924`: the list names units of different sizes, species mistaken for one another and a community that changes; #189's three designs are these. Its two sizes (time left out, unequal visits) are wider than the design of two kinds of unit, so "only what is still untried" is right | held |
| V12 | `R/pk_history_times.R:10-14` (help) and `:136-139` (message) | held |
| V13 | `man/pk_history_times.Rd`, made from that help | held |
| V14 | `tests/testthat/test-pk_history_times.R:369-381` and `:405`, which match `pk_records_wi(utc_offset` in the message | held |
| V15 | the message's remedy is "Read the bundle again with `pk_records_wi(utc_offset = )`", and the help names that reader alone, so a second reader that marks its table the same way makes both short. Searched `R`, `man`, `vignettes`, `tests`, `research` and `NEWS.md`: no other copy of the message. The file is in `records_steps`, outside every digest, so the batch's "no logged run" still holds, and no alignment row cites its lines | held |

15 units, 14 held and 1 with no claim; none is left.

## The four checks besides

- **(a)** Batches 36, 37, 38 and 41 read whole. Nothing near a changed sentence contradicts it. Batch 36's "no logged run" still holds with the two comments #187 names, since `recovery_code_digest()` (`R/recovery.R:305-311`) reads code parsed and deparsed, without comments. Batch 37's "three more designs" and its nine designs agree with the changed sentences, and its four things to plan for are four.
- **(b)** Umbrellas 196 (batch 36), 197 (37 and 38) and 198 (39), live: each batch's text is in its umbrella word for word, but for the `- [ ] Carried by move` line, which the umbrella leaves out.
- **(c)** `backlog_edits.py` over `origin/main`'s file, with its stand-ins replaced (3, 5 and 3 places), is byte for byte `planning/backlog.md`. A second run refuses and writes nothing.
- **(d)** All twelve members, live and open, name their own move and batch in their last line, checked against each batch's carry line and Members. #194's last line goes on with its wait in prose, as settled.

Move 29's branch differs from the export used so far only under `planning/`, so what was read there stands.
