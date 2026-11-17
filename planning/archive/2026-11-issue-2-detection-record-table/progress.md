# Progress — Detection records in, detection histories out: the core pipeline (#2)

## Session 2026-11-16

- Plan-mode exploration — phases approved by user
- Created branch `2-detection-records-in-detection-histories` off origin/main
- Scaffolded PWF baseline from issue #2 with approved phases
- Phase 1: `research/records.md`, the columns mapped onto five sources on paper; no column failed (`bc669e4`)
- Plan review (Plan subagent, read-only) folded in: `planning/active/review-plan.md` (`cf84127`)
- Phase 2: `pk_records_check()` and `R/records-columns.R` (`108169e`)
- Phase 3: `pk_events_group()` (`d26c32b`)
- Phase 4: `pk_effort_tally()` (`a41947e`)
- Phase 5: `pk_history_build()` (`92ad59d`)
- Phase 6: the article, NEWS, CLAUDE.md (`765aab4`); 78 mutation rows (`ffe2c3c`), a first run of
  those rows alone: 78 of 78 noticed, 49 of 49 new tests red
- Phase 7: filed #25 to #29 under the umbrella #9; edited #2, #4, #5, #11 to #14
- Drafts for knowledge, bag and crate written, not filed (shown in the final report)
- Review: `/code-check branch`, four rounds (`0e627b9`, `4761968`, `98c687e`, `4d80da9`), closed by
  enumeration (`review-close.md`)
- Logged: the recovery run (`14060de`), the full mutation table (`6c58b38`), the alignment
  check (`df07cd0`)
- Archived; pull request opened with `/gh-pr-push`
- Next: the owner reads the three drafts for knowledge, bag and crate; `/gh-pr-merge` when ready
- `main` was merged in three times while the long runs ran (#22, #23, #19 landed); the recovery
  run and the mutation table were repeated on the merged code (`15c0eca`, `2d3dadc`), and #35
  filed for the machine difference on `split`
- Pull request: #36, opened 2026-11-17
- Review copy: https://claude.ai/artifact/2jXwZiKwqud2A1Yr8tkZUV (vignettes/records.Rmd)
- Owner: "file as written" (2026-11-17). Filed knowledge#225, bag#36, crate#73; #26 and #29 point at them
