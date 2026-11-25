# Review round 6: the cut, #83's body, the enumeration's changed entries (#69)

Reviewed at `6f04e8b`, 2026-11-25, 18:17 to 18:28 UTC by `date -u`, in a clone of the branch
(`scratchpad/r6/peek`). Rounds 1 to 5 were not seen before the brief. This round is the four
parts of the brief's "ROUND 6" and nothing wider. No subagent was spawned, and nothing was
edited outside the clone but this file.

## Checklist read

- The index: read in full (1,091 lines).
- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see
  the claim around it" and "Extracted PDF text carries corrupted glyphs, and a tolerant
  parser turns them into wrong numbers". 21 of 38 headings not read.
- `code-check-shell.md`: 3 of 75: "`git diff a..b` compares TIPS; a change on `a` shows up as
  the branch's" and "`grep -c` prints the count AND exits 1 when it is zero" in full, and "A
  verification command can be shadowed by a shell function or alias" to its first 40 lines
  (so every negative here is from Python over the extracted text or `command grep`). 72 not
  read.
- `code-check-r.md`: none of 132. This round's change to R is two integer pins.
- `code-check-spatial.md`: none of 98.
- **Not read whole:** `branch.diff` (575 KB, the whole branch). Read whole instead, as the
  round's scope says: `git diff 776cf30..HEAD` for `research/`, `data-raw/`,
  `planning/active/enumeration/`, `planning/active/findings.md` and
  `planning/active/review-enumeration.md`; both research files as they stand; #83's body;
  `planning/active/review-round5.md`.

## What was run

- **The check.** `Rscript data-raw/bayesian_alignment_check.R` in the clone: exit 0, `PASS`.
  Pattern file: 25 quotes, `Rethinking 15 cited, 15 listed`, `BDA3 24 cited, 24 listed`, `118
  citations read`, 53 rows for 53, outside the books 6. Multi-scale file: 4 quotes, 13 and 13,
  15 and 15, `57 citations read`, 37 rows for 37. The log it rewrote was restored with `git
  checkout`; the tree was clean after. A count of my own, by a regex over each file above
  "The pages read", gives the same 118 and 57, and no page cited and not listed or listed and
  not cited. Pages 49, 555, 16 and 245 are cited nowhere in either file now. No other file
  holds a copy of the old pins (123, 60). The planted-defects runner was not run (not one of
  the four parts; it reads the pins from the script).
- **#83's pages**, each with `pdftotext -layout` and read whole: Rethinking 8, 9, 49, 51, 97,
  249, 499, 521, 554, 555; BDA3 16 to 19, 150, 245. Then each of the body's 11 quotations
  searched on its page by script, line breaks folded and a line-end hyphen read both ways: 11
  of 11. The live body (`gh issue view 83`) is the file given, but for a final newline.
- **Both PDFs whole** (610 and 678 pages, split on the form feed, by printed page) for
  occupancy, multi-scale, eDNA, closure, closed and open population, immigration, emigration,
  colonisation, turnover, capture-recapture, false positive, false detection, false
  negative, falsely, false alarm, false match, misclassification, pre-registration,
  pre-plan, p-hacking, forking paths, before or after seeing the data.
- **The enumeration.** `quantified_list.py | wc -l`: 250. Each line matched to its row by
  number and sentence: 0 mismatches; 155, 82, 4 and 9 by file. `enumeration_write.py` run on
  that list writes the committed table byte for byte (250 rows, 0 different). Eight rows of
  the table changed since `776cf30` (122, 154, 155, 208, 215, 234, 235, 240), and entry 1's
  sentence gained "#83" past where the table cuts it: nine read, each over what its cell
  names.
- **git, for what the notes say the review did:** the two rows and the limits beside them at
  each of `d13a138`, `499c2dc`, `b2e83dc`, `86d6525`, `d302151`, `776cf30` and `6f04e8b`.

## What holds

**Part 1.** The three rows say what the code does and carry `outside the books`, as both
pattern rows did at the base and at #18's own commits (`715cd8d`, `9c7c472`), so "carry that
verdict from #18" is true. "The verdict is the pattern's row's" is true of the multi-scale
row. Both lists of pages match what is cited. BDA3 p. 150 stays listed in the pattern file
because `gof_alpha`, `diag_pass_fail` and `falling_p_case` cite it. Neither "In brief", the
multi-scale file's parts, `research/README.md`'s two rows, `research/references.md` (six rows
`outside the books`, a row each for `no_false_positive` and `bar_refuses`) nor `CLAUDE.md`'s
paragraph leans on a deleted sentence. The multi-scale limit that remains ("Occupancy at two
scales and a species that arrives or leaves between samples are in neither book") holds
against my own search: no closure, closed or open population, emigration, turnover, eDNA or
multi-scale occupancy in either; BDA3's capture-recapture exercise (p. 233) states no closure.

**Part 2.** Every quotation of #83 is on its page word for word. Every chapter is the page's
(Rethinking pp. 8 to 9 "1. THE GOLEM OF PRAGUE", 49 and 51 chapter 3, 97 section 4.4, 521
chapter 15, 554 and 555 "17. HOROSCOPES"; BDA3 16 to 19 section 1.7, 150 "6. MODEL CHECKING",
245 section 9.3). Each description is what its page says: p. 521's section is "15.3.2.
Discrete error", gives each house a probability of a cat, and has no "false positive"; p. 51
has "the false-positive rate, like the 5% of conventional significance testing"; BDA3's
record linkage runs p. 16 to p. 19 and estimates the false-match rate with a mixture model;
p. 150 has "tests chosen by inspection of the data" and "We do not make this adjustment".
Rethinking names occupancy models on pp. 249 and 499. `standard_rule` says "written before
the results" in both files and neither cites p. 555. Both rows had `outside the books` and a
sentence that neither book treats the thing, from #18.

**Part 3.** Entry 1 is in the fifth finding. Entries 122, 154, 155 (13 and 15), 215, 234, 235 and 240 (four rows cite no
page: `design_from_kept_data`, `visits_independent`, `no_false_positive`,
`recovery_gof_off`) hold. The seven rows of the table of negatives are in the files it
names. The counts of "How the loop ended" are the notes': 8 of 13, 4 of 6, 2 of 6, 3 of 3.

## Findings

All six are **inside round 5's fix** (`6f04e8b`), and none is in a sentence about what a book
says: the quotations and pages of #83 hold. Five are in what the fix wrote about the review
itself, written from the round's report and not from `git`; one is a header the fix did not
reach.

- **[severity: fragile]** #83's body, line 5 ("The review reworded the two sentences in three
  rounds, and each rewording was found to say more than the pages do"), with
  planning/active/review-enumeration.md:74 ("each had a sentence on what the books lack,
  three rounds reworded it, and each rewording was found short of a passage (round 3:
  Rethinking p. 49; ...)"), :291 (entry 208, `bar_refuses`: "reworded at rounds 3 and 4 and
  found short each time"; its source, planning/active/enumeration/enumeration_write.py:266)
  and planning/active/findings.md:631 ("These two sentences were reworded at rounds 3, 4 and
  5") — untrue of the repository. The row `bar_refuses` reads the same, word for word, at
  `d13a138`, `499c2dc`, `b2e83dc`, `86d6525` and `d302151`: it was reworded **once**, at
  `776cf30` (round 4's fix), found short once (round 5) and cut. The sentence of
  `no_false_positive`, and the limit beside it, was reworded **twice**, at `d302151` and
  `776cf30`, and cut at `6f04e8b`; nothing was reworded at round 5. What round 3 found a page
  against (Rethinking p. 49) was the sentence as #18 and the first draft had it, not a
  rewording, and the notes say that search was the author's and "no reviewer had" it. So
  "three rounds" is three findings, not three rewordings, and it is true of one sentence and
  written of two. Entry 215's cell, the same words for `no_false_positive`, is true. Ran:
  `git show <commit>:research/bayesian_alignment.md | grep` for the two rows at each of the
  seven commits. The commit message of `6f04e8b` and the brief for this round say the same.
  No verdict turns on it; it is the reason #83 gives the owner for the cut.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** #83's body, line 5 ("The passages below are the ones three searches
  of the books' text found"), with planning/active/findings.md:635 ("#83 lists every
  passage") — the list is short of one the third search found. **Rethinking ch. 10, p. 319**
  (the box "When in doubt, play with assumptions"): "In p-hacking, many justifiable analyses
  are tried, and the one that attains statistical significance is reported. In sensitivity
  analysis, many justifiable analyses are tried, and all of them are described."
  planning/active/review-round5.md:150-151 names it ("Rethinking ch. 10, p. 319 has p-hacking
  once more, against sensitivity analysis") and its "What was run" lists the page; #83 has
  p. 97 for p-hacking and not p. 319. The body's hedge covers a fourth search, not the
  third's own hit. My search of both books whole finds no other page for either row beyond
  those #83 lists (false positive, detection or negative: Rethinking 8, 9, 49, 51, 554 and
  the bibliography; BDA3 16 to 19 and 245; p-hacking: Rethinking 97, 319 and the back
  matter; pre-plan and pre-registration: Rethinking 555 and the index).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** #83's body, line 24 ("**BDA3 ch. 6, p. 150** is the row's page
  since #18") — untrue of the row at this commit, which cites no page
  (research/bayesian_alignment.md:384; by a regex of mine it is one of the pattern file's
  eight rows with no page citation). It was the row's page from `9c7c472` to
  `776cf30`, and is on `main` until #69 merges; #83's own plan is to be worked after that
  merge, when a reader who opens the row finds no page. The page is still in the file's list,
  for three other rows.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** research/bayesian_alignment.md:152-154, with
  planning/active/review-enumeration.md:70 and :77-78 and entry 175 (:258) — "the model's
  other two assumptions, nothing detected where the species is absent and visits independent
  given the state, are **outside the books** (`no_false_positive`, `visits_independent`)" is
  the one place the cut did not reach. The rows and the limits now say the verdict is #18's
  and that #83 asks it again; this sentence says it flat, in the present tense, of the books.
  As the verdict's name it agrees with the row's last cell, so it is not false of the table.
  But the enumeration says of it what is not so: "Three sentences were negatives and are in
  neither file now" (:70) and "the rows claim nothing of the books" (:77), while this
  negative about a false detection stands in the pattern file, and the table of negatives,
  which says it lists each "in both files whole", has no row for it (row 2 names this part
  for occupancy models, row 5 for `visits_independent`). Entry 175 rests on "the two rows
  named", and one of the two now rests on #83. It is the claim round 3 found a page against
  as "outside both books" and round 5 as "only". Whether to carry the pointer here or leave
  the verdict's name bare is the author's; the enumeration's two sentences are untrue either
  way.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/bayesian_alignment.md:7 — the header says "#38 and #33 are
  what is open". #83 is open (`gh issue view 83`: OPEN, created 18:14 UTC), its first sentence
  names this file's two rows, and this file's own limits (:455) and rows (:384, :401) point at
  it. The fix added #83 to the multi-scale file's header (research/
  bayesian_alignment_multiscale.md:5, "#81 and #83 the questions this read files"), where one
  of the three rows is and whose read did not file it (#83's body: "#69's branch review ...
  filed this"; it relates itself to #18, #69 and #60, not #39), and left the header of the
  file whose verdicts are the question. Entry 156's cell for that header is "the check's log",
  which holds nothing about which issues are open.
  - **Rule:** none

- **[severity: fragile]** planning/active/review-enumeration.md:360-366 ("How the loop
  ended"), with planning/active/findings.md:643 — two statements the section's own numbers
  and the diff do not bear out. (a) "Each of rounds 2 to 5 found defects inside the fix before
  it, in falling number ...: 8 of 13, then 4 of 6 ..., then 2 of 6 ..., then 3 of 3": the
  number inside the fix rose at the last round (8, 4, 2, 3), and the totals did not fall
  between rounds 3 and 4 (13, 6, 6, 3). The four pairs themselves are the notes'. (b) "two
  sentences that point at #83": `6f04e8b` wrote "#83" into five places in four wordings (the
  rows at research/bayesian_alignment.md:384 and :401, its limits at :455-456, and the
  multi-scale file's row at :193 and header at :5). The sentence is the section's account of
  what has had no fresh reader, so the count is what this round was sized by.
  - **Rule:** code-check.md "One fact derived twice"

## Not a finding

- #83, line 11: "Of a claimed sighting of the Ivory-billed Woodpecker". Rethinking p. 8 says
  the team "claimed to have evidence of an individual Ivory-billed Woodpecker" and, further
  on, "a claimed falsification"; "sighting" is round 5's word (review-round5.md:102) and not
  the page's. The sense is the page's.
- The table of negatives, row 1: "Rethinking names occupancy models (pp. 249, 499, and its
  index)". It is also in the bibliography (p. 578, the title of MacKenzie et al. 2017). Not
  changed by this fix.
- Entry 234's cell says "the table of negatives below"; the table is above the entries.
- `enumeration_write.py` prints three `UNUSED` entries, two of them added by this fix
  ("Those rows are `outside the books`." and "What the detection literature says of each,
  and of closure"): both sentences stand at the base word for word, so the lister leaves
  them out and their cells reach no row. Its comment says each entry "must match at least
  one sentence"; nothing enforces it and the table is unaffected.

## The count

Four parts done. (1) The cut: the check passes with 118 and 57 over 15 and 24, and 13 and 15;
no page is listed and uncited or cited and unlisted; "carry that verdict from #18" is true;
one sentence of the pattern file still states the verdict flat and its header does not name
#83. (2) #83: 11 of 11 quotations on their pages, every chapter and description right; three
sentences about the review or the row say more than `git` or the round's report do. (3) The
enumeration: 250 lines, 0 mismatches, the table regenerated byte for byte; of the nine
entries read, entry 208's cell is untrue of its row, and the two sections asked for each
have a sentence that is. (4) Not clean: six findings, all fragile, all inside round 5's fix,
none in a sentence that says what a book has or lacks.
