# Task: Backlog sweep 2027-01-01 (#191)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session read the open issues and parks the report below as its plan. The build then writes `planning/backlog.md`, files three umbrella issues, and opens one pull request that closes this issue when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 6 moves, 7 batches, 0 closures, 30/30 placed

## Decided at the gate

Explored and drafted on 2026-12-31 (2027-01-01 in UTC) in a session a coordinator dispatched, with no plan gate in
its pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- The ten issues placed nowhere (#179 to #183, #185 to #189) all come from the last two reads against the books. Every
  open move but 27 is claimed, and a claimed move takes no fold; move 27 is a reader and shares no work with them. So
  they are four new moves.
- #193 and #194 were filed while this plan was under review, split from #28 at move 24's plan gate, where the answer was
  one reader a pull request. So each is a move of its own, and neither joins move 27, the one reader move nobody holds.
  #194 waits on move 22, whose readers open a workbook the same way, by the owner's answer on #27 of 2027-01-01.
- The pairs the two reads found go together, since each pair is one question asked of two estimates: help that leaves
  something out (#179, #187), checks that pass a poor estimate (#181, #188), designs that break nothing (#180, #189).
- Moves 31 and 33 wait on move 29: both edit `research/bayesian_alignment_richness.md`, and move 33 the check's entry
  for richness, which exist only on move 29's branch. Move 32 waits on move 31, whose gate decides whether a fit
  returns a new row: a yes is an issue of its own, built with move 32 so that the same logged runs are paid for once. Move 30 waits on nothing. A file two
  moves share is no wait.
- #181 and #188 each carry a decision the owner makes at move 31's own gate, with a suggested answer that costs no
  logged run. The sweep decides neither.
- #186 was filed without knowing how many lines the other models' reads leave out, so it was counted here: 15.
- The singles stay as the pass of 2026-12-30 left them. None of their conditions has been met. #107's and #5's questions could be asked at a
  move's own gate, and the last report, which the owner answered on 2026-12-31, left both as singles with that reason
  given: a yes to #107 is a design and logged runs of its own, and #5 has a function family's stem to ask for.
- Five research files are over their line: three are in #65 or #185, and two are recorded with no issue, as before.
- The Plan review raised no blocker and no fork for the owner. What it changed is in `review-plan.md`.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and no open issue's asks are all met on `main`. #65's are met on
its own branch, whose pull request #192 closes it.

### The moves and their batches

- **Move 30, umbrella #185**, batch 35, the lessons notes under their line again. Model `sonnet`: prose, as the last
  consolidation of these files was. Gate: for each file, a topic split
  into a file of its own (suggested), or which lessons go.
- **Move 31, a new umbrella** (#179, #187, #181, #188), batch 36, what two fits take as given and what their checks
  cannot see. Model `opus`: public help text over two estimates, with real choices. Gate: for #181 and #188 each,
  a sentence in the help (suggested), or more, in an issue of its own. Waits on move 29.
- **Move 32, a new umbrella** (#180, #189), batches 37 and 38, overlap and then richness measured where what each takes
  as given breaks. Model `opus`: designs and rules written before their runs, on a pattern five models already follow.
  Gate: whether the new patterns are a run of their own (suggested) or standard designs; each design's numbers and the
  truth it is held against; whether a simulator gains an argument. Waits on move 31. If its plan runs long, the run on
  new patterns is the piece to split off.
- **Move 33, a new umbrella** (#182, #183, #186), batch 39, the alignment read's passages and a row for a model's
  constants. Model `fable`: a read where a missed defect is expensive. Gate: whether the check asks for a row for each
  constant (suggested). Waits on move 29.

- **Move 34, umbrella #193**, batch 40, a weir's hourly counts. Model `opus`: a reader with its guards, as the ones before
  it. Gate: the reader's name.
- **Move 35, umbrella #194**, batch 41, an underwater camera trap's workbook. Model `opus`, as 34. Gate: the reader's name,
  and what a video nobody annotated means for a species not seen. Waits on move 22.

No batch is `likely` headless: each has a gate. **Moves 30 and 34 can start once this merges**, 31 and 33 once move 29
has merged as well, 35 once move 22 has, and 32 after 31.

### Ranked top three

1. Move 31: a fit that passes every check while its estimate is poor was found in activity overlap (#181) and then again
   in richness (#188), and an assumption missing from the help likewise (#179, #187), so the recurrence puts it first.
2. Move 30: both notes are read at the start of every branch and added to at its end, and both are over their line.
3. Move 32: it measures what move 31's help can only state.

Move 31 is first by worth and not by date: moves 30 and 34 are the ones that can start at once.

### The singles that stay

- #38, #97, #107, #139: each asks the owner whether a fit should take or return something new.
- #4 and #5: each has a function family's stem to ask the owner for, and #5 is a survey of platforms first.
- #29: needs a schema in crate, whose own issue for it (73) is open; crate 0.29.0 has none.
- #51: waits on an unmarked release.

### The waits, and what claimed branches build

No row is waiting on anything outside the file. No member was dropped from a move and no batch is in no move. Moves
22, 24, 25, 26 and 29 are claimed, each with its branch on origin. Move 26 has pull request #192 open.

- **Move 29's branch (#80)** names all ten issues, and settles none: it filed #187, #188 and #189, added seven lessons to
  #185's body and left `research/lessons.md` alone, and its pattern file still has `gof_refit`'s sentence of #182.
- **Move 26's branch (#65)** adds no mention of the ten and settles none. It adds a sentence to `research/lessons_results.md`, which is #185's second file, and splits `research/recovery.md` into a file
  a model, so batches 37 and 38 name both the old file and the new ones.
- Moves 22 and 24 are being built, and neither has a pull request yet. Move 24's branch adds to the pass of 2026-12-30's
  `**Verified:**` paragraph that #193 and #194 are placed nowhere in this file, which this pass makes untrue. Move 25's has planning files alone; the three questions in its umbrella's body were answered on
  2027-01-01, and none changes a batch here.

The ten, #193, #194 and #29 all carry the label of #9's track. #9's body says the order of its open members is
this file's, so placing them here breaks no order the owner wrote.

### Other repos' open work

Searched across the organisation for the subjects of the ten: nothing open outside this repo. For #29, crate's issue 73.

### The lanes the pass makes

Ordered: 31 after 29, 33 after 29, 32 after 31, 35 after 22. Moves 34 and 35 share the record table's files with each
other and with moves 22, 24 and 27. Move 30 shares `research/lessons.md` with moves 22, 24, 27, 29, 34 and 35,
`research/lessons_results.md` with move 26, and the two index files with most. Moves 31, 32 and 33 share the alignment files and their check with each other
and with moves 25, 26 and 29. Each is a clash and no wait: both run, and whichever merges second brings `main` in. The
sweep's lanes check prints every pair with its files from the Touches lines, and no copy of that list is kept here.

No document takes a section per move: each of these moves edits its own rows or topics in the files they share.

No open pull request belongs to no move.

### Orders outside the moves

#38, #97, #107 and #139 would edit the alignment files, and #107 and #38 the fits' checks, but each waits on the owner's
answer, so the moves go first. #51 and #29 wait on releases and share only `data-raw/recovery_mutate.R` and
`research/recovery_guards.md` (#51).

### Research issues

None to file. `research/recovery.md` is #65's. `research/lessons.md` (3,159 words) and `research/lessons_results.md`
(3,069) are #185's. `research/bayesian_alignment.md` (4,865) and `research/bayesian_alignment_removal.md` (3,221) are over
their line as at every pass since #64 and #52 set them, and are recorded, as those passes did.

### The umbrellas

Moves 30, 34 and 35 have their one member as umbrella: #185, #193 and #194. The other three are filed as below.

#### Move 31

Title: `Backlog move 31: what two fits take as given, and what their checks cannot see`

> **If we do it:** a user of `pk_fit_overlap()` or `pk_fit_richness()` reads in its help everything the estimate takes as given, and what its two checks cannot see. **If we never do:** the help of both leaves out an assumption that one wrong record or one night-blind camera breaks, and a fit that passes every check is taken for a good one.
>
> Move 31 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 31.
>
> **Waits on:** move 29, ticked in `planning/backlog.md` first.
>
> ## Batch 36: What two fits take as given, and what their checks cannot see
>
> **Why here:** one pass over the help of the same two fits; the lines the alignment files and the references record cite move once, and one run of the alignment check serves all four
>
> **Touches:** `R/pk_fit_overlap.R`, `R/pk_fit_richness.R`, `R/pk_diag_sample.R`, `man/pk_fit_overlap.Rd`, `man/pk_fit_richness.Rd`, `man/pk_diag_sample.Rd`, `vignettes/overlap.Rmd`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment_richness.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `NEWS.md`
>
> Activity overlap and richness are the two estimates with no model behind them, so their help and two checks each are all
> a user has. #179: `?pk_fit_overlap` states nothing the estimate takes as given. The article states three things, and a
> fourth is stated nowhere: that a species is as likely to be detected at one hour as at another while it is active. #187:
> `?pk_fit_richness` states two of its article's three, and leaves out that the species are told apart correctly and the
> community does not change. #181: with 100 and 200 detections of each species an overlap fit passes both checks while, on
> the pair of patterns measured near the top of the range, its estimates average 75.1% and 77.0% where the truth is 79.4%.
> #188: on four richness designs the fits that pass both checks average further from the truth than all fits do. Help text
> moves no model's digest, so the suggested answers cost no logged run. It does move lines: the rows of the two alignment
> files that cite them are renumbered. `research/references.csv` is anchored by text, so a row changes only where its line is
> reworded, or where its note names a line number, as two notes do. The row `visits_independent` of each file, which
> says the help should change, is read again and its anchor in the check's entry moves to the new sentence. The richness
> file is written by #80, which is why this waits on move 29. `research/README.md` says of each file that it
> has a row that should change.
>
> **Gate:** for #181, the two checks as now with a sentence in `?pk_fit_overlap` and `?pk_diag_sample` (suggested), a third
> row between 50 and 400 detections, or a note on the two rows there. A third row cannot be one that fails, since every
> survey with fewer than 400 detections of either species would then fail a check. For #188, the two checks as now with a sentence in
> `?pk_fit_richness` of what was measured (suggested), or a measurement first of whether anything a fit holds marks a
> survey whose estimate is far off. A row or a note changes what a fit returns, which costs that estimate's logged runs,
> so it is split from this move as an issue of its own, and so is the measurement. An issue for a row or a note belongs
> with batch 37 or 38, which pays for the same runs.
>
> Members: #179, #187, #181, #188.
>
> | issue | title |
> |---|---|
> | #179 | pk_fit_overlap()'s help does not say what the estimate takes as given |
> | #187 | pk_fit_richness()'s help states two of the three things the estimate takes as given |
> | #181 | Between 50 and 400 detections an overlap fit passes every check while it runs low at high overlap |
> | #188 | A richness fit can pass both of its checks while its estimate is half the community |

#### Move 32

Title: `Backlog move 32: overlap, then richness, measured where what each takes as given breaks`

> **If we do it:** the articles on activity overlap and richness can say how far each thing the estimate takes as given matters, and overlap is measured on activity patterns its smoothing was not chosen on. **If we never do:** no number says what a burst counted as many detections, pooled places, a misnamed species or a changing community does to either estimate.
>
> Move 32 of `planning/backlog.md`, which holds the batches as they stand. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 32.
>
> **Waits on:** move 31, ticked in `planning/backlog.md` first.
>
> ## Batch 37: Overlap on patterns its smoothing did not see, and where what it takes as given breaks
>
> **Why here:** one mutation table, one check of the alignment files and one review serve this batch and the next
>
> **Touches:** `R/recovery-overlap.R`, `R/pk_fit_overlap.R`, `man/pk_fit_overlap.Rd`, `R/pk_sim_overlap.R`, `man/pk_sim_overlap.Rd`, `tests/testthat/test-pk_sim_overlap.R`, a new `data-raw/overlap_patterns.R`, a new `data-raw/logs/overlap_patterns/`, a new `research/recovery_patterns.csv`, a new `inst/vignette-data/patterns_overlap.rds`, `data-raw/runs_list.tsv`, `data-raw/recovery_tables.R`, `tests/testthat/test-recovery-overlap-designs.R`, `tests/testthat/test-recovery-overlap-hard.R`, `tests/testthat/test-recovery-overlap.R`, `tests/testthat/test-recovery-bundle.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `data-raw/logs/overlap_smoothing/`, `data-raw/logs/overlap_interval/`, `inst/vignette-data/recovery_overlap.rds`, `inst/vignette-data/smoothing_overlap.rds`, `inst/vignette-data/interval_overlap.rds`, `research/recovery.csv`, `research/recovery_designs.csv`, `research/recovery_flags.csv`, `research/recovery_smoothing.csv`, `research/recovery_interval.csv`, `research/recovery.md`, `research/recovery_overlap.md`, `research/recovery_guards.md`, `research/public.md`, `research/bayesian_alignment_overlap.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `vignettes/overlap.Rmd`, `NEWS.md`
>
> #180 has two parts. The four standard designs are four of the 45 pairs of patterns the smoothing constant was chosen on,
> and the first part measures the estimate on patterns that run did not hold, inside the standard range at 400 detections.
> No design breaks what the estimate takes as given, and the second part adds a hard design for each such thing: a burst of
> detections of one animal, two places with different patterns pooled, detections thinned at some hours. Each rule is written before its run, and whether the
> smoothing is looked at again is a question for the numbers and not part of this. What it costs: `R/recovery-overlap.R`
> is in the digest of three bundles, so the logged run, the smoothing run and the interval run are all made again, on the
> machine the bundles name; on 2026-12-02, beside other runs, they took 85, 56 and 67 minutes. The
> mutation table comes after both batches' logged runs, as a closing phase of the move. An issue that move 31's gate splits off for
> a row or a note is built with this batch, so that its runs are paid for once: that is why this waits on move 31.
>
> Four things to plan for. A design that breaks an assumption can sit inside the standard range, where the design test, and
> the article above its table of hard surveys, say every hard design misses a condition; occupancy's design test has the
> wording for that case. The designs are counted in several places: `vignettes/overlap.Rmd` stops unless there are four
> standard and five hard, and its list of number words ends at ten, which three more designs pass; the design test, `research/public.md`,
> the recovery notes' index and the alignment file's row `hard_designs` have the count too. `?pk_fit_overlap` says every pair simulated
> in the range averaged within 0.02 of the truth at 400 detections, which a new pattern can make false. And the two parts share a file and
> no decision, so the first is the piece to split off where the plan runs long. File names above are free to change.
>
> **Gate:** whether the new patterns are a run of their own (suggested), which leaves the package's interval and its bar as they are,
> or standard designs, which enter the run that chooses the interval and so can change what a fit returns. The patterns and the
> rule their run is read by. For each hard design, its numbers and the truth it is held against, where there are two: the
> overlap of what was detected or of when the animals are active, and of the places pooled or averaged over them. Whether a
> survey is changed after it is drawn, inside the design (suggested, since no export changes), or `pk_sim_overlap()` gains
> an argument, with which a user could draw such a survey. All are written before any run.
>
> **Done when:** `vignettes/overlap.Rmd` says how far each thing matters, and its list of what was not tried no longer
> names bursts or pooled places.
>
> Members: #180.
>
> | issue | title |
> |---|---|
> | #180 | Activity overlap's standard designs are all pairs of the patterns its smoothing was chosen on, and no design breaks what it takes as given |
>
> ## Batch 38: Richness where what it takes as given breaks
>
> **Why here:** the same gap as batch 37's, in the other estimate with no model
>
> **Touches:** `R/recovery-richness.R`, `R/pk_sim_richness.R`, `man/pk_sim_richness.Rd`, `tests/testthat/test-pk_sim_richness.R`, `tests/testthat/test-recovery-richness-designs.R`, `tests/testthat/test-recovery-richness.R`, `tests/testthat/test-recovery-bundle.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `data-raw/logs/richness_range/`, `data-raw/logs/richness_units/`, `inst/vignette-data/recovery_richness.rds`, `inst/vignette-data/range_richness.rds`, `inst/vignette-data/units_richness.rds`, `research/recovery.csv`, `research/recovery_designs.csv`, `research/recovery_flags.csv`, `research/recovery_range.csv`, `research/recovery_range_theirs.csv`, `research/recovery.md`, `research/recovery_richness.md`, `research/recovery_guards.md`, `research/public.md`, `research/bayesian_alignment_richness.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `vignettes/richness.Rmd`, `NEWS.md`
>
> #189: three hard designs, each asserting what it is measured to do: units of two kinds, half detecting every species at a
> fraction of the other half's chance; a small share of detections recorded as a species not in the community; and a
> community that changes once. The first breaks that a species has one chance of being detected in any unit, which no
> design breaks now, and the other two the third thing the estimate takes as given. `R/recovery-richness.R` is in the
> digest of three bundles, so the logged run, the range run and the run of a visit against a site as the unit are made
> again: 14 and 65 minutes on 2026-12-02, beside other runs, and under a minute on 2026-12-26. The article stops unless there
> are ten hard designs and thirteen in all, and its list of number words ends at thirteen; `research/public.md`, the recovery
> notes' index and the alignment file's row `hard_designs` have the count too. A design that breaks an assumption can sit
> inside the standard range, where the article stops unless each hard design misses one or two conditions, and the design
> test names the ones each misses; occupancy's design test has the wording for that case. A default of a new argument is a
> setting the alignment check asks a row for.
>
> **Gate:** the numbers of each design, written before its run. The truth each is held against where there are two, as with a
> community that changes: the species ever present, or those present at one time. Whether a survey is changed after it is
> drawn, inside the design (suggested, since no export changes), or `pk_sim_richness()` gains an argument, with which a user
> could draw such a survey.
>
> **Done when:** `vignettes/richness.Rmd` says how far each thing matters, and its list of what was not tried no longer names
> species mistaken for one another or a community that changes.
>
> Members: #189.
>
> | issue | title |
> |---|---|
> | #189 | No richness design has units of two kinds, a species misnamed or a community that changes |

#### Move 33

Title: `Backlog move 33: the alignment read's passages, and a row for a model's constants`

> **If we do it:** two rows of the read of peek's models against *Statistical Rethinking* and *Bayesian Data Analysis* (BDA3) rest on every page found, and a constant a model sets in its own file cannot change without a row that says what it is. **If we never do:** one row stays short of five pages, and 15 lines of the constants in three models' files are cited by no row.
>
> Move 33 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 33.
>
> **Waits on:** move 29, ticked in `planning/backlog.md` first.
>
> ## Batch 39: The alignment read's passages, and a row for a model's constants
>
> **Why here:** all three edit the alignment files or their check, and one run of the check and its planted defects serves them
>
> **Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/bayesian_alignment_removal.md`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment_richness.md`, `research/references.md`, `research/references.csv`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `data-raw/bayesian_alignment_mutate.py`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`
>
> #182: the pattern file's row `gof_refit` says BDA3 names the bootstrap on one page, and #182 lists five more. #183: what
> the two books have on a time that wraps round a cycle, read whole (BDA3 pp. 502 to 510) against overlap's row
> `kernel_rule`. Each passage is read on its printed page before a sentence is written from it, so the work runs on a
> machine that has the two PDFs, and a page or a quote added changes the counts the check pins for that file. The overlap
> file is at the research check's line of 3,000 words, so a sentence added there is paid for by one cut. #186: the check
> asks for no row for a constant a model's own file sets at its top level. Counted on 2026-12-31 by #186's script, which
> counts the line that opens a constant too, the value lines no row cites are 1 of 2 in occupancy, 12 of 15 in multi-scale
> occupancy, 2 of 3 in removal and none of 29 in overlap. #80's read leaves 1 of richness's 24, a `list(` that opens a
> call. Of the 15 uncited across the three models 8 hold a number, most
> of them in the four constants behind the rules that chose multi-scale's floors and range. Anchors alone cannot cover
> them: an anchor must be a whole line that is in its file once, and `margin = 2` is twice in `R/recovery-multiscale.R`, so the
> walk holds a repeated line by its constant's name. The script reads a model's own three files. Of the files every model
> shares, `R/recovery.R` sets six more at its top level and `R/utils.R` one, some of which have a row, and the plan says whether the walk
> reads those. Where it joins the check, the check's header and the limits of the overlap and richness files, which say such a
> constant asks for no row, are corrected. `research/README.md` counts each file's rows, `CLAUDE.md` says what the check
> asks, and `research/references.md`, with the rows of `research/references.csv` anchored in it, counts the verdicts
> outside the books, if that of `gof_refit` changes. #80 writes richness's file and its entry in the check, which is why this waits on
> move 29. Nothing under `R/` changes, so no logged run. Once the walk is in, a constant that a later design adds needs a row.
>
> **Gate:** for #186, the walk joins the check for every model (suggested), so that a constant added or changed fails until a
> row says what it is, or the check stays as it is, at no cost, with the limit in its header. If it joins: whether a line
> that only opens a constant or a call needs a row, or only the lines that hold a value (suggested). The verdict of a row read again goes to
> the owner only if it changes.
>
> **Done when:** the check passes on all five models, each new failure it can report is seen red by a planted defect, a line
> excused from the walk is named with its reason, and each page #182 lists has been read, and BDA3 pp. 502 to 510.
>
> Members: #182, #183, #186.
>
> | issue | title |
> |---|---|
> | #182 | The alignment read's row gof_refit says BDA3 names the bootstrap on one page; five more have it |
> | #183 | Overlap's read: what the two books have on a time that wraps round a cycle |
> | #186 | The alignment check asks no row for a constant a model's file sets at its top level |

### Edits to members' bodies

One line at the end of each body: "Move N of `planning/backlog.md`: read batch B there before planning.", with N and B:

- **#185**: 30 and 35
- **#179, #181, #187, #188**: 31 and 36
- **#180**: 32 and 37; **#189**: 32 and 38
- **#182, #183, #186**: 33 and 39
- **#193**: 34 and 40
- **#194**: 35 and 41, and "After move 22 (#27), whose readers open a workbook the same way." Its second question for
  the gate is marked answered by #27: a reader opens a workbook

And two that set a sentence right:

- **#186**: "It was not run on occupancy, multi-scale occupancy or removal, so how many of their value lines no row cites
  is not known." becomes "Run on the other models on 2026-12-31, it found 1 of 2 value lines cited by no row in occupancy,
  12 of 15 in multi-scale occupancy and 2 of 3 in removal; #80's read cites 23 of richness's 24." And "all four models"
  in option (a), with "the other three models'" after it, is set right for five.
- **#185**: the title says seven lessons and the body holds fourteen, so the title becomes "research/lessons.md is past
  its 3,000-word line, and fourteen lessons of the last two reads are not in it". In the body, the counts that mean all
  of them follow: "the seven below", "these seven live only in this issue", "add the seven" and "only keeps the seven".
  "The seven above", which means the first read's, stays.

### The placed count

Frozen set: 30 open issues. Batched 19: twelve placed by this pass, and seven in open moves already (#27, #28, #65, #80, #81,
#83, #104). Singles 8 (#4, #5, #29, #38, #51, #97, #107, #139). Move 25's umbrella (#177), the track (#9), and this sweep's
own issue (#191), named only in the `**Verified:**` paragraph. None closed, none transferred, none left open in a ticked
batch. The coverage check on the draft names only #191.

public repo: the file, the umbrellas' bodies and the body edits will be scanned before writing.

## Phase 1: Write the pass

- [x] Merge `origin/main` into this branch first, whatever has landed
- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to the sweep's
  frozen file in the git directory every time, replacing whatever is there, and refuse when that section is
  missing or empty. The record stays in `findings.md`, where the go reads it
- [x] `/backlog-sweep` step 5 with this pass's issue number, the draft made by
  `planning/active/backlog_edits.py` over origin's file, then step 6, with three umbrella bodies drafted, and the scan.
  Before the script runs, set its `VERIFIED` paragraph right for what has landed since: the open moves, the commit, the
  count of open issues, "every open move but 27 ... is claimed" and the word counts. Where move 22, 24, 26 or 29 has merged by
  then, read batches 35 to 41 against it too: the word counts, the alignment files' rows, the recovery notes'
  files. Where move 24 has merged, take out the sentence its branch added that #193 and #194 are placed nowhere; where
  it has not, say in the pull request's body that move 24 drops it when it merges `main`
- [x] Step 7: file the three umbrellas with no label, write their numbers in the file in place of the stand-ins, make
  the body and title edits above, and run the tick, lanes, model and umbrella checks. Moves 30, 34 and 35 have
  their one member as umbrella: what the umbrella check prints of each is read, and its body takes only the edits above. No closure to comment
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge
  `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [ ] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived
  `findings.md`; the pull request's body carries `Closes #191` outside any code span, and no closing word
  before another issue

## Validation

- [x] No code changes (`planning/` only): the pull request's check runs the suite
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The coverage check places all 30 frozen issues (#191 exempt); the reader of members lists the twelve in moves 30 to
35; the tick check says every open move ticks cleanly on a copy; the lanes print four new ordered pairs, and a
fifth through them (32 after 29), and no move as unknown; the model check names no move outside the rubric; the scan
is clean.
