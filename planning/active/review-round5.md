# Review round 5: inside round 4's fixes, the changed entries, the negatives, the check (#69)

Reviewed at `776cf30`, 2026-11-25, 18:01 to 18:13 UTC by `date -u`, in a clone of the branch
(`scratchpad/r5/peek`). Rounds 1 to 4 were not seen before the brief. This round is the four
parts of the brief's "ROUND 5" and nothing wider. No subagent was spawned.

## Checklist read

- The index: read in full (1,091 lines).
- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped), and in
  full "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into
  wrong numbers", "An assertion that matches an interpolated value cannot see the claim
  around it" and "Documentation Staleness". 21 of 38 headings not read.
- `code-check-r.md`: 2 of 132, each to its first 1,500 characters (the rule and the start of
  its evidence): "Rscript reads a script as it runs, so never edit a script while a run of it
  is in flight" and "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so
  a `tryCatch(error =)` around it never fires". 130 not read.
- `code-check-shell.md`: 2 of 75, each to its first 1,500 characters: "`grep -c` prints the
  count AND exits 1 when it is zero" and "A verification command can be shadowed by a shell
  function or alias" (so every search here is Python over the extracted text or
  `command grep`). 73 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).

## What was run

- **Part 4, the check.** `Rscript data-raw/bayesian_alignment_check.R` in the clone: exit 0,
  `PASS`. It printed, for the pattern file, `quotes: 25 checked`, `pages: Rethinking 17
  cited, 17 listed`, `pages: BDA3 26 cited, 26 listed`, `pages: 123 citations read; the
  chapter of 100 pages held to the running head`, 53 rows for 53; for the multi-scale file,
  `quotes: 4 checked`, `pages: Rethinking 14 cited, 14 listed`, `pages: BDA3 17 cited, 17
  listed`, `pages: 60 citations read; the chapter of 56 pages held to the running head`, 37
  rows for 37. The log it wrote was restored with `git checkout`; the tree was clean after.
  The planted-defects runner was not run (not one of the four parts; no case of it names a
  sentence round 4 reworded, and it reads the pins from the script).
- **Both PDFs whole**, through `pdftotext` (609 and 677 pages), split on the form feed, each
  page searched with line breaks folded and a line-end hyphen read both ways. The pages the
  brief names were read whole with `-layout`: Rethinking 49 and 555; BDA3 16 to 19, 150 and
  245; and, where a search hit, Rethinking 8, 9, 51, 97, 319, 516, 517, 520 to 522 and 554, and BDA3
  10, 146, 233, 407 and 420.
- **Part 2.** `python3 planning/active/enumeration/quantified_list.py | wc -l`: 251. Each
  line matched to its row of the table by number and by the sentence as the table prints it:
  0 mismatches; 155, 83, 4 and 9 by file, as the file says. 23 entries have a sentence or a
  "rests on" cell that is not in the table at `d302151` (13, 106, 122, 148 to 155, 208 to
  210, 216, 217, 231 to 234, 236, 241, 251); each was run over what its cell names.
- **One measurement repeated:** the test's construction for `gof_keeps_missing`
  (`set.seed(61)`, 20 surveys, `nsim = 39`), from the clone with `pkgload::load_all()`:
  `stopped: 0 rejected: 20 of 20`.

**Part 1, what holds.** Each page is in the chapter its citation names (Rethinking p. 49 is
the first page of "3 Sampling the Imaginary", p. 555 has the head "17. HOROSCOPES"; BDA3
p. 16 "1. PROBABILITY AND INFERENCE", p. 150 "6. MODEL CHECKING", p. 245 section 9.3). "A
test's, in examples of Bayes' rule" is true of Rethinking p. 49 (a blood test, "false
positives", "use Bayes' theorem") and BDA3 p. 245 (bronchoscopy, "a 2% chance of falsely
finding cancer", then Pr(cancer|T)). "A false match between two records" is true of BDA3
p. 16 (the false-match rate of record linkage, to p. 19). "In none of the three as part of a
model of detection" holds as worded: none is a model in which a survey detects or misses,
though BDA3 pp. 17 to 18 do model the false match, with a two-part mixture, which round 4
found and the notes put to the owner. "Raises the worry of a test chosen after seeing the
data, and does not adjust for it" is BDA3 p. 150 ("tests chosen by inspection of the data",
"We do not make this adjustment"). "Warns that an analysis not designed before the data are
seen may overfit them" is a sentence of Rethinking p. 555. The test file holds the 20
surveys and they came back 20 of 20. "Among them" in the multi-scale file is followed by six
rows that are each among its ten `differs` or `differs by design` rows, each of which has
the pattern's name and verdict; in the README, by choices that are each among the eleven
that are the model's own (37 less the entry's 26). The three citations added to the pattern
file and the two added to the multi-scale file account for 123 and 60.

**Part 2, what holds.** 19 of the 23 changed entries hold with a cell that says nothing
untrue: 13, 106 (`research/recovery.md` records the 20 of 20, seed 61), 122 and 217 as
worded, 148 (eleven settings owned as `pattern:<row>`, over eight rows), 149 (no file under
`R/` or `tests/` in the diff), 150, 151 (30 lookups and one by eye in the notes; 28 pages
then, 31 now), 152, 153 (`check_terms()` holds both anchors; #44, #49 and #68 are open and
say what the cell says; #68's body line 24 and #69's line 31 carry the owed check), 155 (14
and 17), 210, 216 (the help page's lines 9 to 11), 231 to 234 (#52, #56 and #80 open, titled
as the entries say), 241 (three rows cite no page), 251. Entries 154 and 236 are the first
finding, 208 and 209 the second.

**Part 3, what holds.** All eight sentences of the table are in the files the table names,
and my own searches bear out the last column of rows 1 to 4 and 6 to 8: occupancy by name
only (Rethinking pp. 249 and 499, its references and index); no multi-scale, eDNA, PCR,
closure, closed population, immigration or colonisation of a site (BDA3's one "multiscale"
is p. 502; its capture-recapture exercise, p. 233, states no closure); the bootstrap named
on BDA3 pp. 93, 96 and 100, used in an exercise on p. 379 and as the Bayesian bootstrap on
p. 548, never the parametric one; no c-hat, dispersion factor or statistic over its
simulated mean (overdispersion is modelled in both: Rethinking ch. 12, BDA3 pp. 407 and
437); no convergence, return, exit or error code; "eigenvalue" on BDA3 p. 318 alone, of a
prior; BDA3 p. 146 read whole, and it does not count the data among the simulations. Row 5
is in the second finding. The other way, the table lacks one negative, which is the first
finding, and names only the pattern file for closure, where the multi-scale file's limit
says the same of "a species that arrives or leaves between samples" (it holds).

## Findings

- **[bug]** research/bayesian_alignment.md:454-455 and
  research/bayesian_alignment_multiscale.md:226-227 (the limits), with the rows at :401 and
  :193, planning/active/review-enumeration.md:71-75, :232 (entry 154), :314 (entry 236) and
  :343, and planning/active/findings.md:600 — "a false detection is in them only as a test's
  or a record match's" (pattern) and "a false positive is in them only as a test's or a
  record match's" (multi-scale) are untrue of Rethinking. **Rethinking ch. 1, pp. 8 to 9**
  (section 1.2.2.1, "Observation error") has it as an observer's, of a species: the claimed
  2005 sighting of the Ivory-billed Woodpecker, "a species thought extinct", then "Finding
  disconfirming cases is complicated by the difficulties of observation ... There are
  mistaken confirmations (false positives) and mistaken disconfirmations (false negatives)",
  and on p. 9, of the woodpecker and the neutrinos, "Measurement is complicated in both
  cases, but in quite different ways, rendering both true-detection and false-detection
  plausible". That is the pattern file's own word, "false detection", in the book, of a
  species recorded where it may not be, and it is neither a test's nor a record match's.
  **Rethinking ch. 17, p. 554** has a third kind: "If most theories are wrong, most findings
  will be false positives." (Rethinking p. 51 has "the false-positive rate, like the 5% of
  conventional significance testing", in the box that follows the vampire example, which
  "a test's, in examples of Bayes' rule" can be read to cover.) Found with `false[- ]?posit`,
  `false[- ]?negat`, `false[- ]?detect`, `false[- ]?alarm`, `false[- ]?match`, `falsely`,
  `mistaken`, `false[- ]?discover`, `misclassif`, `specificity`, `type I err` over every page
  of both books; the BDA3 hits are the two round 4 found (pp. 16 to 19, 245), a
  misclassified category in a survey (p. 420) and a mistyped word (p. 10), neither called a
  false positive. What this does and does not break: the rows' own sentence has no "only",
  and "in none of the three as part of a model of detection" stands, since pp. 8 to 9 are a
  discussion and not a model; but the rows give three passages as what the books have and
  leave out the one nearest their subject, and each limit turns the rows' list into "only"
  and cites the row for it. Nothing was run for that word: entry 154's cell rests on "the row
  named", entry 236's cell lists searches for occupancy, the bootstrap, c-hat, closure and a
  convergence code and none for a false detection, and the table of negatives leaves the
  sentence out, its closing paragraph saying it is "not now" a negative. The planning notes
  say both rows "claim no absence beyond 'none of the three is a model of detection'", which
  is untrue of the two limits. The sentence at the base ("neither book treats a false
  detection") was untrue of the same two pages, and it was reworded at round 3 and again at
  round 4, each time from the passages the round before had found. **Inside round
  4's fix** (both limits and both rows were reworded there) **and inside the enumeration**
  (entries 154 and 236, the table of negatives and its closing paragraph).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** research/bayesian_alignment.md:384 (row `bar_refuses`), with
  planning/active/review-enumeration.md:66 and :286-287 (entries 208 and 209) — "The nearest
  are a worry and a warning: BDA3 ch. 6, p. 150 ... and Rethinking ch. 17, p. 555 warns that
  an analysis not designed before the data are seen may overfit them." Each half is on its
  page; "the nearest" was not run, and two passages of Rethinking are nearer to a limit
  "never loosened to pass" than the warning is. (a) **The same page, p. 555, below the
  sentence the row gives**: "Pre-plan your research together with the statistical analysis
  ... Register it publicly ... Then collect the data. Then analyze the data as planned. If
  you must change the plan, that's fine. But document the changes and justify them." That is
  the rule itself, set for a study, and it allows what peek's rule refuses (a documented
  change); round 4's finding quoted it and said it "takes a position the row could be read
  against", and the fix carried the warning alone. (b) **Rethinking ch. 4, p. 97** (the box
  "Prior predictive simulation and p-hacking"): "'p-hacking,' the practice of adjusting the
  model and the data to achieve a desired result ... when the model is adjusted in light of
  the observed data, then p-values no longer retain their original meaning ... the danger
  remains, if we choose our priors conditional on the observed sample, just to get some
  desired result", and the book's own practice there is to choose before the data are shown.
  That names the thing the rule forbids, and no page list has p. 97. (Rethinking ch. 10,
  p. 319 has p-hacking once more, against sensitivity analysis.) "Neither book sets such a
  rule for a simulation" still holds with its last three words. The searched words in
  entry 208's cell and the table's row 5 ("preregist-, before seeing the data, registered")
  cannot see either passage: p. 555's has "Pre-plan" and "Register", p. 97's "in light of
  the observed data"; found here with `pre-?plan`, `regist(er|ration|ered)`, `p-hack`,
  `data dredg`. The cell is also wrong about its own hits: BDA3's for "registered" are
  registered voters (pp. 79, 207, 208, 460), its one "before seeing the data" is a prior
  (p. 106), and Rethinking has five of those too (pp. 83, 84, 154, 215, 245), where the cell
  says "Rethinking p. 555 is of a study's analysis, the BDA3 hits are of priors chosen before
  data". Entry 209's cell, "the two pages after it", is evidence that the two pages say what
  the next sentence says, not that nothing is nearer. **Inside round 4's fix** (the sentence
  is round 4's) **and inside the enumeration** (entries 208 and 209, and row 5 of the
  negatives).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** planning/active/review-enumeration.md:34 — "A table row is split into its
  sentences and keeps its row's name; a list is one entry." Untrue of
  `planning/active/enumeration/quantified_list.py` at this commit (lines 25 to 35: each list
  item is taken apart and split into its sentences), and of the same file at line 47 ("the
  lister now makes a list's items entries of their own") and of its table, where the
  multi-scale file's five limits are entries 148 to 154. Round 4's fix changed the lister and
  the count and left the sentence that describes it. **Inside round 4's fix, inside the
  enumeration.**
  - **Rule:** code-check.md "Documentation Staleness"

## Not a finding, and outside this round

- `research/recovery.md:1013` still opens its item with "A rule that stops after a batch is
  not read, and the check fails its sound surveys", the wording round 3 cut back in the
  multi-scale file to one construction of 20 surveys. The file is not in the branch's diff
  and the measurement under the sentence is the same 20 of 20, so it is named here only as
  the sibling the cut did not reach.
- Rethinking ch. 15, p. 521 (15.3.2, "Discrete error") says a presence recorded with error
  is handled as a missing one is, by a probability a unit; it does not use the words false
  positive. It is the nearest thing in either book to an error in a recorded presence inside
  a model, and whoever rewords the first finding's sentences should have it open.

## The count

Four parts done. Part 4 passes with 123 and 60. Part 1: every page is in its chapter and
every description of a page is on that page; two sentences round 4 wrote say more than the
pages they cite can carry ("only", "the nearest"). Part 2: 251 entries, 0 mismatches, 23
changed, 19 hold; entries 154 and 236 (the "only") and 208 and 209 (a cell wrong about its
search, a superlative with no run behind it) do not, and one sentence of the file about its own lister
is stale. Part 3: the eight rows are in their files and seven hold against my own searches;
row 5 holds for "for a simulation" and its search missed two passages; the table lacks one
negative, and that one is false. Not clean: three findings, all inside round 4's fixes.
