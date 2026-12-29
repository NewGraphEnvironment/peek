"""Edit planning/backlog.md in place for the pass of 2026-12-27 (#167).

Usage: python3 backlog_edits.py <path to the backlog file>

Each edit is on an anchor that must match exactly once. On any refusal nothing is written and the
exit status is 1. A second run refuses, by the new move's stand-in number.
"""
import re
import sys

STANDIN = "#90001"

VERIFIED = """**Verified:** 2026-12-27 against 26 open issues, moves 18 and 19 open · **Produced by:** a read of
the one open issue body this file placed nowhere, #166 (no comment), and of every single's, for
whether what it waits on still holds · probed against `origin/main` `89a39d5` (peek 0.9.0), after move
17 merged as pull request #160: nothing under `R/` or `vignettes/` changed since the last pass's
`4198f48` · #166's example gives its body's numbers to the digit. The rule it proposes, more than half
of the distinct histories seen once, does not tell a c-hat that can be read from one that cannot: on
24 simulated surveys a setting, with the model true, it marked every survey of 100 sites and 10 visits
at a detection of 0.3, whose c-hat ran from 0.71 to 1.50. At 150 sites, 27 visits and a detection of
0.08 c-hat ran from 0.00 to 503 with the model true, so it says little there in either direction · what each remedy costs, by the digest of each
model's sources on a copy: a help line in `R/pk_diag_gof.R`, `R/pk_fit_occupancy.R` or
`R/pk_fit_multiscale.R` changes none; a change to the note in `R/pk_diag_gof.R` changes all five; the
warning of a dropped site, one model each · #99, #137 and #145 wait on nothing and what each says still
holds, so they leave the singles with #166: as singles nothing starts them (#99 was one by the go of
2026-11-27, which took that pass's proposal and gave no reason that still holds), and moves 18 and 19 are
both claimed, each with its plan on its branch (read 2026-12-27), so neither takes a fold and no other
move was free · #132 waited on pull request #160, which has merged, so it is a
move; it shares files with moves 18 and 19 and needs nothing of theirs · the other singles stay, each for the reason it
gives; #27 and #28, whose gates are answered, wait on nothing and are each a pull request of their own · the first-user repo's issue on very large c-hat values, open on 2026-12-27, closed the next day and left #166 here; no other open
work in the organisation was found on these subjects · unmarked 1.5.2 is still CRAN's latest (#51) · the research check
flagged `research/recovery.md` (24,287 words, #65), `research/lessons.md` (8,580, #132),
`research/records.md` (3,382, #132), `research/bayesian_alignment.md` (4,838) and
`research/bayesian_alignment_removal.md` (3,221), the last two as at earlier passes: no new issue · no
closure proposed · this pass is #167.
"""

MOVES = """| - [ ] 20 | #90001 | 24, 25: what the help says of a fit's values; statements that no longer hold (4 issues) | open | C | — | opus |
| - [ ] 21 | #132 | 26: the lessons and records notes, cut to what holds (1 issue) | open | D | — | sonnet |
"""

ORDER = """| 24 | #90001 | what the help says of a fit's values: #145, #166 | 2 | for each, help text alone (suggested) or a change to what a fit returns or prints, which costs logged runs | — | both add to the help of the same fits and move lines the two alignment files cite, so those rows are updated and the alignment check run once; with help text alone, no logged run |
| 25 | #90001 | statements that no longer hold: #99, #137 | 2 | whether an abundance interval of width 0 is reported as it is (suggested) or widened to a fish, which costs removal's logged run | — | small edits to prose with no run of their own, so they share batch 24's review and its one wait on the check |
| 26 | #132 | the lessons and records notes, cut to what holds: #132 | 1 | — | likely | one pass over two of the files the research check flags for length, both prose; most branches add to `research/lessons.md`, and those that change a reader or a history step to `research/records.md` |
"""

BATCHES = """### 24. What the help says of a fit's values

- [ ] Carried by move 20, #90001

**Touches:** `R/pk_diag_gof.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_occupancy.Rd`, `man/pk_fit_multiscale.Rd`, `tests/testthat/test-pk_fit_occupancy.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/lessons.md`, `NEWS.md`

#145: `fitted$psi` has one value for each site kept, and nothing says which. `fit$states$site$site`
gives each one's row of `y`, in the same order, so the smallest remedy is help text in
`?pk_fit_occupancy` and `?pk_fit_multiscale` that says so, with an example that lines them up, and one
expectation that holds the rows of occupancy's `fitted$p` to that order where a site is left out, with
its mutation row. #166: `?pk_diag_gof` says that a c-hat "well above 1 is overdispersion". With many
visits most of the distinct histories are seen once, one rare history can carry the chi-square, and
c-hat then measures nothing a user could correct by. Measured on 24 surveys a setting with the model
true, 39 simulated surveys each: c-hat ran from 0.42 to 1.51 at 100 sites, 5 visits and a
detection of 0.3; from 0.24 to 2.85 at 10 visits and 0.2; and from 0.00 to 503 at 150 sites, 27 visits
and 0.08. With three sites of high detection added to that last setting it was never under a billion,
and the check failed all 24, against 2 of 24 with the model true: the p-value still separates them.

Gate, for each: help text alone, or a change to code. Help text costs no logged run, since the digest
reads code and not comments. For #145 the kept rows beside `fitted`, a warning that names them, or a
value for every site passed in costs the run of each model changed (multi-scale already returns the
rows, in `fit$data$rows`). For #166 a note on the row is written in `R/pk_diag_gof.R`, which is in all
five models' recovery sources, so it costs five logged runs; and neither rule tried for when to write it tells
a c-hat that can be read from one that cannot. The share of histories seen once marked every sound
survey of 10 visits, those with a c-hat near 1 included. The largest term's share of the chi-square
ran from 0.15 to 1 on sound surveys at 27 visits and up to 0.65 at 10. Printing that share beside c-hat,
with no rule, is a change to the same note and the same five runs. A warning when the fit is made, which
#166 also asks about, can be written in `R/pk_fit_occupancy.R` for occupancy's run alone, and needs a
rule for when, as the note does. A statistic that groups
histories would be occupancy's own, in `R/pk_fit_occupancy.R`, chosen by a rule written before its run
as removal's `gof_sites` was: at least occupancy's logged run, and a pull request of its own. If code
is chosen for either, that issue is split from this move and the help text goes in without it, and the
split is planned beside #38, #81, #107 and #139 where those are also a yes, since they pay for the same
runs. The
lines the two alignment files cite move either way, so those rows are updated and the alignment check
is run; the page behind the help's sentence on c-hat is already in `research/references.md`, on its
`gof_chat` row. #81's second option is one sentence in two of these help pages: it stays a single, its
answer the owner's, and if that is the answer before this is built the sentence goes in here. The other
singles that would edit these files (#38, #56, #80, #83, #107, #139) each wait on an answer or a plan of
their own, so this move goes first.

Members: #145, #166.

### 25. Statements that no longer hold

- [ ] Carried by move 20, #90001

**Touches:** `vignettes/removal.Rmd`, `research/recovery.md`, `research/boundary.md`, `research/dependencies.md`, `CLAUDE.md`

#99: the removal article and `research/recovery.md` say that abundance's interval cannot be narrower
than a fish. That is true of the designs measured and false at many passes, where both ends can be the
catch. The smallest edit cuts the clause; one that keeps it says it of the designs measured, and in
the article is held by a guard, as the numbers beside it are. #137: `research/boundary.md` says #2 plans an
electrofishing reader and that functions are still to move into peek; `CLAUDE.md` calls #2 the next
issue its sizing rule applies to; and `research/dependencies.md` says peek takes crate now and cannot go
to CRAN while it does, where `DESCRIPTION` imports chk and base packages alone and crate waits on #29.
Each is made to say what holds now, with the CRAN consequence kept as conditional; #29, which would make
it true, comes after. Gate: whether an interval of width 0 is reported as it is (suggested, since
at 20 passes essentially no fish is missed) or widened to one fish, a change to `R/pk_fit_removal.R`
that costs removal's logged run and would be split from this move.

Members: #99, #137.

### 26. The lessons and records notes, cut to what holds

- [ ] Carried by move 21, #132

**Touches:** `research/lessons.md`, `research/records.md`, `research/README.md`, `CLAUDE.md`, `data-raw/logs/history_units_measure/README.md`

#132: `research/lessons.md` (8,580 words) and `research/records.md` (3,382) are both over the research
check's 3,000. In the first, lessons that say one thing are merged, what a later lesson superseded is
cut, and each keeps its issue and date. The second is cut or split. Four things to hold.
`CLAUDE.md` and `research/README.md` list the topics of the first, so a topic renamed is renamed there.
A test in `tests/testthat/test-pk_records_check.R` reads the columns in `research/records.md`, and a
mutation row changes a meaning in the code to show it. The test finds the table between the headings
"The columns" and "How each source fills them", each once, so the table and both headings stay in that
file whatever is split out. The README of the log directory for the history units names two of its
sections. And other branches add to both files while this is built, so whichever merges second brings
`main` in, and what they added is read again before this one is finished. Prose only, so no logged run.
No gate.

Members: #132.

"""

CLOSED = """
Closed since the report of 2026-12-26, by move 17's pull request https://github.com/NewGraphEnvironment/peek/pull/160: #151 (the slow recovery tests, side by side).
"""


def refuse(why):
    print("REFUSE: " + why)
    sys.exit(1)


def insert(text, anchor, new, where):
    n = text.count(anchor)
    if n != 1:
        refuse("anchor found %d times, not once: %r" % (n, anchor[:70]))
    return text.replace(anchor, new + anchor if where == "before" else anchor + new)


def bullet(text, number, change):
    """The one line of a single, cut (change is None) or added to."""
    hits = re.findall(r"(?m)^- #%d: .*\n" % number, text)
    if len(hits) != 1:
        refuse("the bullet of #%d found %d times, not once" % (number, len(hits)))
    new = "" if change is None else hits[0].rstrip("\n") + change + "\n"
    return text.replace(hits[0], new)


def main():
    if len(sys.argv) != 2:
        refuse("give the path of the backlog file")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if STANDIN in text or "this pass is #167." in text:
        refuse("this pass's edits are already in " + path)
    text = insert(text, "\nHow to use this file: `/backlog-sweep` writes it.", "\n" + VERIFIED, "before")
    text = insert(text, "\nTracks are separate efforts, not moves: #9", MOVES, "before")
    text = insert(text, "\n### 1. The mutation table side by side\n", ORDER, "before")
    text = insert(text, "## Singles\n", BATCHES, "before")
    for n in (99, 132, 137, 145):
        text = bullet(text, n, None)
    text = bullet(text, 65, " It follows move 20, which rewords one sentence there. Its gate is open: a file per model, or one file consolidated in place.")
    old = "beside #38 and the first-user repo's issue 6.\n"
    if text.count(old) != 1:
        refuse("the end of #97's bullet found %d times, not once" % text.count(old))
    text = text.replace(old, "beside #38, and it reads first what the first-user repo's issue 6 (occupancy against removal on real passes, closed 2026-12-24) found.\n")
    text = bullet(text, 81, " Its second option is one sentence in two of the help pages batch 24 edits.")
    text = insert(text, "#59 (the species by units matrix) and its umbrella #131.\n", CLOSED, "after")
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("EDITED: " + path)


main()
