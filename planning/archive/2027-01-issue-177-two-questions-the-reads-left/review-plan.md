# Plan review for #177, backlog move 25: two questions the reads against the books left

Blockers raised: 0
Owner forks: 0

Made on 2026-12-31 by a reader that could not write, given the plan, the three issues, the
backlog's batch 30 and the files the plan names. Fifteen findings: fourteen folded into
`task_plan.md` after each was reproduced, one declined. The three questions under
`## Open decisions` were in the plan before the review and are the issues' own; the review
raised no new one.

## Findings

### Ordering

1. **The branch review, the suite and the lint came after the logs were committed "last".** A
   fix after them changes a file whose md5 a log names (`research/lessons.md`, the lesson on a
   log that names a file's md5). Reproduced: the plan's Validation held all three, after Part D.
   **Folded:** Part D now runs the branch review, the suite, the lint and `check_pkgdown()`
   between the merge and the check's final run.
2. **Rows were renumbered before Part D's merge, and nothing read the references rows' line
   numbers again after it; no checkbox made the last merge or opened the pull request.**
   Reproduced. **Folded:** Part A merges, Part D's first checkbox repeats the renumbering and
   the read after a merge that touched those files, and Part D's last checkbox is the fetch,
   the merge and the pull request, with which issues it closes.
3. **The baseline run "for every model" writes the branch's log of the day before any edit, and
   the planted defects could not run from the tree as committed with the check's log
   untracked.** Reproduced: a run of every model on a branch named for an issue writes a log
   (`data-raw/bayesian_alignment_check.R`, its last block), and the planted-defects log of
   2026-11-28 opens "the working tree is NOT as committed" for that reason, where the one of
   2026-11-27 opens clean. **Folded:** the baseline runs one model at a time; the check's log is
   committed before the planted defects run, whose output (it prints, and writes no file) is
   written outside the tree and then copied in.

### Gap

4. **Open decisions 2 and 3 were written for the builder, and their recommendation is the
   planner's own, where #83 recommends neither.** Reproduced: #83 says the verdict "is the
   read's to reach with the page open, and whether it changes is the owner's". **Folded:** each
   question now says the recommendation is the planning session's and carries #83's two caveats
   (the pages about falsification fit no model; p. 521 does not use the words false positive);
   each option says what the published read then claims, that no issue is filed and no fit
   changes, and that a later read can change it. The recommendations stay, each with its
   reason and its weak point, since the shape a decision is written in needs one.
5. **Decision 1's default closed #81 and recorded "one statistic" with no answer from the
   owner.** #81 says the choice is the owner's and recommends neither. **Folded:** unanswered,
   the help sentence lands, the read keeps pointing at #81 as open, and #81 leaves the move and
   stays open. Option (b) now says what a user would later get: a second goodness-of-fit row.
6. **"Read at the line the row cites and run" did not say what is run,** and
   `data-raw/recovery_run.R` writes the recovery CSVs and the bundle when its designs pass.
   Reproduced: `recovery_refused()` is in `R/recovery.R` and is what the script's stop reads.
   **Folded:** the checkbox calls `recovery_refused()` on three made-up summaries and says the
   script is not run.
7. **`progress.md` points at a block under `### Resume` that the file does not have.**
   **Declined:** the park's next step appends that block before the baseline is committed; the
   review read the files before it.
8. **The bookkeeping of answer (b) to decision 1 left out two cells of the backlog:** "(2
   issues)" in move 25's row of the moves table and the count in row 30 of the order table.
   Reproduced at both lines. **Folded** into the drop's checkbox.

### Assumption

9. **Move 26 was described as touching only `research/recovery.md`.** Reproduced: its parked
   plan edits a line of `R/pk_fit_multiscale.R`, the three alignment files and two sentences of
   `research/references.md`, and commits an alignment log. **Folded:** "Decided at the gate" and
   Part D's merge name move 26 beside move 28.
10. **"Two of the nine" in `research/references.md` was treated as a count that moves with a
    verdict.** Reproduced: it counts rows with no source in the store. **Folded:** the checkbox
    says which sentence moves and which two do not.
11. **Answer (b) keeps #81 as the split issue, where the umbrella says a split files an issue of
    its own.** **Folded:** "Decided at the gate" says it is intended and why.

### Scope

12. **Citing p. 555 on removal's `standard_rule` row was decided as a mechanism.** #83 names
    the pattern's file and multi-scale's; removal's is outside the batch's Touches line, over
    the length line already, and edited by move 26. **Folded** by taking it back out: the plan
    now keeps to the two files #83 names and says in the pull request's body that removal's row
    was left. No scope was added or cut against the issue, so nothing went to
    `## Open decisions`.

### Acceptance

13. **`test-references.R` cannot fail on a wrong line number in a row's prose.** Its header
    says so. **Folded:** the lines each row names are printed and recorded, again after the
    last merge.
14. **The closing search missed lower-case counts and `research/README.md`, and the word counts
    were held to no line.** Reproduced: "none of those nine differences" and "the question it
    files" were found by none of its terms; words outside tables are 4,838, 2,759 and 3,221.
    **Folded:** the search ignores case and reads the README, and multi-scale's file is held
    under 3,000.
15. **"Adds no lint" had no baseline.** **Folded:** Part A lints the two files before any edit.

## What the review checked and found as the plan says

Every ask of #81, #83, #177 and batch 30 has a checkbox. The cited lines (four rows of the
pattern file on `R/pk_diag_gof.R`; twenty-four of multi-scale's on `R/pk_fit_multiscale.R`, one
above the new sentence; none of removal's). The digest parses and deparses, and the check's word
counts drop comment lines, so a help line moves neither. The pins (quotes 25, 4, 4; pages 124,
57, 71) and the rows outside the books (six, two, two). Where the tree names #81 and #83. The
measured rates and the article's sentence. No private name, host or home path in
`planning/active/`.

## What it did not check

The books' pages; the check, the tests and the planted defects (none run by it); #81's algebra;
move 28's plan, whose branch had no commit.

## Files the plan names

```
R/pk_diag_gof.R
R/pk_fit_multiscale.R
R/pk_sim_multiscale.R
R/pk_sim_occupancy.R
R/recovery-multiscale.R
R/recovery-occupancy.R
R/recovery.R
man/pk_diag_gof.Rd
man/pk_fit_multiscale.Rd
NEWS.md
planning/backlog.md
research/README.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/bayesian_alignment_removal.md
research/lessons.md
research/recovery_gof.csv
research/references.csv
research/references.md
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_mutate.py
data-raw/public_scan.py
data-raw/recovery_run.R
data-raw/references_check.R
data-raw/logs/bayesian_alignment
tests/testthat/test-references.R
vignettes/multiscale.Rmd
```
