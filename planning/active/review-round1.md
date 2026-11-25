# Code-check round 1, the code (#69)

Reviewer of `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`,
`data-raw/bayesian_alignment_mutate.py`, `data-raw/bayesian_alignment_fixture.R`, and the two logs
and the README under `data-raw/logs/bayesian_alignment/`, at `499c2dc`. The two research files
were read only for what the code says of them.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and 3
  of the 24 below them: "Documentation Staleness", "An assertion that matches an interpolated
  value cannot see the claim around it", "Do not edit files a long test run is reading". 21 not
  read.
- `code-check-r.md`: 10 of 132 headings: "`source()`ing a config into the render environment
  leaks it into the next render", "A `data-raw/` script must load the source tree, not the
  installed package", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising",
  "Rscript reads a script as it runs", "`$` on a list partial-matches", "`paste()` with a
  zero-length argument returns length ONE", "`[[` on a named ATOMIC vector with an absent key is
  an error", "`match()` treats NA as a matchable VALUE", "`strsplit()` drops a trailing empty
  field", "`on.exit()` at a script's top level never fires". 122 not read.
- `code-check-shell.md`: 2 of 75 headings: "`git worktree prune` deregisters every missing
  worktree in the repo", "A verification command can be shadowed by a shell function or alias".
  73 not read.
- `code-check-spatial.md`: none of 98 (the diff uses nothing spatial).

## What was run

All in clones under the scratchpad (`r1code/peek`, and a second clone of it, `r1code/peek_plant`,
for planted defects); the repo's checkout was not touched.

- The check as committed, at `499c2dc`: PASS, exit 0, 10 seconds; occupancy 25 quotes, 119
  citations, 53 rows, 24 settings; multi-scale 4, 57, 37, 29.
- The planted-defects runner as committed, at `499c2dc`: 113 of 113, 65 failures the check can
  report (61 `bad()` calls and 4 reasons), 63 seen red, 2 excused; 16:23:01 to 16:26:15 UTC.
  Under its two head lines it is equal to the committed log by `/usr/bin/diff`.
- The runner's parse of `bad(` replayed apart from it: 62 matches in the two files (2 in the
  script, 60 in the body), one of them the body's header comment with no text, so 61 calls.
- The driver's refusals and its log rule: `MD=` with no model and with two (both stop, exit 1);
  an argument that is no model (stops); `multiscale` alone (PASS, "no log written", `git
  status` clean); both models with the arguments reversed (run in `models`' order, log written).
- The line that clears the model before's settings, replayed in a three-entry script: a
  setting only the second entry has (`pattern`) is gone for the third.
- Planted, each watched red: the pattern file's `bar` row saying 0.03 (multi-scale alone: "the
  pattern's row bar does not hold it"; both models: one failure in each block); a stand-in for
  the second model's file with a row removed, a number only other models' CSV rows hold (0.550)
  and a page citation added: three failures, each its own ("56 page citations read where 57",
  "the number 0.550 is in no recovery CSV", "no row for log_scale").
- The numbers of both files against each model's CSV rows: one number of the multi-scale file
  (0.049) is in occupancy's rows only, and its sentence says it is occupancy's
  (`recovery_starts.csv`, `long_weak`). All 8 of occupancy's `numbers_other` are still in its
  file.

## Findings

- **[severity: fragile]** `data-raw/bayesian_alignment_check-model.R:371-389`, with
  `data-raw/bayesian_alignment_check.R:190-194` and `:288-291` — the tripwire on the pattern's
  row `gof_chat` ("c-hat ... is printed in the note and used for nothing") now reaches only the
  first model's files. `mentions` is counted over `r_files`, the files of the one model the body
  is run for. `gof_chat` is in occupancy's `mentions` only, and multi-scale's entry cannot carry
  it: a key of `mentions` must be one of the model's own `choices` (body L388), and the
  multi-scale file has no such row because the pattern's row is meant to hold it for every
  model (`planning/active/findings.md`, Phase 3: "The pattern file's rows hold those"). So a use
  of c-hat in a file that is
  multi-scale's alone is counted by neither model. Planted in the second clone:
  `inflate_ms <- function(se, c_hat) se * sqrt(c_hat)` appended to `R/pk_fit_multiscale.R`,
  then `Rscript data-raw/bayesian_alignment_check.R`: both blocks ran, `PASS`, exit 0. The
  control, the same line appended to `R/pk_fit_occupancy.R`: `FAIL choice gof_chat: 2 lines of
  the models' code match /c.?hat/, where its row was written against 1`, exit 1. Before the
  split a model added to `models` put its files into the one count; the header (check L54-56),
  the entry's comment (L186), the body's comment (L372) and the failure's own words still say
  "the models' source files", which is no longer what is counted. And `task_plan.md:186` is
  ticked for multi-scale's entry carrying "`/c.?hat/` 1" (`findings.md:61` gives the same
  count); the entry has `likelihood_no_prior` and `aic` only.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/bayesian_alignment_check.R:375-376` (and `:328`) — `models`
  and `reviews` are held one way. A model in `models` with no entry fails; an entry of
  `reviews` whose name is not in `models` is never read, cannot be named as an argument, and
  nothing says so. Planted in the second clone: a third entry, `reviews$removal`, with a file
  that does not exist and `n_quotes <- 99L`, and `models` left as it is. The full run printed
  both blocks and `PASS`, exit 0, and wrote the day's log; `Rscript ... removal` stopped with
  "`removal` is not a model in `models`". CLAUDE.md's paragraph gives adding a model as two
  edits ("an entry of the check's `reviews` and its name in `models`"), and the one that can be
  forgotten is the one whose absence passes.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]**
  `data-raw/logs/bayesian_alignment/20261125_i69_bayesian_alignment_check.txt:2,39-43` — the
  committed check log is not of HEAD's multi-scale file. It was run at `7db90b1` and names
  `research/bayesian_alignment_multiscale.md` at md5 `2e15706a…` with its quotes on lines 65,
  85, 91 and 128. `499c2dc`, the branch's last commit, edited that file's header after both
  logs were committed; HEAD's file is md5 `c3705913…` and its quotes are on lines 66, 86, 92 and
  129 (my run at `499c2dc`, PASS; those five lines and the two head lines are the whole
  `/usr/bin/diff` against the committed log). `planning/active/findings.md:419-420` says "The
  logs committed are of the final files", which stopped being so with that commit, and line 294
  of the same file records the header edit. The planted-defects log names HEAD `6980a66` and ran
  its nine second-model cases on the file before the edit; run again at `499c2dc` it is equal
  under its head. Nothing fails at HEAD; what is missing is a committed log that holds the file
  as merged.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "A shared working tree, and what generators leave in it"

- **[severity: fragile]** `data-raw/logs/bayesian_alignment/README.md:53-57` — "were each
  written three times that day, and `git log` has each" is true of the planted-defects log
  (`ffc6a03`, `012ae63`, `7334b8d`) and not of the check log, which `git log` has four times:
  `0cf3898` (the consolidated file), `e6b02c7` (the split, occupancy), `ace206d` (both models,
  at `8092410`) and `6980a66` (both models again, at `7db90b1`). The three occasions the
  sentence lists leave out the fourth; a log written for the finding above would make it five.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** three comments that are not true of the code as it stands:
  - `data-raw/bayesian_alignment_mutate.py:79` — "named as the real file, so the quote count is
    held". The test of the file's name went with the split (body L99 and L190 hold both counts
    for any file), so the name does nothing now.
  - `data-raw/bayesian_alignment_mutate.py:29-31` — "Every run ... names the one model the
    fixture stands in for (`MODEL`), and passes the fixture as `MD=`". Nine runs name
    `multiscale` and pass the repo's own `research/bayesian_alignment_multiscale.md` (the clean
    run of the second model and the eight `theirs()` cases), and one passes a path that is not
    there. `run()`'s own docstring (L112-114) says so; the module's does not, and it is the one
    that tells a reader which files a run reads.
  - `data-raw/bayesian_alignment_check-model.R:4-7` — the list of what the script puts where
    the body reads it leaves out `pattern` (a setting of a model's entry, read at L321), and
    `pattern_model` and `reviews` (L251, L314-315), which the body cannot run without.
  - **Rule:** code-check.md "Documentation Staleness"

## Read and found sound

So the next round need not repeat it: the body reads no variable before it sets it apart from
the ones the driver hands it, and sets none the driver reads (`models`, `log`, `fail`, `this`,
`entry`, `models_all`, `run_models`, `md_env`); the pinned counts are compared for every model
and every stand-in; the log is written only for a run of every model without `MD=`; a
`pattern:` owner is looked up in the pattern file's rows and its text (the clean second-model
run would fail otherwise, since none of the eight rows so named is a row of multi-scale's
file); the `pattern` list is held all three ways and each of its three planted cases gives only
the failure it plants; every `setting()` and `pin()` asserts one match inside one entry;
`data-raw/references_check.R`'s read of the `books` line for BDA3 still matches one line; the
`stop()` counts in the runner's docstring (four and three) are the files'; multi-scale's
`mentions` comment (aic on two lines of the fit and two of `R/fit-object.R`) is the count.
