"""Every sentence the branch wrote or changed in the research files, the research README and CLAUDE.md.

Copied from the read of activity overlap (its archive, enumeration/) and changed for this read's files.

usage, from the package root:  python3 <this script> <out.tsv>

The set is taken by construction, with no filter on words: every line `git diff origin/main...HEAD` adds to
research/bayesian_alignment_richness.md, research/bayesian_alignment.md, research/bayesian_alignment_overlap.md,
research/references.md, research/README.md and CLAUDE.md, cut into units. A unit is a sentence of prose, a quotation, a heading, a list item's sentence, or a whole
table row (a row's cell is read as one statement of its line of code). Blank lines, table header and
separator rows, and the two lists of pages under "## The pages read" (which the check holds both ways)
are not units.
"""
import os
import re
import subprocess
import sys

FILES = ["research/bayesian_alignment_richness.md", "research/bayesian_alignment.md", "research/bayesian_alignment_overlap.md",
         "research/references.md", "research/README.md", "CLAUDE.md"]
# The base of the diff: BASE=<commit> where `origin/main` is not the pull request's base (a clone of a checkout
# has the checkout's own `main` there, which can be far behind), else the merge-base with `origin/main`. It is
# printed, and the second script writes it into the list.
base = os.environ.get("BASE") or subprocess.run(["git", "merge-base", "origin/main", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()


def added(path):
    """The lines the branch added to `path`, in order, with the paragraph breaks between them kept."""
    out = subprocess.run(["git", "diff", "-U0", base, "HEAD", "--", path], capture_output=True, text=True, check=True).stdout
    lines = []
    for ln in out.split("\n"):
        if ln.startswith("@@"):
            lines.append("")            # a hunk boundary ends a paragraph
        elif ln.startswith("+") and not ln.startswith("+++"):
            lines.append(ln[1:])
    return lines


def units(lines):
    para, out = [], []

    def flush():
        if not para:
            return
        text = " ".join(x.strip() for x in para)
        para.clear()
        text = re.sub(r"^(- |> )", "", text)
        # a sentence ends at . ? or : before a space and a capital, a backtick, an asterisk or a quote mark,
        # or the word peek or iNEXT (two names a sentence can open with in lower case: one sentence of this set
        # opens with iNEXT, found at round 3 of the review, when it was one unit with the sentence before it);
        # "ch. 4", "p. 89", "ed. (", "al.," and "2nd ed." do not end one
        text = re.sub(r"\b(ch|p|pp|ed|al|vs)\. ", lambda m_: m_.group(1) + ". ", text)
        for s in re.split(r"(?<=[.?:])\s+(?=[A-Z`*\"#]|peek\b|iNEXT\b)", text):
            s = s.replace(" ", " ").strip()
            if s:
                out.append(("sentence", s))

    for ln in lines:
        s = ln.strip()
        if not s:
            flush()
        elif s.startswith("|"):
            flush()
            if not re.match(r"^\|[\s:|-]+\|?$", s) and not s.startswith("| choice |") and not s.startswith("| File |"):
                out.append(("row", s))
        elif re.match(r"#+ ", s):        # a heading; a wrapped line that opens with an issue's number is prose
            flush()
            out.append(("heading", s))
        elif re.match(r"^- (Rethinking|BDA3): [0-9, ]+$", s):
            flush()
        elif s.startswith("- ") or s.startswith("> "):
            flush()
            para.append(s)
        else:
            para.append(s)
    flush()
    return out


rows = []
for f in FILES:
    for kind, text in units(added(f)):
        rows.append((f, kind, text))
with open(sys.argv[1], "w", encoding="utf-8") as fh:
    for i, (f, kind, text) in enumerate(rows, 1):
        fh.write(f"{i}\t{f}\t{kind}\t{text}\n")
by = {}
for f, kind, _ in rows:
    by[(f, kind)] = by.get((f, kind), 0) + 1
print(len(rows), "units; base", base)
for k in sorted(by):
    print(f"  {k[0]} {k[1]}: {by[k]}")
