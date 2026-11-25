"""List every sentence the branch wrote or changed, in the files a reader takes as what is known.
The whole of the multi-scale file; in the pattern file, research/README.md, CLAUDE.md above the conventions and
the logs' README, each sentence that is not in the file at the base word for word. No sentence is left out for
its words: the first version kept only sentences with a counting or quantifying word, and round 3 of the review
found that filter passing over the kind of sentence it was built to catch. Headings, quotations and the two
lists of pages are not sentences of ours and are left out."""
import re, subprocess, sys
BASE = "d13a138"
Q = re.compile(r"\b(every|each|all|only|never|none|always|almost never|the one|both|any|nothing|neither|no more|no one|whatever|alone|whole|once)\b|\bno [a-z]+\b|\b(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twenty-six|thirty-seven|fifty-three)\b|\b\d[\d,.]*\b", re.I)
WORDS = re.compile(r"\b(every|each|all|only|never|none|always|almost never|the one|both|any|nothing|neither|no more|whatever|alone)\b|\bno (?!bearing)[a-z]+\b", re.I)
COUNT = re.compile(r"\b(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twenty-six|thirty-seven|fifty-three)\b(?! (?:is|was|of them\b))|\b\d+ (?:of|rows|choices|quotes|pages|settings|surveys|fits|sites|samples|replicates|designs|scenarios|cases|models|books|starts|states|checks|times|lines)\b", re.I)
def sentences(text):
    out = []
    for block in re.split(r"\n\s*\n", text):
        if block.lstrip().startswith(("#", ">", "|---")): continue
        rows = [l for l in block.split("\n") if l.startswith(("| `", "| ["))]
        if rows:
            for r in rows:
                cells = [c.strip() for c in r.strip("|").split("|")]
                rid = cells[0]
                for s in re.split(r"(?<=[.:;]) (?=[A-Z`])", cells[2] if len(cells) > 3 else cells[-1]):
                    out.append((rid, s.strip()))
            continue
        lines = [l for l in block.split("\n") if not l.startswith("|")]
        # a list's items are entries of their own, each split into its sentences (round 4 of the review found
        # an item glued to the sentence before it, so that one cell of evidence answered for several claims)
        items, cur = [], []
        for l in lines:
            if l.startswith("- ") and cur:
                items.append(cur); cur = []
            cur.append(re.sub(r"^- ", "", l).strip())
        if cur: items.append(cur)
        for it in items:
            for s in re.split(r"(?<=[.]) (?=[A-Z`*])", " ".join(it)):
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
        if s.startswith(("- Rethinking:", "- BDA3:", "Rethinking: ", "BDA3: ")) or re.fullmatch(r"[\W\d]*", s): continue
        n += 1
        print(f"{n}\t{path.split('/')[-1]}\t{rid}\t{s}")
