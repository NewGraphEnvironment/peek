# Progress — Removal estimates for electrofishing passes that show they recover the truth (#12)

## Session 2026-11-21

- Plan-mode exploration — phases approved by user (gate decisions 13 to 15 by question)
- Created branch `12-removal-estimates-for-electrofishing-pas` off origin/main
- Scaffolded PWF baseline from issue #12 with approved phases; claimed #12 (in-flight)
- Next: start Phase 1

## Phases 1 to 11, 2026-11-21 to 2026-11-22

- Phase 1: gate decisions 13 to 21 and the designs into #12's body; FSA on the M1 Max (0.10.1); the full read
  found the floor in Hedger et al. 2013 (Riley & Fausch's 30 fish caught), and `floor` moved to N 40.
  Commits 385cc20. Plan review returned (review-12.md): the joint likelihood and the continuous interval
  were wrong, as Phase 3's prototype had measured; both went to the owner by question.
- Phase 2: `pk_sim_removal()` (9300e4c).
- Phases 3 to 5: the conditional likelihood, Chao's interval (after round 1), the checks; the shared
  boundary and fit_checked change; the harness's count bar and per-survey MC error (6b46efc, 990da12).
- Phase 6: `pk_history_build(count = TRUE)` (c12bb67).
- Phase 7: designs and live recovery (73125b0); 50 mutation rows, run by id: 44 of 46 then 16 of 16
  (1687518, b57891b); code-check rounds 1 to 3 (595bd25, f383183, ed7cd33, verdict 9973bd6); lint, check,
  alignment check.
- Phase 8: the three logged runs side by side on the M4 Max in 36 minutes, merged (a3dc252); research section
  (f5c4dfb).
- Phase 9: the full table stopped twice for broken rows (rounds 4 and 5 found them: 418e957, 22c0a06),
  then 388 of 388 at 22c0a06 in 3 h 37 min; two rows for the two tests none reached, both noticed by id
  (088255d, 4d1ace4).
- Phase 10: the article (1f28020), rendered and sent to the owner; pkgdown build checked.
- Phase 11: NEWS, README, CLAUDE.md (df46a11); follow-up #52 filed and attached to #9; code-check rounds
  4 and 5, verdict 0d275a9.
- Next: archive, PR.

Review copy: https://claude.ai/artifact/K52LnSUb1nkL74moDmF9hR (vignettes/removal.Rmd, login second)
