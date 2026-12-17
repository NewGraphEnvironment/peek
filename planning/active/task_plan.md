# Task: Backlog sweep 2026-12-15 (#127)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the
next move can be started. **If we never do:** the issues filed since the last sweep stay in no
move, and nothing starts them.

A backlog sweep, run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0
to 4), parked for the owner, whose yes is the go. The build writes `planning/backlog.md`, files
the three umbrella issues, comments each agreed closure's reason, and opens one pull request that
closes this issue and the agreed closures when it merges.

Sweep: 3 moves, 3 batches, 1 closures, 28/28 placed

## Decided at the gate

No plan gate in this pane: a running coordinator launched this park (the coordinator's plan
gate), and the owner reads the report there. Mechanism choices made while planning, each with
why (the owner overrides any of them at the go):

- **#118 is a move of its own, first** (move 12): it edits two of the steps move 13 edits, it
  needs neither the cameras' clock nor a measurement, and it fixes a stop that a site or survey
  name beyond ASCII, of unknown encoding, meets today (a site in `pk_history_build()`, a survey
  in the other two, measured 2026-12-17). Its remedy is the bytes-marked sort `R/pk_history_times.R`
  already has (`text_order()`, `text_sorted()`), as #118's body now says, not `enc2utf8()`, which writes text
  beyond ASCII as escapes in a C locale and which the mutation table plants as a defect
  (`times-taxa-enc2utf8`); the helpers stay where they are, not in `R/utils.R`, which is in every
  model's recovery sources (the Plan review).
- **#123, #125 and #122 are one batch** (move 13): one calendar in `pk_history_build()` decides
  where a row's periods begin, on whose midnight, and which columns the days-out matrix keeps
  (#123's body says the days-out matrix must keep the history's columns; #123's "where a row's periods begin" is #125's
  midnight). #79's `data-raw/history_units_measure.R`, extended to take the offset and to run
  without a fixes file, measures all three, once on each of the example bundle and #79's two
  camera surveys (the first user's bundles, outside the repository). It waits on pull request #128
  (#121), which gives the reader `utc_offset`.
- **#59 is a move of its own** (move 14), after move 13, which settles what a column is.
  **#126 is a single**, after #128, which edits the reader it changes: the first user's
  richness measurement links the two by topic only, and #126's gate reads nothing of move 13
  (the Plan review; first drafted as one batch).
- **Three moves, one lane**: every pair clashes (`lanes`, below), so they run 12, 13, 14.
- **No logged run in any of them**: the history steps are in `recovery_sources_none` and
  `records_steps`, outside every model's digest (`R/recovery.R`, `R/records-columns.R`); a new
  file joins `records_steps`. Move 14 reads the repeat-visit designs' facts from
  `R/recovery-richness.R` and adds nothing there, which would cost a richness logged run.
- **`_pkgdown.yml` is in no Touches line**: it selects `starts_with("pk_history_")`, and #55 and
  #79 added history functions without editing it.
- **Closing #8 updates its ledger too**: `research/public.md`'s status line and its step 9 still
  say step 9 is left, so with open decision 1 a the pass edits that file beside the backlog (the
  Plan review). With b, the draft's `## Closed and transferred` line for #8 goes, and the Tracks
  paragraph keeps "#8, going public, stays open" with the registry step recorded done.
- **The `## Order` table gains its `headless` column**, `—` on every earlier row.
- **#121 is a single** (in pull request #128, open), not a batch: it is built.
- **Singles reworded**: #38's line drops "shares move 8's logged runs" (move 8 merged); #27's
  says it follows move 13, since its decision 3 makes `pk_history_build()` index by position.
- **Models**: move 12 `sonnet` (well-specified, tests in place: a small fix the issue spells
  out); moves 13 and 14 `opus` (multi-file code with real design choices).

## Answered at the plan gate, 2026-12-17

From #127's body (owner):

1. Close #8 (going public) as done: **a**, close it in this pass's pull request, its reason
   commented first. Its asks, each with its verdict: the bar's six rows (met, #8's body); the
   flip's steps (done, 2026-12-01); the release, Zenodo, `Config/DOI` and `CITATION.cff` (done,
   `v0.1.0` and #117); peek's registry row reading `readme: true` (in the conventions repo since
   2026-12-01). `showcase` waits on the website, and the body says it is not needed to close #8.
2. `research/lessons.md` flagged (6,529 words): **a**, file "Consolidate research/lessons.md"
   (the draft below); the next pass places it.

## The report

### Proposed closures

- **#8**, going public: done. Every ask of its body, each with its verdict on 2026-12-15:
  - the bar: every model recovers known values (met, each model's bundle); every method's
    references read (#60, closed); each reader checked against real tables (#25 and #26 met;
    #27 and #28 checked when they land, decision 4); every guard shown red (694 of 694 at #115);
    a release tagged with NEWS (`v0.1.0`, 2026-12-01); every dependency public (met);
  - the flip's steps (`research/public.md`, "The flip"): all done by 2026-12-01 (#103, #110,
    #114, #115, #116, #117);
  - left in the body: peek's registry row reading `readme: true`, in the conventions repo's
    registry since 2026-12-01 (read 2026-12-15).
  The owner filed it: it closes only on the owner's word (open decision 1).

No other closure: every other open issue has an ask open on `origin/main` (`76659e2`).

### The moves and their batches

| move | umbrella | batches | state | lane | waits on | model | rubric |
|---|---|---|---|---|---|---|---|
| 12 | new | 16: text keys before a radix sort (#118) | open: start here | A | — | sonnet | well-specified, tests in place |
| 13 | new | 17: a history's calendar (#123, #125, #122) | **waiting** on PR #128 | A | 12 | opus | multi-file code with real design choices |
| 14 | new | 18: the species by units matrix (#59) | open | A | 13 | opus | multi-file code with real design choices |

`## Order` rows (`headless` is `likely` only where the gate cell is `—`):

| # | batch | gate | headless | why here |
|---|---|---|---|---|
| 16 | text keys before a radix sort: #118 | — | likely | one fix in the three steps that sort text keys by radix, five sorts in all, through the bytes-marked sort they share, each sort with a test and a mutation row |
| 17 | a history's calendar: #123, #125, #122 | #123's columns and where a row's periods begin; #125's steps, mixed offsets and an `NA` offset; #122's zero-day visit, days or a share, and a visit `min_share` leaves out; each measured before it is chosen | — | one calendar decides all three; #79's script measures them, once per survey |
| 18 | the species by units matrix: #59 | its columns (sites, visits or periods), unknown cells and taxa (name and shape settled 2026-12-01) | — | it reads move 13's answer on what a column is; both write `R/records-columns.R` and `research/records.md` |

Touches lines, as the file will carry them:

- **16:** `R/pk_history_build.R`, `R/pk_events_group.R`, `R/pk_effort_tally.R`,
  `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_events_group.R`,
  `tests/testthat/test-pk_effort_tally.R`, `data-raw/recovery_mutate.R`, `NEWS.md`
- **17:** `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R`,
  `R/pk_records_wi.R`, a new `R/pk_history_days.R`, `R/records-columns.R`,
  `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_effort_tally.R`,
  `tests/testthat/test-pk_history_units.R`, a new `tests/testthat/test-pk_history_days.R`,
  `data-raw/history_units_measure.R`, `data-raw/logs/history_units_measure/`,
  `data-raw/recovery_mutate.R`, `research/records.md`, `vignettes/wildlife-insights.Rmd`,
  `NEWS.md`
- **18:** a new `R/pk_history_matrix.R`, `R/records-columns.R`, a new
  `tests/testthat/test-pk_history_matrix.R`, `tests/testthat/test-recovery-bundle.R`, a new
  `data-raw/richness_units.R`, a new `data-raw/logs/richness_units/`, `inst/vignette-data/`,
  `vignettes/richness.Rmd`, `research/records.md`, `data-raw/recovery_mutate.R`, `NEWS.md`

Singles, changed: #121 is added ("built, in pull request #128, open; move 13 waits on it");
#126 is added ("after pull request #128, which edits the same reader; its own pull request",
model opus); the line for the three reads against the books drops #52 (merged in pull request
#100) and keeps #56 then #80; #38's drops "shares move 8's logged runs"; #27's says it follows
move 13. The other singles stand as the last pass wrote them, each premise still open on main.

Other repos' open work on these subjects: the first-user repo's open camera-survey move keeps
hand-built helpers for the UTC shift, periods from each unit's own start, the days-out matrix,
the species by units matrix and the put-back of pictures outside their deployment, until #121,
#123, #122, #59 and #126 land; nothing open there changes these batches. No open issue or pull
request in flick or knowledge names these subjects (searched 2026-12-15).

### Ranked top three

1. **Pull request #128 (#121) and move 12 (#118), side by side, then move 13**, the calendar:
   every time of day from a Wildlife Insights bundle is wrong by the site's offset until #128
   merges, and the first user's open move waits on these pieces, built by hand meanwhile. #128 and
   move 12 share only the mutation table and `NEWS.md` (merge `main` into whichever is second).
2. **Move 12 (#118)** on its own merit: an accented site first in a history's table, or survey
   first in an event grouping's or effort tally's, stops at a radix sort with an error that names
   neither; small, and it clears two files move 13 edits.
3. **#99**: two public sentences (the removal article and `research/recovery.md`) say
   abundance's interval "cannot be narrower than a fish", false at many passes; prose only, first
   among the singles since 2026-11-27.

No recurrence found: no open issue names a failure that has happened again since it was filed.

### The lanes the pass makes

`backlog_moves.sh lanes` on the draft (stand-in umbrellas): `CLASH 12 13`
(`pk_history_build()`, `pk_effort_tally()`, their tests, the mutation table, `NEWS.md`),
`CLASH 12 14` (the mutation table, `NEWS.md`), `CLASH 13 14` (`R/records-columns.R`, the
mutation table, `research/records.md`, `NEWS.md`). Every earlier move is ticked, so no existing row's `waits on` changes
and no older Touches line is narrowed. Move 13 waits on 12, and move 14 on 13. Pull request
#128 is not a move, so `lanes` cannot see that it shares the mutation table and `NEWS.md` with
move 12 and the reader and article with move 13; move 13 waits on it by name.

### The research issue (open decision 2, option a)

Title: `Consolidate research/lessons.md before it grows past what a branch reads at its start`

Body:

> **If we do it:** a branch's start reads the lessons for the topics its work touches in minutes,
> each lesson once, in the words that hold now. **If we never do:** the file grows by every
> branch's lessons (6,529 words on 2026-12-15, flagged by the research check's word count), the
> same lesson stands in several entries' words, and a start that should read three topics reads
> the whole file.
>
> `research/lessons.md` holds what each branch learned, by topic, each lesson with the issue and
> date it came from (`CLAUDE.md`, "What each branch learned"). Merge lessons that say one thing,
> cut what a later lesson superseded, keep each one's issue and date, and keep the topics
> `CLAUDE.md` names.

### Each umbrella's title and body

Each is filed by the build from `$GD/umbrella_<n>.md`, as below, the backlog file then carrying
its number in place of the stand-in.

**Move 12.** Title: `Backlog move 12: text keys before a radix sort`

> **If we do it:** each step after the read takes a table whose names carry accents, as
> `read.csv()` returns them. **If we never do:** a history whose first site is named "Rivière",
> or an event grouping or effort tally whose first survey is, stops at a radix sort with an error
> that names neither.
>
> Move 12 of `planning/backlog.md`. Run `/planning-init <this issue>`.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
> the first piece and files each other piece as its own issue naming move 12, and places it
> nowhere in `planning/backlog.md`.
>
> First of three moves on the steps after the read: move 13 edits two of the same steps.
>
> ## Batch 16: Text keys before a radix sort
>
> **Why here:** one fix in each of the three steps that sort text keys by radix
> (`pk_history_build()`, `pk_events_group()`, `pk_effort_tally()`; `pk_history_units()` sorts only
> numbers); no file here is in a model's recovery sources, so no logged run.
>
> **Touches:** `R/pk_history_build.R`, `R/pk_events_group.R`, `R/pk_effort_tally.R`,
> `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_events_group.R`,
> `tests/testthat/test-pk_effort_tally.R`, `data-raw/recovery_mutate.R`, `NEWS.md`
>
> **The remedy, decided:** #118's body's (edited 2026-12-17). Each of the three steps'
> five radix sorts of text keys, `R/pk_history_build.R:327` (`history_sorted()`, on every path)
> and `:250` (only with `visit = "replicate"`), `R/pk_events_group.R:59`, and
> `R/pk_effort_tally.R:56` (`by = "visit"`) and `:87` (`by = "day"` or `"week"`), sorts through
> `text_order()` or `text_sorted()`, the bytes-marked sort `R/pk_history_times.R` already has,
> called where they are. A radix sort checks the encoding of only the first element of its first
> key: measured on 2026-12-17, a site of unknown encoding first in the table stops
> `pk_history_build()`, and a survey name so marked stops the other two. So each sort gets a test
> whose first key is so marked, reached through the argument that reaches it, and a mutation row.
> Not `enc2utf8()`, which writes text beyond ASCII as escapes in a C locale, and which the
> mutation table plants as a defect (`times-taxa-enc2utf8`). Not moved into `R/utils.R`, which
> is in every model's recovery sources.
>
> **At the gate:** nothing.
>
> | issue | title |
> |---|---|
> | #118 | Text of unknown encoding stops the steps after the read at a radix sort |

**Move 13.** Title: `Backlog move 13: a history's calendar, on the cameras' clock`

> **If we do it:** a detection history counts each unit's periods from its own start, cuts days
> at the cameras' midnight, and comes with each visit's days out for a detection covariate, so a
> short visit is read for what it is. **If we never do:** every unit runs on one UTC calendar
> from the survey's first day, a deployment far from Greenwich runs hours into another day once
> its read is moved to UTC, and a caller who wants days out builds the matrix by hand.
>
> Move 13 of `planning/backlog.md`. Run `/planning-init <this issue>`.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
> the first piece and files each other piece as its own issue naming move 13, and places it
> nowhere in `planning/backlog.md`.
>
> Waits on pull request #128 (#121), which gives `pk_records_wi()` the cameras' offset, and on
> move 12, which edits two of the same steps.
>
> ## Batch 17: A history's calendar
>
> **Why here:** one calendar in `pk_history_build()` decides all three: where a row's periods
> begin, on whose midnight, and which columns the days-out matrix keeps (#122 must keep #123's).
> #79's `data-raw/history_units_measure.R`, extended to take the offset and to run without a
> fixes file, measures each answer before it is chosen, once on each of the example bundle and
> #79's two camera surveys; the two surveys are the first user's bundles, outside the repository,
> so the move runs where they are. #125 also changes what the reader's help and the Wildlife
> Insights article say of UTC days, as #128 leaves them. No logged run: the new function's file
> joins `records_steps`. `research/records.md` is near the research check's 3,000 words after
> #128.
>
> **Touches:** `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R`,
> `R/pk_records_wi.R`, a new `R/pk_history_days.R`, `R/records-columns.R`,
> `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_effort_tally.R`,
> `tests/testthat/test-pk_history_units.R`, a new `tests/testthat/test-pk_history_days.R`,
> `data-raw/history_units_measure.R`, `data-raw/logs/history_units_measure/`,
> `data-raw/recovery_mutate.R`, `research/records.md`, `vignettes/wildlife-insights.Rmd`,
> `NEWS.md`
>
> **At the gate:** #123's columns and what a column means when it is not one date, where a row's
> periods begin, and how they meet `min_share`; #125's steps, one calendar or each row's own
> offset, and a row whose `utc_offset` is `NA`; #122's visit of zero days, days or a share of the
> period, and a visit `min_share` leaves out. The plan may split #122 into a pull request of its
> own, or #125.
>
> | issue | title |
> |---|---|
> | #123 | Count a detection history's periods from each unit's own start |
> | #125 | Count days in histories and effort on the cameras' clock, once a camera read is moved to UTC |
> | #122 | A matrix of each visit's days out, for a detection covariate |

**Move 14.** Title: `Backlog move 14: the species by units matrix, for richness`

> **If we do it:** the matrix `pk_fit_richness()` takes comes from the detection-record table by
> one tested step, with what a unit is stated. **If we never do:** every user builds it by hand,
> and two surveys' richness can differ by what each called a unit.
>
> Move 14 of `planning/backlog.md`. Run `/planning-init <this issue>`.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
> the first piece and files each other piece as its own issue naming move 14, and places it
> nowhere in `planning/backlog.md`.
>
> Waits on move 13, whose answer on what a column is this move's gate reads.
>
> ## Batch 18: The species by units matrix
>
> **Why here:** split from move 6 at its gate (2026-12-01), after #79, which has merged. Its plan
> and seven decisions are in #59's body. Its measurement of the richness article's two
> repeat-visit designs (`repeat_visits`, `repeat_few`) reads their facts from
> `R/recovery-richness.R` and adds nothing there: that file is in richness's recovery sources,
> and an edit costs a richness logged run. Its bundle is held by
> `tests/testthat/test-recovery-bundle.R`, as every bundle in `inst/vignette-data/` is.
>
> **Touches:** a new `R/pk_history_matrix.R`, `R/records-columns.R`, a new
> `tests/testthat/test-pk_history_matrix.R`, `tests/testthat/test-recovery-bundle.R`, a new
> `data-raw/richness_units.R`, a new `data-raw/logs/richness_units/`, `inst/vignette-data/`,
> `vignettes/richness.Rmd`, `research/records.md`, `data-raw/recovery_mutate.R`, `NEWS.md`
>
> **At the gate:** its columns (sites, visits or periods), what an unknown cell does, and which
> taxa are rows (its name and shape were settled on 2026-12-01, in its body).
>
> | issue | title |
> |---|---|
> | #59 | The species by units matrix from records, for richness |

### The placed count

The frozen set is 28 open issues (`findings.md`, "Frozen set"): 5 batched (#118; #123, #125,
#122; #59), 20 singles (18 as before, #121 and #126), 1 on the track (#9, the umbrella), 1
proposed closed (#8; on the track if the owner keeps it), and this pass's own issue (#127) on the
`**Verified:**` line. #59 was named only in a ticked batch's prose (split from move 6): placed
this pass. Nothing transferred.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Re-establish the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set
  must not stand), and refuse when that section is missing or empty

## Phase 2: Write the pass

- [x] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`,
  `GO-NEW` and `GO-MERGED`; write `planning/backlog.md` from `planning/active/backlog_draft.md`
  (the reviewed draft, stand-in umbrellas #9901, #9902 and #9903 for moves 12 to 14 until step
  7), changed only by the owner's answers at the go and the re-list; copy it to
  `$GD/backlog_draft.md` too, which step 5's re-list reads; the coverage check with
  `SWEEP_ISSUE=127`; then remove `planning/active/backlog_draft.md`
- [x] `/backlog-sweep` step 6: the three umbrella bodies to `$GD/umbrella_<n>.md` after the go
  stamp, `UMBRELLAS=3`, then the public scan of the file and every draft

## Phase 3: File

- [x] `/backlog-sweep` step 7: file the three umbrellas (and the research issue, if open decision
  2 is a), write their numbers into the Moves table, the `## Order` table and the batch sections;
  the tick check on a copy, `lanes` and the model check; comment #8's reason on it if open
  decision 1 is a, without closing it: the pull request closes it at the merge

## Phase 4: Commit, review, pull request

- [x] If open decision 1 is a: `research/public.md`'s status line and its step 9 say the
  registry row reads `readme: true` (2026-12-01) and `showcase` waits on the website, the
  `**Verified:**` date moved; a commit of its own
- [x] `/backlog-sweep` step 8 on this branch, never on `main`: commit `planning/backlog.md`
  ("Backlog pass: 3 moves, 3 batches, <c> closures")
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the pull request body carrying `Closes #127` and,
  if open decision 1 is a, `Closes #8`, outside any code span

## Validation

- [ ] Tests pass (nothing under `R/` changes; the pass edits `planning/`, and `research/public.md` with decision 1 a)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: `backlog_moves.sh unplaced` against the frozen set (every frozen
issue placed, #127 exempt); the tick of every open move on a copy; `lanes` showing the three
clashes this report names and no other; the model check; the public scan of the file and the
umbrella bodies clean; and the diff touching `planning/` only, with `research/public.md` beside
it where open decision 1 is a.
