# Review round 1: branch `177-backlog-move-25-two-questions-the-reads`

Read at commit `4f6ae4c`, 2027-01-01 UTC. Origin's default branch had not moved past the
branch's merge-base (`96e2553`) when this was read.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "Do not edit files a long test run is reading", "An assertion
  that matches an interpolated value cannot see the claim around it", "A link to a repo-hosted
  artifact must be *tracked*, not merely present", "Extracted PDF text carries corrupted glyphs,
  and a tolerant parser turns them into wrong numbers", "Secrets in Committed Files" and
  "Credentials"; 18 headings not read.
- `code-check-r.md`: 6 headings read in full ("Inserting a helper between a roxygen block and its
  function rebinds `@export`", "Rscript reads a script as it runs, so never edit a script while a
  run of it is in flight", "A `data-raw/` script must load the source tree, not the installed
  package", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests",
  "Regenerated binaries churn git even when nothing changed", "`R CMD build` ships every
  top-level directory not in `.Rbuildignore`"); 138 not read.
- `code-check-shell.md`: 5 headings read, for the shell lines committed in
  `planning/active/progress.md` ("`git diff a..b` compares TIPS; a change on `a` shows up as the
  branch's", "`gh` CLI" (its longest bullets to their first 900 characters), "`gh api` prints an
  HTTP error's body on stdout and exits 1, ignoring `--jq`", "A failed `git fetch` leaves the
  comparison you make next reading stale refs", "Git plumbing calls whose default answers a
  different question"); 76 not read.
- `code-check-spatial.md`: no heading read (the diff uses no spatial tool); 103 not read.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** `research/bayesian_alignment.md:14` — the header the branch rewrote says
  "#38 and #33 are what is open". Issue 33 is closed on GitHub (closed as completed,
  2026-11-29T05:52:11Z; read through the REST API on 2027-01-01). Issue 38 is open. The same
  file's lines 476 to 478 say what #33 asked was measured at #70 and that building it is #107,
  which is open, so the header contradicts the file's own "What was measured". The clause was
  stale before the branch ("#38, #33 and #83 are what is open"), and the branch edited it and
  kept #33. `planning/active/findings.md:293` records this claim as checked against "both issues
  open on GitHub", which is false of #33, so the list of claims that terminates the branch's
  prose check holds one verdict that was not measured.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment.md:134` and `:264` — each part's heading
  lists the chapters its text cites, and the two parts this branch extended were not brought to
  their new citations. Line 134 still reads "(Rethinking ch. 12, 15; BDA3 ch. 22)" where the part
  now also cites Rethinking ch. 1 (pp. 8, 9), ch. 3 (pp. 49, 51) and ch. 8 (p. 249), and BDA3
  ch. 1 (pp. 16-19) and ch. 9 (p. 245). Line 264 still reads "(Rethinking ch. 3; BDA3 ch. 4, 10)"
  where the part now also quotes Rethinking ch. 17 (p. 555) and cites ch. 4 (p. 97) and ch. 10
  (p. 319). The same edit was made in the sibling file in this diff:
  `research/bayesian_alignment_multiscale.md:167` went from "(Rethinking ch. 3)" to
  "(Rethinking ch. 3, 17)". Measured by comparing, part by part, the chapters in the heading with
  the chapters of every page the part cites: at the merge-base ten of the pattern file's eleven
  headings named every chapter their part cites (the exception, line 205, is not this branch's),
  and at HEAD these two do not. The check does not read a heading's list, so nothing else will
  show it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** `planning/active/task_plan.md:233` — Part D's last, unticked step
  still says the pull request's body carries "the two stale counts in `research/README.md`".
  Line 91 of the same file says those counts no longer hold and that the body does not name
  them, and that is the true one: `research/README.md` gives 58, 36 and 36 choices, which are the
  counts the check printed for occupancy, multiscale and removal in this round's runs. The step
  is still to be run, so followed as written it puts a statement that is no longer true into the
  pull request's body. Line 70's bullet ("The pull request's body names it") is the copy line 91
  corrects; line 233 is the copy it missed.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found as written

Recorded so that a quiet area reads as read, not skipped.

- **The alignment check**, one model a call (no log written, tree left as committed): occupancy
  PASS (27 quotes, 140 page citations, 58 rows: aligned 35, differs 10, differs by design 4, no
  bearing 5, outside the books 4); multiscale PASS (4, 61, 36 rows: aligned 24, differs 6,
  differs by design 3, no bearing 2, outside the books 1); removal PASS (71 citations, 36 rows);
  overlap PASS (58 citations, 33 rows). So every renumbered `file:line`, both lists of pages read
  and the three pins hold.
- **Every page the diff cites without a quote, read on its printed page** from the books' PDFs:
  Rethinking pp. 8, 9, 49, 51, 97, 249, 319, 499, 519 to 523, 554, 555; BDA3 pp. 150 and 245, and
  pp. 16 to 19 by their hits. Each sentence the diff wrote about a page is borne by it: p. 9's
  sentence is said of the woodpecker and the neutrinos together; pp. 8 and 9 fit no model;
  p. 521's section "Discrete error" gives each house a probability of a cat and uses it as the
  weight for averaging, and does not hold the words false positive; p. 249 is the book's first
  mention of occupancy models (a search of the whole text finds the next on p. 499) and says the
  untrusted value is usually zero; pp. 49 and 51 are a blood test and a significance test; p. 97
  is a model adjusted in light of the data; p. 319 is many analyses tried and one reported;
  p. 555 has the quoted sentence, "analyze the data as planned" and the documented change; BDA3
  p. 245 is the 2% chance of falsely finding cancer; pp. 16 to 19 are the false-match rate of a
  mixture model for record linkage. The chapters named are the pages' chapters.
- **The help sentences against the code.** `multiscale_chisq()` tabulates samples by positive
  replicates within each number of replicates run and sums expected counts over the same
  samples; no site enters the table. Probed on one survey of 40 sites, 5 samples and 6
  replicates: the statistic was 9.094451, 9.094451 with the same fit on the samples dealt to
  other sites at random, and 9.094466 after a refit of the dealt survey (psi and theta moved, p
  did not). Multi-scale's rows of `research/recovery_gof.csv` read `holds` 0.045, `theta_differs`
  0.02 and `p_differs` 1, each on 200 surveys of 40 sites, 5 samples and 6 replicates, so "no
  more often" holds, and the article's table has the rate. `man/` matches the roxygen text; the
  two files lint clean and the longest added line is 95 characters.
- **`bar_refuses` against the code.** `data-raw/recovery_run.R` lines 116 to 121 stop above every
  write, with no argument or variable that overrides the stop. `recovery_refused()` on made-up
  summaries: a standard design inside the bar FALSE, one with a bias of 0.03 TRUE, one with an
  error TRUE, a hard design that misses with errors FALSE. The bar's comment in `R/recovery.R`
  dates it to the first model's plan gate.
- **`research/references.csv`.** The three corrected line ranges (77 to 79; 146 to 149; 151 to
  154) and the three left alone (lines 12 and 10; 41 to 44 of the simulator) each name the lines
  they say. The file still parses to 150 rows of 8 columns.
- **Counts in `planning/active/findings.md`.** Words outside tables are 5,344, 2,848 and 2,998
  (4,865, 2,759 and 2,995 at the merge-base), as written. The 16 and 4 page citations added by
  hand sum to the pins. The files listed as moved on the default branch since the park are the
  files `git diff --name-only` prints. The owner's three answers are in the umbrella issue's body
  under the heading and date the plan names. The false-detection word family, searched by page in
  both books, gives the pages the file lists.
- **Other copies of the changed facts.** A search of `research/`, `R/`, `vignettes/`, `NEWS.md`
  and the check for the two rows' names, the verdict's words, "help pages" and "second statistic"
  found no copy left at the old verdict outside what is listed above. `planning/backlog.md` still
  describes both issues as awaiting an answer; it is the sweep's record and the branch does not
  edit it.
- **Private text.** The branch's added lines were searched for home paths, host names, network
  addresses, email addresses, credential words and private repository names: none found. The one
  repository named bare in `planning/active/` is the conventions repo, which the project's own
  rule allows there.

## Not checked

The test suite, `R CMD check`, the planted defects and `data-raw/references_check.R` (none run,
as instructed); the two hit counts the searches in `findings.md` report (52 and 77), which depend
on the exact patterns used; the two seeded statistics `findings.md` reports (1.982111 and
3.510723), whose seed is not recorded, though the property they show was reproduced on another
survey.
