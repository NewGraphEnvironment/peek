"""List every sentence that counts or quantifies, in the text this branch wrote or changed.
Candidates: the whole of the multi-scale file; in the pattern file, README, CLAUDE.md and the logs' README, the
sentences of paragraphs or rows the branch added or changed (a sentence not in the file at the base)."""
import re, subprocess, sys
BASE = "d13a138"
Q = re.compile(r"\b(every|each|all|only|never|none|always|almost never|the one|both|any|nothing|neither|no more|no one|whatever|alone|whole|once)\b|\bno [a-z]+\b|\b(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twenty-six|thirty-seven|fifty-three)\b|\b\d[\d,.]*\b", re.I)
WORDS = re.compile(r"\b(every|each|all|only|never|none|always|almost never|the one|both|any|nothing|neither|no more|whatever|alone)\b|\bno (?!bearing)[a-z]+\b", re.I)
COUNT = re.compile(r"\b(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twenty-six|thirty-seven|fifty-three)\b(?! (?:is|was|of them\b))|\b\d+ (?:of|rows|choices|quotes|pages|settings|surveys|fits|sites|samples|replicates|designs|scenarios|cases|models|books|starts|states|checks|times|lines)\b", re.I)
def sentences(text):
    out = []
    for block in re.split(r"\n\s*\n", text):
        if block.lstrip().startswith(("#", ">", "|---")): continue
        rows = [l for l in block.split("\n") if l.startswith("| `")]
        if rows:
            for r in rows:
                cells = [c.strip() for c in r.strip("|").split("|")]
                rid = cells[0]
                for s in re.split(r"(?<=[.:;]) (?=[A-Z`])", cells[2] if len(cells) > 2 else ""):
                    out.append((rid, s.strip()))
            continue
        flat = " ".join(l.strip() for l in block.split("\n") if not l.startswith("|"))
        flat = re.sub(r"^- ", "", flat)
        for s in re.split(r"(?<=[.]) (?=[A-Z`*])", flat):
            if s.strip(): out.append(("", s.strip()))
    return out
def base(path):
    r = subprocess.run(["git", "show", f"{BASE}:{path}"], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""
def norm(s): return re.sub(r"\s+", " ", s)
files = [("research/bayesian_alignment_multiscale.md", None), ("research/bayesian_alignment.md", None),
         ("research/README.md", None), ("CLAUDE.md", "# Agent Operating Rules"), ("data-raw/logs/bayesian_alignment/README.md", None)]
n = 0
for path, stop in files:
    text = open(path, encoding="utf-8").read()
    if stop: text = text[:text.index(stop)]
    old = norm(base(path))
    for rid, s in sentences(text):
        if norm(s) in old: continue            # stood at the base, word for word
        if not (WORDS.search(s) or COUNT.search(s)): continue
        n += 1
        print(f"{n}\t{path.split('/')[-1]}\t{rid}\t{s}")
