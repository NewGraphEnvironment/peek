#!/usr/bin/env python3
"""Did splitting the lessons files and adding #185's numbered lessons lose or invent anything?

Usage, from the repository: lessons_check.py <old-sha> [root]

The old files are research/lessons.md and research/lessons_results.md at <old-sha>. The new ones
are those two, research/lessons_reads.md and research/lessons_articles.md under <root> (default:
the current directory), where planning/active/ also holds findings.md, with #185's numbered
lessons, and lessons-ledger.tsv, one row for each thing a numbered lesson tells the reader.

It stops (exit 1) unless:

  - every old bullet is, word for word, in exactly one new file under the heading it was under,
    or is the `old_lead` of a `merged` row;
  - every numbered lesson in findings.md, by (source, number), has a row, and every row's
    (source, number) is a numbered lesson;
  - every `not taken` row has a reason (each is listed);
  - every `lead` is found exactly once in the new files, and every `old_lead` once in the old;
  - a `new` or `merged` row's lead is a bullet the old files did not hold, and a `held` row's is one
    they did; a `new` row names no `old_lead`;
  - every new bullet that is not an old one is some row's lead;
  - each such lesson carries the tags of its rows and of the old lesson merged into it, and no
    other;
  - each of the eight topic headings appears exactly once, in the file the split gives it;
  - each file's **Issues:** list is the set of issues in its lessons' tags;
  - each file is at 2,700 words or fewer, by the research check's count.

It then lists, for a reader, every backticked name and number of a numbered lesson or a merged old
bullet that the carrying lesson lacks. That list is not a failure.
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
        "Git, shell and the machines",
    ],
    "research/lessons_reads.md": ["The references and the reads against the two books"],
    "research/lessons_results.md": [
        "Logged runs, the mutation table and CI time",
        "Prototypes, rules and verdicts chosen on results",
    ],
    "research/lessons_articles.md": ["Articles, write-ups and their review"],
}
OLD = ["research/lessons.md", "research/lessons_results.md"]
WORDS_MAX = 2700
SOURCES = {"## Problem": "#56", "## From the read of richness (#80)": "#80",
           "## From the eDNA readers (#27)": "#27"}
ONE = r"#\d+, \d{4}-\d{2}-\d{2}"
TAGS = re.compile(r"\((%s(?:; %s)*)\)$" % (ONE, ONE))


def bullets(text):
    """(heading, bullet joined to one line) for each top-level bullet."""
    out, cur, head = [], None, None
    for line in text.split("\n"):
        if line.startswith("## "):
            head, cur = line[3:], None
        elif line.startswith("- "):
            cur = [head, [line[2:].strip()]]
            out.append(cur)
        elif cur is not None and line.startswith("  "):
            cur[1].append(line.strip())
    return [(h, " ".join(b)) for h, b in out]


def tags(bullet):
    m = TAGS.search(bullet)
    return set(m.group(1).split("; ")) if m else set()


def lead_of(bullet):
    m = re.match(r"\*\*(.*?)\*\*", bullet)
    return m.group(1) if m else None


def words(text):
    n, fence = 0, False
    for line in text.splitlines():
        s = line.strip()
        if s.startswith("```"):
            fence = not fence
        elif not fence and not s.startswith("|"):
            n += len(s.split())
    return n


def numbered(text):
    """{(source, number): the lesson's text} from findings.md."""
    out, source, cur = {}, None, None
    for line in text.split("\n"):
        if line.startswith("## "):
            source, cur = SOURCES.get(line.strip()), None
            continue
        m = re.match(r"(\d+)\. (\*\*.*)", line)
        if m and source:
            cur = (source, m.group(1))
            out[cur] = m.group(2)
        elif not line.strip():
            cur = None
        elif cur:
            out[cur] += " " + line.strip()
    return out


def marks(text):
    body = TAGS.sub("", text)
    names = set(re.findall(r"`([^`]+)`", body))
    numbers = set(re.findall(r"(?<![\w.])#?\d+(?:[.,:]\d+)*(?:e-?\d+)?(?!\w)",
                             re.sub(r"`[^`]+`", " ", body)))
    return names | numbers


def read(root, path):
    with open(os.path.join(root, path), encoding="utf-8") as fh:
        return fh.read()


def main(sha, root="."):
    bad = []
    old = []
    for f in OLD:
        old += bullets(subprocess.run(["git", "show", f"{sha}:{f}"], check=True,
                                      capture_output=True, text=True).stdout)
    texts = {f: read(root, f) for f in HEADINGS}
    new = [x for t in texts.values() for x in bullets(t)]
    with open(os.path.join(root, "planning/active/lessons-ledger.tsv"), encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh, delimiter="\t", quoting=csv.QUOTE_NONE))
    lessons = numbered(read(root, "planning/active/findings.md"))

    seen = []
    for f, t in texts.items():
        here = [line[3:] for line in t.split("\n") if line.startswith("## ")]
        seen += here
        if sorted(here) != sorted(HEADINGS[f]):
            bad.append(f"{f}: headings are {here}, wanted {HEADINGS[f]}")
        listed = re.search(r"\*\*Issues:\*\*(.*?)\*\*Produced", t, re.S)
        listed = set(re.findall(r"#\d+", listed.group(1))) if listed else set()
        tagged = {x.split(",")[0] for _, b in bullets(t) for x in tags(b)}
        if listed != tagged:
            bad.append(f"{f}: Issues list lacks {sorted(tagged - listed)}, has extra {sorted(listed - tagged)}")
        if words(t) > WORDS_MAX:
            bad.append(f"{f}: {words(t)} words, over {WORDS_MAX}")
    bad += [f"heading {h!r} appears {seen.count(h)} times"
            for h in sum(HEADINGS.values(), []) if seen.count(h) != 1]

    new_by_lead, old_by_lead = {}, {}
    for h, b in new:
        new_by_lead.setdefault(lead_of(b), []).append(b)
        if lead_of(b) is None or not tags(b):
            bad.append(f"a lesson with no bold lead or no tag: {b[:60]!r}")
    for h, b in old:
        old_by_lead.setdefault(lead_of(b), []).append(b)

    def found(lead, table, where):
        n = len(table.get(lead, []))
        if n != 1:
            bad.append(f"{where}: lead found {n} times: {lead!r}")
        return n == 1

    want, merged_old, not_taken = {}, set(), []
    old_texts = {b for _, b in old}
    for i, r in enumerate(rows, start=2):
        where = f"ledger line {i}"
        key = (r["source"], r["number"])
        if key not in lessons:
            bad.append(f"{where}: no numbered lesson {key}")
        if r["status"] not in ("new", "merged", "held", "not taken"):
            bad.append(f"{where}: status {r['status']!r}")
            continue
        if r["status"] == "not taken":
            not_taken.append(f"{key}: {r['claim']}: {r['why']}")
            if not r["why"].strip():
                bad.append(f"{where}: not taken, with no reason")
            continue
        ok = found(r["lead"], new_by_lead, where)
        if ok and (new_by_lead[r["lead"]][0] in old_texts) != (r["status"] == "held"):
            bad.append(f"{where}: {r['status']}, and its lead is "
                       f"{'a standing' if r['status'] != 'held' else 'not a standing'} bullet: {r['lead']!r}")
        if r["status"] == "new" and r["old_lead"]:
            bad.append(f"{where}: new, and names an old_lead")
        tagset = want.setdefault(r["lead"], set())
        tagset.add(r["tag"])
        if r["status"] == "merged":
            merged_old.add(r["old_lead"])
        if r["status"] in ("merged", "held") and found(r["old_lead"], old_by_lead, where):
            tagset.update(tags(old_by_lead[r["old_lead"]][0]))
        if ok:
            for t in sorted(tagset - tags(new_by_lead[r["lead"]][0])):
                bad.append(f"{where}: tag ({t}) is not on {r['lead']!r}")
    bad += [f"numbered lesson {k} has no row" for k in lessons
            if k not in {(r["source"], r["number"]) for r in rows}]

    old_set, new_set = set(old), set(new)
    for h, b in old:
        n = new.count((h, b))
        if n == 0 and lead_of(b) in merged_old:
            continue
        if n != 1:
            bad.append(f"old bullet found {n} times under {h!r}: {b[:60]!r}")
    for h, b in new:
        if (h, b) in old_set:
            continue
        lead = lead_of(b)
        if lead not in want:
            bad.append(f"a new bullet that no row targets: {lead!r}")
            continue
        for t in sorted(tags(b) - want[lead]):
            bad.append(f"tag ({t}) on {lead!r} is from none of its rows")

    missing = []

    def lacking(label, source_text, lead):
        target = " ".join(TAGS.sub("", x) for x in new_by_lead.get(lead, []))
        flat = target.replace("**", "")
        lost = sorted(m for m in marks(source_text) if not re.search(
            r"(?<![\w])" + re.escape(m) + r"(?![\w]|[.,:]\d)", flat))
        if lost:
            missing.append(f"{label}: " + " | ".join(lost))

    for key, text in lessons.items():
        leads = {r["lead"] for r in rows if (r["source"], r["number"]) == key and r["lead"]}
        lacking(f"{key[0]} {key[1]}", text, next(iter(leads), None))
    for lead in sorted(merged_old):
        if old_by_lead.get(lead):
            lacking(f"merged {lead[:40]!r}", old_by_lead[lead][0],
                    next(r["lead"] for r in rows if r["old_lead"] == lead))

    print(f"old bullets {len(old)}, new bullets {len(new)}, rows {len(rows)}, numbered lessons {len(lessons)}")
    for status in ("new", "merged", "held", "not taken"):
        print(f"  {status}: {sum(r['status'] == status for r in rows)}")
    print("  " + ", ".join(f"{f.split('/')[1]} {words(t)}" for f, t in texts.items()) + " words")
    for x in not_taken:
        print("NOT TAKEN", x)
    print(f"names and numbers a carrying lesson lacks ({len(missing)}):")
    for m in missing:
        print("  " + m)
    for b in bad:
        print("FAIL", b)
    print("OK" if not bad else f"{len(bad)} problem(s)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
