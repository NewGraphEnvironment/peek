# peek backlog: move order

**Verified:** 2026-11-23 against 29 open issues · **Produced by:** a read of every open issue
body (`gh issue list --state open`) and its comments (none had any) · premises probed against
`origin/main` `7a9f862`: `check_terms()` only in `R/pk_fit_multiscale.R` (#44), the alignment
check's log named by date alone (#54), unmarked 1.5.2 still CRAN's latest (#51),
NewGraphEnvironment/knowledge#225 closed 2026-11-20 (so #26 no longer waits), flick with
functions in `R/` (so #15 no longer waits) · `research_check.sh` flagged
`research/bayesian_alignment.md` (6,928 words) and `research/recovery.md` (16,676), filed as
#64 and #65 · #14 was in flight on its own branch.

**Verified:** 2026-11-26 against 34 open issues, after moves 1 to 4 merged · **Produced by:** a
read of the 16 open issue bodies this file placed nowhere (none had a comment) · probed against
`origin/main` `08ed41d`: `R/utils.R` is in all five models' recovery sources and each model's
fit and simulator files are in its own, so an edit there costs logged runs (`recovery_sources`,
`R/recovery.R`); the four statements of #74 still in their files; `data-raw/vignette_bib.R` still
on Crossref; #68's run scripts only in its archive; unmarked 1.5.2 still CRAN's latest (#51) ·
NewGraphEnvironment/knowledge#274 closed 2026-11-26, so move 9 does not wait · `research_check.sh`
flagged `research/recovery.md` (19,476 words, #65), `research/bayesian_alignment.md` (4,660, its
floor recorded when #64 closed) and `research/dependencies.md` (3,068, noted in #15) · no
closure proposed · the owner's answers at the go (2026-11-26): moves 7 and 8 stay two moves; the
three reads split from move 4 are singles, in order; #38 stays a single · lanes
(`backlog_moves.sh lanes`): move 7 clashes with every other open move and was ranked first, so
moves 5, 6, 8 and 9 each wait on it; after move 8, moves 5 and 9 are free of each other, and
move 6 follows move 9.

**Verified:** 2026-11-27 against 42 open issues, after #52's read · **Produced by:** a read of
the 5 open issue bodies this file placed nowhere, #95 to #99, each filed on 2026-11-26 or
2026-11-27 by the read of removal against the two books and its branch review (none had a
comment) · probed: each premise run against the code that day, `R/` being unchanged on that
branch (50 sites that caught 4 and then 6 for #98; 20 passes at a capture probability of 0.95
for #99; `optimiser` failing on 0 of 2,000 fits of each removal design in
`research/recovery_flags.csv` for #95) · the first-user repo's issue 6 (occupancy against
removal on real passes) is open and changes no grouping · `research_check.sh` flagged
`research/recovery.md` (19,479 words, #65), `research/bayesian_alignment.md` (4,676, its floor
recorded when #64 closed), `research/dependencies.md` (3,068, noted in #15) and, on pull request
#100's branch, `research/bayesian_alignment_removal.md` (3,123, 123 over the line: recorded
here and no issue filed, the owner's word at the go; it is a read with no section per issue,
and the words over are the scope its review added to sentences) · no closure proposed · the
owner's answer at the go (2026-11-27): as proposed, the three removal issues that edit its
recovery sources a twelfth batch in move 8, and #99 and #97 singles · move 8 waits on pull
request #100, which adds the research file batch 12 edits.

**Verified:** 2026-11-29 against 30 open issues · **Produced by:** a read of every unplaced open
issue body and its comments (#107, #105, #102; `backlog_moves.sh unplaced` named no other) · #102
was split from move 7 (#92) and #105 filed by move 8 (#93), so neither joins those moves; #107 was
split from move 5 (#70) · `research_check.sh` flagged `research/recovery.md` (22,637 words, #65),
`research/bayesian_alignment.md` (4,838), `research/dependencies.md` (3,068, noted in #15) and
`research/bayesian_alignment_removal.md` (3,171): no new issue, as the owner said of the last two
at the last go and #64's close recorded for the alignment file · no closure proposed · #105 and
#102 share one launch of the logged runs, one mutation table and one write-up in
`research/recovery.md`, so they are one move.

**Verified:** 2026-12-15 against 28 open issues, every move in the table merged · **Produced
by:** a read of the seven open issue bodies this file placed nowhere (#59, #118, #121, #122,
#123, #125, #126) and their comments, and of every placed issue changed since the last pass ·
probed against `origin/main` `76659e2`: each new premise holds (radix sorts of text keys in
`R/pk_history_build.R`, `R/pk_events_group.R` and `R/pk_effort_tally.R`: the first stops on
#118's reproduction, a site of unknown encoding, and the other two on a survey name of unknown
encoding, their first key, re-measured 2026-12-17; `pk_history_units()` sorts only numbers;
`min_share` and one calendar from the survey's first UTC midnight in `pk_history_build()`; the
`outside` drop in `R/pk_records_wi.R`; no `R/pk_history_matrix.R` yet); no file the three new
batches edit is in a model's recovery sources (the history steps are in `recovery_sources_none`
and `records_steps`), so none pays for a logged run; #99's two sentences are still in
`vignettes/removal.Rmd` and `research/recovery.md`; unmarked 1.5.2 is still CRAN's latest (#51)
· #121 is in pull request #128, open: #125 counts days after it, and #126 edits the reader it
changes; #126 needs only #128, so it is a single · the first-user repo's open camera-survey move keeps hand-built helpers until #121,
#123, #122, #59 and #126 land · the one step #8's body left, peek's registry row reading
`readme: true`, is in the conventions repo since 2026-12-01 · `research_check.sh` flagged
`research/recovery.md` (24,071 words, #65), `research/lessons.md` (6,529, flagged for the first
time), `research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221)
and `research/dependencies.md` (3,080), the last three as at earlier passes · #59 was split from
move 6 (#71) and is placed here in a move of its own · #132, filed by this pass for
`research/lessons.md`, is left for the next pass to place · this pass is #127.

**Verified:** 2026-12-17 against 32 open issues, moves 12 to 14 open · **Produced by:** a read
of the two open issue bodies this file placed nowhere (#135, #132) and their comments (none had
any), and of every placed issue changed since the last pass · probed against `origin/main`
`71545b9`: nothing under `R/` or `vignettes/` changed since the last pass's `76659e2`; each file
batch 19 edits (`R/records-columns.R`, `R/pk_records_check.R`, `R/pk_history_build.R` and
`R/pk_effort_tally.R` in `recovery_sources_none`, `R/pk_history_units.R` and
`R/pk_history_times.R` in `records_steps`) is outside every model's digest, so it pays for no
logged run; unmarked 1.5.2 is still CRAN's latest (#51) · re-listed at the go, 2026-12-18 (UTC):
move 12 merged in pull request #138, closing #118 and #129; it ranks the sorts' text keys and the
events group's, and #135's two failures, measured again on `main` at `711c941`, stand; #135's
body has since named the same split in the shared unit key, `history_short()` and
`pk_history_times()`'s place key, and a sort that can follow table order in a Latin-1 session,
each in a file batch 19 already touches; #137 and #139, filed since the report, are left for the
next pass · #135 was filed by move 12's plan (#129), which left it out as no radix sort, so it
joins a move of its own: it goes before move 13, which waits on pull request #128, and move 13
now waits on it · #15 is built, in pull request #136, open; it and pull request #128 both add to
`research/lessons.md`, so #132 follows them · `research_check.sh` flagged `research/recovery.md`
(24,071 words, #65), `research/lessons.md` (6,681, #132), `research/bayesian_alignment.md`
(4,838), `research/bayesian_alignment_removal.md` (3,221) and `research/dependencies.md` (3,080
on `main`, which pull request #136 revises): no new issue · no closure proposed · this pass is
#134.

**Verified:** 2026-12-18 against 33 open issues, moves 13 to 15 open · **Produced by:** a read
of the two open issue bodies this file placed nowhere (#137, #139) and their comments (neither had
any), and of every placed issue changed since the last pass · probed against `origin/main`
`9b3d87d`: nothing under `R/`, `tests/`, `vignettes/` or `data-raw/` changed since the last pass's
`711c941`, so the placed issues' premises stand · #137's three claims are still in
`research/boundary.md`, `CLAUDE.md` and `research/dependencies.md`, and on pull request #136's
branch too, which edits the same three files and corrects none of them, so #137 follows it ·
#139's premise holds: `check_terms()` (`R/utils.R`) refuses a `|` in either formula, and on 40
simulated surveys of 59 places over six years (a place standard deviation of 1.2 on the logit
scale, a true slope of 0.8 for a place covariate) the slope averaged 0.60 with the place left out, its
standard error about a fifth under the spread of its estimates, and 0.74 with the place as a random
intercept, whose 95% interval covered 0.8 in 95% of fits; the second fits were
`unmarked::occu()`'s own, `(1 | place)` in its formula, so the package peek already wraps is an
option that #139's body did not list · both are singles: #139's gate is whether the term is fitted
in peek, handed on or refused, and fitting or refusing it in `pk_fit_occupancy()` costs at least
occupancy's logged run, which no open move pays for, and #137 is prose · move 15 is planned and parked on
its branch (#140) · pull requests #128 and #136 are open and each conflicts with `main`, #128 in
`NEWS.md` and `research/lessons.md`, #136 in `research/lessons.md` · unmarked 1.5.2 is still CRAN's
latest (#51) · `research_check.sh` flagged `research/recovery.md` (24,071 words, #65),
`research/lessons.md` (6,869, #132), `research/bayesian_alignment.md` (4,838),
`research/bayesian_alignment_removal.md` (3,221) and `research/dependencies.md` (3,080 on `main`,
which pull request #136 revises): no new issue · no closure proposed · this pass is #142.

**Verified:** 2026-12-19 against 32 open issues, moves 13 and 14 open · **Produced by:** a read
of the one open issue body this file placed nowhere, #145 (no comment), and of every placed issue
changed since the last pass · probed against `origin/main` `9a42227`, after move 15 merged in pull
request #144: what changed under `R/`, `tests/` and `data-raw/` since the last pass is that move's,
and the periods counted from one UTC midnight that move 13 changes are still in
`pk_history_build()` · no move can start: move 13 waits on pull request #128 and move 14 on move
13, so finishing #128 is what frees one · #145's premise holds in part, on a simulated survey of 60
sites with three never visited: `fitted$psi` has 57 values and no names, and the help does not say
what order they are in, but the fit does name the sites kept, in `states$site$site`, each one's row
of `y`; on 40 sites with two never sampled, `pk_fit_multiscale()` does the same · what is left of
#145 is that `fitted` does not point there; help text that says so changes no model's recovery
digest (measured with a help line added to `R/pk_fit_occupancy.R`), and a change to what a fit
returns or warns costs that model's logged run, so it is a single · pull requests #128 and #136 are
open and each conflicts with `main`, #128 in `NEWS.md`, `research/lessons.md` and
`tests/testthat/test-pk_history_times.R`, #136 in `research/lessons.md` · unmarked 1.5.2 is still
CRAN's latest (#51) · `research_check.sh` flagged `research/recovery.md` (24,071 words, #65),
`research/lessons.md` (7,211, #132), `research/bayesian_alignment.md` (4,838),
`research/bayesian_alignment_removal.md` (3,221) and `research/dependencies.md` (3,080 on `main`,
which pull request #136 revises): no new issue · no closure proposed · this pass is #146.

**Verified:** 2026-12-22 against 33 open issues, moves 13 and 14 open · **Produced by:** a read
of the one open issue body this file placed nowhere, #148 (no comment), and of every placed issue
changed since the last pass · #148 closed before this was written, by pull request #150, released
in 0.5.0 · probed against `origin/main` `3fe2ba2`: what changed under `R/`, `tests/`, `vignettes/`
and `data-raw/` since the last pass's `9a42227` is that pull request's, in `pk_records_wi()`, its
checks, its tests, its mutation rows and its article, so the other placed issues' premises stand ·
#126 names the detections #150 lets a caller leave out among its reasons since 2026-12-22, and stays
a single · no move can start: move 13 waits on pull request #128 and move 14 on move 13, so
finishing #128 is what frees one · pull requests #128 and #136 are open and each conflicts with
`main`, #128 in `NEWS.md`, `R/pk_records_wi.R`, `man/pk_records_wi.Rd`, `research/lessons.md`,
`research/records.md`, `tests/testthat/helper-wi.R` and `tests/testthat/test-pk_history_times.R`,
#136 in `research/lessons.md` · unmarked 1.5.2 is still CRAN's latest (#51) · `research_check.sh`
flagged `research/recovery.md` (24,071 words, #65), `research/lessons.md` (7,211, #132),
`research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221) and
`research/dependencies.md` (3,080 on `main`, which pull request #136 revises): no new issue · no
closure proposed · #151, filed while this pass waited, is left for the next · this pass is #149.

**Verified:** 2026-12-24 against 34 open issues, moves 13 and 14 open · **Produced by:** a read
of the two open issue bodies this file placed nowhere, #151 and #153 (neither had a comment), and
of every placed issue changed since the last pass · probed against `origin/main` `3835abb`, and
again at the go, the same day, at `2febeef`: pull request #128 had merged (peek 0.6.0), closing
#121, and no issue had been filed since the report · what changed under `R/`, `tests/`,
`vignettes/` and `data-raw/` since the last pass's `3fe2ba2` is that pull request's, in
`pk_records_wi()` and `pk_history_times()`, their tests, the mutation table and the Wildlife
Insights article, so the other placed issues' premises stand · #153's premise holds after it:
`wi_fix_fields` (`R/records-wi.R`) has no field for a picture's time, and the first-user repo has
an open issue that waits on the release that carries it · #153 and #126 edit the same reader, help
page, checks, article and tests, and #126's table of what was dropped shows which deployments need
#153's shift, so #126 leaves the singles and the two are batch 20, in move 16 · #151's premise
holds: the check step took 38 to 67 minutes on the last thirteen runs that passed (2026-12-19 to
2026-12-24), no file under `tests/` or in `DESCRIPTION` turns on testthat's parallel running, and
testthat 3.3.2 runs two workers unless it is told otherwise; it is batch 21, a move of its own with
#151 as its umbrella, since it shares no run or decision with another open issue and every pull
request waits on it; moves 13, 14 and 16 edit the mutation table too, #56, #80, #83 and #145 the alignment
check or the files it reads, and #65 and #99 `research/recovery.md`, so whichever merges second
brings `main` in · moves 16 and 17 can start; move 13 is claimed and being built on its own branch,
whose plan also edits `R/records-wi.R` and the help in `R/pk_records_wi.R`, and builds nothing
of #126, #151 or #153, and move 14 waits on move 13 · pull request #136 is open, has `main` merged
in, its checks passed, and does not conflict with it · unmarked 1.5.2 is still CRAN's latest (#51) ·
`research_check.sh` flagged `research/recovery.md` (24,071 words, #65), `research/lessons.md`
(7,435, #132), `research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md`
(3,221), `research/dependencies.md` (3,080 on `main`, which pull request #136 revises) and, for the
first time, `research/records.md` (3,270), left for the next pass; moves 13 and 16 both edit it and
neither is to add to its length · no new issue · no closure proposed · this pass is #154.

**Verified:** 2026-12-26 against 26 open issues, move 17 open · **Produced by:** a read
of the two open issue bodies this file placed nowhere, #161 and #162 (neither had a comment), and
of every placed issue changed since the last pass · probed against `origin/main` `39894fc` (peek
0.8.0), after moves 13 and 16 and pull request #136 merged, and #161's probes and the sentences of
#99 and #137 again at `4198f48` (peek 0.9.0), after move 14 merged as pull request #163 · #161's premise holds: `taxon` takes one
name, #161's example gives the misses its body shows, and records whose codes were renamed to one name
are refused by `pk_records_check()` where a pass then names the taxon twice at one time, so that
route stops rather than misreads · #162's premise holds: `wi_fix_fields` (`R/records-wi.R`) has `drop` for a whole
deployment and nothing for part of one, and the first-user repo has an open issue that would use it ·
the two share the mutation table and the notes but no code, so each is a move of its own with the
issue as its umbrella, as move 17 is · move 17 is built, in the open pull request #160, whose checks
passed and which conflicts with `main` in `data-raw/logs/recovery_run/README.md` alone; it does not
name #161 or #162 · move 14 put what a survey unit says of a taxon in one helper, `history_state()`,
whose lines move 19 would edit or be tested against, so move 19 waited on it and is now free ·
moves 18 and 19 can start ·
what the last pass left waiting on pull request #136 or move 13 no longer waits: #137, whose
three claims are still in the files, #27, and #139's helper; #132 now follows pull request #160,
which adds to `research/lessons.md` · #99's sentence is still in both files · unmarked 1.5.2
is still CRAN's latest (#51) · the research check flagged `research/recovery.md` (24,279 words, #65),
`research/lessons.md` (8,318, #132), `research/records.md` (3,382, which #132's body takes in since
2026-12-24), `research/bayesian_alignment.md` (4,838) and `research/bayesian_alignment_removal.md`
(3,221), the last two as at earlier passes: no new issue · no closure proposed · this pass is #164.

**Verified:** 2026-12-27 against 26 open issues, moves 18 and 19 open · **Produced by:** a read of
the one open issue body this file placed nowhere, #166 (no comment), and of every single's, for
whether what it waits on still holds · probed against `origin/main` `89a39d5` (peek 0.9.0), after move
17 merged as pull request #160: nothing under `R/` or `vignettes/` changed since the last pass's
`4198f48` · #166's example gives its body's numbers to the digit. The rule it proposes, more than half
of the distinct histories seen once, does not tell a c-hat that can be read from one that cannot: on
24 simulated surveys a setting, with the model true, it marked every survey of 100 sites and 10 visits
at a detection of 0.3, whose c-hat ran from 0.71 to 1.50. At 150 sites, 27 visits and a detection of
0.08 c-hat ran from 0.00 to 503 with the model true, so it says little there in either direction · what each remedy costs, by the digest of each
model's sources on a copy: a help line in `R/pk_diag_gof.R`, `R/pk_fit_occupancy.R` or
`R/pk_fit_multiscale.R` changes none; a change to the note in `R/pk_diag_gof.R` changes all five; the
warning of a dropped site, one model each · #99, #137 and #145 wait on nothing and what each says still
holds, so they leave the singles with #166: as singles nothing starts them (#99 was one by the go of
2026-11-27, which took that pass's proposal and gave no reason that still holds), and moves 18 and 19 are
both claimed, each with its plan on its branch (read 2026-12-27), so neither takes a fold and no other
move was free · #132 waited on pull request #160, which has merged, so it is a
move; it shares files with moves 18 and 19 and needs nothing of theirs · the other singles stay, each for the reason it
gives; #27 and #28, whose gates are answered, wait on nothing and are each a pull request of their own · the first-user repo's issue on very large c-hat values, open on 2026-12-27, closed the next day and left #166 here; no other open
work in the organisation was found on these subjects · unmarked 1.5.2 is still CRAN's latest (#51) · the research check
flagged `research/recovery.md` (24,287 words, #65), `research/lessons.md` (8,580, #132),
`research/records.md` (3,382, #132), `research/bayesian_alignment.md` (4,838) and
`research/bayesian_alignment_removal.md` (3,221), the last two as at earlier passes: no new issue · no
closure proposed · this pass is #167.

**Verified:** 2026-12-30 against 19 open issues, no move open · **Produced by:** a read of every open
issue's body and comments. This file already placed all of them but this pass's own: #9 as a track and the
other 17 as singles, which nothing starts · probed against
`origin/main` `d5d6356` (peek 0.11.1), after moves 18 to 21 merged as pull requests #173, #172, #175
and #174 · nine singles leave for moves: each waits on nothing outside this file, or on an answer that a
move's own gate can ask for.
#27 and #28 had their gates answered on 2026-11-27. #104 follows #27's reader. #65 waited on move 20,
merged. #47, #81 and #83 each need an answer from the owner, and each has one that costs no logged run · #56 and #80 leave the singles for a move each, 28 and 29, one after the other: singles in order by the owner's answer of 2026-11-26, changed by the owner's answer to this pass · #27's premise holds: 30 sites of 4 samples and 3 PCRs, every id
unique, give an array of 30 x 120 x 360, and 30 x 4 x 3 where the ids are numbered within a site · #28's
holds: its file of weir counts has 2,520 rows dated 2021-02-21 to 02-27, of 89,280 · #47's holds: deer
photographed at 68% of sites, fitted at 72%, held 78% · #81's holds: neither help page names DNA that is
likelier in some sites' samples than in others' · the other singles stay, each for the reason it gives:
unmarked 1.5.2 is still CRAN's latest (#51); crate's issue 73, which #29 needs, is open; #4 and #5 each
have a stem to ask the owner for; #38 is a single by the owner's word (2026-11-26); #97 and #107 each wait on the owner's answer, where a yes is a
design and logged runs of its own; and #139 waits on the owner's choice among the ways its line gives, from help
text, which costs no logged run, to a term in the fit, which needs a design and logged runs · the research check flagged `research/recovery.md` (24,282 words, #65),
`research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221), both as at
earlier passes, and, for the first time, `research/lessons_results.md` (3,069, 69 over the line since move 20 added
to it): recorded here, no issue filed · no closure proposed · this pass is #176.

**Verified:** 2026-12-31 against 30 open issues, moves 22, 24, 25, 26, 27 and 29 open · **Produced by:** a read of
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

How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for
a blocker outside this file (the owner, another repo, a PR, a count).
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue, naming the move it was split from, and places it nowhere in this file. The split may be recorded by number only in a `**Verified:**` paragraph, the move's state cell, its batch's carry line or an `## Order` table's `gate` cell, which `backlog_moves.sh unplaced` reads as provenance (the conventions repo's issue 1054): the next `/backlog-sweep` reads the issue as unplaced, and folds it into a move other than the one it was split from.
`/gh-pr-merge` step 9c ticks the move on merge, and opens a move `**waiting** on PR #N` (this
repo's PR, and no other condition) when that PR merges; `/compact-prep` names the next, skipping a
move whose `waits on` names a move not yet ticked. A plan that defers one of its batches sets that
section's first line to `- [ ] Not yet in a move`: the tick leaves it open and says so, and `next`
names it once the move is done, for the next pass to place. A `NONE` from
`backlog_moves.sh next` that names batch sections means those batches have no move yet, and a
plain `NONE` is not the end either while an open issue is named nowhere here (`/compact-prep`
counts them): run `/backlog-sweep` again, the backlog is not finished.

peek's order toward a public release also lives in #9's member table; this file orders the
moves, and #9 points here.

## Moves

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| - [x] 1 | #66 | 1: the mutation table side by side (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/78 | A | — | opus |
| - [x] 2 | #67 | 2: the references (3 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/75 | B | — | fable |
| - [x] 3 | #68 | 3: multi-scale occupancy and the shared fit code (4 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/87 | A | 1, 2 | opus |
| - [x] 4 | #69 | 4: the models against the two books (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/84 | B | 2 | fable |
| - [x] 5 | #70 | 5: the penalised fit, measured further (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/108 | A | 3, 7, 8 | opus |
| - [x] 6 | #71 | 6: estimator inputs from records (3 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/119 | B | 2, 3, 7, 8, 9 | opus |
| - [x] 7 | #92 | 7, 8: the driver for the logged runs; multi-scale's rule and what is measured beside it (5 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/101; the range's high end a fallback, follow-up #102 | A | — | fable then opus |
| - [x] 8 | #93 | 9, 10, 12: occupancy's search on an orthogonal form; what the references read left under `R/`; removal's checks (6 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/106 | A | 7 | opus |
| - [x] 9 | #94 | 11: the references from the group library (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/112 | B | 7, 8 | sonnet |
| - [x] 10 | #103 | 13: before the flip (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/111 | B | 8 | opus |
| - [x] 11 | #109 | 14, 15: removal's statistic that keeps sites apart; multi-scale above 0.5 (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/120 | A | 9 | opus |
| - [x] 12 | #129 | 16: text keys before a radix sort (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/138 | A | — | sonnet |
| - [x] 13 | #130 | 17: a history's calendar (3 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/157 | A | 12, 15 | opus |
| - [x] 14 | #131 | 18: the species by units matrix (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/163 | A | 13 | opus |
| - [x] 15 | #140 | 19: Latin-1 names in the history steps (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/144 | A | 12 | sonnet |
| - [x] 16 | #155 | 20: what the Wildlife Insights reader drops and corrects (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/158 | B | — | opus |
| - [x] 17 | #151 | 21: the slow recovery tests, side by side (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/160 | C | — | sonnet |
| - [x] 18 | #162 | 22: pictures filed under the wrong deployment (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/173 | B | — | opus |
| - [x] 19 | #161 | 23: several taxa read as one species (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/172 | A | 14 | opus |
| - [x] 20 | #170 | 24, 25: what the help says of a fit's values; statements that no longer hold (4 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/175 | C | — | opus |
| - [x] 21 | #132 | 26: the lessons and records notes, cut to what holds (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/174 | D | — | sonnet |
| - [x] 22 | #27 | 27: the eDNA readers (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/195 | A | — | opus |
| - [x] 23 | #47 | 28: Get started, built around what a survey missed (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/190 | B | — | opus |
| - [ ] 24 | #28 | 29: the fish camera readers (1 issue) | open | A | — | opus |
| - [x] 25 | #177 | 30: two questions the reads left (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/202 | C | — | fable |
| - [ ] 26 | #65 | 31: the recovery notes, cut to what holds (1 issue) | open | D | — | opus then sonnet |
| - [ ] 27 | #104 | 32: a digital PCR laboratory's results (1 issue) | open | A | 22 | opus |
| - [x] 28 | #56 | 33: activity overlap against the two books (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/184 | C | — | fable |
| - [x] 29 | #80 | 34: richness against the two books (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/199 | C | 28 | fable |
| - [ ] 30 | #185 | 35: the lessons notes, under their line again (1 issue) | open | D | — | sonnet |
| - [ ] 31 | #196 | 36: what two fits take as given, and what their checks cannot see (4 issues) | open | C | 29 | opus |
| - [ ] 32 | #197 | 37, 38: overlap, then richness, measured where what each takes as given breaks (2 issues) | open | C | 31 | opus |
| - [ ] 33 | #198 | 39: the alignment read's passages, and a row for a model's constants (3 issues) | open | C | 29 | fable |
| - [ ] 34 | #193 | 40: a weir's hourly counts (1 issue) | open | A | — | opus |
| - [ ] 35 | #194 | 41: an underwater camera trap's workbook (1 issue) | open | A | 22 | opus |

Tracks are separate efforts, not moves: #9 (`track:detection`), peek to a well-tested public
release.

## Order

| # | tracking | batch | issues | gate | headless | why here |
|---|---|---|---:|---|---|---|
| 1 | #66 | the mutation table side by side: #63 | 1 | worker count and its default; the proof that only time changes | — | moves 3 and 4 each end on the whole table, 4 hours on one core at #14 |
| 2 | #67 | the references: #62, #60, #54 | 3 | how much of the statistics store each article's read takes | — | #60 is on #8's bar and reads every `.bib` #62's script writes; #54 rides with the check this move runs |
| 3 | #68 | multi-scale occupancy and the shared fit code: #44, #40, #49, #50 | 4 | #40's remedy; #49's floor; #50's outcome | — | one occupancy and one multi-scale logged run, the samples run and the table, paid once |
| 4 | #69 | the models against the two books: #64, #39 | 2 | one pull request for all, or the first two and the rest split; answered 2026-11-25: the first two, with #52, #56 and #80 split | — | one consolidation, the check made to take a file per model, the first model read as the pattern |
| 5 | #70 | the penalised fit, measured further: #31, #33 | 2 | #31's survey count against its cost; #33's cut-off rule before results | — | both run `data-raw/recovery_run-penalised.R` on #23's designs |
| 6 | #71 | estimator inputs from records: #55, #59, #79 | 3 | a mode of `pk_history_build()` or a function of its own, asked once; #79's units and its minimum share of a visit | — | all in the `history` family, all write `research/records.md`, and all turn on what a unit is |
| 7 | #92 | the driver for the logged runs: #91 | 1 | the three scripts' names; the one place the list of runs is read from | — | this move pays for the runs it drives, so it is written first and used |
| 8 | #92 | multi-scale's rule and what is measured beside it: #88, #86, #90, #89 | 4 | #88's rule for the rule's form and half or every site; #86's rule for the range of occupancy; #90's two designs; #89's script or rewording; each written before its run | — | one multi-scale logged run, one samples run and one table serve #88 and #86; #90 and #89 run through the same harness |
| 9 | #93 | occupancy's search on an orthogonal form: #85 | 1 | which Hessian the check reads; the two starts on the form; a shared helper or a copy | — | the one silent wrong answer on the list; a shared helper changes every model's recovery sources |
| 10 | #93 | what the references read left under `R/`: #74, #76 | 2 | each of #74's four statements reworded, cited or owned; where the caption reader lives | — | `R/utils.R` is in all five models' recovery sources, so these ride the runs batch 9 pays for |
| 11 | #94 | the references from the group library: #73, #60 | 2 | whether the occupancy article cites Guillera-Arroita et al. (2010); the four works the store named | — | both waited on the same seven works, and both end in `research/references.csv` and the five `.bib` files |
| 12 | #93 | removal's checks, and what its read found: #95, #98, #96 | 3 | #95's three options for the `optimiser` row; #96's hard design, its facts written before its run, then a second statistic or a sentence in the help page | — | all three edit removal's recovery sources, whose help page batch 10 already rewords: one removal logged run, the table and the article rebuild, once |
| 13 | #103 | before the flip: #8 (decisions 2 and 3), and `CLAUDE.md` above its marker | 1 | decided 2026-11-27: scrub what is current, rewrite no history; the course section to private memory | — | each piece stops a count the flip must clear from growing, so it runs while the bar's last rows are met |
| 14 | #109 | removal's statistic that keeps sites apart: #105 | 1 | which statistic, beside or in place of the pooled one, its power on `p_differs` and level where the model holds measured before it is chosen, and what it does at two passes | — | one removal logged run, the mutation table and the write-up, shared with batch 15 |
| 15 | #109 | multi-scale above 0.5: #102 | 1 | the form before any run: a floor on site detection that rises with occupancy, a range that widens with sites, or both; its grid and rule written before the run | — | one samples run beside batch 14's removal run, one table and one write-up |
| 16 | #129 | text keys before a radix sort: #118 | 1 | — | likely | one fix in the three steps after the read that sort text keys by radix, five sorts in all, through the bytes-marked sort `R/pk_history_times.R` already has, each sort with a test and a mutation row |
| 17 | #130 | a history's calendar: #123, #125, #122 | 3 | #123's columns and where a row's periods begin; #125's steps, mixed offsets and an `NA` offset; #122's zero-day visit, days or a share, and a visit `min_share` leaves out; each measured on the example bundle and #79's two surveys before it is chosen | — | one calendar in `pk_history_build()` decides all three: where a period begins, on whose midnight, and the columns the days-out matrix keeps; #79's script measures them, once per survey |
| 18 | #131 | the species by units matrix: #59 | 1 | its columns (sites, visits or periods), unknown cells and taxa (its name and shape settled 2026-12-01) | — | it reads move 13's answer on what a column is, and both write `R/records-columns.R` and `research/records.md` |
| 19 | #140 | Latin-1 names in the history steps: #135 | 1 | which spelling a unit's name carries where one name comes in two, in what `pk_history_units()` returns and in a check's message | — | one unit key shared by every step after the read, and the steps' own text keys, fixed with one test-and-mutation chain; after move 12 (merged), which ranked the sorts' keys and the events group's, and before move 13, which edits three of the steps |
| 20 | #155 | what the Wildlife Insights reader drops and corrects: #126, #153 | 2 | whether #126 keeps the pictures of a deployment the bundle lacks; how #153's shift is written | — | one reader, one set of made-up bundles, one help page and one article section, and one run of the reader's mutation rows; #126's table shows which deployments need a shift |
| 21 | #151 | the slow recovery tests, side by side: #151 | 1 | — | likely | every pull request waits on the check step, 38 to 67 minutes on the last thirteen runs that passed, so it pays back on each move after it |
| 22 | #162 | pictures filed under the wrong deployment: #162 | 1 | the fix's field name, and whether one deployment may have two runs; whether the check that finds the case comes with it | — | the reader and its made-up bundles were last changed by batch 20, so it needs nothing unmerged |
| 23 | #161 | several taxa read as one species: #161 | 1 | which of #161's three options (suggested: its second, a function beside the readers), and the function's name | — | after move 14, whose `history_state()` is the one place a unit's word on a taxon is read |
| 24 | #170 | what the help says of a fit's values: #145, #166 | 2 | for each, help text alone (suggested) or a change to what a fit returns or prints, which costs logged runs | — | both add to the help of the same fits and move lines the two alignment files cite, so those rows are updated and the alignment check run once; with help text alone, no logged run |
| 25 | #170 | statements that no longer hold: #99, #137 | 2 | whether an abundance interval of width 0 is reported as it is (suggested) or widened to a fish, which costs removal's logged run | — | small edits to prose with no run of their own, so they share batch 24's review and its one wait on the check |
| 26 | #132 | the lessons and records notes, cut to what holds: #132 | 1 | — | likely | one pass over two of the files the research check flags for length, both prose |
| 27 | #27 | the eDNA readers: #27 | 1 | the two readers' names; what a reader takes: a path, workbooks included (suggested), a path to a CSV, or a table already read | — | its other decisions were made on 2026-11-27, and batch 32 is built on its long reader |
| 28 | #47 | Get started, built around what a survey missed: #47 | 1 | how a reader gets the records table (suggested: a second file under `inst/extdata/`) | — | the first page a user opens; with the suggested answer it changes no file under `R/` |
| 29 | #28 | the fish camera readers: #28 | 1 | the three readers' names; whether xml2 joins `Suggests`; whether a reader opens a workbook, unless move 22 has answered it | — | its other decisions were made on 2026-11-27; it needs no code of batch 27 |
| 30 | #177 | two questions the reads left: #81, #83 | 2 | #81: a sentence in two help pages (suggested), or a second statistic, measured in an issue of its own; #83: the verdict of each of two rows | — | both turn on the same two alignment files, and one run of the alignment check serves both |
| 31 | #65 | the recovery notes, cut to what holds: #65 | 1 | a file per model with `research/recovery.md` as the index (suggested), or one file cut in place | — | the longest file the research check flags, and every model's section adds to it |
| 32 | #104 | a digital PCR laboratory's results: #104 | 1 | the reader's name; how the user states the threshold for a well's call; the columns that say what a rerun was | — | built on batch 27's long reader |
| 33 | #56 | activity overlap against the two books: #56 | 1 | — | likely | first of the two reads left, each a pull request of its own (owner, 2026-11-25), in order (owner, 2026-11-26) |
| 34 | #80 | richness against the two books: #80 | 1 | — | likely | after batch 33, one read after the other (owner, 2026-11-26) |
| 35 | #185 | the lessons notes, under their line again: #185 | 1 | for each of the two files, a topic split into a file of its own (suggested), or which lessons go | — | every branch reads these notes at its start and adds to them at its end, and both are over their line |
| 36 | #196 | what two fits take as given, and what their checks cannot see: #179, #187, #181, #188 | 4 | for #181 and #188 each: the checks as now, with the help saying what was measured (suggested), or more, in an issue of its own | — | one pass over the help of the same two fits; the lines the alignment files and the references record cite move once, and one run of the alignment check serves all four |
| 37 | #197 | overlap on patterns its smoothing did not see, and where what it takes as given breaks: #180 | 1 | whether the new patterns are a run of their own (suggested) or standard designs; each design's numbers and truth, written before its run | — | one mutation table, one check of the alignment files and one review serve this batch and the next |
| 38 | #197 | richness where what it takes as given breaks: #189 | 1 | each design's numbers and truth, written before its run; whether the simulator gains an argument | — | the same gap as batch 37's, in the other estimate with no model |
| 39 | #198 | the alignment read's passages, and a row for a model's constants: #182, #183, #186 | 3 | #186: the check asks for a row (suggested), or the limit stays in its header | — | all three edit the alignment files or their check, and one run of the check and its planted defects serves them |
| 40 | #193 | a weir's hourly counts: #193 | 1 | the reader's name | — | its other decisions are made; split from #28 at its plan gate, one reader a pull request |
| 41 | #194 | an underwater camera trap's workbook: #194 | 1 | the reader's name; what a video nobody annotated means for a species not seen | — | split from #28 likewise, and opens a workbook the way batch 27's readers do |

### 1. The mutation table side by side

- [x] Carried by move 1, #66 (merged in https://github.com/NewGraphEnvironment/peek/pull/78)

**Touches:** `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/recovery.md`, `CLAUDE.md`

#63: run the table's rows across the machine's cores, each worker in its own worktree, slow
rows first, the log in the table's order. Gate: the worker count and its default (the machine
is a daily driver), and a serial and a parallel run of one commit compared row by row.

### 2. The references

- [x] Carried by move 2, #67 (merged in https://github.com/NewGraphEnvironment/peek/pull/75)

**Touches:** `data-raw/vignette_bib.R`, `vignettes/`, `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`

#62 first (the `.bib` files written all or none, named fixes in one table), then #60 (every
article's citations checked against the page, the six rows #18 left outside its books given a
verdict with a source), and #54 (the check's log named `i<N>` off the default branch). Waits on
#14's pull request: its article is one of the five read.

### 3. Multi-scale occupancy and the shared fit code

- [x] Carried by move 3, #68 (merged in https://github.com/NewGraphEnvironment/peek/pull/87)

**Touches:** `R/pk_fit_multiscale.R`, `R/pk_fit_occupancy.R`, `R/utils.R`, `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

#44 moves `check_terms()` to `R/utils.R` and calls it from occupancy; #40 gives a polynomial
far from zero its remedy; #49 decides the rule's floor on site detection; #50 measures sites
that share water. One occupancy and one multi-scale logged run, the samples run and the table.
#38, a single, comes after this move: it changes the same fits.

### 4. The models against the two books

- [x] Carried by move 4, #69 (#64 and #39; #52, #56 and #80 were split from it at its gate, 2026-11-25, each its own pull request) (merged in https://github.com/NewGraphEnvironment/peek/pull/84)

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_mutate.py`, `data-raw/bayesian_alignment_fixture.R`, `data-raw/logs/bayesian_alignment/`

#64 consolidates the file first; then #39 adds multi-scale occupancy to the check's `models`, in a
research file of its own, as the pattern the reads of removal, activity overlap and richness
follow. After move 2, which writes the same file.

### 5. The penalised fit, measured further

- [x] Carried by move 5, #70 (merged in https://github.com/NewGraphEnvironment/peek/pull/108)

**Touches:** `data-raw/recovery_run-penalised.R`, `data-raw/logs/recovery_run/`, `research/recovery.md`

#31 measures occuPEN's bootstrap interval; #33 measures how far a weak penalty moves each
survey's estimate, with its cut-off set by a rule before the results. Nothing is built unless
#33's rule says it adds signal.

### 6. Estimator inputs from records

- [x] Carried by move 6, #71 (#55; #79 and #59 were split from it at its gate, 2026-12-01, each its own pull request, #79 first) (merged in https://github.com/NewGraphEnvironment/peek/pull/119)

**Touches:** `R/pk_history_build.R`, `R/pk_fit_overlap.R`, `R/pk_fit_richness.R`, a new `R/pk_history_times.R`, a new `R/pk_history_matrix.R`, `tests/testthat/test-pk_history_build.R`, a new `tests/testthat/test-pk_history_times.R`, a new `tests/testthat/test-pk_history_matrix.R`, `research/records.md`, `NEWS.md`, `_pkgdown.yml`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd` (the new files are named at its gate: a mode of the history builder, or functions of their own)

#55 (times of day in radians from records, for overlap) and #59 (the species x units matrix,
for richness), with their shared gate question asked once; #14's pull request, which this
waited on, has merged. #79 joined on 2026-11-26: units larger than a deployment, and a short
first or last visit, in `pk_history_build()`, measured on two surveys before either is chosen.

### 7. The driver for the logged runs

- [x] Carried by move 7, #92 (merged in https://github.com/NewGraphEnvironment/peek/pull/101)

**Touches:** `data-raw/logs/recovery_run/README.md`, `CLAUDE.md`, and three new scripts under data-raw whose names its gate sets

#91: the launch, the collection and the comparison of the logged runs made side by side, kept
as run in #68's archive, become `data-raw/` scripts with the list of runs read from one place.
Written first in this move and used for its runs.

### 8. Multi-scale's rule, and what is measured beside it

- [x] Carried by move 7, #92 (merged in https://github.com/NewGraphEnvironment/peek/pull/101)

**Touches:** `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/multiscale_shared.R`, `data-raw/recovery_mutate.R`, `tests/testthat/test-recovery-multiscale-designs.R`, `tests/testthat/test-recovery-bundle.R`, `research/recovery.md`, `research/bayesian_alignment_multiscale.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

#88 (the rule's form: one floor admits a survey that misses and turns away one that meets) and
#86 (the rule's range of occupancy, measured at 0.5 only) both end in
`recovery_rule_multiscale`. #90 runs the shared-water script on two more designs, and #89 gives
the two-starts counts a seeded producer or rewords them. Each gate is a rule written before its
run. The alignment read's rows `standard_rule` and `two_starts` are read again, with the check.

### 9. Occupancy's search on an orthogonal form

- [x] Carried by move 8, #93 (merged in https://github.com/NewGraphEnvironment/peek/pull/106)

**Touches:** `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `R/utils.R`, `tests/testthat/`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `vignettes/occupancy.Rmd`, `inst/vignette-data/`, `NEWS.md`

#85: `~ x + I(x^2)` with `x` far from zero ends short of its maximum with every check passing,
measured on 120 surveys. The remedy #40 gave the multi-scale fit, with a test first to the rule
#40 was held to. After move 7, which writes the same table, record and bundles.

### 10. What the references read left under `R/`

- [x] Carried by move 8, #93 (merged in https://github.com/NewGraphEnvironment/peek/pull/106)

**Touches:** `R/utils.R`, `R/pk_sim_removal.R`, `R/pk_fit_removal.R`, `R/pk_fit_richness.R`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`, `tests/testthat/test-references.R`, `research/references.csv`, `data-raw/recovery_mutate.R`

#74 (four statements that say more than the page they cite) and #76 (a citation key in a
chunk's caption, seen by neither guard). Each edit under `R/` costs logged runs, which batch 9
already pays for.

### 11. The references from the group library

- [x] Carried by move 9, #94 (merged in https://github.com/NewGraphEnvironment/peek/pull/112)

**Touches:** `data-raw/vignette_bib.R`, `vignettes/`, `research/references.csv`, `research/references_sources.csv`, `research/references.md`, `data-raw/references_check.R`

#73 writes each article's `.bib` from the Zotero group library and takes the library's keys;
#60 reads there the rows the references record still has as `not read`, which is a row of #8's
bar. The plan first confirms the seven works NewGraphEnvironment/knowledge#274 named are in the
library.

### 12. Removal's checks, and what its read found

- [x] Carried by move 8, #93 (merged in https://github.com/NewGraphEnvironment/peek/pull/106)

**Touches:** `R/pk_fit_removal.R`, `R/recovery-removal.R`, `tests/testthat/test-pk_fit_removal.R`, `tests/testthat/test-recovery-removal.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment_removal.md`, `data-raw/bayesian_alignment_check.R`, `vignettes/removal.Rmd`, `inst/vignette-data/`, `NEWS.md`, and `R/pk_diag_convergence.R` where #95's gate chooses a row that is not run

#95 (the `optimiser` row passes on every removal fit, since the fit writes the code that row
reads), #98 (at two passes the goodness-of-fit row gives its reason to fits it is false of:
test the catch before the passes, and reword four sentences) and #96 (a hard design with a
capture probability that differs among sites, then a second statistic or a sentence in the help
page, by its number). Filed by #52's read and its review. After pull request #100, which adds
`research/bayesian_alignment_removal.md`: two of that file's rows stop being `should change`,
and the alignment check is run after.

### 13. Before the flip

- [x] Carried by move 10, #103 (merged in https://github.com/NewGraphEnvironment/peek/pull/111)

**Touches:** `CLAUDE.md`, `.claude/`, `planning/archive/`, `research/public.md`, `data-raw/public_scan.py`

#8 left two of its decisions for later: the remedy for each kind of name, and the
`--pre-public` run. This move takes both, and slims `CLAUDE.md` above its marker. It neither
flips the repository nor cuts the release.

### 14. Removal's statistic that keeps sites apart

- [x] Carried by move 11, #109 (merged in https://github.com/NewGraphEnvironment/peek/pull/120)

**Touches:** `R/pk_fit_removal.R`, `R/recovery-removal.R`, `tests/testthat/test-pk_fit_removal.R`, `tests/testthat/test-recovery-removal.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/removal.Rmd`, `inst/vignette-data/`

#105: a goodness-of-fit statistic that keeps the sites apart, beside or in place of the pooled
chi-square, because on `p_differs` the pooled one rejects about one survey in five while
abundance at the low-capture sites runs 28% short. The gate chooses the statistic and its row,
measured on the goodness-of-fit scenarios before it is chosen.

### 15. Multi-scale above 0.5

- [x] Carried by move 11, #109 (merged in https://github.com/NewGraphEnvironment/peek/pull/120)

**Touches:** `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `tests/testthat/test-recovery-multiscale-designs.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

#102: the rule's range of occupancy stops at 0.5, a fallback, though larger surveys hold the bar
at 0.6 and 0.7. The gate chooses the form before any run; the grid and its rule are written
before the samples run, and the rule changes only as that rule reads it.

### 16. Text keys before a radix sort

- [x] Carried by move 12, #129 (merged in https://github.com/NewGraphEnvironment/peek/pull/138)

**Touches:** `R/pk_history_build.R`, `R/pk_events_group.R`, `R/pk_effort_tally.R`, `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_events_group.R`, `tests/testthat/test-pk_effort_tally.R`, `data-raw/recovery_mutate.R`, `NEWS.md`

#118: text beyond ASCII whose encoding is `unknown`, as `read.csv()` marks it, stops a radix
sort when it is the first element of the first key, with an error that names no site: measured
2026-12-17, `pk_history_build()` stops on a site so marked first in the table, and
`pk_events_group()` and `pk_effort_tally()` on a survey name so marked (`pk_history_units()`
sorts only numbers). The remedy is #118's body's (edited 2026-12-17). Each of the steps' five
radix sorts of text keys, `R/pk_history_build.R:327` (`history_sorted()`, on every path) and
`:250` (only with `visit = "replicate"`), `R/pk_events_group.R:59`, and `R/pk_effort_tally.R:56`
(`by = "visit"`) and `:87` (`by = "day"` or `"week"`), sorts through `text_order()` or
`text_sorted()`, the bytes-marked sort `R/pk_history_times.R` already has, called where they
are, with a test whose first key is so marked, reached through the argument that reaches it,
and a mutation row. Not `enc2utf8()`, which writes text beyond ASCII as escapes in a C locale
and which the mutation table plants as a defect (`times-taxa-enc2utf8`); not moved into
`R/utils.R`, which is in every model's recovery sources. No gate. First,
since move 13 edits two of the same steps.

### 17. A history's calendar

- [x] Carried by move 13, #130 (merged in https://github.com/NewGraphEnvironment/peek/pull/157)

**Touches:** `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R`, `R/pk_records_wi.R`, a new `R/pk_history_days.R`, `R/records-columns.R`, `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_effort_tally.R`, `tests/testthat/test-pk_history_units.R`, a new `tests/testthat/test-pk_history_days.R`, `data-raw/history_units_measure.R`, `data-raw/logs/history_units_measure/`, `data-raw/recovery_mutate.R`, `research/records.md`, `vignettes/wildlife-insights.Rmd`, `NEWS.md`

#123 (count each row's periods from its own start, so a unit has a short visit at its end only and
a history is as wide as its longest unit), #125 (cut days at the cameras' midnight once a camera
read is moved to UTC, from the table's `utc_offset`) and #122 (a sites x visits matrix of days
out, in step with the history, for a detection covariate). One calendar decides all three: where
a row's periods begin, on whose midnight, and which columns the days-out matrix keeps, which
#123's body says must be the history's own. Each gate question is answered on a measurement of the example
bundle and #79's two camera surveys before it is chosen: #79's script, extended to take the
offset and to run without a fixes file, run once per survey; the two surveys are the first
user's bundles, outside the repository, so the move runs where they are. #125 also changes what
the reader's help and the Wildlife Insights article say of UTC days, as #128 leaves them. Pull
request #128 (#121), merged 2026-12-24, gave the reader `utc_offset`. The new function's file is listed
in `records_steps`, outside every model's digest; the file name is the gate's.
`research/records.md` is over the research check's 3,000 words after #128 (3,270). Its plan may split
#122, or #125, into a pull request of its own. Its new step keys names the way batch 19
settles (move 15 goes first).

### 18. The species by units matrix

- [x] Carried by move 14, #131 (merged in https://github.com/NewGraphEnvironment/peek/pull/163)

**Touches:** a new `R/pk_history_matrix.R`, `R/records-columns.R`, a new `tests/testthat/test-pk_history_matrix.R`, `tests/testthat/test-recovery-bundle.R`, a new `data-raw/richness_units.R`, a new `data-raw/logs/richness_units/`, `inst/vignette-data/`, `vignettes/richness.Rmd`, `research/records.md`, `data-raw/recovery_mutate.R`, `NEWS.md`

#59: `pk_history_matrix()`, the species x units matrix `pk_fit_richness()` takes, with its plan and
seven decisions in its body. Its measurement of the richness article's two repeat-visit designs
(`repeat_visits`, `repeat_few`) reads their facts from `R/recovery-richness.R` and adds nothing
there: that file is in richness's recovery sources, and an edit costs a richness logged run. Its
bundle is held by `tests/testthat/test-recovery-bundle.R`, as every bundle in
`inst/vignette-data/` is. After move 13, whose answer on what a column is its gate reads. Its new step keys names the
way batch 19 settles.


### 19. Latin-1 names in the history steps

- [x] Carried by move 15, #140 (merged in https://github.com/NewGraphEnvironment/peek/pull/144)

**Touches:** `R/records-columns.R`, `R/pk_records_check.R`, `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R`, `R/pk_history_times.R`, `tests/testthat/test-pk_records_check.R`, `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_effort_tally.R`, `tests/testthat/test-pk_history_units.R`, `tests/testthat/test-pk_history_times.R`, `data-raw/recovery_mutate.R`, `NEWS.md`

#135: two failures move 12's plan found and left out, neither a radix sort, measured on `main`
at `71545b9` and again at `711c941`, after move 12 merged. A visit or replicate label in Latin-1
beyond ASCII stops `pk_history_build()` with `invalid multibyte string`, at `as.numeric()` in
`history_order()`. And in a C locale a name spelled once in Latin-1 and once in UTF-8 is two
names to `paste()` though one to `match()`, so a key built by pasting splits the site:
`pk_history_build()` gives `NA` where the taxon was detected, and `pk_effort_tally(by = "day")`
lists the one site twice on each day. The unit key every step after the read shares,
`records_unit_key()` in `R/records-columns.R`, pastes text, as `pk_records_check()` does for its
own keys, and so do `R/pk_history_build.R` (`key()` and `history_short()`), `R/pk_effort_tally.R`
(the day key), `R/pk_history_units.R` (the unit's label, which becomes the returned `site`) and
`R/pk_history_times.R` (the event's place). #135's body adds a third case: in a session whose
native encoding is Latin-1, `text_order()` converts only strings declared `latin1`, so a column
that mixes text of unknown encoding with UTF-8 names beyond Latin-1 can sort by which spelling
comes first. The plan fixes every one a two-spelling name reaches, with a test in a C locale
reached through the argument that reaches it, and a mutation row for each fix. Not `enc2utf8()`
on its own, which writes text beyond ASCII as escapes in a C locale and which the mutation table
plants as a defect (`times-taxa-enc2utf8`). Move 12's `text_rank()` (`R/pk_history_times.R`)
already holds two spellings as one rank; `pk_events_group()` was move 12's, which ranks its keys
with it. No file here is in a model's recovery sources, so no logged run. Gate: which spelling a
unit's name carries where one name comes in two, in what `pk_history_units()` returns and in a
check's message (the first, as `unique()` keeps it, unless the owner says otherwise). After move
12 (merged in pull request #138), and before move 13, which edits some of the same steps. Pull request #128, open, edits `R/pk_history_times.R`, its test,
`data-raw/recovery_mutate.R` and `NEWS.md`: merge `main` in first wherever it has merged.

### 20. What the Wildlife Insights reader drops and corrects

- [x] Carried by move 16, #155 (merged in https://github.com/NewGraphEnvironment/peek/pull/158)

**Touches:** `R/pk_records_wi.R`, `R/records-wi.R`, `R/records-wi-checks.R`, `man/pk_records_wi.Rd`, `tests/testthat/test-pk_records_wi.R`, `tests/testthat/helper-wi.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`, `vignettes/wildlife-insights.Rmd`, `NEWS.md`

#126 keeps the detections `pk_records_wi()` drops, with the reason, beside its checks. #153 adds a
fix that moves the picture times of one deployment by a constant, for a camera whose clock went
back to a factory date. They share one reader and its made-up bundles, and #126's table shows
which deployments need a shift and how far out their pictures are; a picture put back leaves it.
Pull request #128 (#121), merged 2026-12-24, made the move to UTC the read's last step: a shift
works on the camera's own clock before it, and the clock of a dropped row turns on it. The
reader's three files are in `records_readers`, outside every model's digest, so no logged run.
`research/records.md` says a camera whose own clock was wrong is not corrected, which #153 changes;
the research check flags that file (3,270 words), so the move adds no net length.
Gate: whether #126 keeps the pictures of a deployment the bundle lacks, a drop the checks count
(`rec_orphan`, blank images included) and its list of reasons leaves out; and how a shift is written in the fixes, days and hours or the true
time of a named picture. The plan decides the rest and says so. Suggested: a dropped row's time is
moved to UTC as the table's `time` is, so it can be put back, and a picture with no deployment has a
`utc_offset` of `NA`; one deployment may have more than one window, though a fix may change each field
of a deployment once now. A shift that lands outside the deployment's dates is refused, as #153's body
has it. It edits files move 13 edits, `R/records-wi.R` and the reader's help among them, and needs
nothing of it: whichever merges second brings `main` in. Members: #126, #153.

### 21. The slow recovery tests, side by side

- [x] Carried by move 17, #151 (merged in https://github.com/NewGraphEnvironment/peek/pull/160)

**Touches:** `tests/testthat/test-recovery-overlap.R`, `tests/testthat/test-recovery-multiscale.R`, `tests/testthat/test-recovery-occupancy.R`, a new `tests/testthat/test-recovery-overlap-hard.R`, a new `tests/testthat/test-recovery-multiscale-hard.R`, a new `tests/testthat/test-recovery-occupancy-hard.R`, `tests/testthat.R`, `DESCRIPTION`, `.github/workflows/R-CMD-check.yaml`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/recovery.md`, `CLAUDE.md`

#151: split the three slowest recovery test files so parallel workers can share them, and turn on
testthat's parallel running for the check. No test is dropped, shortened or given another seed: the
list of tests, by name, is the same before and after, and so is each one's result. Four things to
plan for. The mutation table picks test files by a pattern on their names, and `recovery-overlap$`
and `recovery-multiscale$` would miss a new file, so its rows are read again. The two alignment
files, and the check that holds them, cite lines of the occupancy and multi-scale test files. And
the mutation script runs several test runs side by side, each of which would start workers of its
own once `DESCRIPTION` turns parallel running on, so the script says which it wants. testthat runs
two workers unless told otherwise, and the shared check workflow takes no worker count, so
`tests/testthat.R` is where one is set. Fourth, the suite already keeps nearly three cores busy with
no parallel running: the check's log gives it 100 minutes of processor time in 36 minutes on one
run and 175 in 64 on another. The runner installs a threaded OpenBLAS, the likely cause, not tested.
So a worker a core may gain little unless each worker's threads are held to one, and the plan
measures that before it chooses a worker count. The gain is measured on the check's own runner,
more than one run before and after, since the check step has taken 38 to 67 minutes, and is written
in the pull request; the workflow's comment on its time limit is then read again. No file under `R/`
changes, so no logged run. Members: #151.

### 22. Pictures filed under the wrong deployment

- [x] Carried by move 18, #162 (merged in https://github.com/NewGraphEnvironment/peek/pull/173)

**Touches:** `R/records-wi.R`, `R/pk_records_wi.R`, `R/records-wi-checks.R`, `man/pk_records_wi.Rd`, `tests/testthat/test-pk_records_wi.R`, `tests/testthat/helper-wi.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`, `vignettes/wildlife-insights.Rmd`, `NEWS.md`

#162: a fix that leaves out a run of one deployment's pictures, by its first and last file name, for
pictures of one camera also filed under another. Its body says when the read stops. Five things to
plan for. `wi_fixes_read()` refuses two changes to one field of one deployment, but for `timestamp`,
so two runs in one deployment need a rule. A picture can be several rows of `images.csv` under one
file name, and the whole picture goes. A camera that starts its file names again gives names whose
order is not the order the pictures were taken in, and a file name can be empty or stand twice in one
deployment, so what "no order to go by" means is written before it is built. A `timestamp` fix on the
same deployment looks for its `from` among the deployment's pictures, so the order of the two fixes
matters: the run goes first, as a dropped deployment does. And `attr(x, "dropped")` lists what the
read drops but not the pictures of a deployment a `drop` fix removes: the plan says which of the two a
run is. The check that would find the case, two deployments that share many picture times, compares
pairs of deployments, so its time on a large bundle is measured before it is kept; cameras that take a
picture on a set hour share those times without any copy. If it is more than this pull request holds,
it is split. The reader's files are in `records_readers`, outside every model's digest, so no logged
run. `research/records.md` is over the research check's 3,000 words (3,382), so the move adds no net
length. #162 settles what a fix's row holds (the deployment, the field, the two file names and a reason).
Gate: the field's name and whether one deployment may have two runs, since callers keep their fixes in
files of their own, and whether the check comes with it. Members: #162.

### 23. Several taxa read as one species

- [x] Carried by move 19, #161 (merged in https://github.com/NewGraphEnvironment/peek/pull/172)

**Touches:** a new `R/pk_records_pool.R`, `R/records-columns.R`, `R/pk_history_build.R`, `R/pk_records_fdis.R`, `NAMESPACE`, `man/pk_history_build.Rd`, `man/pk_records_fdis.Rd`, a new `man/pk_records_pool.Rd`, a new `tests/testthat/test-pk_records_pool.R`, `tests/testthat/test-pk_history_build.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`, `CLAUDE.md`, `NEWS.md`

#161: several codes read as one species, for a survey whose crews could not always tell two species
apart. Its body has three options and says the second, records in and records out beside the readers,
fits what was needed, since the history, the counts and the species matrix then all see the pooled
species. The file name above is that option's, free to change; the first option would also change
`pk_history_matrix()`, which move 14 added and which reads one name at a time. Four things to plan for.
Since move 14, `history_state()` in `R/pk_history_build.R` reads what a unit says of a taxon, and with
several names it already tells caught, cannot say and not caught apart, but gives no counts and no
rows: a test holds the two readings to one answer. They differ where a unit's row with no taxon says
it cannot tell. With a row of `detected` 0 for only some of the names, the helper reads a miss and
#161's rule reads unknown, which is right. With one for every name, the helper's miss is right, and
#161's "no row otherwise" reads unknown. The table's rows can hold a time, as camera records do, so the
pooled rows are one a time: two names at one time must become one row, or the table check refuses them,
and one row a pass gets through that check but loses the times. And a joint code (`BT/DV`) is a name of its own in the
electrofishing records, and hides both species, so a group that leaves it out reads a pass that caught
only it as unknown: the help says so. A new file is listed in `records_steps`
(`R/records-columns.R`), outside every model's digest, and `R/pk_history_build.R` is in no model's
recovery sources, so no logged run. `research/records.md` is over the research check's 3,000 words, so
the move adds no net length. Gate: which option, and the name. Members: #161.

### 24. What the help says of a fit's values

- [x] Carried by move 20, #170 (merged in https://github.com/NewGraphEnvironment/peek/pull/175)

**Touches:** `R/pk_diag_gof.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_occupancy.Rd`, `man/pk_fit_multiscale.Rd`, `tests/testthat/test-pk_fit_occupancy.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/lessons.md`, `NEWS.md`

#145: `fitted$psi` has one value for each site kept, and nothing says which. `fit$states$site$site`
gives each one's row of `y`, in the same order, so the smallest remedy is help text in
`?pk_fit_occupancy` and `?pk_fit_multiscale` that says so, with an example that lines them up, and one
expectation that holds the rows of occupancy's `fitted$p` to that order where a site is left out, with
its mutation row. #166: `?pk_diag_gof` says that a c-hat "well above 1 is overdispersion". With many
visits most of the distinct histories are seen once, one rare history can carry the chi-square, and
c-hat then measures nothing a user could correct by. Measured on 24 surveys a setting with the model
true, 39 simulated surveys each: c-hat ran from 0.42 to 1.51 at 100 sites, 5 visits and a
detection of 0.3; from 0.24 to 2.85 at 10 visits and 0.2; and from 0.00 to 503 at 150 sites, 27 visits
and 0.08. With three sites of high detection added to that last setting it was never under a billion,
and the check failed all 24, against 2 of 24 with the model true: the p-value still separates them.

Gate, for each: help text alone, or a change to code. Help text costs no logged run, since the digest
reads code and not comments. For #145 the kept rows beside `fitted`, a warning that names them, or a
value for every site passed in costs the run of each model changed (multi-scale already returns the
rows, in `fit$data$rows`). For #166 a note on the row is written in `R/pk_diag_gof.R`, which is in all
five models' recovery sources, so it costs five logged runs; and neither rule tried for when to write it tells
a c-hat that can be read from one that cannot. The share of histories seen once marked every sound
survey of 10 visits, those with a c-hat near 1 included. The largest term's share of the chi-square
ran from 0.15 to 1 on sound surveys at 27 visits and up to 0.65 at 10. Printing that share beside c-hat,
with no rule, is a change to the same note and the same five runs. A warning when the fit is made, which
#166 also asks about, can be written in `R/pk_fit_occupancy.R` for occupancy's run alone, and needs a
rule for when, as the note does. A statistic that groups
histories would be occupancy's own, in `R/pk_fit_occupancy.R`, chosen by a rule written before its run
as removal's `gof_sites` was: at least occupancy's logged run, and a pull request of its own. If code
is chosen for either, that issue is split from this move and the help text goes in without it, and the
split is planned beside #38, #81, #107 and #139 where those are also a yes, since they pay for the same
runs. The
lines the two alignment files cite move either way, so those rows are updated and the alignment check
is run; the page behind the help's sentence on c-hat is already in `research/references.md`, on its
`gof_chat` row. #81's second option is one sentence in two of these help pages: it stays a single, its
answer the owner's, and if that is the answer before this is built the sentence goes in here. The other
singles that would edit these files (#38, #56, #80, #83, #107, #139) each wait on an answer or a plan of
their own, so this move goes first.

Members: #145, #166.

### 25. Statements that no longer hold

- [x] Carried by move 20, #170 (merged in https://github.com/NewGraphEnvironment/peek/pull/175)

**Touches:** `vignettes/removal.Rmd`, `research/recovery.md`, `research/boundary.md`, `research/dependencies.md`, `CLAUDE.md`

#99: the removal article and `research/recovery.md` say that abundance's interval cannot be narrower
than a fish. That is true of the designs measured and false at many passes, where both ends can be the
catch. The smallest edit cuts the clause; one that keeps it says it of the designs measured, and in
the article is held by a guard, as the numbers beside it are. #137: `research/boundary.md` says #2 plans an
electrofishing reader and that functions are still to move into peek; `CLAUDE.md` calls #2 the next
issue its sizing rule applies to; and `research/dependencies.md` says peek takes crate now and cannot go
to CRAN while it does, where `DESCRIPTION` imports chk and base packages alone and crate waits on #29.
Each is made to say what holds now, with the CRAN consequence kept as conditional; #29, which would make
it true, comes after. Gate: whether an interval of width 0 is reported as it is (suggested, since
at 20 passes essentially no fish is missed) or widened to one fish, a change to `R/pk_fit_removal.R`
that costs removal's logged run and would be split from this move.

Members: #99, #137.

### 26. The lessons and records notes, cut to what holds

- [x] Carried by move 21, #132 (merged in https://github.com/NewGraphEnvironment/peek/pull/174)

**Touches:** `research/lessons.md`, `research/records.md`, `research/README.md`, `CLAUDE.md`, `data-raw/logs/history_units_measure/README.md`

#132: `research/lessons.md` (8,580 words) and `research/records.md` (3,382) are both over the research
check's 3,000. In the first, lessons that say one thing are merged, what a later lesson superseded is
cut, and each keeps its issue and date. The second is cut or split. Four things to hold.
`CLAUDE.md` and `research/README.md` list the topics of the first, so a topic renamed is renamed there.
A test in `tests/testthat/test-pk_records_check.R` reads the columns in `research/records.md`, and a
mutation row changes a meaning in the code to show it. The test finds the table between the headings
"The columns" and "How each source fills them", each once, so the table and both headings stay in that
file whatever is split out. The README of the log directory for the history units names two of its
sections. And other branches add to both files while this is built, so whichever merges second brings
`main` in, and what they added is read again before this one is finished. Prose only, so no logged run.
No gate.

Members: #132.

### 27. The eDNA readers

- [x] Carried by move 22, #27 (merged in https://github.com/NewGraphEnvironment/peek/pull/195)

**Touches:** a new `R/pk_records_long.R`, a new `R/pk_records_wide.R`, `R/records-columns.R`, `R/pk_history_build.R`, `NAMESPACE`, `DESCRIPTION`, `_pkgdown.yml`, `man/pk_history_build.Rd`, a new `man/pk_records_long.Rd`, a new `man/pk_records_wide.Rd`, a new `tests/testthat/test-pk_records_long.R`, a new `tests/testthat/test-pk_records_wide.R`, `tests/testthat/test-pk_history_build.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, a new `data-raw/records_pcr_compare.R`, a new `data-raw/logs/records_pcr_compare/`, `research/records.md`, `research/boundary.md`, `research/public.md`, `research/dependencies.md`, `research/dependencies.csv`, `data-raw/dependencies_candidates.csv`, `data-raw/dependencies_tables.py`, `data-raw/logs/dependencies_measure/`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#27: a long reader (one row per PCR, its columns named by argument) and a wide one (one column per
PCR), and `pk_history_build(replicate = TRUE)` numbering visits within their site and replicates within
their visit, with the labels as an attribute. The file names above are free to change. Six things to
plan for. The array's dimension names change, and tests in `tests/testthat/test-pk_history_build.R`
pick cells by label, as a user's code may, so `NEWS.md` says so. The goby survey is an Excel file, and
`DESCRIPTION` lists no package that reads one: a reader that opens it puts readxl in `Suggests`, which
is measured for `research/dependencies.md` first. The family is defined as reading files on disk, and both
readers built take a path, so one that takes a table already read changes that definition, in `CLAUDE.md`,
`_pkgdown.yml`, `R/records-columns.R` and `research/boundary.md`. The counts
#27 names are compared by a script on the published files, which are not in this repo, as
`data-raw/records_fdis_compare.R` does for electrofishing. And `vignettes/peek.Rmd` says eDNA results
have no reader yet and `research/public.md` that #27 is not built: both change. `research/lessons.md` is a word under the research
check's 3,000, so a lesson there adds no net length. If the move is more than one pull request, the long reader
goes first, since batch 32 is built on it. A new reader is listed in
`records_readers` (`R/records-columns.R`) and `R/pk_history_build.R` is in no model's recovery sources,
so no logged run.

**Gate:** the two readers' names, and what a reader takes: a path, workbooks included, with readxl in
`Suggests` (suggested), a path to a CSV the user exports from the workbook, or a table already read.

Members: #27.

### 28. Get started, built around what a survey missed

- [x] Carried by move 23, #47 (merged in https://github.com/NewGraphEnvironment/peek/pull/190)

**Touches:** `vignettes/peek.Rmd`, a new `data-raw/records_start.R`, a new `inst/extdata/records_start.rds`, `R/records-columns.R`, `NAMESPACE`, `_pkgdown.yml`, `NEWS.md`

#47: the first page opens with the share of sites where the species was seen, the share fitted and the
share held, on a survey the reader can run. Its body has four ways for the reader to get the records.
There is a fifth: a file under `inst/extdata/` read in one line, as five help pages read
`records_example.rds` now. That file is too small to use here: 12 sites and 4 weeks, on which the fitted
occupancy's interval runs from 0% to 100%. A second one, drawn by a script in `data-raw/` from the facts of
occupancy's `long_weak` design (60 sites, 12 visits, occupancy 0.5, detection 0.15), adds no export, no
help topic and so no section of `_pkgdown.yml`. The design is chosen before its result is seen, never the
seed. Batches 27, 29 and 32 change what the page's last section says peek does not read. With the suggested
answer no file under `R/` changes, so there is no logged run, and `R/records-columns.R`, `NAMESPACE` and `_pkgdown.yml`
stay as they are: they are on the line above for the body's first two ways. The first, as a documented dataset, needs
a help topic and a section of `_pkgdown.yml`, and the second is a new export. Either adds a file under `R/`, which
`tests/testthat/test-recovery-bundle.R` wants named in a list: one in `R/records-columns.R` costs no logged run.

**Gate:** how a reader gets the table: a second file under `inst/extdata/` (suggested), or one of the
four ways in #47's body.

Members: #47.

### 29. The fish camera readers

- [ ] Carried by move 24, #28

**Touches:** a new `R/pk_records_dwca.R`, a new `R/pk_records_weir.R`, a new `R/pk_records_underwater.R`, `R/records-columns.R`, `NAMESPACE`, `DESCRIPTION`, `_pkgdown.yml`, a new `man/pk_records_dwca.Rd`, a new `man/pk_records_weir.Rd`, a new `man/pk_records_underwater.Rd`, a new `tests/testthat/test-pk_records_dwca.R`, a new `tests/testthat/test-pk_records_weir.R`, a new `tests/testthat/test-pk_records_underwater.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, a new `data-raw/records_fish_compare.R`, a new `data-raw/logs/records_fish_compare/`, `research/records.md`, `research/boundary.md`, `research/public.md`, `research/dependencies.md`, `research/dependencies.csv`, `data-raw/dependencies_candidates.csv`, `data-raw/dependencies_tables.py`, `data-raw/logs/dependencies_measure/`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#28: a reader of Darwin Core archives, which takes both baited-video sets, one of the weir's hourly
counts and one of the underwater camera's workbook. The file names above are free to change. Five things
to plan for. `research/records.md` says how the weir's hours fill the table and nothing of baited video
or the underwater camera, so those two are written there first. The underwater camera's data are an Excel
workbook, so batch 27's question on spreadsheets comes up here too, and whichever is built second follows
the first's answer. If that answer is a table already read, whichever is built first changes the family's definition
in the files batch 27 names, which is why `_pkgdown.yml` is on the line above. A Darwin Core archive names its columns in an XML file, and
`DESCRIPTION` has no package that reads one: the reader takes the archive's text files by their own headers, or
xml2 joins `Suggests`. The 2,520 rows dated 2021-02-21 to 02-27 are left out and named in the checks, as
#28 decides, and a test on made-up rows holds that. And `research/boundary.md` and
`research/public.md` say the readers are not built, and `vignettes/peek.Rmd` counts the sources peek reads.
Three readers may be more than one pull request holds: the plan then carries the Darwin Core reader and
files each other as its own issue. Readers are in `records_readers`, outside every model's digest, so no
logged run.

**Gate:** the three readers' names; whether xml2 joins `Suggests`; and, unless move 22 has answered it, whether a
reader opens a workbook.

Members: #28.

### 30. Two questions the reads left

- [x] Carried by move 25, #177 (merged in https://github.com/NewGraphEnvironment/peek/pull/202)

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/references.csv`, `research/references.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_multiscale.Rd`, `NEWS.md`

#81: multi-scale's goodness-of-fit check does not see DNA that is likelier in some sites' samples than in
others': in the logged run it rejected 2% of such surveys and 4.5% of sound ones. The article says so and
the two help pages do not. #83: two rows of the pattern's file, a false detection and a run that refuses
to write a result, keep a verdict given before the passages #83 lists were found; multi-scale's file has
the first of them too. A help line moves no model's digest, so the suggested answer costs no logged run; it
does move the lines that the two alignment files and `research/references.csv` cite, so those rows are updated and the
check is run with its planted defects. `research/references.md` counts six rows as outside the books, which a
changed verdict makes stale. A new page or quote changes the counts the check pins for each file. #83 reads each
passage on its printed page before its verdict is written. The reads of #56 and #80 meet the same question, a rule
fixed before its results, so whichever is second reads the first's verdict.

**Gate:** for #81, a sentence in `?pk_diag_gof` and `?pk_fit_multiscale` (suggested), or a second statistic,
which is measured first and costs multi-scale's logged run, so it is split from this move as an issue of
its own. For #83, the verdict of each row, from the options in its body, which the plan puts to the owner with the
passages beside them.

Members: #81, #83.

### 31. The recovery notes, cut to what holds

- [ ] Carried by move 26, #65

**Touches:** `research/recovery.md`, a new `research/recovery_occupancy.md`, a new `research/recovery_multiscale.md`, a new `research/recovery_removal.md`, a new `research/recovery_overlap.md`, a new `research/recovery_richness.md`, a new `research/recovery_search.md`, a new `research/recovery_penalised.md`, a new `research/recovery_multiscale_rule.md`, a new `research/recovery_guards.md`, `data-raw/recovery_tables.R`, `data-raw/recovery_mutate.R`, `data-raw/multiscale_starts.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `R/recovery.R`, `R/recovery-multiscale.R`, `tests/testthat/test-pk_fit_overlap.R`, `tests/testthat/test-recovery-bundle.R`, `tests/testthat/test-recovery-occupancy.R`, `tests/testthat/test-recovery-occupancy-hard.R`, `tests/testthat/test-recovery-multiscale.R`, `tests/testthat/test-recovery-multiscale-hard.R`, `tests/testthat/test-recovery-removal.R`, `tests/testthat/test-recovery-overlap.R`, `tests/testthat/test-recovery-overlap-hard.R`, `tests/testthat/test-recovery-richness.R`, `data-raw/logs/multiscale_samples/README.md`, `data-raw/logs/multiscale_starts/README.md`, `data-raw/logs/multiscale_shared/README.md`, `data-raw/logs/multiscale_time/README.md`, `data-raw/logs/overlap_interval/README.md`, `data-raw/logs/overlap_smoothing/README.md`, `data-raw/logs/recovery_run/README.md`, `data-raw/logs/removal_gof/README.md`, `data-raw/logs/richness_range/README.md`, `data-raw/logs/richness_units/README.md`, `data-raw/logs/bayesian_alignment/`, `research/README.md`, `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/bayesian_alignment_removal.md`, `research/dependencies.md`, `research/histories.md`, `research/public.md`, `research/references.md`, `research/lessons_results.md`, `CLAUDE.md`

#65: `research/recovery.md` is 24,282 words by the research check, over a line of 3,000. Counted with its tables, the
occupancy section is about 12,400 words, multi-scale's 8,000, richness's 7,600, overlap's 3,600 and
removal's 3,300, so a file per model still needs each section's run-by-run history cut to its verdict. The
new files above are the suggested answer's, beside the CSVs of the same stem, free to change. Four things
to hold. `data-raw/recovery_tables.R` writes the tables between markers in the one file, and moves with
them. `CLAUDE.md`, the notes and the two log READMEs above cite sections by heading, so each old heading is searched for across the
repo. Comments in the files above under `R/`, `tests/` and `data-raw/` name `research/recovery.md`, some of them as the
file that has the tables or the long run: those the split makes false are edited, and a comment moves no digest. `data-raw/recovery_run.R` names it in a string it prints,
which is in every model's digest, so that line is left and the index says where `split` is. And the tests no mutation row turned red, each
with its reason, stand in four sections, "Each guard shown red", which is where the mutation script sends its reader:
they become one list. Prose only, so no logged run.

**Done when:** no reason, verdict or table a reader is sent to is lost, and each file is under 3,000 words by the
research check or its header says why not.

**Gate:** a file per model, with `research/recovery.md` as the index and the shared bar (suggested), or one
file cut in place.

Members: #65.

### 32. A digital PCR laboratory's results

- [ ] Carried by move 27, #104

**Touches:** a new `R/pk_records_dpcr.R`, `R/records-columns.R`, `NAMESPACE`, a new `man/pk_records_dpcr.Rd`, a new `tests/testthat/test-pk_records_dpcr.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`, `research/public.md`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#104: one row per well, with a retest or a cleaned rerun kept and marked, a field blank never a field
sample, and a well's call made from its droplet counts by a threshold the user states, the laboratory's own
call beside it. It is built on batch 27's long reader and takes
its input the same way, so it waits on move 22. The file name above is free to
change. Tested on rows made up in the export's shape; the comparison with a real season is made outside
this repo and reported as counts, as #104 says. The help says that the goodness-of-fit check cannot
simulate a rerun chosen by a first result (#38). A reader is outside every model's digest, so no logged
run.

**Gate:** the reader's name, how the user states the threshold, and the columns that say what a rerun was.

Members: #104.

### 33. Activity overlap against the two books

- [x] Carried by move 28, #56 (merged in https://github.com/NewGraphEnvironment/peek/pull/184)

**Touches:** a new `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment.md`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`

#56: a row and a verdict for every choice in `pk_fit_overlap()` and `pk_sim_overlap()`, in a file of its
own, and an entry for overlap in the alignment check, which covers occupancy, multi-scale occupancy and
removal now. The check takes its numbers from five CSVs, and overlap's smoothing and interval are in two
others: the plan adds those files to the check or names each number in the entry. It starts from what the review of removal's read found, as #56 says. The check reads the two
books' PDFs, so it runs on a machine that has them. A row whose verdict is that something should change
is filed as an issue, as removal's were, and nothing under `R/` changes here. The new file stays under the
research check's 3,000 words where it can: removal's is 3,221. No gate.

Members: #56.

### 34. Richness against the two books

- [x] Carried by move 29, #80 (merged in https://github.com/NewGraphEnvironment/peek/pull/199)

**Touches:** a new `research/bayesian_alignment_richness.md`, `research/bayesian_alignment.md`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`

#80: the same read for `pk_fit_richness()` and `pk_sim_richness()`, the last of the five models. It
follows batch 33, one read after the other (owner, 2026-11-26), and starts from what that read's review
found. The check's entry, the file's length and what is done with a row that should change are as batch 33
has them. No gate.

Members: #80.

### 35. The lessons notes, under their line again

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

- [ ] Carried by move 31, #196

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

- [ ] Carried by move 32, #197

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

- [ ] Carried by move 32, #197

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

- [ ] Carried by move 33, #198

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

## Singles

- #29: the record schema registered in crate, with a crate upgrade at its gate; crate's own issue for it, 73, is open and its latest release (0.29.0, read 2026-12-31) has no such schema.
- #5: the platforms and standards survey; a stem for writing records out is the owner's at its gate.
- #4: report outputs and covariates; a stem for covariates is the owner's at its gate.
- #38: a stopping rule the goodness-of-fit check can simulate; move 3, which changed the same fits, has merged. It stays a single (owner, 2026-11-26).
- #51: waits on an unmarked release newer than 1.5.2.
- #107: build the weak-penalty sensitivity check as a diagnostics row, split from move 5 (#70); whether to build it, and what it says on low-detection data, are its gate's (model: fable).
- #97: whether removal takes sites with different numbers of passes; waits on the owner's answer in its body. If yes it is a plan of its own, beside #38, and it reads first what the first-user repo's issue 6 (occupancy against removal on real passes, closed 2026-12-24) found.
- #139: a survey that visits the same place in several years, fitted with covariates; its gate is the owner's: a random intercept through `unmarked::occu()`, which peek already wraps, one through another package, a helper that hands the history to spOccupancy, or the limit documented and refused. A term or a coded refusal in `pk_fit_occupancy()` costs at least occupancy's logged run, and a term also a recovery design of its own, and every model's run if a step the models share must change for it, which was not measured; a change to the refusal of `|` in `R/utils.R` costs every model's; a helper in a file of its own listed in `records_steps` (`R/records-columns.R`), or help text alone, costs none. If it is built in the fit, plan it beside #107 and #38 where those are also a yes, since each edits the same fit; move 13, which settled what a history's column is, has merged, so a helper waits on nothing (model: fable then opus).

## Closed and transferred

None on the first pass. Closed by their own pull requests since, and listed under Singles until 2026-11-26: #25 (the Wildlife Insights reader, https://github.com/NewGraphEnvironment/peek/pull/82) and #26 (the electrofishing reader, https://github.com/NewGraphEnvironment/peek/pull/77).

Closed at the pass of 2026-12-15, on the owner's word: #8 (going public): done, every step of its body taken, the last one, peek's registry row reading `readme: true`, in the conventions repo since 2026-12-01; `showcase` waits on the website, and the body says it is not needed to close the issue.

Closed since the report of 2026-12-17, by move 12's pull request https://github.com/NewGraphEnvironment/peek/pull/138: #118 (text keys before a radix sort) and its umbrella #129.

Closed since the report of 2026-12-18, by move 15's pull request https://github.com/NewGraphEnvironment/peek/pull/144: #135 (Latin-1 names in the history steps) and its umbrella #140.

Closed since the report of 2026-12-22, by its own pull request https://github.com/NewGraphEnvironment/peek/pull/150: #148 (an argument of `pk_records_wi()` that leaves out the detections only Wildlife Insights' model identified).

Closed since the report of 2026-12-24, by its own pull request https://github.com/NewGraphEnvironment/peek/pull/128: #121 (the cameras' offset from UTC in `pk_records_wi()`, and `pk_history_times()` stopping without it).

Closed since the report of 2026-12-24, by pull requests merged since: #15 (flick in the dependency survey) by https://github.com/NewGraphEnvironment/peek/pull/136; #122, #123 and #125 (a history's calendar), their umbrella #130, and #159 (the electrofishing reader's tests and help behind the rule it reads, filed and closed between passes) by https://github.com/NewGraphEnvironment/peek/pull/157; #126 and #153 (what the Wildlife Insights reader drops and corrects) and their umbrella #155 by https://github.com/NewGraphEnvironment/peek/pull/158.

Closed since the report of 2026-12-26, by move 14's pull request https://github.com/NewGraphEnvironment/peek/pull/163: #59 (the species by units matrix) and its umbrella #131.

Closed since the report of 2026-12-26, by move 17's pull request https://github.com/NewGraphEnvironment/peek/pull/160: #151 (the slow recovery tests, side by side).

Closed since the report of 2026-12-31, by move 22's pull request https://github.com/NewGraphEnvironment/peek/pull/195: #27 (the eDNA readers).
