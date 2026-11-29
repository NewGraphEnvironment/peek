# Plan review for #26 (Plan agent, returned 2026-11-25; written here from its reply)

Findings as returned, condensed; each verdict is after a probe by the session (below each).

## Blocker
- B1. 0299 `PULL=TRUE` restores CSVs with `arrow::write_csv_arrow()`, which writes logicals as
  `true`/`false`; the reader accepts only `TRUE`/`FALSE`, so every flag column of a pulled file
  is refused. Fix: read flags case-insensitively, with a fixture in arrow's style.

## (a) knw_fdis_species per pass
- Fine: blocked never sits on a taxon's own catch row; no NA rows beside a no-taxon row; fish
  passes only, as "fish". ~25-45 s province-wide.
- Acceptance: decision 5 text said taxa = NULL is codes caught; tests and code use the code
  table's fish codes. Rewrite decision 5. (Already rewritten in Phase 2.)
- Gap: write down the catch_status rule for the per-pass units (fish passes only, "fish").
- Gap: the BT rule is BT's alone: DV, BT/DV, DV/BT, SLV are hidden only by codes naming `char`
  (AF, SP, TR); a pass that caught only DV/BT says DV absent. Say so on the help page and in
  the knowledge issue.
- Acceptance: the knowledge-issue draft says SLV blocks `char`; SLV's `blocks_absence_of` is
  empty, it hides BT only through the hard-coded BT rule. Correct; add the DV case and the wider
  set (CT, LSU).

## (b) records_readers and the digests
- Fine: comments only in R/recovery.R; digest unmoved; only test-recovery-bundle.R reads the
  list; bayesian_alignment.md cites R/recovery.R lines 29-216 only.
- Gap: no mutation row for the new guard; the records-columns.R header says its columns move to
  crate, say where records_readers goes then.

## (c) pk_records_check
- Fine: effort agreement, count/detected rules, replicate per visit, unit key.
- Gap: duplicate taxa give duplicate NA rows: unique().
- Gap: duplicate KEY x code in pass_catch refused by name.
- Gap: knowledge does not clamp negative fishing times; refuse by name.
- Help page should say: count = TRUE refuses a taxon with any NA count; pk_fit_removal() needs a
  catch on every pass, so single-pass and multi-method visits are filtered first.

## (d) knowledge in Suggests
- Assumption: research/dependencies.md:84-88 says GDAL does not trigger the "installs apart from
  R packages" clause, so "wrap because of GDAL" misreads the rule; Suggests stands on weight.
- Note: CRAN would want Additional_repositories for a non-CRAN Suggests.
- Assumption: nothing the reader calls needs knowledge >= 0.4.46 (knw_fdis_species unchanged
  since 0.4.3), and the floor is not enforced: drop it or enforce it.
- Assumption: machine-change undo does not cover crate 0.21.0.
- CI fine; flows' "Report skipped tests" step is the evidence for decision 4.
- The mutation runner refuses unexpected skips: run rows where knowledge is installed.

## (e) the ELKR comparison
- Feasible on the M4 Max. The first-user repo has 2,931 ELKR passes, the plan says 2,930: filter each side by its own
  group. fdis_detect/overlay are the first-user repo's: say how they are taken. Compare the four species
  the first-user repo used. Record the code table's sha. ELKR lacks sentinel catches and DV codes: log the
  province-wide read as the real-data check.

## (f) what a new export needs
- Gap: vignettes/peek.Rmd:239-240 says peek has no reader for electrofishing records; line 248
  "does not build counts by pass" stale since #12.
- CLAUDE.md says "no reader" in two places.
- the first-user repo is private: NEWS and help page must not name it.
- Ordering: file the knowledge issue before anything cites it.
- Gap: mutation rows for junk date, flag_no_utm, the taxa default, records_readers.
- Acceptance: decision 5 text lacked flag_effort_sentinel, junk dates, flag_no_utm.

## Verdicts

Probed by the session, 2026-11-25:

- B1 confirmed: `arrow::write_csv_arrow(data.frame(a = TRUE))` writes `true`. Fixed: flags read
  in either case, with a test (`flags read in either case`) and a refusal of anything else.
- (a) decision 5's taxa text: already rewritten in Phase 2. The catch_status rule is now on the
  help page ("only a pass that caught a fish is asked"). The char-group consequence is on the
  help page and pinned by a test (`a code that could be bull trout hides it`); the code names
  were checked against the table (`BT/DV` suspects BT, `DV/BT` suspects DV). The knowledge
  issue draft corrected in `task_plan.md`.
- (b) fine as reviewed; mutation row for `records_readers` added to Phase 5; the
  records-columns.R comment says the list stays in peek when the schema moves.
- (c) duplicate taxa: `unique()`, tested. Duplicate pass x code: already refused by name, now
  tested. Negative fishing time: refused by name, tested. The removal notes are a help-page
  section.
- (d) confirmed: `research/dependencies.md` says GDAL does not trigger the clause. Suggests
  kept, for weight; the floor dropped (nothing called changed after 0.4.3). The crate move is
  in findings and the report. CRAN's Additional_repositories is noted for #8, not done.
- (e) the script filters each side by its own group and records the code table's sha; the
  overlay is copied from the first-user repo at 9f3efd3 into the comparison script, which only reproduces
  the first-user repo's reading and is not package code; the four species compared; the province-wide read
  is logged.
- (f) Get started and CLAUDE.md corrected; NEWS will not name the first-user repo; the knowledge issue is
  filed before NEWS and `research/records.md` cite it; four more mutation rows.

Blockers raised: 1
Owner forks: 0
