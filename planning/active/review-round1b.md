## Checklist read

All 97 entries of pairs.txt; the ten new files (research/recovery.md and the nine recovery_*.md) whole; all the prose of old_recovery.md (table rows skipped), with the sources behind suspected losses checked in data-raw/logs/recovery_run/README.md, planning/archive/, R/ and tests/.

## Findings

Meaning changed (claim now false or a reason gone)

- **[severity: bug]** research/recovery_search.md:140-141 — Scope lost. Old (occupancy's paragraph, "Four kinds of formula are searched as written ..."): "**None** was found short of its best fit with every check passing", where "None" meant fits of those four kinds. New: "**No occupancy fit** was found short of its best with every check passing." That is now a claim about every occupancy fit, and the same file contradicts it (lines 39-43: 119 of 120 short, including all 89 with no failed check; lines 51-53: short in 31 of 103 at the default stopping rule). It should say "No occupancy fit of these four kinds".
  - **Rule:** none

- **[severity: bug]** research/recovery_multiscale.md:167-168 — False pointer. Old: "Measured for this model here; for occupancy it was measured in #18's review." New: "Measured for this model here, and for occupancy apart from this (`research/recovery_occupancy.md`)." recovery_occupancy.md holds no measurement of bias or coverage when replicates or visits stop at a positive; its stopping text is about the goodness-of-fit check only. The measurement is in #18's archive (planning/archive/2026-11-issue-18-bayesian-alignment/README.md: "the fit was sound (200 surveys: occupancy 0.505 against 0.5, coverage 0.945)"). Restore "in #18's review".
  - **Rule:** none

- **[severity: bug]** research/recovery_occupancy.md:288-292 — Condition and reason cut. Old: "Calibration adds a check, not a second measurement. **Where a design's truth is the probability of the state the simulator drew, calibration has the bias's expectation and more noise**; what it adds is the simulator's own states ..." New drops the bold sentence, so "not a second measurement" reads as holding on every design. The table above shows it does not on `closure` (bias +0.355, calibration -0.163). The same paragraph also lost the middle step of why the plot was dropped: "so the sites 'given 0.3' hold the species at the constant, and the plot would read as miscalibration". As written, "estimation error, so the plot would read as miscalibration" does not follow.
  - **Rule:** none

- **[severity: bug]** research/recovery_richness.md:74-77 — A reason and the current rule of a check were cut, not run history. Old, after "... where two or more were detected in exactly one.": "The second was two rows at first, one for each count, each failing at 0; the range run showed both failing on the best surveys, where nothing is left to find (in every survey of 600 units and more with equal detection, each of which was estimated exactly), **so the check now fails only where the estimate uses its second form.**" None of this is anywhere in the new file. "The first as written at the gate" now implies the second was changed, and never says how or why; no sentence says when `seen_twice` fails (R/pk_fit_richness.R:229 still has that rule), although lines 285-286, 359-362 and the flags table report its failure rates.
  - **Rule:** none

- **[severity: bug]** research/recovery_guards.md:85-88 — Scope lost, making a general claim false. Old said this of rows whose tests include the bundle's ("The first of the four **names the bundle's tests too**, where any edit to a source reddens the digest test"; "Two rows **now do**"; "the row that holds coverage against 1 **now runs them**"). New: "**A row that edits a file a bundle's digest reads also turns the digest test red** ... [the four listed] are such." A row runs only the tests named for it (line 5), and nearly every row edits a file under `R/`, so most digest-file edits turn no digest test red. It should say "A row that names a bundle's tests and edits a file its digest reads". "Are such" also reads as the complete list, and data-raw/logs/recovery_run/README.md names more such rows added by #92.
  - **Rule:** none

- **[severity: bug]** research/recovery_multiscale_rule.md:234-238 — Referent lost. Old: "this file said ... that **the miss** came with two samples a site and not with the site detection. At 10,000 surveys, with the states held, it comes with both." New says the first script put these surveys **inside** the bar, then "the miss comes with **that site detection** and not only with two samples a site". No miss has been mentioned in the bullet and no site detection has been named (the old context is 0.808). The reader cannot tell which surveys miss, or that the first measurement was overturned.
  - **Rule:** none

- **[severity: fragile]** research/recovery_occupancy.md:121-130 — A condition of the two-machine comparison was dropped. Old: "the same R, unmarked and BLAS" on "macOS 26.6.2" and "macOS 15.6.1", with the open cause "the OS **and the Accelerate it ships**, or the CPU". New keeps "same ... BLAS" and says "differ in OS and in CPU". Accelerate is the BLAS and comes with the OS, so a reader now takes the BLAS library as ruled out, which was not measured. The two OS versions are gone too.
  - **Rule:** none

- **[severity: fragile]** research/recovery_penalised.md:44-46 — Referent lost. "34 of these three designs' 40 rows moved" was relative to the run named just before it in the old opening paragraph ("the run before it, `20261116_04_...`, gave the same rows on every design but the three searched on a form"). That sentence was cut as run history, so "moved" now has no baseline and no log to check it against; "ML rows among them (now `recovery.csv`'s since #93)" is hard to parse without it. Name the comparison in the sentence itself (against the run on the columns as written).
  - **Rule:** none

- **[severity: fragile]** research/recovery_richness.md:183-188 — Cut: "The exploratory runs before it had pointed to a floor of about 150, **and the owner was told so with the result**." This records what the owner knew when the rule was kept, and why "a floor of 150" is the alternative named. The same kind of record is kept in recovery_overlap.md ("The prototype had pointed to 200 ...", "owner told").
  - **Rule:** none

- **[severity: fragile]** research/recovery_richness.md:101 — "where three fits in four are in the third branch" lost "(code review round 2, on 400 surveys)". The other figures in that sentence are the range table's (2,000 surveys), so the fraction now reads as coming from the same run; it is from a different, smaller measurement and is in no table.
  - **Rule:** none

- **[severity: fragile]** research/recovery_multiscale.md:40-42 — Old: "**The code-check reviewers** also held the likelihood and both state tables to a full enumeration". New: "The likelihood and both state tables were also held to a full enumeration". Straight after "It is held three ways in tests/...", this reads as a standing test. No test does that enumeration; it was a one-off review probe. "The reports" has also lost its antecedent.
  - **Rule:** none

References that no longer resolve for a reader of one file

- **[severity: fragile]** research/recovery_multiscale.md:37-38 — "it is on **the list of tests no row turned red** for that reason". The list was in the same old file; it is now in recovery_guards.md, which this file never names.
  - **Rule:** none

- **[severity: fragile]** research/recovery_occupancy.md:129, 187-189 — "searched `split`'s design on **its form**", "searched a design of two or more columns on **its form**, which climbs farther along a separation". "Form" was defined in the search section of the same old file ("(`split`, above)"). The new file never defines it or names recovery_search.md.
  - **Rule:** none

- **[severity: fragile]** research/recovery_multiscale_rule.md (whole file) — It never names recovery_multiscale.md, where the rule it is about is stated ("The designs, and the rule") and where `balanced`, `long_weak` and "every design" are described. A reader with this file alone sees "the rule", "half the sites", "theta's 0.9" and "a standard design" with no statement of the rule and no pointer to it.
  - **Rule:** none

New wording in the index and headers

- **[severity: fragile]** research/recovery.md:19-20 (and the title of recovery_search.md) — "how **the two likelihood fits** search". Removal also has its own likelihood and search (`stats::optimize()`, described in recovery_removal.md), so there are three. Name them: the two occupancy fits.
  - **Rule:** none

- **[severity: fragile]** research/recovery.md:54-56 — "since its power is measured apart, **in each model's file**". Old: "(below)". Overlap and richness have no goodness-of-fit check and their files measure no power, so this is true of three models only.
  - **Rule:** none

- **[severity: fragile]** research/recovery_search.md:3 — The header says recovery_run.R produced "the two starts tables", but its **Log** lists only `*_recovery_run_occupancy.txt`; the multi-scale starts table's log, `*_recovery_run_multiscale.txt`, is missing.
  - **Rule:** none
