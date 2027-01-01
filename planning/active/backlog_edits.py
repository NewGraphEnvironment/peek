"""Edit planning/backlog.md in place for the pass of 2026-12-31 (#191).

Usage: python3 backlog_edits.py <path to the backlog file>

Each edit is on an anchor that must match exactly once. On any refusal nothing is written and the
exit status is 1. A second run refuses, by the new moves' stand-in numbers.
"""
import re
import sys

STANDINS = ("#90001", "#90002", "#90003")

VERIFIED = """**Verified:** 2026-12-31 against 30 open issues, moves 22, 24, 25, 26, 27 and 29 open · **Produced by:** a read of
the ten open issue bodies this file placed nowhere (#179 to #183 and #185 to #189, none with a comment), and of every
single's, for whether what it waits on still holds; and of #193 and #194, split from #28 at move 24's plan gate while this
pass was under review · probed against `origin/main` `96e2553` (peek 0.11.2), after moves 23
and 28 merged as pull requests #190 and #184 · the ten come from the reads of activity overlap and of richness against
the two books, and every open move but 27, a reader, is claimed, so none of the ten is folded: they are four new moves, and the two readers a move each, as that gate had it · #187's
example gives its body's numbers to the digit (18.0 and 20.4 species; upper ends 33.9 and 40.3), and the means and
coverages #181 quotes are those of `research/recovery.csv` · #187's body was edited on 2027-01-01, while this file
was written, and its two new examples were run: the first holds of iNEXT's interval, and the second of the fit's, which starts
at the species observed (35, where iNEXT's starts at 35.6) · #186 did not know how many value lines of the other
models' constants no row cites: by its own script, pointed at each model's three files, 1 of 2 in occupancy, 12 of 15 in multi-scale
occupancy and 2 of 3 in removal, against 0 of 29 in overlap · the singles stay, each for the reason it gives: unmarked
1.5.2 is still CRAN's latest (#51), crate's issue 73 is open (#29), and the others each ask the owner something ·
move 22 merged after the report, as pull request #195 (0.12.0), and closed #27 ·
nothing else open in the organisation was found on these subjects · the research check flagged `research/recovery.md`
(24,282 words, #65), `research/lessons.md` (3,159, and 3,215 once move 22 had merged) and `research/lessons_results.md` (3,069), both #185's, and
`research/bayesian_alignment.md` (4,865) and `research/bayesian_alignment_removal.md` (3,221), over their line as at
earlier passes: no new issue · no closure proposed · this pass is #191.
"""

MOVES = """| - [ ] 30 | #185 | 35: the lessons notes, under their line again (1 issue) | open | D | — | sonnet |
| - [ ] 31 | #90001 | 36: what two fits take as given, and what their checks cannot see (4 issues) | open | C | 29 | opus |
| - [ ] 32 | #90002 | 37, 38: overlap, then richness, measured where what each takes as given breaks (2 issues) | open | C | 31 | opus |
| - [ ] 33 | #90003 | 39: the alignment read's passages, and a row for a model's constants (3 issues) | open | C | 29 | fable |
| - [ ] 34 | #193 | 40: a weir's hourly counts (1 issue) | open | A | — | opus |
| - [ ] 35 | #194 | 41: an underwater camera trap's workbook (1 issue) | open | A | 22 | opus |
"""

ORDER = """| 35 | #185 | the lessons notes, under their line again: #185 | 1 | for each of the two files, a topic split into a file of its own (suggested), or which lessons go | — | every branch reads these notes at its start and adds to them at its end, and both are over their line |
| 36 | #90001 | what two fits take as given, and what their checks cannot see: #179, #187, #181, #188 | 4 | for #181 and #188 each: the checks as now, with the help saying what was measured (suggested), or more, in an issue of its own | — | one pass over the help of the same two fits; the lines the alignment files and the references record cite move once, and one run of the alignment check serves all four |
| 37 | #90002 | overlap on patterns its smoothing did not see, and where what it takes as given breaks: #180 | 1 | whether the new patterns are a run of their own (suggested) or standard designs; each design's numbers and truth, written before its run | — | one mutation table, one check of the alignment files and one review serve this batch and the next |
| 38 | #90002 | richness where what it takes as given breaks: #189 | 1 | each design's numbers and truth, written before its run; whether the simulator gains an argument | — | the same gap as batch 37's, in the other estimate with no model |
| 39 | #90003 | the alignment read's passages, and a row for a model's constants: #182, #183, #186 | 3 | #186: the check asks for a row (suggested), or the limit stays in its header | — | all three edit the alignment files or their check, and one run of the check and its planted defects serves them |
| 40 | #193 | a weir's hourly counts: #193 | 1 | the reader's name | — | its other decisions are made; split from #28 at its plan gate, one reader a pull request |
| 41 | #194 | an underwater camera trap's workbook: #194 | 1 | the reader's name; what a video nobody annotated means for a species not seen | — | split from #28 likewise, and opens a workbook the way batch 27's readers do |
"""

BATCHES = """### 35. The lessons notes, under their line again

- [ ] Carried by move 30, #185

**Touches:** `research/lessons.md`, `research/lessons_results.md`, a new `research/lessons_reads.md`, a new `research/lessons_articles.md`, `research/README.md`, `CLAUDE.md`

#185: by the research check `research/lessons.md` is 3,215 words and `research/lessons_results.md` 3,069, over a line of
3,000 (read 2026-12-31, after move 22 merged), and the lessons of the last two reads against the books, numbered in #185's body, stand
only there. The suggested split moves the topic "The references and the reads against the two books" to a file of
its own, whose name above is free to change: most of those lessons belong there, and nothing is cut to make room. The
second file is over by less, and needs an answer of its own. `CLAUDE.md` and `research/README.md` say which file holds
what. #132, which wrote both files, found that shortening a lesson loses its condition, its referent or its order
where a check of names and numbers passes, so a fresh reader walks each changed lesson against the old one. Prose
only, so no logged run.

**Gate:** for `research/lessons.md`, a topic split into a file of its own (suggested), or lessons cut. For
`research/lessons_results.md`, the same choice: its topic on articles and their review split out (suggested, since some of
those lessons belong there), or lessons cut. A cut is named in the plan with the guard or the lesson that now holds what
it said. A split loses nothing and gives a branch one more file to choose from at its start.

**Done when:** each lessons file is at least 300 words under the line of 3,000 by the research check, and each lesson
numbered in #185's body is in one of them or the plan says why not.

Members: #185.

### 36. What two fits take as given, and what their checks cannot see

- [ ] Carried by move 31, #90001

**Touches:** `R/pk_fit_overlap.R`, `R/pk_fit_richness.R`, `R/pk_diag_sample.R`, `man/pk_fit_overlap.Rd`, `man/pk_fit_richness.Rd`, `man/pk_diag_sample.Rd`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`, `tests/testthat/test-pk_fit_richness.R`, `data-raw/richness_range.R`, `research/recovery.md`, `research/recovery_richness.md`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment_richness.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `CLAUDE.md`, `NEWS.md`

Activity overlap and richness are the two estimates with no model behind them, so their help and two checks each are all
a user has. #179: `?pk_fit_overlap` states nothing the estimate takes as given. The article states three things, and a
fourth is stated nowhere: that a species is as likely to be detected at one hour as at another while it is active. #187:
`?pk_fit_richness` states two of its article's three, and leaves out that the species are told apart correctly and the
community does not change. Its body also lists sentences about
iNEXT's interval and variance to set right, in the help and elsewhere, with where each copy stands. That list has grown since it was
filed, so it is read there and not repeated here. #181: with 100 and 200 detections of each species an overlap fit passes both checks while, on
the pair of patterns measured near the top of the range, its estimates average 75.1% and 77.0% where the truth is 79.4%.
#188: on the four richness designs in its table the fits that pass both checks average further from the truth than all fits do. Help text
moves no model's digest, so the suggested answers cost no logged run. It does move lines: the rows of the two alignment
files that cite them are renumbered. `research/references.csv` is anchored by text, so a row changes only where its line is
reworded, or where its note names a line number, as two notes do. The row `visits_independent` of each file, which
says the help should change, is read again and its anchor in the check's entry moves to the new sentence. So is every other row and
paragraph of the two files that names one of this batch's four issues. The richness
file is written by #80, which is why this waits on move 29. `research/README.md` says of each file that it
has a row that should change.

**Gate:** for #181, the two checks as now with a sentence in `?pk_fit_overlap` and `?pk_diag_sample` (suggested), a third
row between 50 and 400 detections, or a note on the two rows there. A third row cannot be one that fails, since every
survey with fewer than 400 detections of either species would then fail a check. For #188, the two checks as now with a sentence in
`?pk_fit_richness` of what was measured (suggested), or a measurement first of whether anything a fit holds marks a
survey whose estimate is far off. A row or a note changes what a fit returns, which costs that estimate's logged runs,
so it is split from this move as an issue of its own, and so is the measurement. An issue for a row or a note belongs
with batch 37 or 38, which pays for the same runs.

Members: #179, #187, #181, #188.

### 37. Overlap on patterns its smoothing did not see, and where what it takes as given breaks

- [ ] Carried by move 32, #90002

**Touches:** `R/recovery-overlap.R`, `R/pk_fit_overlap.R`, `man/pk_fit_overlap.Rd`, `R/pk_sim_overlap.R`, `man/pk_sim_overlap.Rd`, `tests/testthat/test-pk_sim_overlap.R`, a new `data-raw/overlap_patterns.R`, a new `data-raw/logs/overlap_patterns/`, a new `research/recovery_patterns.csv`, a new `inst/vignette-data/patterns_overlap.rds`, `data-raw/runs_list.tsv`, `data-raw/recovery_tables.R`, `tests/testthat/test-recovery-overlap-designs.R`, `tests/testthat/test-recovery-overlap-hard.R`, `tests/testthat/test-recovery-overlap.R`, `tests/testthat/test-recovery-bundle.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `data-raw/logs/overlap_smoothing/`, `data-raw/logs/overlap_interval/`, `inst/vignette-data/recovery_overlap.rds`, `inst/vignette-data/smoothing_overlap.rds`, `inst/vignette-data/interval_overlap.rds`, `research/recovery.csv`, `research/recovery_designs.csv`, `research/recovery_flags.csv`, `research/recovery_smoothing.csv`, `research/recovery_interval.csv`, `research/recovery.md`, `research/recovery_overlap.md`, `research/recovery_guards.md`, `research/public.md`, `research/bayesian_alignment_overlap.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `vignettes/overlap.Rmd`, `NEWS.md`

#180 has two parts. The four standard designs are four of the 25 pairs of patterns the smoothing constant was chosen on,
of 45 run, and the first part measures the estimate on patterns that run did not hold, inside the standard range at 400 detections.
No design breaks what the estimate takes as given, and the second part adds a hard design for three such things: a burst of
detections of one animal, two places with different patterns pooled, detections thinned at some hours. The fourth, that the times of day
are the ones that matter to the animals, has no design in #180, so the gate asks about it. Each rule is written before its run, and whether the
smoothing is looked at again is a question for the numbers and not part of this. What it costs: `R/recovery-overlap.R`
is in the digest of three bundles, so the logged run, the smoothing run and the interval run are all made again, on the
machine the bundles name; on 2026-12-02, beside other runs, they took 85, 56 and 67 minutes. The
mutation table comes after both batches' logged runs, as a closing phase of the move. An issue that move 31's gate splits off for
a row or a note is built with this batch, so that its runs are paid for once: that is why this waits on move 31.

Four things to plan for. A design that breaks an assumption can sit inside the standard range, where the design test, and
the article above its table of hard surveys, say every hard design misses a condition; occupancy's design test has the
wording for that case. The designs are counted in several places: `vignettes/overlap.Rmd` stops unless there are four
standard and five hard, and its list of number words ends at ten, which three more designs pass; the design test, `research/public.md`,
the recovery notes' index and the alignment file's row `hard_designs` have the count too. `?pk_fit_overlap` says every pair simulated
in the range averaged within 0.02 of the truth at 400 detections, which a new pattern can make false. And the two parts share a file and
no decision, so the first is the piece to split off where the plan runs long. File names above are free to change.

**Gate:** whether the new patterns are a run of their own (suggested), which leaves the package's interval and its bar as they are,
or standard designs, which enter the run that chooses the interval and so can change what a fit returns. The patterns and the
rule their run is read by. For each hard design, its numbers and the truth it is held against, where there are two: the
overlap of what was detected or of when the animals are active, and of the places pooled or averaged over them. Whether a
survey is changed after it is drawn, inside the design (suggested, since no export changes), or `pk_sim_overlap()` gains
an argument, with which a user could draw such a survey. Whether times read by the clock where the animals keep to the sun get a
design too, or the article names them as not tried (suggested). All are written before any run.

**Done when:** `vignettes/overlap.Rmd` says how far each thing measured matters, and its list of what was not tried no longer
names bursts or pooled places.

Members: #180.

### 38. Richness where what it takes as given breaks

- [ ] Carried by move 32, #90002

**Touches:** `R/recovery-richness.R`, `R/pk_sim_richness.R`, `man/pk_sim_richness.Rd`, `tests/testthat/test-pk_sim_richness.R`, `tests/testthat/test-recovery-richness-designs.R`, `tests/testthat/test-recovery-richness.R`, `tests/testthat/test-recovery-bundle.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `data-raw/logs/richness_range/`, `data-raw/logs/richness_units/`, `inst/vignette-data/recovery_richness.rds`, `inst/vignette-data/range_richness.rds`, `inst/vignette-data/units_richness.rds`, `research/recovery.csv`, `research/recovery_designs.csv`, `research/recovery_flags.csv`, `research/recovery_range.csv`, `research/recovery_range_theirs.csv`, `research/recovery.md`, `research/recovery_richness.md`, `research/recovery_guards.md`, `research/public.md`, `research/bayesian_alignment_richness.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/README.md`, `vignettes/richness.Rmd`, `NEWS.md`

#189: three hard designs, each asserting what it is measured to do: units of two kinds, half detecting every species at a
fraction of the other half's chance; a small share of detections recorded as a species not in the community; and a
community that changes once. The first breaks that a species has one chance of being detected in any unit, which no
design breaks now, and the other two the third thing the estimate takes as given. `R/recovery-richness.R` is in the
digest of three bundles, so the logged run, the range run and the run of a visit against a site as the unit are made
again: 14 and 65 minutes on 2026-12-02, beside other runs, and under a minute on 2026-12-26. The article stops unless there
are ten hard designs and thirteen in all, and its list of number words ends at thirteen; `research/public.md`, the recovery
notes' index and the alignment file's row `hard_designs` have the count too. A design that breaks an assumption can sit
inside the standard range, where the article stops unless each hard design misses one or two conditions, and the design
test names the ones each misses; occupancy's design test has the wording for that case. A default of a new argument is a
setting the alignment check asks a row for.

**Gate:** the numbers of each design, written before its run. The truth each is held against where there are two, as with a
community that changes: the species ever present, or those present at one time. Whether a survey is changed after it is
drawn, inside the design (suggested, since no export changes), or `pk_sim_richness()` gains an argument, with which a user
could draw such a survey.

**Done when:** `vignettes/richness.Rmd` says how far each thing matters, and its list of what was not tried no longer names
species mistaken for one another or a community that changes, and says of units of different sizes only what is still untried.

Members: #189.

### 39. The alignment read's passages, and a row for a model's constants

- [ ] Carried by move 33, #90003

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/bayesian_alignment_removal.md`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment_richness.md`, `research/references.md`, `research/references.csv`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `data-raw/bayesian_alignment_mutate.py`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`

#182: the pattern file's row `gof_refit` says BDA3 names the bootstrap on one page, and #182 lists five more. #183: what
the two books have on a time that wraps round a cycle, read whole (BDA3 pp. 502 to 510) against overlap's row
`kernel_rule`. Each passage is read on its printed page before a sentence is written from it, so the work runs on a
machine that has the two PDFs, and a page or a quote added changes the counts the check pins for that file. The overlap
file is at the research check's line of 3,000 words, so a sentence added there is paid for by one cut. #186: the check
asks for no row for a constant a model's own file sets at its top level. Counted on 2026-12-31 by #186's script, which
counts the line that opens a constant too, the value lines no row cites are 1 of 2 in occupancy, 12 of 15 in multi-scale
occupancy, 2 of 3 in removal and none of 29 in overlap. #80's read leaves 1 of richness's 24, a `list(` that opens a
call. Of the 15 uncited across the three models 8 hold a number, most
of them in the four constants behind the rules that chose multi-scale's floors and range. Anchors alone cannot cover
them: an anchor must be a whole line that is in its file once, and `margin = 2` is twice in `R/recovery-multiscale.R`, so the
walk holds a repeated line by its constant's name. The script reads a model's own three files. Of the files every model
shares, `R/recovery.R` sets six more at its top level and `R/utils.R` one, some of which have a row, and the plan says whether the walk
reads those. Where it joins the check, the check's header and the limits of the overlap and richness files, which say such a
constant asks for no row, are corrected. `research/README.md` counts each file's rows, `CLAUDE.md` says what the check
asks, and `research/references.md`, with the rows of `research/references.csv` anchored in it, counts the verdicts
outside the books, if that of `gof_refit` changes. #80 writes richness's file and its entry in the check, which is why this waits on
move 29. Nothing under `R/` changes, so no logged run. Once the walk is in, a constant that a later design adds needs a row.

**Gate:** for #186, the walk joins the check for every model (suggested), so that a constant added or changed fails until a
row says what it is, or the check stays as it is, at no cost, with the limit in its header. If it joins: whether a line
that only opens a constant or a call needs a row, or only the lines that hold a value (suggested). The verdict of a row read again goes to
the owner only if it changes.

**Done when:** the check passes on all five models, each new failure it can report is seen red by a planted defect, a line
excused from the walk is named with its reason, and each page #182 lists has been read, and BDA3 pp. 502 to 510.

Members: #182, #183, #186.

### 40. A weir's hourly counts

- [ ] Carried by move 34, #193

**Touches:** a new `R/pk_records_weir.R`, `R/records-columns.R`, `NAMESPACE`, a new `man/pk_records_weir.Rd`, a new `tests/testthat/test-pk_records_weir.R`, `tests/testthat/helper-records.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, a new `data-raw/records_weir_compare.R`, a new `data-raw/logs/records_weir_compare/`, `research/records.md`, `research/boundary.md`, `research/public.md`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#193: one reader, from the published CSV of hourly video counts at a salmon weir to the detection-record table, split from
#28 so that each fish reader is a pull request of its own. Its decisions were made on 2026-11-16 and 2026-11-27: the hour
is the `replicate` and the season the `visit`, an hour the feed was down has no row, and the 2,520 rows dated 2021-02-21 to
02-27 are left out and named in the checks. What #28's plan measured on the file is in #193's body, and one thing there
corrects `research/records.md`: a species is `NA` where another was counted that hour, not for the whole season. The counts
are compared by a script on the published file, which is not in this repo, as `data-raw/records_fdis_compare.R` does for
electrofishing, and the tests run on made-up rows. A reader is in `records_readers`, outside every model's digest, so no
logged run. `wi_csv_read()` in `R/records-wi.R` reads a CSV strictly, and since move 22 takes what its messages call the file's owner.
Its message for a file that is not there still says the bundle's, so the PCR readers look for the file first, and this one does the same. Batch 29 was written before the split and still lists this
reader and batch 41's: #28's body, narrowed at its gate, is what holds. The file names above are free to change.

**Gate:** the reader's name.

Members: #193.

### 41. An underwater camera trap's workbook

- [ ] Carried by move 35, #194

**Touches:** a new `R/pk_records_underwater.R`, `R/records-pcr.R`, `R/records-columns.R`, `NAMESPACE`, a new `man/pk_records_underwater.Rd`, a new `tests/testthat/test-pk_records_underwater.R`, `tests/testthat/helper-records.R`, a new `tests/testthat/fixtures/underwater.xlsx`, a new `data-raw/fixtures_underwater.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, a new `data-raw/records_underwater_compare.R`, a new `data-raw/logs/records_underwater_compare/`, `R/pk_history_times.R`, `man/pk_history_times.Rd`, `tests/testthat/test-pk_history_times.R`, `research/dependencies.md`, `research/records.md`, `research/boundary.md`, `research/public.md`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#194: one reader, from an Excel workbook of three sheets to the detection-record table, the other piece split from #28. The
device is the `site` and its working window the `visit`, which is written in `research/records.md` first. It opens the
workbook as the PCR readers of #27 do, with readxl as an optional package (the owner's answer on #27, 2027-01-01), which
is why it came after move 22. `pcr_workbook_read()` in that move's `R/records-pcr.R` reads each cell as its own type, which dates in
two forms need. `research/dependencies.md` says readxl is there for the two PCR readers, which a third user of it changes. Where
the reader takes the clock's offset from UTC as `pk_records_wi()` does, the message of `pk_history_times()`, its help and the test that holds them change too. #194's body has what #28's plan measured: dates in two forms in one column, whole rows
that repeat, and videos outside their window. The counts are compared on the published file by a script, and the tests run on a
made-up workbook. Outside every model's digest, so no logged run. The file names above are free to change.

**Gate:** the reader's name; and what a video nobody annotated means for a species not seen. Every one of the 81 windows has
some, from 2% to all of its rows, so calling each such window unknown leaves a user with no absences at all, and calling it
not detected counts videos nobody looked at as looked at. Between them: a window is unknown where more than a stated share of
its rows is not annotated, an argument the user can change, with each window's share in the checks (suggested).

Members: #194.

"""

CLOSED = """Closed since the report of 2026-12-31, by move 22's pull request https://github.com/NewGraphEnvironment/peek/pull/195: #27 (the eDNA readers).
"""

# (anchor, replacement), each anchor exactly once.
REPLACE = [
    ("its latest release (0.28.0, read 2026-12-30) has no such schema.",
     "its latest release (0.29.0, read 2026-12-31) has no such schema."),
]


def refuse(why):
    print("REFUSE: " + why)
    sys.exit(1)


def once(text, anchor):
    n = text.count(anchor)
    if n != 1:
        refuse("%d matches, not 1, for: %s" % (n, anchor[:90].replace("\n", " ")))


def before(text, anchor, new):
    once(text, anchor)
    return text.replace(anchor, new + anchor)


def after_line(text, pattern, new):
    """Insert `new` below the one line that `pattern` matches at its start."""
    lines = text.splitlines(keepends=True)
    at = [i for i, line in enumerate(lines) if re.match(pattern, line)]
    if len(at) != 1:
        refuse("%d lines, not 1, match: %s" % (len(at), pattern))
    return "".join(lines[: at[0] + 1]) + new + "".join(lines[at[0] + 1:])


def main():
    if len(sys.argv) != 2:
        refuse("give the path to the backlog file")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if any(s in text for s in STANDINS) or "this pass is #191" in text:
        refuse("the edits of this pass are already there")
    text = before(text, "How to use this file: `/backlog-sweep` writes it.", VERIFIED + "\n")
    # ticked or not: move 29 can merge between the park and the go
    text = after_line(text, r"\| - \[[ x]\] 29 \| #80 \|", MOVES)
    text = after_line(text, r"\| 34 \| #80 \|", ORDER)
    text = before(text, "## Singles\n", BATCHES)
    for old, new in REPLACE:
        once(text, old)
        text = text.replace(old, new)
    # the file ends in its closed section
    text = text.rstrip("\n") + "\n\n" + CLOSED
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("EDITED: " + path)


if __name__ == "__main__":
    main()
