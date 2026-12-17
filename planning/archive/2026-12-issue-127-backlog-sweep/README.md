## Outcome

The backlog pass of 2026-12-15, planned and parked, then built on the owner's go (both open
decisions answered `a` in #127's body on 2026-12-17). `planning/backlog.md` places all 28 open
issues again: three moves in one lane, #129 (move 12, batch 16: #118's text keys before a radix
sort), #130 (move 13, batch 17: a history's calendar, #123, #125 and #122, waiting on pull
request #128) and #131 (move 14, batch 18: #59's species by units matrix); #121 and #126 join
the singles; #8 (going public) closes with this pass's pull request, its reason commented, and
`research/public.md` records the flip's step 9 done. #132 was filed for `research/lessons.md`,
for the next pass to place. The review found that #118's body had been edited after the park,
so batch 16, its umbrella and the plan restated a remedy the issue no longer proposed: every
copy now points to the issue and names the five sorts the fix changes. Lessons:
`research/lessons.md` (#127 entries).

## Measurement

On R 4.5.2 in a UTF-8 locale, text beyond ASCII marked `unknown` stops a radix sort only as the
first element of its first key: a site so marked first in the table stops `pk_history_build()`
(`R/pk_history_build.R:327`, and `:250` with `visit = "replicate"`), and a survey name so marked
stops `pk_events_group()` (`:59`) and `pk_effort_tally()` (`:56` by visit, `:87` by day or
week); a site stops neither of those two, and no step stops on a taxon. The pass had written
that an accented site stops all three; review round 2 measured otherwise, round 3 found the two
sorts reached by one argument only, and round 4 checked all 28 passages that restate it.

Closed by: the pull request for branch 127-backlog-sweep-2026-12-15
