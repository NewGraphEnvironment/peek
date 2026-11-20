# Progress — Write shares as percent in the articles, with truth and estimate side by side (#45)

## Session 2026-11-19

- Plan-mode exploration — phases approved by user
- Created branch `45-write-shares-as-percent-in-the-articles` off origin/main
- Scaffolded PWF baseline from issue #45 with approved phases
- Next: start Phase 1
- Phase 1: rule in CLAUDE.md (05b64ff)
- Plan review ran beside Phase 2; 28 findings, verdicts in `review-plan.md`
- Phase 2: occupancy.Rmd rewritten to percents, truth and estimate side by side, new first
  figure; records.Rmd two sentences; README.md example sentence. Both articles render with
  every `stopifnot()`; nine new guards shown red by hand (findings.md). Lint: one, as on main
  (`:65`). `test-peek-package.R` passes.
- Phase 3: branch installed, `pkgdown::build_article()` for both articles (no favicon written to
  the tree). The rendered text has no decimal outside code but the `unmarked` version, and no
  "percentage point" or "N in 10". Review copy: https://claude.ai/artifact/CR3KHGBVb98uvTn9Rhg5bD
- Tests: `test-peek-package.R` (it reads README) passes. The rest of the suite was not run:
  no file under `R/`, `tests/` or `inst/` changed (`git diff --stat origin/main...HEAD`), so
  `recovery_sources` and the alignment check's cited files are unchanged.
- `/code-check branch` round 1 (`review-round1.md`): 5 findings, all fixed: a guard for "a fit
  that passes every check can still run high", the closure row's turnover stated as the code
  defines it, figure 1's caption names the joining line, a vacuous guard removed, records.Rmd
  gains the bridge sentence. New guard shown red by hand.
- Round 2 (`review-round2.md`): 4 findings, all fixed. One inside a round-1 fix: "passes every
  check" named nine checks where the recovery runs eight; now "every check run", in both places.
  Coverage of the "was it here?" interval printed as a floor at one decimal (93.6%, "or more"),
  and the bullet's "98% or more" floored too; "the fits the check does not flag" now "the fits
  with no failed check"; a guard on the margin the circle-and-dot caption depends on.
- Round 3 (`review-round3.md`): asked for the mechanism and an enumeration. Mechanism: each
  sentence names its set in the reader's words and each guard tests the code's variable, with
  no step mapping one to the other. Enumeration: about 65 quantified claims, 3 not held, all
  fixed: the opening now says "on surveys that meet the model's assumptions" (closure,
  falling_p and split meet the survey rule); the states coverage is said as an average in every
  kind of survey; the circle caption claim is replaced by the line's length, and its guard
  removed. Added a guard on "the farthest" at printed precision.
- Round 4 (`review-round4.md`): re-walked round 3's enumeration at HEAD; 4 rows not held, three
  inside round-3 fixes, all the same mechanism. Fixed by defining the set as the code does: the
  answer, the figure caption and legend, the hard-section intro and its table caption now say
  "fitted with a model that matches how they were drawn" in place of a list of assumptions
  (falling_p and split broke assumptions the list never named); "runs high" became "is off, most
  often high", guarded; the states coverage names "each of these kinds of survey" and "sites with
  no detection"; the caption says why the split survey has no row. New guard shown red.
- Round 5 (`review-round5.md`): the inside/outside set confirmed exact design by design; terminal
  enumeration of 29 rows, 4 not mapped (all inside round-4 fixes), fixed with guards shown red.
  The loop ends on the enumeration (`review-enumeration.md`). Six reviewer agents in all (plan
  review and five rounds), one past the bound of about five.
- Code-check rounds added about 120 words to the occupancy article (the set named by model match,
  "where there is one", the split caption line); final 3,518 words. Review copy republished.
