# Task: Consolidate research/recovery.md, one section per model grown to 16,000 words (#65)

**If we do it:** `research/recovery.md` is a document a reader can find a model's verdict in, and
adding a sixth model does not add to one 16,000-word file. **If we never do:** each model keeps
appending a section with its mutation history in prose, and the research check keeps flagging it.

Decide between a file per model, with `research/recovery.md` as the index and the shared bar, and
consolidating in place; either way, cut each section's run-by-run history down to the current
verdict, keeping the runs in their logs and archives. `data-raw/recovery_tables.R` and every
citation by heading move with it, checked by a grep of the repo for each old heading.

**Done when:** no reason, verdict or table a reader is sent to is lost, and each file is under
3,000 words by the research check or its header says why not (`planning/backlog.md`, batch 31).

## Measured at the plan (2026-12-31, `origin/main` `1f97127`)

**The research check** is a script in the conventions repo's shared skills folder that prints one
`RESEARCH <file> words=<n> ... OK` or `FLAG` line a file. It counts the words on every line outside
a fenced block that does not open with `|`, headings and markers included, and flags a file over
3,000, or one whose first date after `**Verified:**` is over 60 days old. It exits 0 when it flags.

- `research/recovery.md`: 24,282 such words, 2,612 lines, about 280 prose blocks (a paragraph or a
  bullet), 35 tables between markers, and 98 `|` lines of tables typed by hand, outside markers.
- Words by part: header 730, shared (decided, how measured, what it does not show) 740, occupancy
  3,830, the penalised fit 2,200, multi-scale 5,380 (1,950 of them the rule's floors and range, and
  shared water), removal 1,870, overlap 2,090, richness 3,010, and the four "Each guard shown red"
  sections 4,460.
- `Rscript data-raw/recovery_tables.R` on a clone rewrites the file byte for byte, in under a second.
- A comment edited in `R/recovery.R` and `R/pk_fit_occupancy.R` leaves the code digest as the bundle
  has it (tried on a copy). `data-raw/recovery_run.R` names `research/recovery.md` in a string it
  prints, which is code and in every model's digest, so that line is not touched.
- No row of `data-raw/recovery_mutate.R` (1,028 rows) quotes the file's name in an edit, and no test
  reads the file.
- `data-raw/bayesian_alignment_check.R` cites lines of `R/` by number, so an edit there keeps the
  number of lines. It passes at `1f97127`, in 15 seconds.
- No open pull request. In flight on other branches: #27, #28, #47, #56 and #177.

## Decided at the gate

No owner was asked. The layout of the notes is mechanism (the planning session, 2026-12-31), and it
is the answer the backlog suggested.

- **A file a model, and `research/recovery.md` stays as the index and the shared bar.** One file cut
  in place could not get near 3,000 words: the parts that hold today are about 15,000.
- **Four parts get a file of their own**, since they would put their model's file over the limit or
  belong to no one model: how the likelihood fits search (the two models' starts and the form they
  share), the penalised fit (it has its own script and three CSVs), the measurements behind
  multi-scale's rule, and the tests no mutation row turns red. The files, with the words each starts
  from; a header adds 100 to 150:

| file | what goes in it (old headings) | words now | expected |
|---|---|---:|---:|
| `research/recovery.md` | "What was decided", "How a model is measured", "What this does not show", the index | 740 | 1,400 |
| `research/recovery_occupancy.md` | "Occupancy" to "Goodness of fit" | 2,920 | 2,700 |
| `research/recovery_search.md` | occupancy's "The default start" and "The search on each design's form", multi-scale's "The two starts" | 1,760 | 1,600 |
| `research/recovery_penalised.md` | "A penalised fit" and its two subsections | 2,200 | 2,300 |
| `research/recovery_multiscale.md` | "Multi-scale occupancy" to "Goodness of fit", and the last two points of "What this does not show for multi-scale occupancy" (a stuck fitted value; a species that arrives or leaves) | 2,210 | 2,200 |
| `research/recovery_multiscale_rule.md` | "The floor on site detection" to "Sites that share water", in that order, and that section's first four points | 2,320 | 2,300 |
| `research/recovery_removal.md` | "Removal", less its guards | 1,870 | 1,900 |
| `research/recovery_overlap.md` | "Activity overlap", less its guards | 2,090 | 2,100 |
| `research/recovery_richness.md` | "Richness and coverage", less its guards | 3,010 | 2,950 |
| `research/recovery_guards.md` | the four "Each guard shown red" sections, as one list | 4,460 | 1,300 |

- **An expected count is a forecast, not a target.** Stop when the cuts named in phases 2 and 3 are
  made. A file still over 3,000 says why in its header.
- **Move first, cut second.** Phase 1 moves every section unchanged, so its commit is proved by a
  script and each later commit shows only what was cut.
- **A reason, a verdict, a condition, a "Not taken" and an owner's decision are never cut to meet a
  count.** What is cut is the story: which run was made when, what an earlier draft said, what the
  code did before an issue changed it, counts of an older table. Where a file cannot reach 3,000
  that way, its header says why.
- **Archives and dated logs are not edited.** They cite the old headings, so the index has a table
  of where each old section went.
- **No NEWS entry, no version bump, no logged run, no whole mutation table.** Only comments change
  under `R/` and `tests/`.
- **The plan review's findings are in `review-plan.md`**, folded in below.

## Phase 1: move every section, unchanged

- [x] `git fetch` and `git merge origin/main`; note the `origin/main` SHA in `findings.md`. It is the
      "old" text every check below reads, not `HEAD`
- [x] Add the four new files the batch does not name (`recovery_search.md`, `recovery_penalised.md`,
      `recovery_multiscale_rule.md`, `recovery_guards.md`) and the eight log READMEs of Phase 4 to batch
      31's **Touches** in `planning/backlog.md`. The file's other mentions are of done batches and dated
      history, and stay
- [x] Move the sections to the files in the table above, each as one block, headings raised so that
      each file has one `#` title ("Removal on simulated surveys") and starts its sections at `##`.
      In `recovery_search.md` the three headings say their model where two could be confused, and in
      `recovery_guards.md` the four sections take their model's name until Phase 2 makes them one.
      The two "What this does not show" lists split by bullet
- [x] A header line for each file: `**Verified:** <date> · **Issues:** ... · **Produced by:** ... ·
      **Log:** ...`, from the old header's parts that are about that file. The date is the day its
      numbers were last produced (2026-12-02 for the five logged runs), never the day its words were
      cut; where a part was produced another day, that part's date follows it. The index carries
      2026-12-02 too
- [x] `data-raw/recovery_tables.R` reads every `research/recovery*.md` that holds a marker, makes
      every table before it writes any file, and stops on a marker that stands in two places. Its
      header says so. Show both of its stops on a marker red by hand on a copy (a marker doubled
      across two files; a missing end marker), and that nothing was written
- [x] Write `planning/active/recovery_check.py`, reading the old file from the noted SHA. For this
      phase it stops unless the body of every old section, its heading line left out, is in exactly one
      new file, and each point of the two "What this does not show" lists likewise; the old file's lines
      above "What was decided" are exempt, by name. For every phase it stops unless each of the 35
      marked tables, markers included, and each table typed by hand is in exactly one new file, once,
      compared as one run of lines: single lines repeat (`|---|---|---|` is in several)
- [x] Run `data-raw/recovery_tables.R`: 35 tables rewritten, no file changed

## Phase 2: the ledger, then the index and the guards

- [x] Write the ledger `planning/active/recovery-ledger.tsv`, one row for each old prose block:
      its heading and first words (not a number, which Phase 5's merge would shift), `kept`,
      `condensed` or `cut`, the new file and heading that carry it, and for `cut` where it stands now
      (`path::text` found in the tree) or what overtook it. `recovery_check.py` defines a block (a
      paragraph or a bullet, outside tables) and prints how many it reads
- [x] `recovery_check.py` gains the ledger's conditions. It stops unless: every old block has a row;
      each target heading exists; each `cut` row's `path::text` is found; every block that matches
      `not taken|owner|decided|gate`, any case, is `kept` or `condensed`, or is `cut` with a reason
      written for it by hand; every `(owner, <date>` in the old text is in some new file; and every new
      heading is some row's target or listed as new. It prints, for the review, every new block by its
      first words that no old block starts, and every number and backticked name of a `condensed` block
      that its target lacks. Write rows section by section, each before its section is cut
- [x] Show `recovery_check.py` red on a copy for each condition (a dropped row, a mistyped heading, a
      typed table's line changed, a marker lost, a table in two files, a `cut` with a text that is not
      there, a "Not taken" cut, an owner's date lost, a heading no row names), then green
- [x] List in `findings.md` each fact something outside these notes sends a reader here for, from the
      search in Phase 4, beside the file that must hold it. Those are kept, whatever Phase 3 says of
      the passage round them
- [x] `research/recovery.md`: "What was decided" and "How a model is measured" say what holds for all
      five models (the first now speaks of occupancy alone); a table of the files, one row a model
      with its verdict in a line, the number of standard and hard designs and its article; a table of
      where each old section went, by its old heading; and one sentence saying that `split`, which
      the logged run's message sends its reader here for, is in `research/recovery_occupancy.md`
- [x] `research/recovery_guards.md`, written from the last whole run
      (`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_table.txt`: 761 of 761 defects
      noticed at `7ff5213`, 566 of 582 tests turned red, 16 under none). It holds:
  - the 16 tests by name, copied from the log, each with its reason, grouped by kind: how a fit
    prints (2), the naming scheme (2), the tagline (1), `goccu()` at 23 samples, skipped (1), the
    same seed gives the same result (7), and the reference record and `.bib` files (3), which read
    no file under `R/` and were each shown red by hand
  - that the whole table has not run since: later rows, and the tests they name, were run by id
    (`data-raw/logs/recovery_run/README.md`), so a test added since is on no whole run's list
  - what no row can reach (the articles' `stopifnot()`s, the scripts' refusals, the workflow's job),
    each shown red by hand, and which archive has each
  - how to read a row that edits a file a bundle's digest reads: by its `red:` lines, which must name
    the test; and that the recovery tests, whose floor is 0.90, do not notice a 90% interval returned
    as a 95% one
  - "A guard is not finished until it has been seen red", with the ways a guard passed wrongly: no
    other note has it. "One design, not two" is in `CLAUDE.md` and is cut
  - why the script refuses a row whose planted file does not parse: it would count as noticed whatever
    the guard does
  - that six of the detection-record rows go red on a message's wording, the input refused either way
  - the time side by side against one after another, which `CLAUDE.md` cites
- [x] Before a run's paragraph is cut, its log is found under `data-raw/logs/recovery_run/` and
      described in that folder's `README.md`; where the README lacks it, its line is added there. Not
      described at the plan: `20261117`, `20261118` (occupancy and multiscale), `20261122_i13`,
      `20261128_i93`, `20261201_i8`, and `20261202_i109`'s rows and table; read the rest against it too

## Phase 3: cut each file to what holds

- [x] Occupancy, about 350 words out:
  - `split` in "Outside it": the comparison of two machines comes down to its verdict and its log.
    Kept: 579 of 2,000 fits differ; every other design is the same on both; the machines differ in OS
    and in CPU, and which matters was not isolated; the difference could be removed only by changing
    how the model is fitted, and rounding would not make them agree; so the run records its machine
    (owner, 2026-11-18), and a rebuild is made on the machine the table names
  - "The boundary": the probes' table and its three warnings stay, and that they were measured before
    #85 and say why the rule was chosen, not what the fit does today. The first rule tried is a
    sentence: what it was and what it missed
  - "The state of a site": the plot planned and not made is a sentence with its reason (it would read
    as miscalibration); the probe behind the interval is a sentence with its two ranges
  - "Goodness of fit": kept are the rates at which the stopping pattern shows with no stopping rule,
    12 of 12 and 40 of 40 rejected, and the 12 stopped surveys with later visits restored
    (`tests/testthat/test-recovery-occupancy-hard.R` and the alignment read cite them). What goes is
    the seeds
- [x] How the fits search, about 250 words out: what the logged run moved at #85 goes, but for
      `split`'s shares; the scan by hand, the earlier draft and #40's first wording go. Kept: the
      counts near theta 1; that before the form both starts stopped short and the Hessian check failed
      in all 120 fits (the alignment read cites it); the kinds of formula searched as written, once for
      both models with what differs; that a fit can stop at an occupancy of 1 with a code of 0; and the
      decision to send nothing about the default start (#17)
- [x] Multi-scale: "Goodness of fit" and "The likelihood" lose who found what and in which round.
      Where a passage points at occupancy's rates ("measured for occupancy, above"), it names
      `recovery_occupancy.md`
- [x] Multi-scale's rule: each floor's reading, its answer and its "Not taken" stay. "A first
      measurement, kept" comes down to two sentences under its bold lead, which
      `data-raw/logs/multiscale_samples/README.md` cites
- [x] Richness, about 200 words out: "What iNEXT's intervals did" and "The range" keep the measured
      shares, the rule, its answer and the floors not taken, and lose the prototype's order of
      events, the count of times the run was made and the rows first written as two (the reason is in
      `R/pk_fit_richness.R`). "Repeat visits" keeps its bold lead, which `research/histories.md` cites
- [x] Removal, overlap and the penalised fit: only "until #N" clauses and runs made twice with one
      result. Kept in removal: the gradient search that ran to p near 0 on 10 of 1,000 surveys, which
      the alignment read cites; and, as #99 left them, the two passages on an interval widened to
      whole fish
- [x] Every "above", "below", "next section" and quoted heading in each new file names something in
      that file, or names the file it moved to. Read each file whole for them: a search for the words
      also finds plain uses ("above the truth")
- [x] `recovery_check.py` green; account in `findings.md` for each number and name it lists
- [x] The research check on the ten files, each at or under 3,000 or its header saying why not; then
      `data-raw/recovery_tables.R` again, no file changed

## Phase 4: point every citation at where it now is

- [ ] Comments that send a reader to `research/recovery.md`, each kept to its number of lines and
      under 120 characters: `R/pk_fit_multiscale.R` 753
      (multi-scale's), `R/pk_fit_occupancy.R` 573 (occupancy's), `R/recovery-multiscale.R` 37 (the
      rule's), `R/recovery.R` 244 and 329 (occupancy's); `data-raw/multiscale_starts.R` 2 (the search's); `data-raw/recovery_mutate.R` 27 (the guards' file); and in
      `tests/testthat/`, `test-pk_fit_overlap.R` 168, `test-recovery-bundle.R` 1, and the heads of
      the eight `test-recovery-<model>*.R` files, with line 172 of `test-recovery-occupancy-hard.R`.
      `data-raw/recovery_run.R` 77 stays as it is
- [ ] The READMEs of the log folders `multiscale_samples`, `multiscale_shared`, `multiscale_starts`,
      `multiscale_time`, `overlap_interval`, `overlap_smoothing`, `recovery_run`, `removal_gof`,
      `richness_range` and `richness_units`: each names the file that states its numbers. The dated
      `.txt` logs stay
- [ ] `research/README.md`: a row for each new file, and each CSV's row naming the file that has its
      table; `research/public.md` lines 17 to 21 and 24, `research/dependencies.md`,
      `research/histories.md`, `research/references.md` (157: the penalised fit's; 161: the search's),
      `research/lessons_results.md`, and the three `research/bayesian_alignment*.md`. In multi-scale's:
      126 the search's; 163, 178 and 186 the rule's
- [ ] `CLAUDE.md`, above the conventions marker: its eight mentions, among them that a model's
      section is now a file of its own and a row of the index, that a test left green has its reason
      in `research/recovery_guards.md`, that the time side by side is cited from there, and that the two starts are in
      `research/recovery_search.md`
- [ ] For each old heading, a search of the repo with line breaks folded, outside `planning/` and the
      `.txt` logs, for the heading in quotes or in one sentence with `recovery` (alone, "Removal" and
      "The range" are ordinary words): every hit names a file that has that heading or bold lead. Then
      the same for `recovery\.md`: every hit left is true of the index
- [ ] `git diff origin/main -- R tests` shows comment lines only, and each file's number of lines is
      unchanged

## Phase 5: take in what landed since, and prove it

- [ ] `git fetch` and `git merge origin/main`. Where `main` changed `research/recovery.md`, put the
      change in the file that now holds the passage, add its ledger row, and move the old SHA
      forward; then search again for citations `main` added (#56 and #177 may cite these notes, #27
      and #28 add rows to the mutation table)
- [ ] `recovery_check.py`, the research check and `data-raw/recovery_tables.R` again
- [ ] `Rscript data-raw/bayesian_alignment_check.R` passes, its log committed
- [ ] The public scan, `python3 data-raw/public_scan.py --only tree`, with the terms and the other
      arguments its header and `CLAUDE.md` ("The repository is written as public") name

## Validation

- [ ] `test-recovery-bundle.R` (the digests), `test-references.R` and `test-names.R` pass with
      `NOT_CRAN=true`, skips read; then the whole suite once with `TESTTHAT_CPUS=4`
- [ ] `/code-check branch` clean. One reader takes the old text against the new, block by block, for
      a condition, a referent or an order lost: at #132 that is what a check of names and numbers
      passed and readers found
- [ ] PWF checkboxes match landed work
- [ ] `Bump: none` in the pull request's body
- [ ] `/planning-archive` on completion
