# How the code review ended (#2)

`/code-check branch`, four reviewer rounds, each a fresh general-purpose subagent working in
its own worktree. No round found a wrong answer on a table a reader could plausibly write;
every finding was a fragile spot.

| Round | Reviewed at | Findings | Fixed | Accepted | Inside previous fix? |
|-------|-------------|----------|-------|----------|----------------------|
| 1 | `14060de` | 8 | 8 | 0 | n/a |
| 2 | `0e627b9` | 3 | 3 | 0 | yes: a `visit` whole only to eight figures cut the wrong periods |
| 3 | `4761968` | 4 (one of six gaps, one of six rows) | 4 | 5 guard rows | yes: the argument enumeration left out `x`; an infinite time passed the check |
| 4 | `e1ba9ae` | 3 | 2 | 1 guard row | yes: the infinite-value guard had no fixture for `start` or `time` |

Because rounds 2 to 4 each found something inside the fix before, a quiet round could not end
the loop. Two enumerations did:

1. **Every argument, every odd value** (`review-enumeration-arguments.md`): 92 cases, each
   refused or right. Round 3 showed it left out `x`; round 4 ran 43 odd tables through
   `pk_records_check()` and found nothing wrong.
2. **Every documented behaviour, against the expectation that would fail** (round 3's table of
   89 sentences, re-walked by round 4 as 106 rows after the documentation changed). Round 3
   left 10 with no test and round 4 showed all 10 red with the defect restored. Round 4 left 5
   (four gaps): an infinite `start`, an infinite `time`, the default `window`, and extra
   columns kept by `pk_events_group()`. Each now has a fixture and a mutation row
   (`rec-endless-start`, `rec-endless-time`, `events-default-window`, `events-extra-dropped`),
   run after this file was written: the rows of `data-raw/recovery_mutate.R` for the pipeline
   are all noticed, and every test of the four files goes red under at least one. So the table
   stands at 106 rows with none untested.

**Accepted, with the reason.** Six guard rows of the mutation table (`rec-not-frame`,
`rec-columns`, `history-visit-any`, `history-undated`, `effort-undated`,
`history-visit-strings`) restore a guard whose input is then refused by a later line with
other wording. The test goes red on the wording; the input is refused either way, which is
the property that matters. `history-visit-strings` is refused by R itself from 4.2, and
accepted only on R 4.1, the declared floor.

**The mechanism**, as round 3 named it: a claim is written three times by hand (the roxygen
sentence, the fixture, the mutation row's `what`) and nothing derives one from another, so a
fixture sits on the happy path of the line it was written for. The remedy that held was the
table: walk every sentence, name the expectation, restore the defect.

**Cost.** Four review agents here, one Plan review of the plan, and two Explore sweeps at the
plan gate: seven subagents for the issue, over the working bound of about five.

**Readability.** The article was read as rendered before round 1 and after round 3's wording
changes (text and figure); the claim rounds changed two of its sentences.
