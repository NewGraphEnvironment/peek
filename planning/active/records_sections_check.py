#!/usr/bin/env python3
"""Was anything lost when records.md was split (#132)?

Usage: records_sections_check.py <old-sha> [root]

Every `## ` section of records.md at <old-sha> must be in exactly one of research/records.md and
research/histories.md, identical as one block apart from the repointed lines below, which are
listed. Neither file may hold a section the old one lacked, the order within a file is the old
one, and the old preamble is records.md's apart from its Verified and Issues lists.
"""
import re
import subprocess
import sys

HISTORY = [
    "## Times of day from records",
    "## The cameras' clock",
    "## The species by units matrix",
    "## Units larger than a deployment, and short visits",
]
# (old text, new text): each must occur once in the old file and once in the new ones
REPOINTS = [
    ("site-years (`pk_history_units()`, below).",
     "site-years (`pk_history_units()`: `histories.md`, \"Units larger than a deployment, and short visits\")."),
    ("for `pk_fit_overlap()`: see below. A",
     "for `pk_fit_overlap()`: see `histories.md`, \"Times of day from records\". A"),
    ("and the example's log of the next section.",
     "and the example's log that \"Units larger than a deployment, and short visits\" names."),
]


def split(text):
    parts = re.split(r"(?m)^(?=## )", text)
    return parts[0], [p.rstrip("\n") for p in parts[1:]]


def title(section):
    return section.split("\n", 1)[0]


def main(sha, root="."):
    old = subprocess.run(["git", "show", f"{sha}:research/records.md"], cwd=root, check=True,
                         capture_output=True, text=True).stdout
    new = {name: open(f"{root}/research/{name}.md", encoding="utf-8").read()
           for name in ("records", "histories")}
    bad = []
    for before, after in REPOINTS:
        if old.count(before) != 1:
            bad.append(f"repoint: old text found {old.count(before)} times: {before!r}")
        n = sum(t.count(after) for t in new.values())
        if n != 1:
            bad.append(f"repoint: new text found {n} times: {after!r}")
    old_head, old_secs = split(old)
    heads, secs = {}, {}
    for name, text in new.items():
        for before, after in REPOINTS:
            text = text.replace(after, before)
        heads[name], secs[name] = split(text)
    for s in old_secs:
        want = "histories" if title(s) in HISTORY else "records"
        where = [name for name in secs for t in secs[name] if title(t) == title(s)]
        if where != [want]:
            bad.append(f"{title(s)}: in {where}, wanted [{want!r}]")
        elif s not in secs[want]:
            bad.append(f"{title(s)}: changed in {want}.md")
    old_titles = [title(s) for s in old_secs]
    for name, ss in secs.items():
        t = [title(s) for s in ss]
        extra = [x for x in t if x not in old_titles]
        if extra:
            bad.append(f"{name}.md: sections the old file lacked: {extra}")
        if t != [x for x in old_titles if x in t]:
            bad.append(f"{name}.md: sections out of the old order")

    def body(head):
        head = re.sub(r"(?s)\*\*Verified:\*\*.*?\*\*Produced\s+by:\*\*", "", head)
        return head.rstrip("\n")

    if body(old_head) != body(heads["records"]):
        bad.append("records.md: preamble changed outside the Verified and Issues lists")
    print("repointed lines:")
    for before, after in REPOINTS:
        print(f"  - {before}\n  + {after}")
    print(f"sections: {len(old_secs)} old, {len(secs['records'])} in records.md, "
          f"{len(secs['histories'])} in histories.md")
    for b in bad:
        print("FAIL", b)
    print("OK" if not bad else f"{len(bad)} problem(s)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
