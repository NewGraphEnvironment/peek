# Review round 1b: meaning, the two research files (#69)

Reviewed at `499c2dc` in a clone (`scratchpad/r1read/peek`), 2026-11-25, 16:17 to 16:34 UTC.
The clone is as committed again (one log the check rewrote was restored with `git checkout`).

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped); and in full
  "Documentation Staleness", "An assertion that matches an interpolated value cannot see the
  claim around it", "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns
  them into wrong numbers". 21 headings not read (12 stand-alone rules, 6 Security, 3
  Spreadsheets and PDFs).
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed
  package", "Rscript reads a script as it runs, so never edit a script while a run of it is in
  flight". 130 not read (my focus is the two research files' meaning, not the scripts).
- `code-check-shell.md`: "A verification command can be shadowed by a shell function or alias".
  74 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).
- The index was read in full.

## What was checked, and came back sound

- **The pattern file, rows.** 53 rows before and after, the same ids and verdicts (31, 9, 4, 3,
  6). Eight rows' text changed; each new clause is the old prose's and true of its source
  (`closure` 0.029 and 0.033 and 0.1175 in `recovery.csv`; `falling_p_by_pass` four rows
  `meets_bar` TRUE; 200 surveys a scenario in `recovery_gof.csv`). No row's line moved (nothing
  under `R/` or `tests/` changed).
- **The pattern file, prose.** Every bold verdict in a "Where it stands" paragraph matches the
  verdict of the row it names in backticks. No `file:line` is left outside the table. Numbers
  and issue numbers that left: `0.999`, `0.492`, `0.348` (in #18's archive README,
  "Measurement"), `0.2835` (the moved starting list), fourteen line numbers, `#8` (below).
  The five page citations that left are as `findings.md` says, and every page is still cited.
- **What left, against the places named.** The starting list is in the archive word for word
  (`/usr/bin/diff`: only the heading and a note differ). The four model paragraphs are in the
  bodies of #11 to #14 (#13 and #14 whole; #11's body says more; #12's lacks one clause, that
  its logged run refuses on a standard design, which `bar_errors_left_out` holds for every
  model). Both quotes that left are in #13's body. `research/recovery.md`, "A penalised fit",
  has the penalty and the three scales, and the numbers "What was measured" gives are its
  table's.
- **The multi-scale file, code.** All 37 rows read against their line and the function round
  it: true. Counts: 37 rows, 26 under a pattern name, 11 its own; 25 of the 26 share the
  pattern's verdict and the 26th is `standard_rule`; every row that differs has a pattern name.
- **The multi-scale file, numbers.** Each is said of the right design and quantity
  (`recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv`, `recovery_starts.csv`,
  `recovery.md`).
- **The second start.** "Almost never ends elsewhere" rests on the share of fits kept from the
  data's start, which is one direction only. Measured both ways for this review: 300 surveys of
  each of the five standard designs, both starts run as `multiscale_core()` runs them. The two
  ends differ by at most 7.5e-09 in log-likelihood, in either direction, on every survey. The
  sentence holds.
- **The books.** All 28 pages opened (`pdftotext -layout`). The four quotes are on their pages
  and used for what the passage means: p. 146 is the sufficient statistic as a test statistic,
  p. 261 log densities, p. 312 the derivatives in Newton's method, Rethinking p. 169
  non-identifiability. BFGS is on p. 313, `log_sum_exp` on Rethinking p. 211. Both books' full
  text searched: no "multi-scale" occupancy, no eDNA, no closure; Rethinking names occupancy
  models on p. 499.
- **`CLAUDE.md`'s paragraph and "The models".** True of the check as it stands (`reviews`,
  `models`, `pattern`, `pattern:<row>`); #80 exists; the store's md5 on this machine is the
  `a607e293…` the new file's header gives.

## Findings

- **[bug]** `data-raw/logs/bayesian_alignment/20261125_i69_bayesian_alignment_check.txt:39` —
  the committed log is not of the committed file. It records
  `research/bayesian_alignment_multiscale.md md5 2e15706a909e934a3bf5a4d893bbecc3` at commit
  `7db90b1`, with quotes on lines 65, 85, 91 and 128. The file at HEAD is
  `c37059138800625e71b5316218835ff0`: `499c2dc` edited its header after both logs were
  committed, and the quotes are now on lines 66, 86, 92 and 129. So
  `planning/active/findings.md:420`, "The logs committed are of the final files", is untrue of
  this file, and the planted-defects log's clean run of "the second model's own file" is of
  the earlier bytes too. Ran `Rscript data-raw/bayesian_alignment_check.R` in the clone at
  HEAD: PASS, and it rewrote 7 lines of the log (date, commit, md5, four quote lines). Nothing
  fails; the evidence is one commit behind what it is said to hold. Run both again from the
  final tree and commit them last.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[fragile]** `research/bayesian_alignment_multiscale.md:76` — "The documentation says so."
  (that the statistic cannot see theta that differs among sites). Neither help page says it.
  `?pk_diag_gof` describes the multi-scale statistic and says the check "has little power to
  see some failures", naming only a state that changes between visits; `?pk_fit_multiscale`
  says nothing of it; NEWS has only the stopping pattern. The article says it
  (`vignettes/multiscale.Rmd:1038`, "It does not see DNA that is commoner at some sites than
  others"). In this file "the documentation" is the function's (`design_from_kept_data`,
  `visits_independent`), so a reader looks there. True instead: the article says so; the help
  pages do not. #81's body, filed by this read, repeats it ("which the article, the help page
  and `research/recovery.md` already say") and its option 2 ("the documentation keeps saying
  what the check does not see") rests on it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_multiscale.md:10` — "every quote, page, row and
  number held by `data-raw/bayesian_alignment_check.R`". The pattern file's header claims
  quote, page and row only, and the check's own header says a number is read only at three or
  more decimals, against a pool. Planted in a copy: "35, 40 and 60 sites" to "35, 45 and 80",
  "missed the bar at 40 sites and met it at 100" to "50 ... 200", "at 99 simulated surveys
  each" to "at 59", and "+0.008 ... 0.943" to "+0.003 ... 0.962" (other cells of the pool, the
  known limit). `MD=<copy> Rscript data-raw/bayesian_alignment_check.R multiscale` printed
  PASS. True instead: a number to three or more decimals is held to the pool of CSV cells; the
  rest are held by the read.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_multiscale.md:42` — "theta that differs among
  sites, the one kind of misfit this model's second level adds". Nothing measures or argues
  "the one kind", and the file's own first question names another: detection that differs
  among samples, which exists only because there are samples, and which the check sees
  (1.000). Theta that differs among a site's samples (the help page's own `theta = ~litres`)
  and samples of a site that are not independent are second-level misfits too, and neither
  was measured. The "Claim by evidence" table has no row for this sentence. True instead:
  theta that differs among sites is a misfit the second level adds and the one measured that
  the statistic cannot see. #81's opening line carries the same phrase.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `planning/active/findings.md:282` and `:290`, `planning/active/progress.md:75`,
  `planning/active/task_plan.md:172` — four accounts of how the passages were found, which
  cannot all be true, and the new file's "Produced by" (line 7 to 10) rests on one of them.
  `findings.md:282`: "the store's search was tried first, on six topics ... Those gave pages
  (BDA3 pp. 146, 261, 312, 313 and 89; Rethinking pp. 169, 211 and 518)". `findings.md:290`,
  added by `499c2dc`: "The store was searched once ... and returned BDA3's chapter 6 with no
  page", and three lines on, "Its rows carry no page". `progress.md:75`: "the store was tried
  on six topics". `task_plan.md:172` is ticked: "Find each passage in knowledge's `statistics`
  store". The last commit corrected the header and left the three earlier statements. If the
  six topics were searched in the PDFs' text, lines 282 to 287 and `progress.md:75` should say
  so, and the box should say what was done.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[fragile]** `research/README.md:19` — "37 choices ... each with its line, a verdict and a
  page". Four of the 37 rows cite no page: `design_from_kept_data` and `recovery_gof_off` (no
  bearing), `visits_independent` and `no_false_positive` (outside the books). The row above it
  says it rightly of the pattern file: "a page where the verdict is about the books".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_multiscale.md:214` — "Every number is the logged
  run's, or `data-raw/multiscale_samples.R`'s where a sentence names that script." The row
  `standard_rule` (line 191) gives "+0.035", which is that script's (the check's entry says so
  in `numbers_other`), and its sentence names no script: "a later one put four surveys ...".
  The same for "35, 40 and 60 sites" at line 148, "a later measurement". Only line 137 names
  the script. True instead: name the script in the row, or say "where a sentence says a later
  measurement".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_multiscale.md:103` — "with an uncentred polynomial
  of a covariate far from zero both starts stop short, and the checks say so on every such
  fit". The measurement is one construction: `psi ~ x + I(x^2)`, x drawn around 30, 120
  surveys, by hand, where the kept fit failed the Hessian check in 120 of 120
  (`research/recovery.md`, "The two starts"). The same section has an uncentred quadratic on a
  covariate around 10, where the data's start was kept in 1 of 150 and what the checks said is
  not recorded. "Every such fit" reads as every fit of that kind. True instead: "in each of the
  120 fits measured, with x around 30". The "Claim by evidence" row marks it yes on the 120.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `research/bayesian_alignment_multiscale.md:147` — "at the least site detection
  the rule allows". The four surveys have a site detection of 0.808; the least the rule allows
  is 0.8. `research/recovery.md` says "at the rule's floor on site detection, 0.808 against
  0.8". The new wording is exact where its source is approximate. True instead: "at the rule's
  floor on site detection (0.808 against 0.8)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment.md:399` — a fact left with no row holding it,
  where `findings.md:158` names `state_summed_out` and `no_site_state` as its keepers. The old
  prose: "The likelihood is unmarked's, with the state summed out; in peek's own code the
  mixture is in the expected counts of the goodness-of-fit statistic
  (`R/pk_fit_occupancy.R:494`)". Line 494 is `sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))`
  inside the statistic. The row says only "A history with no detection is absent or missed,
  the state summed out: a mixture", so its anchor now reads as the likelihood, which it is
  not, and the new file's lead sends the reader to the row for "what the code does, and the
  line that does it". Rule 3 of the consolidation asks for such a fact to be written into the
  row first.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `planning/active/findings.md:208` — "the six facts written into rows" is one
  short, and the account of changed rows is incomplete. `falling_p_case`
  (`research/bayesian_alignment.md:405`) changed from "a value for each pass brings it inside
  the bar" to "brings every quantity inside the bar". It is neither in the "kept by" table's
  note for that group (`:165`) nor in "Row text that changed for rule 4, with no fact moved"
  (`:186`). The new text is the old prose's and true: all four rows of `falling_p_by_pass` in
  `research/recovery.csv` meet the bar. Seven facts, eight rows changed.
  - **Rule:** code-check.md "One fact derived twice"

- **[fragile]** `planning/active/findings.md:151` (the table of what left) — smaller things in
  the old file that are in neither the new file nor a place the table names. None changes a
  verdict.
  - The header's "its rows outside the two books go to #8", and "(#8)" twice more. `#8` is no
    longer in the file; the new "Limits" points to `research/references.md` (#60) for the same
    topics, so the pointer is superseded and not lost, but the table does not say so.
  - "and the gate's decision on covariates says nothing of pooling" (borrowing strength). The
    row `no_pooling` keeps why the term was refused and not this clause.
  - "on the six standard designs" became "on standard designs" in `interval_wald_logit`.
  - "(BDA3 ch. 4, p. 96 names the bootstrap and sets it aside)": the row has "names the
    bootstrap only".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Not findings, for the merge

- The bodies of #11, #12, #13 and #14 each open their paragraph with
  "(`research/bayesian_alignment.md`, "What this means for each model" ...). Read it before
  this issue's plan." The section is gone after this branch, and "The models" now points back
  at those bodies. The four lead-ins want a word when the pull request merges.
- `CLAUDE.md` gives #21 as 2026-11-20 (the issue closed 2026-11-20T03:27Z) and the pattern file
  gives "(#21, 2026-11-18)". Both stood before this branch.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round1b.md
