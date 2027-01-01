# Review round 2: branch `177-backlog-move-25-two-questions-the-reads`

Read at commit `be51a28`, 2027-01-01 UTC. The default branch's tip, asked of GitHub, was still the
branch's merge-base (`96e2553`) when this was read. Nothing in the checkout was changed but this
file.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Do not edit files a long test run is reading", "Documentation Staleness", "A link to a
  repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an
  interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity
  of whatever was substituted last", "Extracted PDF text carries corrupted glyphs, and a tolerant
  parser turns them into wrong numbers" and the six headings under "Security"; 13 headings not
  read.
- `code-check-r.md`: 6 headings read in full ("Inserting a helper between a roxygen block and its
  function rebinds `@export`", "`R CMD build` ships every top-level directory not in
  `.Rbuildignore`", "A `data-raw/` script must load the source tree, not the installed package",
  "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "Rscript reads a
  script as it runs, so never edit a script while a run of it is in flight", "Moving prose into a
  code chunk hides it from tools that scan the document"); 138 not read.
- `code-check-shell.md`: 6 headings read, for the shell lines committed in
  `planning/active/progress.md` ("`git diff a..b` compares TIPS; a change on `a` shows up as the
  branch's", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A
  failed `git fetch` leaves the comparison you make next reading stale refs", "Git plumbing calls
  whose default answers a different question", "`a && b || c` runs `c` when any step before the
  `||` fails", "`grep -c` prints the count AND exits 1 when it is zero"); 75 not read.
- `code-check-spatial.md`: no heading read (the diff uses no spatial tool); 103 not read.
- Of the changed files: the two alignment files the branch rewrote, the five files under
  `planning/active/`, `NEWS.md`, `research/references.md`, `research/README.md`, both help
  sources' documentation, the check script and overlap's file were read whole (overlap's table
  to each row's first 260 characters); the unchanged code of `R/pk_fit_multiscale.R` was
  skimmed; the two `man/` pages compared with their sources; `research/references.csv` parsed
  (150 rows of 8 columns) and read at its three changed rows and the rows anchored in the two
  edited files, not row by row.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `planning/active/progress.md:8` and `:19` — an edit of the resume
  landed in the wrong place. At the park commit line 8 read "paste the block under ### Resume
  into a fresh session" and the block's heading was `### Resume`. The resume meant to open a
  session heading dated 2027-01-01 above that block; the replacement took the first `### Resume`
  in the file, which is the mention inside line 8's sentence, not the heading. So line 8 now
  ends "paste the block under ## Session 2027-01-01" (a heading the file does not have), the
  words cut from it stand alone at line 19 as a second, empty heading ("### Resume into a fresh
  session") above the real one, and the resume's three entries (lines 10 to 17: the merge, the
  owner's answers read, Parts A to C) sit under `## Session 2026-12-31` with no heading of their
  own. The record therefore dates the reading of answers given on 2027-01-01 to the day before,
  against `findings.md`'s "At the resume (2027-01-01)" and the branch's own commit times. The
  archive keeps this file as the account of what was done when.
  - **Rule:** code-check.md "A wrapper's exit is not the work" ; code-check-python.md "`re.match` with `$` accepts a trailing newline"

- **[severity: fragile]** `planning/active/findings.md:314` — "Words outside tables after: the
  pattern's 5,344 (up 479)" was true at `4f6ae4c` and is not at this commit. Round 1's fixes
  added 14 words outside tables to `research/bayesian_alignment.md` (the header's clause on what
  is open, and the chapters added to two headings). Counted the same way at three commits (lines
  that do not open with `|`, words by `wc -w`): 4,865 at the merge-base, 5,344 at `4f6ae4c`,
  5,358 here, so the growth is 493. Multi-scale's 2,848 and overlap's 2,998 still hold.
  `planning/active/task_plan.md:233` has the pull request's body say "how far the pattern's file
  grew", so the step still to run would carry the stale number out of the tree.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "Written data outlives the fix"

- **[severity: fragile]** `research/bayesian_alignment.md:14` — the header's clause "#38 and #107
  are what is open" is short of one open issue about this file. (This is the clause round 1
  changed; its fix took out the closed #33 and named #107.) Issue 182 is open on GitHub (read
  through the REST API on 2027-01-01, with 33 and 70 closed and 38 and 107 open, as the clause
  now says of those four): its title says the row `gof_refit` names the bootstrap on one page
  where five more have it, and its body asks that the row be read again with those pages. The
  row still carries the sentence it names, at line 417. The sibling file says so of this one:
  `research/bayesian_alignment_overlap.md:5` lists #182 as "a sentence of the pattern file that
  its search found short of pages". The omission predates the branch (the default branch's
  header did not name #182 either), but the branch rewrote the clause twice, and
  `planning/active/findings.md:293` records it as checked against GitHub: that check asked
  whether each issue named is open, not whether the issues named are the ones open, which is
  what "are what is open" says.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:222` (with `:203`) — the row
  `gof_statistic` now records a decision to keep the difference it describes ("it stays the one
  statistic: owner, 2027-01-01, #81") and keeps the verdict `differs`. The table's own legend,
  at line 203, gives that case another word: "`differs by design` names where the decision is
  recorded". Read across the four alignment files, every other row whose difference the owner
  decided to keep, and which names the owner, a date and an issue for it, is `differs by design`
  (`estimate_at_mean`, `likelihood_no_prior`, `gof_simulate_plugin`, `bar_coverage`, and
  removal's `likelihood_conditional` and `shared_p`); the two `differs` rows that name the owner
  name something else (the pattern's `diag_pass_fail` a column's name, `no_false_positive` the
  verdict itself). The pattern's "In brief" draws the same line in prose: its `differs` rows are
  those where "none of those ten differences is itself a decision on the record". So a reader of
  multi-scale's verdict column is told the one statistic was not decided, and the row's last
  sentence says it was. The plan chose the label (`task_plan.md`, Part B: "the decision, its
  date and the verdict `differs`"), and the owner's answer in the umbrella issue's body is "one
  statistic, as now", which names no verdict, so this is not one of the three verdicts the owner
  gave. If `differs` is meant, the row or the legend needs the reason; if not, the label, the
  part's "The statistic **differs**" (line 85), the counts in `planning/active/findings.md`
  (differs 6, differs by design 3) and "in the same rows and for the same reasons" (line 46)
  move with it. The check passes either way: it holds a verdict to the list of words and to a
  page, not to the legend.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found as written

Recorded so that a quiet area reads as read, not skipped.

- **The alignment check**, one model a call (no log written, the tree left as committed):
  occupancy PASS (27 quotes, 140 page citations, 58 rows: aligned 35, differs 10, differs by
  design 4, no bearing 5, outside the books 4); multiscale PASS (4, 61, 36 rows: aligned 24,
  differs 6, differs by design 3, no bearing 2, outside the books 1); removal PASS (71
  citations, 36 rows); overlap PASS (58 citations, 33 rows). So every renumbered `file:line`,
  both lists of pages read and the three pins hold at this commit.
- **Every sentence the diff wrote about a page, read on its printed page** from the books' PDFs
  (the printed page is the PDF's less 16 and less 10): Rethinking pp. 8, 9, 49, 51, 97, 249,
  319, 499, 520 to 522, 554 and 555; BDA3 pp. 16 to 19, 150 and 245. Each is borne by its page.
  p. 9's sentence is said of the woodpecker and the neutrinos together, in a section on
  falsification that fits no model; p. 521's "Discrete error" gives each house a probability of
  a cat and uses it as the weight for averaging; p. 249 says the untrusted value of the outcome
  is usually zero; pp. 49 and 51 are a blood test and a significance test; p. 97 is a model
  adjusted in light of the data to a desired result; p. 319 is many analyses tried and one
  reported; p. 555 has the quoted sentence, "analyze the data as planned" and "document the
  changes and justify them", and is about a study; BDA3 p. 245 is the 2% chance of falsely
  finding cancer; pp. 16 to 19 are the false-match rate of record linkage, estimated with a
  mixture model. The chapters named are the pages' chapters.
- **The sentences about what the books do not have**, by a search of each whole text by page:
  the words false positive are not in the section on p. 521 (nor anywhere in Rethinking between
  p. 51 and p. 554); p. 249 is the first page of Rethinking that names occupancy models, and the
  only other in its text is p. 499 (the notes and the index aside). The false-detection word
  family gives the pages `planning/active/findings.md` lists for both books.
- **Each part's heading against the chapters its text cites**, by a script over the three
  alignment files the branch touched: the two headings round 1 found short now name every
  chapter their parts cite; the only one that does not is the pattern's "Is the optimiser
  believed?", which the instruction for this round gives as accepted.
- **The help sentences against the code and the logged run.** `multiscale_chisq()` tabulates
  the samples by their number of positive replicates within each number of replicates run, and
  sums the expected counts over the same samples; a site enters only through the fitted values,
  which a fit with no covariate makes one for every site. Multi-scale's rows of
  `research/recovery_gof.csv` read `holds` 0.045, `theta_differs` 0.02 and `p_differs` 1, each
  on 200 surveys of 40 sites, 5 samples and 6 replicates with none missing, so "the same number
  of samples at every site and of replicates in every sample" and "no more often" hold. The
  article's section "What does the goodness-of-fit check see?" says it and its table has the
  rate, as the help and NEWS say. The new paragraphs cite no work, and no anchor of
  `research/references.csv` gained a second line.
- **No digest moved.** With the package loaded from the source tree,
  `recovery_code_digest()` equals the bundle's digest for each of the five models.
- **`bar_refuses` against the code.** `data-raw/recovery_run.R` stops at lines 116 to 121, and
  the file's only writes are below them (lines 242 and 272).
- **`research/references.csv`.** The three corrected ranges (77 to 79; 146 to 149; 151 to 154)
  and the three left alone (lines 12 and 10; 41 to 44 of the simulator) name the lines they say.
- **Counts.** The pattern's ten `differs` rows are the ten its "In brief" now counts; the 16 and
  4 page citations `findings.md` lists as added sum to the pins; 4 and 23 rows were renumbered,
  by 5 and 7; `research/references.md`'s "two of the six ... the other four keep the verdict"
  matches the check's count of 4.
- **Issue states named by the diff** (GitHub, 2027-01-01): 33 and 70 closed, 38 and 107 open;
  81, 83 and the umbrella open until the pull request closes them; the owner's three answers are
  in the umbrella's body under the heading and date the plan names, and its author is the
  repository's owner. Overlap's header names 179 to 183, all open.
- **Other copies of the changed facts**, searched by the claim and not by the rows' names
  (a false or contaminated detection; a limit never loosened, a rule before its results; what
  the check does not see; counts of rows in words and digits) over `research/`, `R/`,
  `vignettes/`, `NEWS.md` and the project's own instructions: none left at the old verdict.
  `planning/backlog.md` still describes both issues as awaiting an answer; it is the sweep's
  record, as round 1 said.
- **Private text.** The branch's added lines were searched for home paths, scratch paths, host
  names, network addresses, email addresses, credential words, account names and private
  repository names: none found but the conventions repo's bare name in `planning/active/`,
  which the project's rule allows there.
- **One thing for the step still to run.** `planning/active/task_plan.md`'s last step lists what
  the pull request's body carries and does not list the pattern's heading left short of two
  chapters, which this round was told the pull request will name.

## Not checked

The test suite, `tests/testthat/test-references.R`, `R CMD check`, the planted defects and
`data-raw/references_check.R` (none run); the two hit counts the searches in `findings.md`
report (52 and 77); the two seeded statistics `findings.md` reports (1.982111 and 3.510723),
whose seed is not recorded; whether `devtools::document()` leaves no change (not run, since it
writes; the two changed paragraphs of each `man/` page were compared with their sources by
text).
