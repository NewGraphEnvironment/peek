# Findings — Consolidate research/lessons.md before it grows past what a branch reads at its start (#132)

## Issue context

**If we do it:** a branch's start reads the lessons for the topics its work touches in minutes,
each lesson once, in the words that hold now. **If we never do:** the file grows by every
branch's lessons (6,529 words on 2026-12-15, flagged by the research check's word count), the
same lesson stands in several entries' words, and a start that should read three topics reads
the whole file.

`research/lessons.md` holds what each branch learned, by topic, each lesson with the issue and
date it came from (`CLAUDE.md`, "What each branch learned"). Merge lessons that say one thing,
cut what a later lesson superseded, keep each one's issue and date, and keep the topics
`CLAUDE.md` names.

On 2026-12-24 the file stands at 7,753 words. The research check also flags `research/records.md`, at 3,259 words against its limit of 3,000: cut or split it in the same pass.

Move 21 of `planning/backlog.md`: read batch 26 there before planning. Moves 18 and 19 (#162, #161) add to the same files, so whichever merges second brings `main` in. On 2026-12-27 the files stand at 8,580 and 3,382 words.


## Plan-time exploration (2026-12-29)

- The only test that reads either file is `tests/testthat/test-pk_records_check.R`, "the columns in
  research/records.md are the ones the check reads": it needs "## The columns" and
  "## How each source fills them" once each, with the table between. One mutation row
  (`rec-meaning`) changes a meaning in the code to show it.
- `research/references.csv` holds no row on either file, and no alignment file cites a line of
  `CLAUDE.md`, so editing that file strands no citation.
- Outside `planning/`, `records.md` is named by `CLAUDE.md` (twice), `R/records-columns.R`,
  `research/README.md`, `research/boundary.md` and `data-raw/logs/history_units_measure/README.md`;
  only the last names sections that move. `lessons.md` is named by `CLAUDE.md` and
  `research/README.md`.
- All 140 lessons end in one `(#N, date)` tag, so a script can hold tags to their new homes.
- Why one file may not hold them: the plan review rewrote two topics, every story cut. "Git, shell
  and the machines" went from 566 to 330 words and "Readers" from 839 to 422, so one file would be
  about 4,700 words against 3,000. `review-plan.md` has each finding and its verdict.

## At the resume (2026-12-29 Vancouver)

- **The "old" text every check reads is `origin/main` `7da2e43a1fb4ef85189885beeaabbf82e1bd930b`**
  (merged into the branch as `c9d6a0e`). Since the park: #172 (#161) merged, adding three lessons
  to "Readers" and "Several taxa as one species" to `records.md`; `CLAUDE.md` changed only its
  records family and history steps lines. The plan stands.
- "The cameras' clock" points at "the example's log of the next section": the log is
  `history_units_measure`'s `*_example.txt`, so the section it means is "Units larger than a
  deployment, and short visits", not the matrix that stands next.
- `records_sections_check.py 7da2e43...` reads OK on the split, and red on each of eight
  mutations of a clone: a changed word, a dropped section, one in both files, one in the wrong
  file, a new section, a reverted repoint, a changed preamble, a changed order.

## The consolidation (Phase 2)

- 143 old lessons are 123 new ones; `lessons-ledger.tsv` has 198 rows (kept and merged 191, 7
  superseded), one for each thing a lesson tells the reader.
- **Superseded, each with what overtook it:** `recovery_run-merge.R` run by hand (the driver runs
  it); R-CMD-check's 35 to 58 minutes (#151 runs the test files side by side); its 90-minute limit
  (70 now); `--workers` above 4 untested (rows by id have run at 8); a site of unknown encoding
  stopping one history step and not others, and "the older steps after the read are #118" (#118
  closed, `text_rank()`); pasted keys splitting in a C locale, #135 (closed, `records_key()`).
- **Reworded against the tree, not cut:** a new file outside the digests also goes in
  `records_steps`, which did not exist at #26; "a search of knowledge's `statistics` store returns
  chunks with no page" (cred#56 closed 2026-11-29: only a store built before it). `text_order()`,
  `text_rank()` and `R/records-wi.R` are named where a lesson's words describe them.
- **The script's list of names and numbers an old bullet has and its new lessons lack** (81
  bullets after fixes): measurements and counts that were the story of how a lesson was learned
  (rounds, rows, seconds, verdicts); examples whose lesson keeps the rule (`bar_count`,
  `many_rare`, `multinomPois()`); names the lesson gives without a `data-raw/` prefix or `()`; and
  the superseded claims above. Reading it found real losses, now restored: `recovery_run.R` is in
  every digest beside `pk_diag_gof()`; a mutation row's `done` line; "under any shell, inside
  `$( )` or not"; `R/recovery-overlap.R` and `R/records-wi.R`; `pk_records_pool()`; one `gh api`
  call a repository.
- `lessons_check.py` is green on the real files and red on each of fourteen mutations of a clone: a
  bullet's rows dropped, a mistyped lead, a tag dropped from a lesson and from a merged one, a tag
  no source has, `superseded` with nothing named and with text not in the tree, every row of a
  lesson superseded, an added lesson, a doubled heading, a row's first words not its bullet's, a
  header lacking an issue or holding one no lesson has, a topic moved to the other file.
- Words, by the research check after round 5's fixes: `lessons.md` 2,877 and `lessons_results.md`
  2,926, against 3,000 (aim 2,700, passed where a condition went back in); `records.md` 1,662, `histories.md` 1,775. No third file.

## What the review rounds found (rounds 1 and 2)

- Both rounds' defects in the rewrite were the same kind: compression cut a condition, a referent
  or a trigger, or widened a claim. Neither round found a lesson missing. The ledger check cannot
  see this, since it reads names and numbers, not conditions.
- The read that finds it is each new lesson beside its source bullets, built by script from the
  ledger and read sentence by sentence.
- Round 3 walked every new sentence (152) and every old sentence (349) against each other: no
  lesson missing, 11 places where words had lost what they pointed at. Two were inside round 2's
  fixes.
- Round 4 read the 14 sentences round 3's fixes changed: five findings, one a bug the fix had
  brought in (a mutation row's source is counted in its row's file, not across the tree).
- Public tree scan at the verdict commit, beside one of `origin/main`: the same hits by kind, file
  and line text, so the branch adds none.
