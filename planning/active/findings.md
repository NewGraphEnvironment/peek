# Findings — Backlog move 25: two questions the reads against the books left (#177)

## Issue context

**If we do it:** a user of `pk_fit_multiscale()` reads in its help what its goodness-of-fit check cannot see, and two rows of the alignment read carry a verdict their pages bear out. **If we never do:** the help stays silent where the article is not, and both rows keep a verdict that predates the passages found.

Move 25 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 25.

**Waits on:** no other move.

## Batch 30: Two questions the reads left

**Why here:** both turn on the same two alignment files, and one run of the alignment check serves both

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/references.csv`, `research/references.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_multiscale.Rd`, `NEWS.md`

#81: multi-scale's goodness-of-fit check does not see DNA that is likelier in some sites' samples than in
others': in the logged run it rejected 2% of such surveys and 4.5% of sound ones. The article says so and
the two help pages do not. #83: two rows of the pattern's file, a false detection and a run that refuses
to write a result, keep a verdict given before the passages #83 lists were found; multi-scale's file has
the first of them too. A help line moves no model's digest, so the suggested answer costs no logged run; it
does move the lines that the two alignment files and `research/references.csv` cite, so those rows are updated and the
check is run with its planted defects. `research/references.md` counts six rows as outside the books, which a
changed verdict makes stale. A new page or quote changes the counts the check pins for each file. #83 reads each
passage on its printed page before its verdict is written. The reads of #56 and #80 meet the same question, a rule
fixed before its results, so whichever is second reads the first's verdict.

**Gate:** for #81, a sentence in `?pk_diag_gof` and `?pk_fit_multiscale` (suggested), or a second statistic,
which is measured first and costs multi-scale's logged run, so it is split from this move as an issue of
its own. For #83, the verdict of each row, from the options in its body, which the plan puts to the owner with the
passages beside them.

Members: #81, #83.

| issue | title |
|---|---|
| #81 | Multi-scale occupancy's goodness-of-fit check cannot see theta that differs among sites: a second statistic, or one as now |
| #83 | Two verdicts of the alignment read, with pages found since: a false detection, and a rule that refuses a result |


## What the planning session measured (2026-12-31, at `1f97127`)

### The check as it stands

- `Rscript data-raw/bayesian_alignment_check.R` on the default branch's tip: PASS for all three
  models in 10 seconds, on a machine with both books' PDFs. Quotes 25 (pattern), 4 (multi-scale),
  4 (removal); page citations 124, 57, 71, as the entries pin them.
- Rows with the verdict `outside the books`: six in the pattern file (`optimiser_code`,
  `gof_refit`, `gof_chat`, `bar_refuses`, `no_false_positive`, `visits_independent`), two in
  multi-scale's (`visits_independent`, `no_false_positive`), two in removal's
  (`optimiser_not_run`, `visits_independent`).
- The planted-defects runner reads each model's pins from the check, so a changed `n_pages` or
  `n_quotes` needs no edit there. It runs from the tree as committed. Its last full log
  (2026-11-28) had 118 defects. How long it takes was not measured.
- The logs' README does not list each run's log, so the two new logs need no line there.

### What a help line moves

- The recovery digest: nothing. `R/recovery.R` digests each source file "parsed and deparsed, so
  a comment or a blank line changes nothing".
- The check's word counts (`mentions`): nothing. `code_lines()` drops every line that starts
  with `#`, a roxygen line included.
- Cited lines: the pattern file's rows `gof_alpha` (`R/pk_diag_gof.R:82`), `gof_refit` (`:114`),
  `gof_p_value` (`:123`) and `gof_chat` (`:125`); twenty-four rows of multi-scale's file cite
  `R/pk_fit_multiscale.R`, and one of them (`visits_independent`, line 11) sits above
  `# Diagnostics`. Removal's file cites neither.
- `research/references.csv`: two rows anchored in `R/pk_diag_gof.R` and four in
  `R/pk_fit_multiscale.R`. Five of the six name lines in their prose (the references entries at
  lines 72 to 74, 139 to 142 and 144 to 147, and a line beside two anchors). The anchors
  themselves are text, held to one line each by `tests/testthat/test-references.R`.
- Two rows of `research/references.csv` are anchored on lines of `research/references.md`'s
  table: the rows that begin `no_false_positive` and `bar_refuses`.

### Where the tree names #81 and #83 today

- `research/bayesian_alignment.md`: the header (line 10), "Is not detected the same as absent?"
  (line 157), the rows `bar_refuses` (line 396) and `no_false_positive` (line 413), and "Limits
  of this review" (line 470).
- `research/bayesian_alignment_multiscale.md`: the header (line 7), "Can the check see what the
  model adds?" (lines 91 to 93, with "the help pages do not"), and the rows `gof_statistic`
  (line 218) and `no_false_positive` (line 227).
- No file under `R/`, `vignettes/`, `data-raw/` or `tests/` names either.

### The article's sentence the help would follow

`vignettes/multiscale.Rmd`, "What does the goodness-of-fit check see?": "It does not see DNA
that is commoner at some sites than others. The check counts positive replicates within a
sample, and those say nothing about how samples differ among sites."

The measured rates, multi-scale's rows of `research/recovery_gof.csv` (40 sites, 5 samples, 6
replicates, 200 surveys, 99 simulated surveys each): `holds` 0.045, `theta_differs` 0.02,
`p_differs` 1.

### The passages #83 lists, searched for

A search of each printed page's text for the phrase #83 quotes, not a read of the page:

| book | page | found |
|---|---|---|
| Rethinking | 8 | "mistaken confirmations (false positives) and mistaken disconfirmations (false negatives)" |
| Rethinking | 9 | "rendering both true-detection and false-detection plausible" |
| Rethinking | 49 | a blood test's false positives |
| Rethinking | 51 | "That's the false-positive rate, like the 5% of conventional significance testing" |
| Rethinking | 97 | the box on p-hacking, "adjusting the model and the data to achieve a desired result" |
| Rethinking | 249 | "occupancy" detection, named |
| Rethinking | 319 | "In p-hacking, many justifiable analyses are tried, and the one that attains statistical significance is reported" |
| Rethinking | 499 | "An entire category of models, occupancy models" |
| Rethinking | 521 | "15.3.2. Discrete error", "These ki values replace the parameter k in the previous model, becoming the weights for averaging over our uncertainty" |
| Rethinking | 554 | "false positives" beside Popper; the page is mostly on false discoveries |
| Rethinking | 555 | "If you are not designing your analysis before you see the data", "Pre-plan your research together with the statistical analysis", "If you must change the plan, that's fine. But document the changes and justify them." |
| BDA3 | 16 to 19 | the false-match rate of record linkage |
| BDA3 | 245 | "a 2% chance of falsely finding cancer if the tumor is actually benign" |

BDA3 p. 150 was not searched; the pattern file already cites it.

### Other sessions on the same files

- Move 28 (#56, activity overlap against the two books) was claimed for another session on
  2026-12-31, one minute after this move. It is in the same lane, waits on nothing, and edits
  `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R` and the logs folder.
- Move 26 (#65) is in flight on `research/recovery.md`, which this move does not edit.
- No pull request was open on the repository when this plan was written.

### Packages

The check of installed first-party packages found the package that reads the electrofishing
files behind its release on the planning machine (0.19.0 installed). Three fish-reader tests
skip below 0.22.0. This move edits nothing they read.

### After the plan review (2026-12-31)

- Words outside tables: the pattern file 4,838, multi-scale's 2,759, removal's 3,221.
- The check counts 56 rows in the pattern file and 36 in multi-scale's; `research/README.md`
  says 55 and 37. Noticed, not changed here.
- Move 26's parked plan (its branch is on origin) edits a line of `R/pk_fit_multiscale.R`, the
  three alignment files and two sentences of `research/references.md`, and commits an alignment
  log.
- Of the references rows that name lines of the two files under `R/`, three name lines below
  the new sentences (72 to 74, 139 to 142, 144 to 147).
- The planted-defects runner prints its log and writes no file. A run of the check for every
  model on a branch named for an issue writes that branch's log of the day; a run of one model
  writes none.
- `recovery_refused()` in `R/recovery.R` is what `data-raw/recovery_run.R` reads before it
  stops with "nothing was written".
