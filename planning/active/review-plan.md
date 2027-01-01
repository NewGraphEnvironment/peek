# Plan review for #198, before the park

Blockers raised: 1
Owner forks: 0

One `Plan` reader read `task_plan.md` and `findings.md` against #198, its members #182, #183 and
#186, batch 39 of the backlog, the check's two files, its planted-defects runner and fixture, the
five research files and the last read's archive, on 2027-01-01 (15 minutes). It parsed every file
under `R/`, ran the check on one model and read both open pull requests' diffs. It did not run
the runner or the check with no argument, and read no page for its meaning. Its counts of the
constants, the word counts and the pages with the word bootstrap agree with the plan's.

The two entries under "Open decisions" are the backlog's gate for this move and were in the plan
before the review; no finding added one. Each finding below was reproduced before it was folded.

## Blocker

- **B1. The rule that tells a line that only opens from a line that holds a value was not
  written.** The plan's own description ("holds a name and no number") gives 8 lines, not its 9,
  and a rule on a closing bracket lets a function wrapped round the values pass. **Folded:**
  reproduced with a token rule (`enumeration/constants_count.R`, which gives every count of the
  table); the rule is a box of Phase 1 and a planted case of Phase 4.

## Gap

- **G1. The walk had no behaviour with no file to read, and a file that will not parse cannot
  be planted** (it does not load, and the walk then has no file). **Folded:** one failure for
  reading no file, none for a parse; the walk works out its own files; an item is checked by
  parsing the file it names.
- **G2. `x$y <- 1` at top level does not load.** **Folded:** the element set again is planted on
  an object the same file sets.
- **G3. Three existing cases plant a top-level constant and would fail for a second reason.**
  Read at the runner's lines 442 to 452 and 491 to 497. **Folded:** named in Phase 4 with the two
  cases that have no file for the walk; a name set twice is two constants (decision 4).
- **G4. Mechanics:** `keep.source = TRUE`; optional elements read with `exists()`; the new
  elements outside the nolint markers the fixture reads by; a failure's words as literals in its
  `bad()` call; one item of `constants` to one line. **Folded** into Phase 1 and decision 5.
- **G5. A value line cannot be changed in a scratch copy of one file:** the check reads `R/` at
  the package root. **Folded:** Phase 2's by-hand red is made in a clone or a detached worktree.
- **G6. Copies of the counts of rows** in each file's own prose (multi-scale's and removal's near
  line 32; the pattern's "Sixty choices"; overlap's and richness's "Of the pattern's 60 rows").
  **Folded** into Phase 2.
- **G7. The runner writes no log, and a redirect into the tree makes it say the tree is not as
  committed.** **Folded:** output written outside the tree and copied in, the log's name given;
  the baseline is run from a tree as committed.
- **G8. No step opened the pull request.** **Folded:** Phase 6's last box.
- **G9. #183 lists pages beyond BDA3's range that no step read, and the limit had no test.**
  **Folded:** each page #183 lists is read; the limit states only what was found on pages read.
- **G10. Eight copies of the bootstrap sentence, two named;** the overlap file's lines 118 and 244
  disagree today. **Folded:** listed by line in Phase 3, with the part heading's list of chapters.
- **G11. The counting script "made to take a model" was not in the plan's folder, and the word
  count was named by a check this repository does not hold.** **Folded:** the script is
  `enumeration/constants_count.R`; the count is defined in the plan and reproduced in
  `findings.md`.
- **G12. Open decision 2 was written for the builder, and its "a renamed constant passes unseen"
  is true of three constants only; decision 1 did not say what is passed by name or what a later
  design owes.** **Folded:** both reworded for the owner, each saying how it is undone.
- **G13. Three more places state what the check asks** (the header's paragraph on guards and
  their counts, what it cannot see, the body's header). **Folded** into Phase 5. No test reads
  the alignment files.

## Ordering

- **O1. Phase 2 read move 25's answer only if it had merged.** The answer is on its pull request
  already. **Folded:** read either way; the new multi-scale row does not say again what
  `standard_rule` says.
- **O2. The merge handling missed the overlap file's word count after a merge, three files all
  branches edit, and the counts Phase 5 writes.** **Folded** into Phase 3 and Phase 6.

## Assumption

- **A1. `interval_cols` was excused as column names; a fit reads it.** Reproduced
  (`R/utils.R` line 25). **Folded:** an anchor on the pattern's row `interval_missing`.
- **A2. `research/lessons.md` cannot be under its line.** **Folded:** decision 10 names #185.
- **A3. No row of the pattern's on `R/recovery-occupancy.R` is about the simulator, and the
  reason for excusing `recovery_sources` should name what holds it.** **Folded** into decision 6;
  the reason is checked before it is written.

## Scope

- **S1. BDA3's section 21.5, a density estimated by a Gaussian process, is pp. 513 to 515.**
  Running heads checked. **Folded:** decision 11, the chapter read to p. 516.
- **S2. "Owed at the end" let a changed sentence merge beside an unchanged verdict.** **Folded:**
  decision 8 has the pull request say the merge waits on the answer; the owed item is gone.

## Acceptance

- **Ac1. "Seen red or listed with the reason" was weaker than the issue's "seen red".**
  **Folded:** with G1, every failure of the walk can be planted, and Validation says so.
- **Ac2. Lines that only open are passed by rule and were named nowhere.** **Folded:** the log
  gives their count with the rule.

## Text that must not be in a public tree

None found by the reader in the planning files.

## Files the plan names

```
CLAUDE.md
R/fit-object.R
R/pk_diag_sample.R
R/recovery-multiscale.R
R/recovery-occupancy.R
R/recovery-removal.R
R/recovery-richness.R
R/recovery.R
R/utils.R
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_fixture.R
data-raw/bayesian_alignment_mutate.py
data-raw/logs/bayesian_alignment/README.md
data-raw/public_scan.py
planning/backlog.md
research/README.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/bayesian_alignment_overlap.md
research/bayesian_alignment_removal.md
research/bayesian_alignment_richness.md
research/lessons.md
research/references.csv
research/references.md
tests/testthat/test-references.R
```
