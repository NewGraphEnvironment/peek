# Plan review for #15 (Plan agent, 2026-12-17)

No blockers. Findings, each probed before it is folded or declined (verdicts added in Phase 2):

1. Gap: boundary.md:29 says peek has no ecosystem row; the conventions repo's ecosystem.yml now has one.
2. Gap: boundary.md:26 "All 29 kind: tool rows" is stale (now 31; which rows were added and dropped is corrected in the verdicts below).
3. Gap: boundary.md:17-18 says flick's photo-table schema is planned and unregistered; crate registers nge/photo_files and nge/photo_links.
4. Gap: check flick's exports against all 16 subject words, not only photo/camera (flk_organise_visit hits "visit").
5. Gap: with crate, bag, flick and knowledge, NewGraphEnvironment has 4 candidate repos, so convention-sync commits now count as sweeps; prose in "How to read the tables" and "Our own" should say so. crate's "unmaintained" test now depends on reading flick's and knowledge's commits.
6. Gap: flick needs ExifTool for some code, but declares no SystemRequirements, so the ExifTool clause cannot fire for it; say what the survey cannot see.
7. Gap: about 20 measured or dated statements in the prose, not 4 (lines 48, 104-107, 116, 124-126, 137, 142, many verdict paragraphs, 316, 323-325, 49).
8. Gap: commit list must name data-raw/dependencies_candidates.csv.
9. Gap: flick has 11 exports in 5 families, not 6.
10. Ordering: fail check need not be re-run (measuring script unchanged).
11. Ordering: re-run data-raw/dependencies_rule_mutate.py, since its result depends on which CSV rows are clean.
12. Ordering: the Log line must name both dates (20261217 measure; 20261115 fail check and mutate unless re-run).
13. Assumption: a one-day CRAN ERROR on a "use" package stops the tables script; bring it to the owner, never re-run on another day to clear it.
14. Assumption: a Verified date must be scoped to what was re-read (boundary's whole tool table was not).
15. Assumption: read flick's NAMESPACE from origin through the API.
16. Scope: dependencies.md:16 says peek takes crate now, but DESCRIPTION imports only chk; note, not owed by #15.
17. Scope: planning/backlog.md mentions of #15 are /backlog-sweep's job.
18. Nothing stale in CLAUDE.md or the logs README.
19. Acceptance: check prose numbers against the CSV and the 20261217 log, not only the tables.
20. Acceptance: cut to about 2,850 words is feasible: the Status recap, the verdict-date list, recovery figures that are recovery.md's, the knowledge paragraph, the restated rule-check header.
