# Plan review: read richness and sample coverage against the two books (#80)

Blockers raised: 1
Owner forks: 0

One reviewer, read-only, on 2026-12-31, before the baseline commit: the plan against the issue,
its one comment, the backlog's batches 34, 33 and 30, and the code. It reproduced the four
models' PASS, the 17 settings, the tripwires, the pool's shares, the range run's figures, the
constants' count, the five pattern rows that name a richness fit, what #14's merge changed in
shared code, and the runner's last log; it read, and did not run, the 23 failing lines predicted
and Phase 4's counts, and found both right. It did not run the planted defects, and it left
unverified the order of #14's commits and the installed peek's version. Twenty-three findings,
one of them also put under its own heading for the owner. Each was probed here before it was
folded or declined.

## Blocker

1. **The constants' count could not reach 0.** One of the 24 lines the last read's script counts
   as holding a value is `list(`, line 20 of `R/recovery-richness.R`, a whole line of that file
   five times, and the check takes an anchor only where it is there once; no file under `R/`
   changes here. The notes also gave the script's rule in words it does not have (a line that
   opens a call is counted). Reproduced: the five lines, and the 24. Folded: decision 10 and
   Phase 3 hold 23 of 24 and excuse that line by name, written before the run; the rule is
   stated as the script has it and is not changed.

## Gap

1. **No question read the third run on this estimate** (a visit against a site as the unit),
   whose numbers are in a bundle and no CSV. Verified in `research/recovery.md`. Folded as
   decision 12 and in Phase 2: read where the estimate's own files make the choice, a number of
   it named with its producer or written to two decimals, and the step that makes a site the
   unit named as outside the read.
2. **A copy of the pattern's count of rows was missed:** the overlap file's "Of the pattern's 58
   rows" with its four classes. Verified; no other model's file has such a passage. Folded into
   Phase 3, with the class each new row joins.
3. **One of #14's changes to shared code had no state:** `data-raw/recovery_run.R` prints the
   bar's words for an estimate with no interval and reads iNEXT's version with no guard, so any
   model's logged run needs a suggested package. Verified at its three lines. Folded into
   decision 2 and Phase 3's candidate issues.
4. **Only the five pattern rows that name a richness fit were read again,** and others say
   things #14 made untrue of one: `bar` has every estimate held to a coverage and
   `bar_coverage` has a missing interval as a miss. Verified in both rows. Folded: every row
   made in shared code is run on a richness fit.
5. **The sentence on species never seen has copies the plan did not name, and a page against
   it.** `research/references.md` has it in a sentence and a row, the pattern file's limits
   point there, and BDA3 ch. 13, exercise 5, pp. 349 to 350 estimates the number of unseen
   species. Verified: the page was read here, with the three other pages the reviewer named as
   hits a search should find. Folded into Phase 2 and a new box of Phase 3.
6. **Four choices no question reached:** a lower end that is a whole number where the estimate
   is not; iNEXT's answer read by position; the closed form behind each design's description;
   species drawn apart from one another, and no design with units of two kinds. Folded into
   Phase 2 and Phase 3's rows.

## Ordering

1. **The state the branch starts from was recorded after the check was edited.** Folded: it is
   Phase 1's second box.
2. **The runner's baseline run did not say the tree is committed first.** Verified: the runner
   prints whether it is. Folded.
3. **The constants' script was to be shown red before the anchors, on an entry it cannot
   parse.** Verified in the script. Folded: red on a copy of the filled entry with one anchor
   taken out.
4. **Issues are filed before a reader reads the rows.** Folded: an issue a round overturns is
   edited or closed in the same fix and is a unit of the closing list.
5. **The public scan ran before the archive README and the pull request's body exist.** Folded:
   a second scan after the archive, and the body read before it is opened.

## Assumption

1. **"No twin of overlap's row that should change" was half right.** The help says two of the
   three things the article says the estimate takes as given. Verified in both. Folded: the
   notes, Phase 2 and a candidate issue.
2. **With both range files the pool is the widest of the five models**, and restating the
   header "with these measures" would move the rule to fit the files. Reproduced: 0.132, 0.196,
   0.164 and 0.176 for the others. Folded, the files kept: the header keeps its words and gains
   each model's share, no limit is written to fit, a file is kept only if the finished read has
   a number no other pool holds, and the choosing spread's rows alone are named as not taken.
3. **The verdict on a rule written before its results is sound on the record,** with one thing
   to say: if the owner's answer for the pattern's row is not in, that row may differ from this
   file's on the same page. Folded into decision 6.
4. **"No anchor at a line that holds a failure call" was wider than the hazard,** which is the
   check's own call. Folded: a grep for it in the files anchored.

## Scope

1. **Where this read's lessons go.** The reviewer put this to the owner: the plan grew a file
   that is over its line and edited #185. Verified: the backlog has a file over that line gain
   no net length, and the last read kept its lessons in #185 for that reason. Declined as a
   question for the owner, since the record already answers it, and folded as decision 11
   changed: the lessons go into #185's body and the file is not edited. The alternative is
   named there.
2. **The step that makes a site the unit is outside the read, unsaid.** Folded with Gap 1.

## Acceptance

1. **The "nothing moved" diff left out files the suite reads.** Verified: rows of
   `research/references.csv` are anchored in `research/references.md`, which this branch may
   edit, and a test holds them. Folded: the pathspec is wider, and that test is run from the
   source tree after an edit to either file.
2. **Three settings are 1, and a row with any 1 in it holds them.** Verified in the body.
   Folded: each owning row says its setting in a phrase, listed at the end.
3. **Red on a stub proves the reader, not that the finished file needs each file.** Reproduced:
   three values of the smaller file are in no other pool. Folded: the numbers only each file
   holds are listed at the end, and a file with none is taken out.
4. **The false-alarm row's limit of 0 cannot be anchored:** its line is there four times.
   Verified. Folded: the row anchors the other limit and says so.
5. **No known hit was named for the searches.** Folded: four pages of BDA3, each read here.

## Owner forks

None written. The reviewer raised one, Scope 1, which the record settles.

## Files the plan names

data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_mutate.py
data-raw/bayesian_alignment_fixture.R
data-raw/pages_read.R
data-raw/public_scan.py
data-raw/recovery_run.R
data-raw/richness_range.R
data-raw/richness_units.R
data-raw/logs/bayesian_alignment/README.md
research/bayesian_alignment.md
research/bayesian_alignment_overlap.md
research/bayesian_alignment_removal.md
research/bayesian_alignment_multiscale.md
research/recovery.md
research/recovery.csv
research/recovery_flags.csv
research/recovery_range.csv
research/recovery_range_theirs.csv
research/README.md
research/references.md
research/references.csv
research/references_sources.csv
research/records.md
research/lessons.md
research/lessons_results.md
CLAUDE.md
README.md
R/pk_fit_richness.R
R/pk_sim_richness.R
R/recovery-richness.R
R/pk_diag_convergence.R
R/pk_diag_boundary.R
R/pk_diag_gof.R
R/pk_diag_sample.R
R/fit-object.R
R/recovery.R
R/utils.R
vignettes/richness.Rmd
inst/vignette-data/units_richness.rds
tests/testthat/helper-recovery.R
tests/testthat/test-recovery-richness.R
tests/testthat/test-pk_fit_richness.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-references.R
planning/archive/2026-12-issue-56-overlap-against-the-two-books/enumeration/constants_anchored.R
planning/archive/2026-12-issue-56-overlap-against-the-two-books/enumeration/enumeration_write.py
planning/archive/2026-12-issue-56-overlap-against-the-two-books/enumeration/sentences_list.py
