# Code-check round 2, the code (#69)

Reviewer of `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`,
`data-raw/bayesian_alignment_mutate.py`, `data-raw/bayesian_alignment_fixture.R` and
`data-raw/logs/bayesian_alignment/README.md`, at `b2e83dc`. Round 1 was not seen before this
round's own reading; its two files were read afterwards, for the "read and found sound" list.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and 2
  of the 24 below them: "An assertion that matches an interpolated value cannot see the claim
  around it", "Documentation Staleness". 22 not read.
- `code-check-r.md`: 7 of 132 headings: "A `data-raw/` script must load the source tree, not
  the installed package", "`source()`ing a config into the render environment leaks it into
  the next render", "`paste()` with a zero-length argument returns length ONE, not zero",
  "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising", "Rscript reads a
  script as it runs", "`$` on a list partial-matches", "`[[` on a named ATOMIC vector with an
  absent key is an error". 125 not read.
- `code-check-shell.md`: 1 of 75: "`git worktree prune` deregisters every missing worktree in
  the repo". 74 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).

## What was run

Two clones under the scratchpad: `r2code/peek` (kept as committed, for the runner) and a clone
of it, `r2code/b/peek`, for planted defects. Both are at `b2e83dc` with a clean `git status`
now; the repo's checkout was not touched.

- The check as committed: `PASS`, exit 0; occupancy 25 quotes, 119 citations, 53 rows, 24
  settings; multi-scale 4, 57, 37, 29.
- The planted-defects runner as committed, 16:44:00 to 16:47:17 UTC, tree "as committed":
  **115 defects, 115 as expected; 67 failures the check can report (63 `bad()` calls and 4
  reasons), 65 seen red, 2 excused.** These are the numbers `planning/active/findings.md:508`
  states before the run.
- Each of round 1's two guards, planted and then deleted (below, "Round 1's two fixes").
- Three of round 1's "read and found sound" claims, each by a plant (below).
- A parse of the body and the driver for names one assigns and the other reads.

## Findings

No bug. Five things, all `fragile`, the first a limit of a round-1 fix and the rest sentences.

- **[severity: fragile]** `data-raw/bayesian_alignment_check-model.R:402`, with
  `data-raw/bayesian_alignment_check.R:194` and `:293` — INSIDE round 1's fix. The new count
  is skipped for every tripwire the model's entry carries by name
  (`setdiff(names(pattern_mentions), names(mentions))`), whatever words the model's copy
  holds. The words of `likelihood_no_prior` and `aic` are written twice, once an entry, and
  nothing holds the two copies equal. So the hole round 1 found for `gof_chat` is still there
  for a carried key whose pattern copy is widened alone. Planted: `|ridge` added to the words
  in occupancy's entry only, and `fit_ridge_ms <- function(x, ridge) x - ridge` appended to
  `R/pk_fit_multiscale.R`; the full run printed both blocks and `PASS`, exit 0. Control, the
  same line in `R/pk_fit_occupancy.R`: `FAIL choice likelihood_no_prior: 1 lines of the
  models' code match /penal|prior|occuPEN|ridge/`, exit 1. (The same with multi-scale's copy
  narrowed to `penal|occuPEN` and a `prior` line in its fit: `PASS`.) It takes an edit to one
  entry that is not made in the other; the header's sentence (check L58-59, "that a model
  beside it does not carry") is true as written.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/bayesian_alignment_check-model.R:389` — INSIDE round 1's
  fix, the part of its first finding left as it was. Round 1 named four places that say "the
  models'" of a count now taken over one model's files: the header, the entry's comment, the
  body's comment and "the failure's own words". `b2e83dc` reworded three; the failure still
  prints "lines of the models' code match". Seen in a multi-scale block:
  `FAIL choice likelihood_no_prior: 1 lines of the models' code match /penal|prior|occuPEN/,
  where its row was written against 0: R/pk_fit_multiscale.R: ...`. The new failure sixteen
  lines down says "this model's own files". Five expectations of the runner hold the old
  words (`bayesian_alignment_mutate.py:297, 426, 428, 430, 462`), so a rewording changes six
  strings together.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/bayesian_alignment_check-model.R:4-9` — INSIDE round 1's
  fix. The rewritten header names what the driver hands the body, then "It also reads
  `reviews` ... and `pattern_model`", then `say()`, `bad()`, the books and the page reader.
  By round 1's own test ("which the body cannot run without") the list is still four names
  short: the body reads the driver's `near` (L49, L51), `frag_min` (L81, L94), `verdicts`
  (L302) and `needs_page` (L306), and the header names none of them. Derived, not read off:
  every name the body uses that the driver assigns at top level is `bad`, `book_names`,
  `books`, `choices`, `every`, `frag_min`, `md_path`, `mentions`, `models`, `n_pages`,
  `n_quotes`, `near`, `needs_page`, `numbers_other`, `owners`, `pattern`, `pattern_model`,
  `reviews`, `say`, `tiny_fit`, `verdicts` (and the loop variables `m`, `v`, and `file`, which
  in the body is a function's argument).
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `data-raw/bayesian_alignment_mutate.py`, two sentences about the
  second model's cases that are not true of what those runs read:
  - `:335-336`, outside round 1's fix — "The fixture is the pattern's and is not read here,
    but for the pattern's rows, which a model's run reads from the pattern's own file". The
    fixture is not read at all in these ten runs: `MD=` is multi-scale's own file
    (check L390), and the pattern's rows come from the pattern entry's `file`,
    `research/bayesian_alignment.md` in the tree the case runs in (body L318). As written it
    reads as if a defect in the fixture's rows would reach a second-model case; it would not.
  - `:29-30` and `run()`'s docstring `:114`, INSIDE the sentence round 1 rewrote — "(and its
    `n_pages` to the count each case's file makes)" and "`pages` is the count of page
    citations the case's file makes". In the ten runs of the second model the pattern's
    `n_pages` is pinned to 4, the fixture's count, where the case's file makes 57; nothing
    reads the pin there, so no case is affected.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `data-raw/bayesian_alignment_check.R:81` — outside round 1's fix
  (the sentence is `main`'s). "data-raw/bayesian_alignment_mutate.py plants a defect for each
  failure this script reports." The runner plants one for 65 of 67 and says so itself: two
  are in its `UNREACHED` (`bayesian_alignment_mutate.py:57-60`: a number that could not be
  read; no running head giving a chapter) and its last lines print them as "cannot be
  planted". The README (L20-21) has it right: "lists any that no case produced with the
  reason".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Round 1's two fixes, as the brief asked

**The pattern's tripwires over a model's own files** (`check-model.R:399-410`).

- It fires for the reason it plants. `inflate_ms <- function(se, c_hat) se * sqrt(c_hat)`
  appended to `R/pk_fit_multiscale.R`: `multiscale` alone with `MD=` gave one failure,
  `FAIL the pattern's choice gof_chat: 1 lines of this model's own files match /c.?hat/, and
  its row was written against none of them: R/pk_fit_multiscale.R: inflate_ms ...`, exit 1;
  the full run gave the same one failure, in the multi-scale block. The runner's own case
  (in its worktree) printed the same line.
- The case notices the guard's removal. With L399-410 deleted and the same line planted:
  `PASS`, exit 0, so the runner's case would read NOT AS EXPECTED.
- "Own" is the model's files under `R/` less the files `recovery_sources` lists for the
  pattern: for multi-scale, `R/pk_sim_multiscale.R`, `R/pk_fit_multiscale.R` and
  `R/recovery-multiscale.R`. A file the two share is counted in the pattern's block only, so
  a run of `multiscale` alone does not see a new line there; the full run does.
- A key carried under other words: the first finding.
- The package will not load (`broken <- function( {` appended to `R/utils.R`, both models):
  the guard is skipped, each block says "the package could not be loaded", 58 failures, no R
  error.
- The package lists no files for the pattern (`occupancy = c(` renamed in
  `recovery_sources`, `multiscale` alone): `own_files` becomes every file of the model's, and
  the run fails on the shared file's line, `... 1 lines of this model's own files match
  /c.?hat/ ... R/pk_diag_gof.R: ...`, exit 1. It fails the right way; the words name a file
  that is not the model's alone, and in a one-model run nothing says the pattern is unlisted
  (the full run's occupancy block does). Not reported as a finding: the state also fails the
  package's own bundle test.

**An entry of `reviews` that `models` does not name** (`check.R:380-383`).

- Order in the driver: an argument that is no model stops (L332), `MD=` without one model
  stops (L335-337), no pdftotext stops (L342); then the head lines, the page reader, the two
  failures for `models` and `reviews` (L379-383), then the models. So it is reported in every
  run that starts, with `MD=` or without, whichever model is named.
- Planted `models <- "occupancy"`: `occupancy` with `MD=` gave one failure, `` FAIL the entry
  multiscale of `reviews` is not in `models`, so no run reads it ``, exit 1; the full run
  the same; the argument `multiscale` stopped with "is not a model in `models`". With
  L381-383 deleted: `PASS`, exit 0, so the runner's case would read NOT AS EXPECTED.
- Round 1's own plant (a third entry, `reviews$removal`, file absent, `models` as it is): one
  failure naming `removal`, exit 1.
- It cannot make another case pass for the wrong reason. Only two cases change `models`; an
  `expect=` case needs every FAIL line to hold its own text, so a stray line from this guard
  turns it red, and the fixture's clean run with it.

## Round 1's "read and found sound", spot-checked

- "The pinned counts are compared for every model and every stand-in": a copy of the
  pattern's file under another name as `MD=`, the entry's `n_quotes` set to 26: `FAIL 25
  quotes checked where 26 are expected`.
- "The `pattern` list is held all three ways": `"no_pooling"` taken out of multi-scale's
  list: `` FAIL the choice no_pooling has the name of a choice of the pattern's, and
  `pattern` does not list it ``; with that guard's loop deleted (body L326-328): `PASS`.
- "A `pattern:` owner is looked up in the pattern file's rows and its text": `check:
  sites_resampled` handed to `pattern:sample_checks`, a name both files have and only
  multi-scale's row holds: `FAIL ... the pattern's row sample_checks does not hold it`. (The
  runner's own case for this uses `pattern:aic`, a row of both files that holds 0.02 in
  neither, so that case alone could not tell which file was read; the second model's clean
  run does, as round 1 said.)
- "The body ... sets none [of the names] the driver reads": by parse, the body assigns 122
  names at top level; the only ones the driver also names are `m` and `v`, loop variables it
  sets before each use, and `x` and `ns`, which in the driver are local to a function.
- The `stop()` counts (four in the driver, three in `data-raw/pages_read.R`) and both
  `mentions` comments (aic on four lines of occupancy's files; on two of multi-scale's fit and
  two of `R/fit-object.R`; c-hat on one line) are the files'.

## Read and not reported

- The entry's comment for `numbers_other` (check L235-237, rewritten at round 1): 0.808 and
  +0.035 are in no row of the pool (multi-scale's and occupancy's), both are in the samples
  bundle (0.808; 0.0354), and `research/recovery.md:1070-1073` gives both. "In no recovery
  CSV" is the check's own phrase for the pool: +0.035 is a cell of `recovery.csv`, in a
  removal row's `mcse`.
- README L53-58: `git log` has the check's log 4 times and the planted defects' 3 times that
  day, so "more than once" holds. `git log --follow` on the planted-defects log lists 16
  commits, 13 of them earlier days' logs git reads it as renamed from. "And through that
  branch's review" is true once the last logs are written; neither has been yet, as the
  brief says.
- `data-raw/bayesian_alignment_fixture.R`: reads the pattern's `choices` between the entry's
  markers and stops unless each bound is found once; two quotes and four citations, the
  counts the runner pins.
- `data-raw/references_check.R:128-130` still finds one line giving BDA3 its file and offset.

