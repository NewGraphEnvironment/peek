#!/usr/bin/env python3
"""Hold the split recovery notes to the one file they came from (peek#65).

    python3 planning/active/recovery_check.py [--moved] [root]

The old text is research/recovery.md at OLD, read with git. The new notes are every
research/recovery*.md under `root` (the repository by default, a copy for a red test).

Every run: each marked table of the old file, markers included, and each table typed by
hand is in exactly one new file, once, as one run of lines.

--moved (Phase 1): the body of every old section, its heading line left out, is in exactly one
new file, once; each point of the two "What this does not show" lists likewise. The old
file's lines above "What was decided" are its header and are exempt.

Without --moved: the ledger, planning/active/recovery-ledger.tsv. A block is a paragraph or
a bullet, outside tables, headings, comments and the header. A row is
old section, the block's first words, status, new file, new heading, note; tab separated.
Status is `kept` (the block's words stand in the target section as they were, rewrapped or
not), `condensed`, or `cut` (note: `path::text` found in the tree, or `overtaken: why`), and
`new` names a heading no old block moved to. It stops unless: every old block has one row and
every row a block; each target heading exists; each `cut` is found; every block matching
not taken|owner|decided|gate is `kept` or `condensed`, or is `cut` with `hand: why` in its
note; every "(owner, <date>" of the old text is in a new file; and every new heading is some
row's target. It prints, for a reader, every new block no old block starts, and every number
and backticked name of a `condensed` block that its target section lacks.
"""
import glob
import os
import re
import subprocess
import sys

OLD = "d7df1aab755f75989d14187061eebc1d121e8a60"
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
args = [a for a in sys.argv[1:] if a != "--moved"]
MOVED = "--moved" in sys.argv[1:]
ROOT = args[0] if args else REPO
NOT_SHOWN = ("What this does not show", "What this does not show for multi-scale occupancy")
DECISION = re.compile(r"not taken|owner|decided|gate", re.I)
bad = []


def squash(text):
    return " ".join(text.split())


old = subprocess.run(["git", "-C", REPO, "show", f"{OLD}:research/recovery.md"], capture_output=True,
                     text=True, check=True).stdout.split("\n")
new = {os.path.relpath(p, ROOT): open(p).read().split("\n")
       for p in sorted(glob.glob(os.path.join(ROOT, "research", "recovery*.md")))}


def runs(lines, needle):
    n = len(needle)
    return sum(1 for i in range(len(lines) - n + 1) if lines[i:i + n] == needle)


def held_once(needle, what):
    found = {f: runs(lines, needle) for f, lines in new.items()}
    found = {f: n for f, n in found.items() if n}
    if sum(found.values()) != 1:
        bad.append(f"{what}: in {found or 'no new file'}")


def tables(lines):
    """The marked tables (markers included) and the typed ones (runs of `|` lines)."""
    marked, typed, i = [], [], 0
    while i < len(lines):
        if lines[i].startswith("<!-- table: "):
            end = lines.index("<!-- end table -->", i)
            marked.append(lines[i:end + 1])
            i = end + 1
        elif lines[i].startswith("|"):
            j = i
            while j < len(lines) and lines[j].startswith("|"):
                j += 1
            typed.append(lines[i:j])
            i = j
        else:
            i += 1
    return marked, typed


marked, typed = tables(old)
for t in marked:
    held_once(t, f"table {t[0]}")
for t in typed:
    held_once(t, f"typed table starting {t[0][:60]!r}")
print(f"tables: {len(marked)} marked, {len(typed)} typed ({sum(map(len, typed))} lines)")


def headed(lines):
    """[(level, heading, [body lines])]: each heading with the lines up to the next."""
    out, fence = [], False
    for line in lines:
        if line.startswith("```"):
            fence = not fence
        if not fence and re.match(r"#{1,6} ", line):
            out.append((len(line) - len(line.lstrip("#")), line.lstrip("#").strip(), []))
        elif out:
            out[-1][2].append(line)
    return out


def old_sections():
    """The old file's sections by "parent/heading", from "What was decided" on."""
    out, parent = {}, None
    for level, name, body in headed(old):
        if level == 1:
            continue
        if level == 2:
            parent = name
        out[f"{parent}/{name}"] = (name, body)
    return out


def trim(lines):
    lines = list(lines)
    while lines and not lines[0].strip():
        lines.pop(0)
    while lines and not lines[-1].strip():
        lines.pop()
    return lines


def blocks(body):
    """Paragraphs and bullets, each one string; tables and comments left out."""
    out, cur = [], []

    def close():
        if cur:
            out.append(squash(" ".join(cur)))
            cur.clear()

    for line in body:
        if not line.strip() or line.startswith("|") or line.startswith("<!--"):
            close()
            continue
        if re.match(r"(- |\d+\. )", line):
            close()
        cur.append(line)
    close()
    return out


def bare(block):
    return re.sub(r"^(- |\d+\. )", "", block)


OLD_SECTIONS = old_sections()

if MOVED:
    n = 0
    for key, (name, body) in OLD_SECTIONS.items():
        body = trim(body)
        if name in NOT_SHOWN:
            point = []
            for line in body + ["- "]:
                if line.startswith("- ") and point:
                    held_once(trim(point), f"point of {name}: {point[0][:50]!r}")
                    n, point = n + 1, []
                point.append(line)
        else:
            held_once(body, f"section {key}")
            n += 1
    print(f"moved: {n} bodies and points")
else:
    rows = []
    with open(os.path.join(ROOT, "planning", "active", "recovery-ledger.tsv")) as f:
        for i, line in enumerate(f, 1):
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            cells = line.split("\t")
            if len(cells) not in (5, 6):
                sys.exit(f"ledger line {i}: {len(cells)} cells")
            rows.append(dict(zip(("old", "words", "status", "file", "heading", "note"), cells + [""]),
                             line=i))
    old_blocks = [(key, bare(b)) for key, (_, body) in OLD_SECTIONS.items() for b in blocks(body)]
    targets = {}
    for path, lines in new.items():
        for _, heading, body in headed(lines):
            targets[(path, heading)] = body
    taken, used = {}, set()
    for r in rows:
        where = f"ledger line {r['line']} ({r['old']}: {r['words']})"
        if r["status"] == "new":
            if (r["file"], r["heading"]) not in targets:
                bad.append(f"{where}: no heading {r['heading']!r} in {r['file']}")
            used.add((r["file"], r["heading"]))
            continue
        if r["status"] not in ("kept", "condensed", "cut"):
            bad.append(f"{where}: status {r['status']!r}")
            continue
        hits = [i for i, (key, b) in enumerate(old_blocks)
                if key == r["old"] and b.startswith(r["words"])]
        if len(hits) != 1:
            bad.append(f"{where}: {len(hits)} old blocks start so")
            continue
        if hits[0] in taken:
            bad.append(f"{where}: the block has a row at line {taken[hits[0]]} too")
        taken[hits[0]] = r["line"]
        block = old_blocks[hits[0]][1]
        if r["status"] == "cut":
            if DECISION.search(block) and not r["note"].startswith("hand: "):
                bad.append(f"{where}: a decision is cut with no reason written by hand")
            note = r["note"][len("hand: "):] if r["note"].startswith("hand: ") else r["note"]
            if note.startswith("overtaken: "):
                continue
            path, sep, text = note.partition("::")
            full = os.path.join(ROOT if path.startswith("research/recovery") else REPO, path)
            if not sep or not text or not os.path.isfile(full):
                bad.append(f"{where}: cut with no `path::text` and no `overtaken:`: {note!r}")
            elif squash(text) not in squash(open(full).read()):
                bad.append(f"{where}: {path} does not hold {text!r}")
            continue
        target = (r["file"], r["heading"])
        used.add(target)
        if target not in targets:
            bad.append(f"{where}: no heading {r['heading']!r} in {r['file']}")
            continue
        if r["status"] == "kept":
            if block not in [bare(b) for b in blocks(targets[target])]:
                bad.append(f"{where}: `kept`, but its words are not in {r['file']}, {r['heading']}")
        else:
            text = squash(" ".join(targets[target]))
            facts = re.findall(r"`[^`]+`|(?<![\w.#])[+-]?\d[\d,]*(?:\.\d+)?%?", block)
            lacks = sorted({x for x in facts if x.rstrip(",") not in text})
            if lacks:
                print(f"LACKS {r['file']} | {r['heading']} | {r['words']}: {' '.join(lacks)}")
    for i, (key, b) in enumerate(old_blocks):
        if i not in taken:
            bad.append(f"no row for the block of {key}: {b[:60]!r}")
    for target in targets:
        if target not in used:
            bad.append(f"no row names the heading {target[1]!r} of {target[0]}")
    everything = squash(" ".join(line for lines in new.values() for line in lines))
    dates = re.findall(r"\(owner, \d{4}-\d{2}-\d{2}", squash(" ".join(old)))
    for d in sorted(set(dates)):
        if d not in everything:
            bad.append(f"{d}) is in no new file")
    old_starts = {b[:30] for _, b in old_blocks}
    for path, lines in new.items():
        for _, heading, body in headed(lines):
            for b in blocks(body):
                if bare(b)[:30] not in old_starts and not b.startswith("**Verified:**"):
                    print(f"NEW {path} | {heading} | {bare(b)[:80]}")
    kinds = [r["status"] for r in rows]
    print(f"ledger: {len(old_blocks)} old blocks; " +
          ", ".join(f"{kinds.count(k)} {k}" for k in ("kept", "condensed", "cut", "new")))
    print(f"owner's dates: {len(dates)} in the old text, {len(set(dates))} different")

for b in bad:
    print("FAIL " + b)
sys.exit(1 if bad else 0)
