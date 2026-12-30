# Task: Consolidate research/lessons.md before it grows past what a branch reads at its start (#132)

**If we do it:** a branch's start reads the lessons for the topics its work touches in minutes,
each lesson once, in the words that hold now. **If we never do:** the file grows by every
branch's lessons, the same lesson stands in several entries' words, and a start that should read
three topics reads the whole file.

`research/lessons.md` holds what each branch learned, by topic. Merge lessons that say one thing,
cut what a later lesson superseded, keep each one's issue and date, and keep the topics
`CLAUDE.md` names. `research/records.md` is also over the research check's 3,000 words: cut or
split it in the same pass.

## Measured at the plan (2026-12-29, `origin/main` `3e5b871`)

**The word count**, the research check's rule: the words on every line outside a fenced block
that does not open with `|`, headings included; a file above 3,000 is flagged. The check is the
conventions repo's shared script that prints one `RESEARCH <file> words=<n> ... OK` or `FLAG`
line a file. It exits 0 when it flags, so read each line.

- `research/lessons.md`: 8,580 words; 140 lessons in 8 topics, each a top-level bullet ending in
  one `(#N, date)` tag, its bold lead unique. By topic, lessons and words: models 8 and 423,
  runs 24 and 1,593, prototypes 23 and 1,468, tests 23 and 1,389, readers 13 and 840, articles
  26 and 1,563, references 12 and 595, git 11 and 567.
- `research/records.md`: 3,382 words. Its four history sections ("Times of day from records",
  "The cameras' clock", "The species by units matrix", "Units larger than a deployment, and
  short visits") hold 1,703 of them.
- Two open pull requests add to both files: #172 (#161) and #173 (#162). Their six lessons, 355
  words, all go to "Readers". Both edit `records.md`'s header and sources sections, and #172 adds
  a section, "Several taxa as one species", among the history sections.
- A trial consolidation at the plan review, every story cut: "Git, shell and the machines" kept
  58% of its words and "Readers" 50%. One lessons file would be about 4,700 words.

**Re-measured at the resume (`origin/main` `7da2e43`, after #172 merged):** `lessons.md` 8,745
words and 143 lessons (#161 added three, "Readers" now 16 and 1,003 words); `records.md` 3,381,
its history sections unchanged and #161's "Several taxa as one species" among them, staying.
Only #173 (#162) is still open. The line numbers above are `3e5b871`'s.

## Decided at the gate

No owner was asked: this is a park, and every choice below is mechanism (the planning session and
its plan review, 2026-12-29).

- **`lessons.md` is split in two, by topic.** `research/lessons.md` keeps "Models and the code
  they share", "Tests and guards", "Readers", "The references and the reads against the two
  books" and "Git, shell and the machines". A new `research/lessons_results.md` takes "Logged
  runs, the mutation table and CI time", "Prototypes, rules and verdicts chosen on results" and
  "Articles, write-ups and their review". The eight headings are unchanged.
- **A lesson that still holds is never dropped or shortened past its conditions to meet a
  count.** Aim for 2,700 words a file, so a few branches can add before the next pass. Where a
  file cannot reach 3,000 that way, move a whole topic to a third file and name it in the report.
- **`records.md` is split, not cut.** The four history sections move word for word to a new
  `research/histories.md`; the row, column and source sections stay, and so does a section about
  a `pk_records_*()` step, such as #172's.
- **A lesson is rewritten as what to do, when, and why, with its tags.** The story of how it was
  learned is cut: it is in `planning/archive/`.
- **The only lesson cut is one that a later lesson or the code has overtaken.** A lesson that
  `CLAUDE.md` also states is kept, short.
- **No NEWS entry, no version bump, no logged run:** `research/` is outside the package.

## Phase 1: take in what landed, then split `records.md`

- [x] `git fetch` and `git merge origin/main`; note the `origin/main` SHA in `findings.md`. It is
      the "old" text every check below reads, not `HEAD`
- [x] Move the four history sections, each as one unchanged block, to `research/histories.md`,
      under this header (re-read the sections, and add any date or issue they have since gained):
      `# The history steps: times of day, clocks, units and the matrix`, then
      `**Verified:** 2026-12-01 times of day (#55); 2026-12-24 units, short visits, a history's calendar and the cameras' clock (#79, #121, #130); 2026-12-26 the species by units matrix (#59) · **Issues:** #55, #59, #71, #79, #121, #122, #123, #125, #130, #131, #153 · **Produced by:** what each section's own line names; split from records.md by #132.`
- [x] In `records.md`'s header, cut the three history entries from the `**Verified:**` list (times
      of day; units, short visits, calendar and clock; the matrix) and keep the rest; in its
      `**Issues:**` list keep every number the file still cites or that a kept date names
- [x] Repoint the three pointers that cross files or are wrong (line numbers at `3e5b871`):
      line 91, `(see "Units larger than a deployment" below)`, and after #172 a bare `below`;
      line 224, `see below`; line 289, `the next section`, which already names the wrong section
      and should name "Units larger than a deployment, and short visits". Then read both files
      whole for any other
- [x] A row for `histories.md` in `research/README.md`, `records.md`'s row kept true; name
      `histories.md` in `data-raw/logs/history_units_measure/README.md` for its two sections
- [x] `git grep -n 'records\.md'` outside `planning/`: each hit still says something true of the file
      it names (`CLAUDE.md`, `R/records-columns.R`, `research/boundary.md`; the dated logs stay)
- [x] Show nothing was lost, by script: every `## ` section of the old `records.md` is in exactly
      one of the two files, identical as one block apart from the repointed lines, which the
      script lists
- [x] `test-pk_records_check.R` passes with `NOT_CRAN=true`, 0 skipped in the column test

## Phase 2: consolidate and split the lessons

- [x] Write the ledger `planning/active/lessons-ledger.tsv`, **one row for each thing a lesson
      tells the reader**, not one a bullet: many bullets hold two (run times and a launch that
      failed to connect; CI time and timing the suite before a pull request). Columns: the old
      bullet's number and first words, the claim in a few words, `kept`, `merged` or
      `superseded`, the lead of the lesson that carries it, and for `superseded` what overtook
      it (that lead, or `path::text` found in the tree)
- [x] For each lesson that names an open item, a file, a script, a function or a constant, check
      it against the tree (and `gh issue view` for an item called open): where the code or a later
      lesson has overtaken it, the words change and the ledger says why
- [x] Rewrite topic by topic into the two files, headings as decided: lessons that say one thing
      are one lesson ending `(#N, date; #M, date)` with every tag of its sources; no merged lesson
      claims more than its sources do. The run times measure different things, so keep one budget
      with its range and conditions (rows, workers, load), never the newest number alone
- [x] Both files' heads: `**Verified:**` starting with an ISO date and saying "against the previous
      text and the tree" (nothing is re-run); `**Issues:**` built from that file's tags;
      `**Produced by:**` and the intro rewritten (they say "word for word" and describe one file);
      each file names the other's topics, and says a tag's story is in `planning/archive/`, under
      the directory of the move that built it where the issue has none (#55 under #71's, #59
      under #131's, #153 under #155's)
- [x] Write `planning/active/lessons_check.py`, reading the old file from the noted SHA, the
      ledger and the new files. It stops unless: every old bullet has a row; every named lead is
      found exactly once; every tag of a `kept` or `merged` row is on its target; no target
      carries a tag none of its sources has; every `superseded` row names a lead or a
      `path::text` that exists; every new lesson ends in a tag and is some row's target; each of
      the eight headings appears exactly once across the files. It also lists, for the review,
      every backticked name and number in an old bullet that its targets lack
- [x] Show the check red on a copy for each condition (a dropped row, a mistyped lead, a dropped
      tag, an added tag, a `superseded` with nothing named, an added lesson, a doubled heading),
      then green on the real files; account for each listed name and number in `findings.md`

## Phase 3: fit the limit, and point at what there is

- [x] Run the research check on the four files. Each is at or under 3,000, aiming at 2,700; where
      one is over, merge further without losing a condition, else move a whole topic to a third
      file
- [x] `CLAUDE.md`, "What each branch learned" (above the conventions marker): name the files,
      each one's topics, and where a new lesson goes; `research/README.md`'s rows to match
- [x] Re-run `lessons_check.py`

## Phase 4: take in what landed since

- [x] `git fetch` and `git merge origin/main`. On a conflict in `records.md`, take `origin/main`'s
      file, redo the split from it by heading, and reapply the repoints and the header. On a
      conflict in `lessons.md`, keep this branch's text and add ledger rows for each lesson main
      added, folding it into its topic. Move the "old" SHA forward to the merged `origin/main`
- [x] Re-run Phase 1's section script, `lessons_check.py` and the research check, and fit again
      as in Phase 3
- [ ] Where #172 or #173 is still open, say so in the pull request body: whichever merges second
      brings `main` in, and its additions go to the files as this branch leaves them

## Validation

- [x] `test-pk_records_check.R` and `test-references.R` pass with `NOT_CRAN=true`, skips read
- [x] The research check reads `OK` for every file this task touched under `research/`
- [x] `lessons_check.py` and the section script pass, and were shown red
- [x] `/code-check branch`, its brief naming the ledger: **every row** read against the old text,
      `kept` and `superseded` ones included, for a claim the new lesson adds, a condition or
      number it lost, or a cut that was not overtaken. After its fixes, re-run both scripts and
      the research check
- [x] The public scan of the tree, as `CLAUDE.md`'s public-repo section gives it, before the archive
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
