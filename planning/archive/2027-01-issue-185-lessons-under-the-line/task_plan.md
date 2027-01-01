# Task: research/lessons.md is past its 3,000-word line, and the lessons of the last two reads are not in it (#185)

**If we do this:** the lessons a branch reads at its start fit under the 3,000-word line the
research check holds, and the numbered lessons in #185's body sit where the next read against the
two books will find them. **If we never do:** the files are flagged at every archive, and those
lessons live only in the issue.

`research/lessons.md` and `research/lessons_results.md` are both over the research check's 3,000
words, and the numbered lessons in #185's body (from the reads of #56 and #80, and one from the
eDNA readers of #27) are in neither.

## Measured at the plan (2027-01-01 UTC, `origin/main` `89138f1`)

The research check's count: the words on every line outside a fenced block that does not open
with `|`, headings included. Above 3,000 a file is flagged. The check exits 0 when it flags, so
read each file's line.

| file | words | by topic (lessons, words) |
|---|---:|---|
| `research/lessons.md` | 3,215 | header 161; models 7, 333; tests 24, 942; readers 19, 838; references and the reads 16, 557; git, shell and machines 11, 384 |
| `research/lessons_results.md` | 3,069 | header 212; runs and CI 19, 1,182; prototypes and rules 19, 795; articles and review 20, 880 |

The numbered lessons in #185's body are 21 entries (1 to 20, then a second 17 from #27), 1,146
words as the issue words them. After the move `lessons.md` reads about 2,675, so it has about 25
words of room under 2,700.

## Decided at the gate

No owner was asked in the planning pane. Each choice below is mechanism, made by the planning
session on 2027-01-01 (UTC); the plan review agreed that none is the owner's.

- **Both files are split by topic and no lesson is cut.** "The references and the reads against
  the two books" moves from `research/lessons.md` to `research/lessons_reads.md`. "Articles,
  write-ups and their review" moves from `research/lessons_results.md` to
  `research/lessons_articles.md`. This is the answer `planning/backlog.md` (batch 35) suggests for
  each file; it loses nothing, it is undone by moving the text back, and the earlier
  consolidation (#132) split by topic the same way without asking. #185 reserves "which lessons
  go" to the owner; none goes, so that question does not arise.
- **Dropping anything does arise as the owner's question.** A numbered lesson marked `not
  taken`, or a merge that cannot keep both lessons' conditions, is not decided by the build: it
  is put to the owner, or the two lessons stay apart.
- **The topic headings are unchanged**, and so is every lesson that only moves.
- **Every numbered lesson goes into one of the two new files**, the #27 one included: it is about
  whether a help sentence or a message holds on each route to it, so it sits with the other
  lessons on sentences about the code, under "Articles, write-ups and their review". The pull
  request says that "Readers", where #27's other lessons are, had no room.
- **A numbered lesson that says what a standing lesson says is merged into it**, keeping both
  conditions and both tags. A merge is not a cut.
- **"At least 300 words under the line" means 2,700 or fewer**, for each lessons file.
- **If a file reads above 2,700 once `main` is merged in** (another move may add a lesson
  first), trim its header's wording without dropping anything it says; if that is not enough,
  move a whole further topic to a file of its own ("Readers" to `research/lessons_readers.md`
  for `lessons.md`, and the #27 lesson with it) and say so in the report, since that file is
  outside batch 35's list. Nothing is shortened or cut to meet the count.
- No NEWS entry, `Bump: none`, no logged run and no mutation table: `research/` and `CLAUDE.md`
  are outside the package.

## Phase 1: take in what landed, then move the two topics

- [x] `git fetch` and `git merge origin/main`. Record the SHA in `findings.md`: it is the "old"
      text every check below reads. Re-read #185's body (its list has grown before), re-count the
      words by topic, and note whether the pull requests for #65 and #80 have merged
- [x] Move "The references and the reads against the two books" to `research/lessons_reads.md`
      and "Articles, write-ups and their review" to `research/lessons_articles.md`, each heading
      and bullet word for word
- [x] Give each of the four files a true header: title, `**Verified:**` line, `**Issues:**` list
      built from that file's own tags (not copied: today's `lessons.md` tags #47 and does not
      list it), and which topics the other three hold. `lessons.md`'s title drops "references";
      `lessons_results.md`'s drops "write-ups". Every file also keeps what today's headers say
      (review): read the topics before a plan, a long run or a review; a branch adds its lessons
      under the topic that fits, with issue and date; the story behind a tag is in
      `planning/archive/`, with the directory rule for #55, #59 and #153; the working rules every
      model follows stay in `CLAUDE.md`. Keep `lessons.md`'s header short
- [x] Update the "What each branch learned" paragraph of `CLAUDE.md` (four files, which topics
      each holds) and `research/README.md` (two rows rewritten, two added)
- [x] `git grep -n -i 'lessons'` outside `planning/`: every pointer names the file that now holds
      what it points at. `planning/backlog.md` and the archives are records and stay
- [x] Show by script that every old bullet is, word for word, in exactly one of the four files,
      under the heading it was under, and that every heading appears once, in its expected file

## Phase 2: add the numbered lessons

- [x] Write `planning/active/lessons-ledger.tsv`, one row for each thing a numbered lesson tells
      the reader (several hold two), with: `source` (#56, #80 or #27) and `number` (there are two
      17s, so the pair is the key), the claim in a few words, `status` (`new`, `merged`, `held`
      where a standing lesson already says all of it, or `not taken`), `why`, `lead` (the bold
      lead of the lesson that carries it), `old_lead` (the standing lesson's lead at the old SHA,
      for `merged` and `held`) and `tag` (review)
- [x] Reads file (`lessons_reads.md`): numbers 6, 8, 9, 10, 11, 12, 13, 14, 17 (#80's) and 20.
      Likely merges: 8 into "'Written before its run' rests on the order of the commits"; 9 beside
      or into "'Neither book says X' is searched with a word family"; 12 beside or into "A
      model's read is its own file"; 13 into "A run's file with no `model` column", keeping both
      conditions (small, and holds a number no other pool has). The second half of 7 (run each
      sentence of an issue against its page) is `held` by "Run each sentence of an issue the read
      files before filing it", if that lesson says all of it
- [x] Articles file (`lessons_articles.md`): numbers 1, 2, 3, 4, 5, 7, 15, 16, 18, 19 and #27's.
      Likely merges: 2 into "Run a sentence over what it names"; 3 and 4 into one lesson beside
      "The list that ends a review loop takes its set by construction"; 15 beside "Run a sentence
      about the code on the code"; 16 `held` by or merged into "A claim found short twice is
      measured"
- [x] Write each as what to do, with its condition, referent and source, and its tag; the story
      of how it was learned is cut (it stays in #185's body and the branches' archives). Tag
      dates: #56 2026-12-31, #27 2026-12-31, #80 2027-01-01. Check each against that branch's
      review files where the issue's wording is unclear; while #80's pull request is open they
      are read with `git show origin/80-read-richness-and-sample-coverage-agains:<path>` under
      `planning/archive/2027-01-issue-80-richness-against-the-two-books/`
- [x] Bring each file's `**Issues:**` list level with its tags

## Phase 3: prove it, then review

- [x] `planning/active/lessons_check.py`, adapted from the #132 archive's. It stops unless: every
      old bullet is word for word in one of the four files under its heading, or is the
      `old_lead` of a `merged` row; **every numbered lesson in `findings.md`, by (source,
      number), has at least one row** (the review's blocker); a `not taken` row has a reason and
      is listed; every `lead` and `old_lead` is found exactly once; every bullet that is not an
      old one is some row's target; each lesson carries the tags of its rows and of the old
      lesson merged into it, and no other; each file's `**Issues:**` list equals its tags; each
      of the eight headings appears once, in its expected file; each file is at 2,700 words or
      fewer. It lists, for a reader, each backticked name and number of a numbered lesson or a
      merged old bullet that the carrying lesson lacks
- [x] Show it red on each: a dropped bullet, an added bullet, a numbered lesson with no row, a
      mistyped lead, a dropped tag, an `**Issues:**` mismatch, a missing and a doubled heading,
      a file over the count
- [x] Run the research check on the four files and read each line: `OK`, at 2,700 words or fewer
- [x] A fresh reader walks both ways: each new and merged lesson against #185's text and the
      standing lesson it came from, and **each numbered lesson of the issue into the files**,
      claim by claim, every `held` and `not taken` row included, for a lost condition, referent,
      order, baseline or source
- [x] Before the pull request, and again if `main` moves: fetch and merge, move the old SHA, put
      any lesson that landed meanwhile in its topic's file, then re-run the script and the
      research check
- [x] If the pull request for #65 is still open when this one is opened: it edits three lessons
      that move to `lessons_articles.md` (one of them the merge target of number 2) and adds a
      #65 tag without listing #65 in `**Issues:**`. Write into both #65's and #185's bodies that
      whichever merges second carries those edits to the file that holds the lesson, adds #65 to
      that file's list, and keeps both sets of rows in `CLAUDE.md` and `research/README.md`
- [x] Say in the pull request body that the archive behind the `(#80, …)` tags arrives with
      #80's pull request, where that is still open

## Validation

- [x] The checks of Phase 3 read clean (no test reads these files, so no test run is evidence
      for this change)
- [x] `/code-check branch` clean
- [x] PWF checkboxes match landed work
- [x] The tree scan `CLAUDE.md` describes for private names, before `/planning-archive`
- [x] `/planning-archive` on completion

Each change is proved by the Phase 3 script (nothing lost, counts, tags, headings), the research
check (the line), and the fresh reader (meaning kept, which no script sees).
