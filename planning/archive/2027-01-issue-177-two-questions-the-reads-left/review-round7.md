# Review round 7 (#177): the merge of main, resolved

Read over `85dd5a0..cae747e` on 2027-01-01 UTC, from 17:27 to about 17:35: the merge `2c1e3ce`, the
fix `3142467` and the two logs of `cae747e`. Nothing in the checkout was changed but this file. The
check was run in a clone of its own at `3142467`, one model at a time, so it wrote no log; its
planted defects were not run again, only their committed log read.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 headings under "Mechanisms" (table rows skipped), and
  "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion that
  matches an interpolated value cannot see the claim around it"; the other headings by the index only.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: no full section read (144, 81
  and 103 headings). The hand-written part of the range is two integers and prose, and no heading
  names a tool or shape it uses.
- The index: its headings through "Mechanisms" and, from the project's own copy, the first
  sentences that copy carries; not every first sentence of the index file.
- index and diff read from file.

## What was walked

The resolution's own values and claims:

| value or claim | source | holds |
|---|---|---|
| occupancy's `n_quotes` 27 | the check, run at `3142467`: 27 checked, each on its page | yes |
| occupancy's `n_pages` 141 | the same run: 141 citations read (the base's 125 is one more than the merge base's 124, the branch's 140 is 16 more) | yes |
| pins git merged by itself: multi-scale 4 and 61, removal 4 and 71, overlap 6 and 58, richness 5 and 77 | the same run, each model PASS | yes |
| index: 60 choices in the pattern | rows counted by script: 60 (35 aligned, 10 differ, 5 differ by design, 6 no bearing, 4 outside the books) | yes |
| index, multi-scale's row: the branch's wording, without "the form its search is made on" | `search_form` is a row of the pattern and not of multi-scale's 36 | yes; the base only carried the old words |
| index, multi-scale's question "answered: one statistic, as now (#81)" | multi-scale's row `gof_statistic` and its part on the check | yes |
| pattern's header: two rows on 2027-01-01 for richness, three rows that gained a sentence, three read again | the base's diff (`bar_point`, `backend_version`; `bar`, `bar_coverage`, `recovery_logged`) and the branch's (`no_false_positive`, `bar_refuses`, `standard_rule`) | yes |
| pattern's "In brief": five decisions on the record and ten more that differ | the same count of rows: each of the five named is `differs by design`, and the ten are `differs` | yes |
| "Occupancy's bar and the rule that calls its designs standard were written before the results" | #3's archived plan, decision 4, and its README ("inside the rule written before the results") | yes |
| "Richness's bar was changed after a prototype, with the reason on the record" | #14's archived plan, decisions 7 and 19, the second from the prototype in its findings | yes |
| "row `lower_bound`", "the change the page allows" | the richness file's row: aligned, on Rethinking p. 555, which allows a documented change; the pattern's part says the same of the page | yes |
| "the verdict on that row (`bar_refuses`)", owner, 2027-01-01, #83, outside the books until then | the row; #177's archived findings, "The owner's answers" | yes, and naming the row removes an ambiguity the first wording of the merge had |
| richness's header: "#83 asked" | #83 is answered on this branch | yes |
| richness's limits: the verdict "reached without the owner's answer", the same, on the same page | #80's archived findings say #177 held no answer when its rows were written; `bar_refuses` cites Rethinking p. 555 and is aligned, as `lower_bound` and `range_rule` are | yes |
| `3142467`'s message: which came first is not claimed | the two branches' commits overlap in time | yes |

What each side made stale in the other, looked for in all of `research/`, `CLAUDE.md`, `NEWS.md`, the
help pages, `planning/backlog.md`, the check and its mutate script:

- Each count of the pattern's rows reads 60 (pattern, index, overlap, richness). Overlap's split is
  11 + 14 + 7 + 28 and richness's 12 + 17 + 4 + 27, both 60. `bar_refuses` is among the rows #80 read
  as holding of richness, and its new text still holds of the logged run there.
- `research/references.md`: six rows were outside the books when it was read, two are read on the
  books' pages since #83, four remain: the table has four. The base's paragraph on species never seen
  is about a topic, not one of the six, and stands beside it.
- No "four models", no "not yet read", and no sentence that #83 or #81 is open is left outside the
  plans and the archives. `CLAUDE.md` lists the five models. `planning/backlog.md` keeps what move 25 was
  given to do, as a move's text does until it is ticked.
- The mutate script's planted edits still land on the merged files: 127 of 127, below.

What was kept: at the merge commit, no file that only one side changed differs from that side, except the richness file, by
the resolution's two edits. In the five files both sides changed, each line either side added is in the
merged file, except the two pins and the lines of the header and of "Where it stands" that the
resolution rewrote, whose content is all there.

Tests: the check passes on each of the five models at `3142467`. `tests/testthat/test-references.R`
from the source tree: 295 passed, 0 failed, 0 skipped.

The logs of `cae747e`: both name `3142467`, a commit of this range, and say the tree was as committed.
The check's log covers five models and ends in PASS, and its five file digests are those of the
files now. The planted defects' log has 134 runs as expected and ends in 127 of 127 failed as
expected. Neither holds a path of a machine.

Private text, in what the range adds: searched for links and names of private repositories, host
names, home and scratch paths, ports, and client names. None found. The names searched were the ones
known to this reader, not the project's own list of terms.

## Clean

No issues found.
