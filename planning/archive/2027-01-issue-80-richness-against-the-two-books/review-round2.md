# Review round 2 of #80: round 1's fixes against their sources, and the rest of the file

Read at `f6f42de`, in a clone of the branch; base `d7df1aa`. `Rscript data-raw/bayesian_alignment_check.R`
ends PASS on the five models there (richness: 36 rows; aligned 15, differs 9, differs by design 3, no
bearing 8, should change 1; 17 settings, 5 quotes, 77 citations, 21 numbers).

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`: 6 headings read, 138 not: "A `data-raw/` script must load the source tree, not
  the installed package"; "`paste()` with a zero-length argument returns length ONE, not zero";
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight";
  "Numeric routines that err at their edge, and `round()`"; "Long non-ASCII text makes base R
  extraction crawl"; "Moving prose into a code chunk hides it from tools that scan the document".
- `code-check-shell.md`: 3 headings read, 78 not: "Git plumbing calls whose default answers a
  different question"; "A verification command can be shadowed by a shell function or alias";
  "`grep -c` prints the count AND exits 1 when it is zero".
- `code-check-spatial.md`: none read, 103 not (the diff uses nothing spatial).
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and 3
  more: "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the
  claim around it"; "A link to a repo-hosted artifact must be *tracked*, not merely present". 22 not
  read.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** `research/bayesian_alignment_richness.md:219` (row `unit_is_visit`) — inside
  round 1's fix. "the estimates lie further apart, ..., and further from the truth, a root mean
  square error of 6.1 and 11.4 against 4.7 and 8.9". The four numbers are the bundle's `rmse` and
  are right. "Further from the truth" holds by that one column and is reversed by the two others
  the same bundle carries for the design with 15 sites: `inst/vignette-data/units_richness.rds`,
  `cells`, `repeat_few`: `mean` 29.06 with a site as the unit against 24.13 with a visit (`bias`
  -0.94 against -5.87, truth 30), and `closer`, the share of surveys in which that form's estimate
  is the closer of the two, 0.606 for the site against 0.393 for the visit. With 60 sites all three
  agree (`bias` 1.36 against 0.25, `closer` 0.4955 against 0.498). The article gives the root mean
  square error with that caveat (`vignettes/richness.Rmd:857` to 858, "their root mean square error
  is larger though the pooled one is the closer in most surveys of 15 sites"), and its `stopifnot()`
  asserts both. The fix took the gloss from round 1's sentence ("`rmse`, which is distance from the
  truth") and not from the bundle's other columns, so the row now reads as a site being the worse
  unit on accuracy at both sizes.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:35` ("In brief", "What stands") —
  a copy round 1's fix left. "The one assumption a design breaks, units drawn on their own, is
  measured both ways." "Both ways" is the row `unit_is_visit` (its own words: "fits the same 2,000
  surveys of each of those two designs both ways"), whose verdict the head commit changed from
  aligned to differs, with "Neither form is the book's model of a cluster sample". The brief still
  lists it under what stands, and "Where it differs" (lines 37 to 42) names no difference on the
  cluster sample: of the nine rows marked differs it speaks for `unseen_counted`, `gof_none`,
  `designs_on_chosen_cells` and `sample_checks`. The measurement stands (`units_not_independent`,
  aligned); that the second way is not the book's model is in the row alone.
  `planning/active/findings.md:736` to 741 records a search for copies of the exercise's account
  and none for copies of this row's verdict.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:109` to 111 ("so its interval
  starts above the species observed wherever the estimate adds any, and a survey that has found
  every species, where the estimate still adds one, gets an interval wholly above the truth"; the
  second clause is inside round 1's fix) and line 203 (row `interval_from_observed`, "wherever its
  estimate adds any") — true of the interval before iNEXT rounds it, and not of the one iNEXT
  returns, which the same row says is rounded to 3 decimals. Run from the package root:
  `Rscript -e 'print(iNEXT::ChaoRichness(c(40, 1, rep(2, 25), 10, 12), datatype = "incidence_freq"))'`
  prints `Observed 28`, `Estimator 28.02`, `95% Lower 28`, `95% Upper 28.998`: the estimate adds
  0.02 and the lower end is the species observed, so a community of 28 is held. At another level it
  takes few species:
  `iNEXT::ChaoRichness(c(40, 1, rep(2, 6), 10, 12), datatype = "incidence_freq", conf = 0.999)`
  prints `Observed 9`, `Estimator 9.081`, `99.9% Lower 9`. It needs one species detected in exactly
  one unit and many in exactly two (about 22 or more at the default level), which no survey of
  round 1's probes had (102 of 102, 1,295 of 1,295) and which my redraw of the record's 4,000
  small surveys did not reach either (1,569 of 1,569 above). An edge, and the sentence's
  quantifier is what it breaks.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `planning/active/findings.md:714` to 746 (section "Phase 6, round 1 of the
  review") — three things its account has that the round files and the head commit do not bear.
  (a) The counts by kind are 7, 1, 2, 1 and 1, which is 12, beside "10 findings" and "3 findings"
  at line 704 to 705 and the commit message's thirteen. The seventh item of "A sentence wider than
  its source (7)" folds two of `review-round1b.md`'s findings into one (its second, on "data of the
  kind this estimate uses" at the section, and its third, on "ends in a check" at row `gof_none`),
  so that kind holds 8. (b) Line 736 to 739 says the copies of the exercise's account were found
  "by a grep for "exercise" and "answer" over the research files", and lists the research index
  among them. The index's row as it stood before the head commit (`git show HEAD -- research/README.md`)
  has neither word: its phrase was "where the books do count what was never seen". (c) The list of
  sentences reworded, "for the next round's reader" (lines 743 to 749), leaves out three the head
  commit also reworded in `research/bayesian_alignment_richness.md`: "What this is not" (line 48),
  the sentence under "The questions, one at a time" (line 53) and the first of the limits (line
  239). Each was shortened and none changed in what it says.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and holding

Listed so a later round need not redo them; each was walked to its page, cell, run or archive line.

- **The exercise**, BDA3 pp. 349 to 350 read whole, against the brief (line 38 to 39), the section
  (lines 75 to 83), rows `unseen_counted` and `gof_none`, `research/references.md`'s paragraph and
  the research index's row: the data (species observed exactly k times, by animals caught), the
  model (a rate for each species, the rates from one distribution), and what is asked in the order
  asked (an interval for the species a further catch would add, a check of the fit, the sensitivity
  of that inference to each assumption) each say what the page says. The quotation is part (d)
  word for word. BDA3 p. 211 read whole for `unit_is_visit`'s new sentences and verdict: the page's
  principle is a parameter for each level, and its example models both levels. BDA3 pp. 59, 80 and
  233 each set one unknown count with a prior, as "Other passages found" says.
- **Code, run**: the third form's condition (none in exactly one unit, or one and none in exactly
  two) against iNEXT's source and a fit; iNEXT's lower end where no species is added, at the
  species observed or above them in 2,415 of 2,415 such small surveys with a variance; the record's
  4,000 small surveys made again from its seed and its way of drawing, 16 with no interval, each
  with no species in exactly one unit; a value of 2 and of 0.5 refused, one unit and no detection
  refused, a logical matrix taken. The variance can also come out below zero with one species in
  exactly one unit and none in exactly two (3 units, incidences 1 and ten of 3), which the row's
  general sentence covers and its count of 16 does not claim.
- **Cells**: `cover + upper_below` is 1 and `no_interval` 0 in all 32 rows of
  `research/recovery_range.csv`; `many_rare` at 60 units has `mean` 15.12, a share of 0 under the
  coverage floor and `bias_rest` below `bias`; the bundle's `sd` (5.99, 11.34, 4.73, 6.75) and
  `rmse` (6.14, 11.38, 4.74, 8.94) round to the eight numbers the row gives.
- **The archive of issue 14** against the section on the range: the bar at the gate was a bound's
  (decision 7), missed on all three first standard designs by its coverage half (its findings,
  "Decision 7's bar is missed"); after the prototype, decision 19 (a count's bar, the interval from
  the species observed, a range by a rule) and decision 20 (sample coverage's interval dropped);
  after the range run, decision 27; after the first recovery run, `repeat_few`, "adding one on a
  result chooses nothing".
- **Headings and tallies**: each of the seven sections' lists of chapters is the chapters it cites;
  the table's verdicts counted by hand are 15, 9, 3, 8 and 1; no copy of "aligned 16, differs 8" is
  left but the dated one under "The file as first whole"; 12, 17, 4 and 27 make 60, and the overlap
  file's 11, 14, 7 and 28. No row marked `no bearing` cites a page.
- **Limits**: the check fails when a cited line moves (a line added at the top of
  `R/pk_fit_richness.R` in the clone: 18 problems, then restored); `list(` is a whole line of
  `R/recovery-richness.R` five times and the line of `recovery_false_alarm` a whole line of its
  file four times; the two numbers of `numbers_other` are in no pool and the other two in the
  pool by other cells, by `planning/active/enumeration/numbers_pools.R`.
- **The three issues** (#187, #188, #189) read for a copy of any sentence round 1 corrected: none;
  #188's table walked to `research/recovery.csv` and `research/recovery_flags.csv` again.
- **Private text**: the diff's added lines (the two round-1 files among them) and the nine commit
  messages searched for home and scratch paths, host names, ssh, tunnel and port text, addresses,
  links, `name#N` to other repositories, and bare names of private repositories as words. Nothing
  found but the conventions repository's bare name once, in `planning/`, where it may stand.
