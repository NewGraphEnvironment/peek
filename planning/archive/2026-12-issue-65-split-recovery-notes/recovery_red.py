"""Plant one defect in a copy of the notes and their ledger, for recovery_check.py to refuse.

    python3 planning/active/recovery_red.py <copy-dir> <case>     (from the repository root)
    python3 planning/active/recovery_check.py <copy-dir>           must exit non-zero

Cases: dropped heading kept cut-none cut-absent cut-decision date unnamed table-two typed
marker twice. Each was red at f0034cf's split, on the ledger's rows as first written; a case
names its block by first words, so a block since rewritten needs new words here.
"""
import sys, shutil, glob, os
T, c = sys.argv[1:]
os.makedirs(f"{T}/research", exist_ok=True); os.makedirs(f"{T}/planning/active", exist_ok=True)
for f in glob.glob("research/recovery*.md"): shutil.copy(f, f"{T}/research/")
shutil.copy("planning/active/recovery-ledger.tsv", f"{T}/planning/active/")
L = f"{T}/planning/active/recovery-ledger.tsv"
rows = open(L).read().split("\n")
def find(words):
    return next(i for i, r in enumerate(rows) if words in r.split("\t")[1:2][0:1].__str__() or (len(r.split("\t"))>1 and r.split("\t")[1].startswith(words)))
def setrow(words, **kw):
    i = find(words); c_ = rows[i].split("\t") + [""] * 6; c_ = c_[:6]
    for k, v in kw.items(): c_[dict(status=2, file=3, heading=4, note=5)[k]] = v
    rows[i] = "\t".join(c_)
def edit(f, a, b):
    p = f"{T}/research/{f}"; s = open(p).read(); assert a in s, (a, f); open(p, "w").write(s.replace(a, b, 1))
if c == "dropped": del rows[find("unmarked 1.5.2 was")]
if c == "heading": setrow("unmarked 1.5.2 was", heading="Occupancy: the defalt start")
if c == "kept": edit("recovery_search.md", "Nothing has been reported", "Nothing was reported")
if c == "cut-none": setrow("unmarked 1.5.2 was", status="cut", note="hand: x")
if c == "cut-absent": setrow("The machine is in it", status="cut", note="research/recovery.md::no such sentence anywhere")
if c == "cut-decision": setrow("**Decided (owner, 2026-11-16)", status="cut", note="overtaken: nothing")
if c == "date":
    p = f"{T}/research/recovery_multiscale.md"; s = open(p).read()
    for f in glob.glob(f"{T}/research/*.md"):
        s = open(f).read(); open(f, "w").write(s.replace("(owner, 2026-11-18", "(2026-11-18"))
if c == "unnamed": edit("recovery_removal.md", "## Goodness of fit", "## A heading nothing moved to\n\nText.\n\n## Goodness of fit")
if c == "table-two":
    s = open(f"{T}/research/recovery_overlap.md").read(); i = s.index("<!-- table: overlap list -->"); j = s.index("<!-- end table -->", i) + 18
    open(f"{T}/research/recovery_removal.md", "a").write("\n" + s[i:j] + "\n")
if c == "typed": edit("recovery_multiscale.md", "| 8 | 256 | 0.015 s |", "| 8 | 256 | 0.016 s |")
if c == "marker": edit("recovery_removal.md", "<!-- table: removal gof -->\n", "")
if c == "twice": rows.append(rows[find("unmarked 1.5.2 was")])
open(L, "w").write("\n".join(rows))
