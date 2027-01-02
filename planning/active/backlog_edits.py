"""Edit planning/backlog.md in place for the pass of 2027-01-02 (#205).

Usage: python3 backlog_edits.py <path to the backlog file>

Each edit is on an anchor that must match exactly once. On any refusal nothing is written and the
exit status is 1. A second run refuses, by this pass's own line in the file.
"""
import re
import sys

VERIFIED = """**Verified:** 2027-01-02 against 29 open issues, moves 24, 26, 27 and 30 to 35 open · **Produced by:** a read of the
one open issue body this file placed nowhere, #201 (no comment), and of every single's, for whether what it waits on still
holds · probed against `origin/main` `8f3358e` (peek 0.12.1), after moves 22, 25 and 29 merged as pull requests #195, #202
and #199 · #201's premise holds to the digit: the samples bundle has 102 kinds of survey, 49 inside the rule, all of which
meet the bar, the least by 3.33 errors, and 16 outside it that meet it too, 12 of them by 2 errors or more, where the part
#201 names says 31 of 78 and nine; no other file has the old counts · #201 is a move of its own: every open move but 32 was
claimed when this was read, and move 32 measures the two other estimates and edits no file of multi-scale's · the singles
stay, each for the reason it gives: unmarked 1.5.2 is still CRAN's latest (#51), crate's issue 73 is open (#29), and the
others each ask the owner something · the research check flagged `research/recovery.md` (24,282 words, #65),
`research/lessons.md` (3,396) and `research/lessons_results.md` (3,069), both #185's, `research/bayesian_alignment.md`
(5,423), `research/bayesian_alignment_removal.md` (3,221) and, for the first time, `research/bayesian_alignment_overlap.md`
(3,003) and `research/bayesian_alignment_richness.md` (3,002): recorded here and no issue filed, since open moves are editing
all four alignment files and the next pass can count them once those have merged · no closure proposed · this pass is #205.
"""

MOVES = """| - [ ] 36 | #201 | 42: the multi-scale read's counts of the samples run (1 issue) | open | C | — | sonnet |
"""

ORDER = """| 42 | #201 | the multi-scale read's counts of the samples run: #201 | 1 | — | likely | one part of one file, read against a bundle that is already in the repo, with no run to share |
"""

BATCHES = """### 42. The multi-scale read's counts of the samples run

- [ ] Carried by move 36, #201

**Touches:** `research/bayesian_alignment_multiscale.md`

#201: the part "Does the rule name where the model works?" counts the kinds of survey in the samples run as it was before
#109 rebuilt it, and calls surveys at occupancy 0.6 and 0.7 past the rule's range, where since #109 the rule admits them at
a higher floor on site detection. The counts that hold are in #201's body, and are read again from
`inst/vignette-data/samples_multiscale.rds` when this is built, not copied. Four things to hold. The row `standard_rule` of
the same file is right, and the part is made to agree with it. The part cites the recovery notes by file and section, so
each citation is checked against where that section stands when this is built, and one that is to cover the floor above 0.5
names its section too. The file's `**Verified:**` line dates the part, as it dates each row read again. And the file is
under the research check's line of 3,000 words (2,848 on 2027-01-02), and stays under it. Prose only, so no logged run. The
alignment check holds the file's rows, pages and quotes and none of these counts, so a pass says that nothing else in the
file broke, and the counts are shown by the script that read them. The check reads the two books' PDFs, so it runs on a
machine that has them; run on one model it writes no log.

**Done when:** each count in that part is the bundle's, what it says of occupancy above 0.5 is what the row says, the
file is under 3,000 words by the research check, and `Rscript data-raw/bayesian_alignment_check.R multiscale` passes.

Members: #201.

"""


def refuse(why):
    print("REFUSE: " + why)
    sys.exit(1)


def before(text, anchor, new):
    n = text.count(anchor)
    if n != 1:
        refuse("%d matches, not 1, for: %s" % (n, anchor[:90].replace("\n", " ")))
    return text.replace(anchor, new + anchor)


def after_line(text, pattern, new):
    """Insert `new` below the one line that `pattern` matches at its start."""
    lines = text.splitlines(keepends=True)
    at = [i for i, line in enumerate(lines) if re.match(pattern, line)]
    if len(at) != 1:
        refuse("%d lines, not 1, match: %s" % (len(at), pattern))
    return "".join(lines[: at[0] + 1]) + new + "".join(lines[at[0] + 1:])


def main():
    if len(sys.argv) != 2:
        refuse("give the path to the backlog file")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if "this pass is #205" in text or "### 42. " in text:
        refuse("the edits of this pass are already there")
    text = before(text, "How to use this file: `/backlog-sweep` writes it.", VERIFIED + "\n")
    # ticked or not: move 35 can merge between the park and the go
    text = after_line(text, r"\| - \[[ x]\] 35 \| #194 \|", MOVES)
    text = after_line(text, r"\| 41 \| #194 \|", ORDER)
    text = before(text, "## Singles\n", BATCHES)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("EDITED: " + path)


if __name__ == "__main__":
    main()
