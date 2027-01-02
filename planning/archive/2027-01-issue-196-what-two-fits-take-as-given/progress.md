# Progress — Backlog move 31: what two fits take as given, and what their checks cannot see (#196)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `196-backlog-move-31-what-two-fits-take-as-gi` off origin/main
- Scaffolded PWF baseline from issue #196 with the drafted phases

## Session 2027-01-02

- Resumed. `origin/main` merged in at 73ab066 (a sync of `CLAUDE.md`'s conventions, nothing a phase edits); it holds
  neither #192 nor #202, both still open. The owner answered both open decisions (a) in #196's body.
- Phase 1, overlap: the four assumptions in the help and the article, what the two checks cannot see in
  `?pk_fit_overlap` and `?pk_diag_sample`, and a guard in the article on the numbers the help quotes.
- Phase 2, richness: the third assumption, the interval and the coverage said of the surveys they hold of, what the two
  checks cannot see, every copy corrected, and the two iNEXT cases run in a hidden chunk of the article.
- Phase 3, the records: both alignment files read again where they name the four issues, every row renumbered, the
  check's entries moved to the new sentences, and NEWS. The check passes on each of the two models.
- Review rounds 1 and 2 (`review-round1.md`, `review-round2.md`): two findings each, all fixed. Round 2's first was in
  round 1's guard, which read 25 of the 45 pairs its sentence covers, so the loop ends by an enumeration.
- `origin/main` merged in with #202 (release 0.12.1): conflicts in `NEWS.md` (this branch's bullets go under a new
  development heading) and in the header of the richness alignment file (both sides' words kept). #192 is still open.
- Review round 3 (`review-round3.md`) walked the 124 sentences and chunks the branch wrote or changed, taken by script
  from the diff: 123 hold, and one help sentence cited the article for a number it did not print, which it now prints.
  The suite on the merged tree before that edit: 761 tests, none failed, 4 skipped.
- Phase 4: on the tree as committed the alignment check passes on five models and the planted-defects run fails every defect
  as expected (both logged, `20270102_i196_*`); lint adds nothing to main's count, `check_pkgdown()` finds no problem,
  both articles render, and the public scan adds no hit to main's.
