#!/usr/bin/env python3
"""Did the consolidation of research/lessons.md lose or invent anything a script can see (#132)?

Usage: lessons_check.py <old-sha> [root]

The old file is research/lessons.md at <old-sha>. The new ones are research/lessons.md and
research/lessons_results.md. planning/active/lessons-ledger.tsv holds one row for each thing an
old lesson tells the reader. It stops (exit 1) unless:

  - every old bullet has a row, and each row's first words are that bullet's;
  - every lead a row names is found exactly once in the new files;
  - every tag of a `kept` or `merged` row's bullet is on the lesson that carries it;
  - no new lesson carries a tag none of its `kept` or `merged` rows has;
  - every `superseded` row names what overtook it: a lead, or `path::text` found in the tree;
  - every new lesson ends in a tag and is the target of a `kept` or `merged` row;
  - each of the eight topic headings appears exactly once, in the file the split gives it;
  - each file's **Issues:** list is the set of issues in its lessons' tags.

It then lists, for a reader, every backticked name and number in an old bullet that the lessons
its rows point at do not have. That list is not a failure.
"""
import csv
import os
import re
import subprocess
import sys

HEADINGS = {
    "research/lessons.md": [
        "Models and the code they share",
        "Tests and guards",
        "Readers",
        "The references and the reads against the two books",
        "Git, shell and the machines",
    ],
    "research/lessons_results.md": [
        "Logged runs, the mutation table and CI time",
        "Prototypes, rules and verdicts chosen on results",
        "Articles, write-ups and their review",
    ],
}
NEW = list(HEADINGS)
ONE = r"#\d+, \d{4}-\d{2}-\d{2}"
TAGS = re.compile(r"\((%s(?:; %s)*)\)$" % (ONE, ONE))


def bullets(text):
    """Each top-level bullet joined to one line."""
    out, cur = [], None
    for line in text.split("\n"):
        if line.startswith("- "):
            cur = [line[2:].strip()]
            out.append(cur)
        elif cur is not None and line.startswith("  "):
            cur.append(line.strip())
        elif line.startswith("## "):
            cur = None
    return [" ".join(b) for b in out]


def tags(bullet):
    m = TAGS.search(bullet)
    return set(m.group(1).split("; ")) if m else set()


def first_words(bullet):
    return " ".join(bullet.replace("**", "").split()[:6])


def lead_of(bullet):
    m = re.match(r"\*\*(.*?)\*\*", bullet)
    return m.group(1) if m else None


def marks(bullet):
    """The backticked names and the numbers of a bullet, its tags aside."""
    body = TAGS.sub("", bullet)
    names = set(re.findall(r"`([^`]+)`", body))
    numbers = set(re.findall(r"(?<![\w.])#?\d+(?:[.,:]\d+)*(?:e-?\d+)?(?!\w)", re.sub(r"`[^`]+`", " ", body)))
    return names | numbers


def main(sha, root="."):
    old = bullets(subprocess.run(["git", "show", f"{sha}:research/lessons.md"], cwd=root, check=True,
                                 capture_output=True, text=True).stdout)
    texts = [open(os.path.join(root, f), encoding="utf-8").read() for f in NEW]
    new = [b for t in texts for b in bullets(t)]
    with open(os.path.join(root, "planning/active/lessons-ledger.tsv"), encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh, delimiter="\t", quoting=csv.QUOTE_NONE))
    bad = []

    for f, t in zip(NEW, texts):
        seen = [line[3:] for line in t.split("\n") if line.startswith("## ")]
        if sorted(seen) != sorted(HEADINGS[f]):
            bad.append(f"{f}: headings are {seen}, wanted {HEADINGS[f]}")
        listed = re.search(r"\*\*Issues:\*\*(.*?)\*\*Produced", t, re.S)
        listed = set(re.findall(r"#\d+", listed.group(1))) if listed else set()
        tagged = {x.split(",")[0] for b in bullets(t) for x in tags(b)}
        if listed != tagged:
            bad.append(f"{f}: Issues list lacks {sorted(tagged - listed)}, has extra {sorted(listed - tagged)}")

    by_lead = {}
    for b in new:
        by_lead.setdefault(lead_of(b), []).append(b)
        if lead_of(b) is None:
            bad.append(f"a lesson with no bold lead: {b[:60]!r}")
        if not tags(b):
            bad.append(f"a lesson that does not end in a tag: {b[:60]!r}")

    def found(lead, where):
        n = len(by_lead.get(lead, []))
        if n != 1:
            bad.append(f"{where}: lead found {n} times: {lead!r}")
        return n == 1

    covered, sources = set(), {}
    for i, r in enumerate(rows, start=2):
        where = f"ledger line {i}"
        n = int(r["bullet"])
        if not 1 <= n <= len(old):
            bad.append(f"{where}: no old bullet {n}")
            continue
        covered.add(n)
        if r["first_words"] != first_words(old[n - 1]):
            bad.append(f"{where}: first words are not bullet {n}'s")
        if r["status"] not in ("kept", "merged", "superseded"):
            bad.append(f"{where}: status {r['status']!r}")
            continue
        ok = found(r["lead"], where)
        if r["status"] == "superseded":
            over = r["overtaken_by"] or ""
            if "::" in over:
                path, text = over.split("::", 1)
                full = os.path.join(root, path)
                if not (text and os.path.isfile(full) and text in open(full, encoding="utf-8").read()):
                    bad.append(f"{where}: not in the tree: {over!r}")
            elif over:
                found(over, where)
            else:
                bad.append(f"{where}: superseded, and nothing named")
            continue
        sources.setdefault(r["lead"], set()).update(tags(old[n - 1]))
        if ok:
            for t in sorted(tags(old[n - 1]) - tags(by_lead[r["lead"]][0])):
                bad.append(f"{where}: tag ({t}) of bullet {n} is not on {r['lead']!r}")
    bad += [f"old bullet {n} has no row: {old[n - 1][:60]!r}"
            for n in range(1, len(old) + 1) if n not in covered]
    for lead, bs in by_lead.items():
        if lead not in sources:
            bad.append(f"no kept or merged row points at {lead!r}")
            continue
        for t in sorted(tags(bs[0]) - sources[lead]):
            bad.append(f"tag ({t}) on {lead!r} is from none of its rows")

    missing = []
    for n, b in enumerate(old, start=1):
        leads = {r["lead"] for r in rows if int(r["bullet"]) == n}
        leads |= {r["overtaken_by"] for r in rows if int(r["bullet"]) == n}
        # the targets' tags are left out, or a short number is "found" inside any date
        target = " ".join(TAGS.sub("", x) for lead in leads for x in by_lead.get(lead, []))
        flat = target.replace("**", "")
        lost = sorted(m for m in marks(b) if not re.search(
            r"(?<![\w])" + re.escape(m) + r"(?![\w]|[.,:]\d)", flat))
        if lost:
            missing.append(f"[{n}] " + " | ".join(lost))

    print(f"old bullets {len(old)}, rows {len(rows)}, new lessons {len(new)}")
    for status in ("kept", "merged", "superseded"):
        print(f"  {status}: {sum(r['status'] == status for r in rows)}")
    print(f"names and numbers in an old bullet that its lessons lack ({len(missing)} bullets):")
    for m in missing:
        print("  " + m)
    for b in bad:
        print("FAIL", b)
    print("OK" if not bad else f"{len(bad)} problem(s)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
