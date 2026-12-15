# Enumeration after round 2 (peek#121, 2026-12-15)

**Mechanism** (rounds 1 and 2): a sentence about what a step does with `utc_offset`, or a worked
number, written from the design rather than read off the code, and reworded from the last
wording rather than re-measured.

**The set, by construction:** every prose or comment line the diff adds outside `planning/` and
`man/` (generated from the roxygen counted here), taken from `git diff -U0 7c1ee06...HEAD` for
`R/`, the two test files, `NEWS.md`, `research/records.md` and `vignettes/wildlife-insights.Rmd`, grouped below by place.
Each was checked against the code, a run on the example bundle, or the measurement it
quotes.

| where | claim | verdict |
|---|---|---|
| `pk_records_wi()` help, What a row is | `start` and `end` are the dates as written, on the cameras' clock | **wrong** with an offset: now "and moved to UTC where an offset is given" |
| same | `utc_offset` the hours ahead, `NA` where not given | holds |
| The cameras' clock | -6 in Costa Rica; 0 for UTC; clock as set; one number or named; dropped may be named; -12 to 14 | holds (tests) |
| same | the move is last; moves start, end, time and the attribute's; effort kept; each row carries its offset | holds (tests) |
| same | left out: clocks as written, `NA`; history and tally build; `pk_history_times()` stops | holds (example run, tests) |
| same | with an offset, `pk_history_build()` and `pk_effort_tally()` cut at UTC midnight | holds (13 vs 14 weeks) |
| The checks | 4 hours; no zone over about 3 hours; also flags UTC far from Greenwich; sign seen about 2 to 10 hours | holds (zone1970.tab, 3.03 max; arithmetic min(2|o|, 24 - 2|o|)) |
| deployments attribute | start, end in UTC where given, `utc_offset` | holds (test) |
| `@param`, `@return` | NULL marks `NA`; column after the table's own | holds |
| example comment | Costa Rica's clock, six hours behind | holds (`country_code` CRI, no daylight saving) |
| code comment, the move | a deployment with no offset keeps its clock's times | holds (`ifelse(is.na(h), 0, h)`) |
| `wi_time()` comment | the clock labelled UTC until moved | holds |
| `wi_offset_read()` comment | NULL gives NA; names; dropped may be named; -12 to 14 | holds |
| checks comment | about 3 hours; sign arithmetic; 2 to 10 | holds |
| `pk_history_times()` help | a reader that cannot say marks `NA`; a timed `NA` stops; no column is UTC | holds (tests) |
| its example | runs on the bundle at -6 | holds (`R CMD check` runs it) |
| its code comment | moved twice | holds |
| wi test comments | 10:00 for 16:00; d2 5:45 ahead, 15:00 is 09:15; d2's end; puma on the last second; edges; 5.6 hours; 11.6; -5.600 to -5.601; 165 W is 1 hour, not 25 (round 2); d2 and d4 far | hold (assertions) |
| same | moved first, d1's person at 07:30 would change date | **wrong**: moving a whole deployment moves its person too; now "each end at midnight would read as 06:00" |
| times test comments | one missing enough; offset error before positions; a non-detection has no time; no column is UTC; 24 minutes ahead of 90 W | hold |
| NEWS | last step; column `NA`; two checks; the stop; hand move no longer lifts it; `rbind()` | holds |
| same | "Histories and effort still count UTC days" | **wrong** without an offset (they count the clocks' days): now "Read with the offset, ..." |
| records.md | the column's paragraph (cut in round 2); mapping rows; the section's 19:06 / 01:06, 3.03 / 2.91 / 2.78, 13 / 14 weeks, 1 / 7, 49 / 48 | the numbers hold; **missed here, found by round 3:** 49 / 48 were labelled weeks with a detection, and are cells (weeks with one: 13 both); and the column's paragraph still described the read without an offset as the reader's whole behaviour. Both fixed after round 3; the paragraph cut to its verified core, its third finding |
| article | Costa Rica's clock; 00:41 and 06:41; the stop; 4 minutes a degree east of 90 W; no count changed; 14 rather than 13; the found list; the bullet | hold (held by `stopifnot()` or run) |

Three wrong, fixed before round 3 reported; round 3 then found two this pass marked as holding, so it did not end the loop. A second enumeration follows round 4.

## Second enumeration, after round 3 (2026-12-15)

**The set, by construction:** every line the diff adds to `R/`, `NEWS.md`, `research/records.md`
and `vignettes/wildlife-insights.Rmd` that carries a number, issue and date references aside
(`git diff -U0 7c1ee06...HEAD`, filtered on a digit), each number re-derived with its label; and
every added public sentence that names the cameras' clock or UTC, read for whether it holds with
an offset and without.

- Numbers: -6 (Costa Rica, no daylight saving); 0; -12 to 14 (the code's bounds); 4 hours and 15
  degrees (the code); about 3 hours, 312 places, 15 January and 15 July, 3.03 / 2.91 / 2.78
  (`zone1970.tab`, re-run); about 2 to 10 hours (min(2|o|, 24 - 2|o|) > 4); 84° W, 00:41, 06:41,
  19:06, 01:06, 4 minutes a degree east of 90° W (the example bundle, re-run); 14 and 13 weeks,
  7 and 1 cells not surveyed, 48 and 49 cells with a detection (re-run: weeks with one are 13
  both). All hold.
- **One overstated:** "not nearer UTC or the date line" (help, records.md). The check compares
  with longitude, not with the right offset, so a sign turned round there may still be flagged
  where the clock sits off its place's sun: now "may miss" / "may be missed".
- Clock and UTC sentences: the help's What a row is, its clock section, `@param`; records.md's
  column paragraph (cut), mapping rows, Local time, Not corrected, the clock section; the
  article's section and bullet; NEWS. Each names its mode or holds in both.
- **Missed here, found by round 4:** 19:06 and 01:06 (records.md) are 19:05:52 and 01:05:52,
  19:05 and 01:05 as a clock reads, as the article prints; carried from the issue's "19.1
  hours". And this pass's help fix joined two lines into one of 158 characters.

## Third enumeration, mechanical, after round 4 (2026-12-15)

Round 4's findings were each made by hand (a time rounded, a line joined by an edit), so this pass
is taken by script, not read:

- **Every clock time the diff writes** in `R/`, the two test files, `NEWS.md`,
  `research/records.md` and the article (`git diff -U0 7c1ee06...HEAD`, the added lines,
  `[0-9]{2}:[0-9]{2}(:[0-9]{2})?`): 19 distinct times. Each is asserted by a test or a
  `stopifnot()` (00:41:53, 06:41:53, 05:59:59, 09:15, 16:00, 14:00:00 and the times tests'
  fixtures), is a fixture's own text (00:00:00, 23:59:59, 10:00, 15:00), or matches a value run
  from the example bundle: 19:05 (19:05:52), 01:05 (01:05:52), 06:00 (an end at midnight moved by
  six hours). None is off.
- **Lines over 120 characters** in the changed `R/` and test files (`awk 'length > 120'`): none.
- **lintr** on the seven changed `R/` and test files, against a scratch install of the branch:
  0 lints.

## Closing enumeration, after round 5 (2026-12-15)

Round 5 found a copy of the sign check's reach (the code comment's "2 to 10 hours only") that
the second enumeration's softening missed, and showed by running the check over `zone1970.tab`
(624 place-dates) that no reach in hours alone holds: it flags a sign turned round outside 2 to
10 hours (Nuuk, Adelaide, Broken Hill) and misses one inside (Nome, Adak at -9). The claim had
been found short three times (the plan review, the second enumeration, round 5), so it is cut,
not reworded.

**The set, by construction:** every copy of the claim, found by `grep -rn "2 to 10\|date line\|
sign turned round\|likely given"` over `R/`, `research/records.md`, `NEWS.md`, the vignettes,
the wi tests and `task_plan.md`: the help (`R/pk_records_wi.R`), the check's comment
(`R/records-wi-checks.R`), `research/records.md`, `task_plan.md`'s mechanism, and a test
comment (11.6 hours at +6 for 84° W, which holds: 6 + 5.6). After the cut the first four say
only that a sign turned round whose offset still lies within 4 hours of the longitude's is not
seen, which holds by construction (the check flags `> 4`); the grep for "2 to 10", "date line"
and "likely given" now returns nothing. With the third enumeration's 19 clock times, the
lines over 120 characters (none) and lintr (0), nothing in these sets sits above its source.

## Closing enumeration, after round 6 (2026-12-15)

Round 6 reviewed the merge of `main` (#79) and the 21 mutation rows, and found two mechanisms:
a row's `what` saying "let through" where the mutant stops the read with a wrong message, and a
line `main` added that describes the reading this branch replaces.

- **Every row's description against how the log caught it** (the 21 rows' `done` lines in
  `20261215_i121_recovery_mutate_clock.txt`, joined to each row's `what` by script): 14 rows
  caught by failed tests, 7 by errors alone (counted by `awk` on the log). Of the 7, five say a stop or a refusal (`range-edge`,
  `dropped`, `untimed`; `unnamed`, and `finite` after round 6's fix); one is round 6's other fix
  (`partly-named`); and one more says "judged" where judging an `NA` distance stops the read
  (`wi-check-offset-no-longitude`): reworded. The 14 caught by failures were each read for their
  `what`: they hold.
- **Every line `main` added since 7c1ee06 that names #121, a local or camera clock, "read as UTC"
  or "the clock the table" is on** (`git diff 7c1ee06 origin/main -U0`, the added lines): six
  hits. Two are `#79`'s archived planning notes (history), one is `#79`'s review note, two are
  `pk_history_units()`'s help and its Rd ("midnight UTC, the clock the table's times are on",
  the accepted tradeoff the reviewers were given), and one is records.md's units sentence, round
  6's finding, reworded.
