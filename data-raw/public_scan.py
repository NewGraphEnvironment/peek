"""What would turn public at the flip: count the names that must not, by kind and surface (#8).

    python3 data-raw/public_scan.py --terms <terms.json> --conventions <filter_conventions.sh> \
        --ref <tree-ref> --hits <hits.tsv> [--only tree]

Run from the repository root after
`git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'`, so the history scanned is every
ref on origin: branches, gh-pages and each pull request's head. Prints one line per kind and
surface with its count, and writes every hit to `--hits` (kind, surface, where, the line). The
hits name what must not be published, so the file is kept out of this repository; the counts
are what `research/public.md` records.

Kinds:
  - private repos, in the three forms of the conventions repo's `private_refs.sh`: a GitHub URL, `<name>#N`, and
    a bare name for the names in `PUBLIC_LEAK_BARE_NAMES`. The private list is read from GitHub
    (`gh repo list --visibility private`) and must hold every name in
    `PUBLIC_LEAK_PRIVATE_REPOS`; this repo's own name is never one of them.
  - every kind in `--terms`, a JSON object `{"kind": {"pattern": <regex>, "blank": <regex>,
    "exempts": [<kind>, ...], "except_under": <folder>}}`: `blank` is removed from a line before
    `pattern` is matched, so a host name inside a CPU string is not counted. `exempts` names other
    kinds that do not count what this kind's pattern matches: its pattern is removed from a line
    before theirs are matched. The R&D tracking line a pull request body carries on purpose is
    counted that way, as its own kind and not as a private repo's `name#N` (#103). `except_under`
    names a folder of this repository, written with its closing `/`, in whose files the `tree`
    surface does not count the kind; every other surface and every other kind still count there.
    The terms are themselves the names, so the file lives outside the repository too.

Surfaces: `history` (every line of `git log -p --cc` over origin's refs, messages and merge
diffs included; also
counted as commits with a hit), `tree` (the files at `--ref`, `CLAUDE.md` apart), `claude_above`
and `claude_below` (`CLAUDE.md` at `--ref`, either side of its marker), `github` (the current
titles, bodies, comments, reviews and review comments of each issue and pull request),
`github_revisions` (every earlier revision of those texts and every earlier title) and `actions`
(the log of every run; a run whose log cannot be read is named, with gh's error). An edit whose
text is the current text is not an earlier revision: GitHub lists the newest edit with the
current body, so before #103 the one `github` surface counted an edited item's current text
twice. `--only tree` reads the tree and `CLAUDE.md` alone, with no network but the private repo
list, for a check before `/planning-archive`.
"""

import argparse
import json
import re
import subprocess
import sys
from collections import Counter

OWNER = "NewGraphEnvironment"
MARKER = "<!-- BEGIN SOUL CONVENTIONS"


def run(*args):
    p = subprocess.run(args, capture_output=True, text=True, errors="replace")
    if p.returncode:
        sys.exit(f"failed: {args[:3]}: {p.stderr[:500]}")
    return p.stdout


def shell_list(path, name):
    m = re.search(r'^' + name + r'="([^"]*)"', open(path).read(), re.M)
    if not m:
        sys.exit(f"{name} not found in {path}")
    return m.group(1).split()


def repo_name():
    url = run("git", "remote", "get-url", "origin").strip()
    return re.sub(r"\.git$", "", url).rsplit("/", 1)[-1].rsplit(":", 1)[-1]


def kinds_build(args):
    own = repo_name()
    private = set(json.loads(run("gh", "repo", "list", OWNER, "--visibility", "private",
                                 "--limit", "2000", "--json", "name", "--jq", "[.[].name]")))
    floor = set(shell_list(args.conventions, "PUBLIC_LEAK_PRIVATE_REPOS"))
    if not floor <= private:
        sys.exit(f"private repo list short: {len(floor - private)} floor name(s) missing")
    private.discard(own)
    bare = [b for b in shell_list(args.conventions, "PUBLIC_LEAK_BARE_NAMES") if b in private]
    alt = "|".join(re.escape(n) for n in sorted(private, key=len, reverse=True))
    end = r"(?![A-Za-z0-9_-])"
    kinds = {
        "private_url": (re.compile(r"(?:github\.com[/:]|githubusercontent\.com/|api\.github\.com/repos/)"
                                   + OWNER + r"/(?:" + alt + r")" + end, re.I), None),
        "private_ref": (re.compile(r"(?<![A-Za-z0-9_.])(?:" + alt + r")#[0-9]+", re.I), None),
        "private_bare": (re.compile(r"(?<![A-Za-z0-9_./:-])(?:" + "|".join(map(re.escape, bare))
                                    + r")(?![A-Za-z0-9_]|::|\.[A-Za-z0-9]|\()"), None),
    }
    terms = json.load(open(args.terms))
    for k, v in terms.items():
        kinds[k] = (re.compile(v["pattern"]), re.compile(v["blank"]) if v.get("blank") else None)
    for k, v in terms.items():
        for other in v.get("exempts", []):
            if other not in kinds:
                sys.exit(f"terms: {k} exempts {other}, which is not a kind")
            pat, blank = kinds[other]
            parts = [b for b in (blank.pattern if blank else None, v["pattern"]) if b]
            kinds[other] = (pat, re.compile("|".join(f"(?:{b})" for b in parts)))
    under = {k: v["except_under"] for k, v in terms.items() if "except_under" in v}
    for k, p in under.items():
        if not re.fullmatch(r"(?:[A-Za-z0-9_-][A-Za-z0-9._-]*/)+", p):
            sys.exit(f"terms: {k}'s except_under is not a folder of the repository ending in /")
    print(f"private repos: {len(private)} (floor {len(floor)}, bare {len(bare)}); "
          f"repo itself excluded: {own}")
    return kinds, under


def scan(kinds, surface, where, text, counts, hits, seen=None):
    for line in text.splitlines():
        for k, (pat, blank) in kinds.items():
            probe = blank.sub("", line) if blank else line
            if pat.search(probe):
                counts[(k, surface)] += 1
                hits.append((k, surface, where, line.strip()[:300]))
                if seen is not None:
                    seen.add((k, where))


def history(kinds, counts, hits):
    # A NUL byte cannot occur in git's text output, so no diff line can fake a boundary.
    # --cc: a merge's diff too, where a resolution can bring in text neither parent had.
    log = run("git", "log", "-p", "--cc", "--remotes=origin", "--tags", "--format=%x00%H%n%B")
    seen = set()
    for chunk in log.split("\0")[1:]:
        sha, _, body = chunk.partition("\n")
        scan(kinds, "history", sha[:9], body, counts, hits, seen)
    for k, _ in seen:
        counts[(k, "history_commits")] += 1


def tree(kinds, under, ref, counts, hits):
    for path in run("git", "ls-tree", "-r", "--name-only", ref).splitlines():
        try:
            text = run("git", "show", f"{ref}:{path}")
        except SystemExit:
            sys.exit(f"tree: cannot read {path} at {ref}")
        if "\0" in text[:8000]:
            continue
        if path == "CLAUDE.md":
            above, _, below = text.partition(MARKER)
            scan(kinds, "claude_above", path, above, counts, hits)
            scan(kinds, "claude_below", path, below, counts, hits)
        else:
            here = {k: v for k, v in kinds.items() if k not in under or not path.startswith(under[k])}
            for i, line in enumerate(text.splitlines(), 1):
                scan(here, "tree", f"{path}:{i}", line, counts, hits)


QUERY = """
query($owner: String!, $name: String!, $cursor: String) {
  repository(owner: $owner, name: $name) {
    %s(first: 10, after: $cursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number title body
        userContentEdits(first: 100) { totalCount nodes { diff } }
        comments(first: 100) { totalCount nodes { body userContentEdits(first: 20) { totalCount nodes { diff } } } }
        timelineItems(first: 100, itemTypes: [RENAMED_TITLE_EVENT]) { filteredCount
          nodes { ... on RenamedTitleEvent { previousTitle currentTitle } }
        }
        %s
      }
    }
  }
}
"""
REVIEWS = ("reviews(first: 20) { totalCount nodes { body userContentEdits(first: 10) { totalCount nodes { diff } }"
           " comments(first: 50) { totalCount nodes { body userContentEdits(first: 10) { totalCount nodes { diff } } } } } }")


def item_texts(it):
    """The current texts of one issue or pull request, and its earlier revisions and titles."""
    current, revisions = [it["title"], it["body"] or ""], []

    def edits(node):
        now = node["body"] or ""
        return [e["diff"] or "" for e in node["userContentEdits"]["nodes"] if (e["diff"] or "") != now]
    revisions += edits(it)
    for c in it["comments"]["nodes"]:
        current.append(c["body"] or "")
        revisions += edits(c)
    for r in it["timelineItems"]["nodes"]:
        revisions.append(r.get("previousTitle", ""))
    for rv in it.get("reviews", {"nodes": []})["nodes"]:
        current.append(rv["body"] or "")
        revisions += edits(rv)
        for c in rv["comments"]["nodes"]:
            current.append(c["body"] or "")
            revisions += edits(c)
    return current, revisions


def github(kinds, counts, hits):
    name = repo_name()
    n_items = Counter()
    for field, extra in (("issues", ""), ("pullRequests", REVIEWS)):
        cursor = None
        while True:
            q = QUERY % (field, extra)
            cmd = ["gh", "api", "graphql", "-f", f"query={q}", "-f", f"owner={OWNER}",
                   "-f", f"name={name}"]
            if cursor:
                cmd += ["-f", f"cursor={cursor}"]
            page = json.loads(run(*cmd))["data"]["repository"][field]
            for it in page["nodes"]:
                n_items[field] += 1
                where = f"#{it['number']}"
                revs = it.get("reviews", {"totalCount": 0, "nodes": []})
                tl = it["timelineItems"]  # its totalCount counts every event; filteredCount the renames
                cut = [it["userContentEdits"], it["comments"], revs,
                       {"totalCount": tl["filteredCount"], "nodes": tl["nodes"]}] + [
                    c["userContentEdits"] for c in it["comments"]["nodes"]]
                for rv in revs["nodes"]:
                    cut += [rv["userContentEdits"], rv["comments"]]
                    cut += [c["userContentEdits"] for c in rv["comments"]["nodes"]]
                if any(x["totalCount"] > len(x["nodes"]) for x in cut):
                    sys.exit(f"{where}: more edits or comments than one page holds")
                current, revisions = item_texts(it)
                scan(kinds, "github", where, "\n".join(current), counts, hits)
                scan(kinds, "github_revisions", where, "\n".join(revisions), counts, hits)
            if not page["pageInfo"]["hasNextPage"]:
                break
            cursor = page["pageInfo"]["endCursor"]
    print(f"github: {n_items['issues']} issues, {n_items['pullRequests']} pull requests")


def actions(kinds, counts, hits):
    runs = json.loads(run("gh", "run", "list", "--limit", "1000",
                          "--json", "databaseId,workflowName,createdAt"))
    missing = []
    for r in runs:
        try:
            log = run("gh", "run", "view", str(r["databaseId"]), "--log")
        except SystemExit as e:
            missing.append(r["databaseId"])
            print(f"actions: run {r['databaseId']} log not read: {e}")
            continue
        scan(kinds, "actions", f"{r['workflowName']} {r['databaseId']}", log, counts, hits)
    print(f"actions: {len(runs)} runs listed, {len(runs) - len(missing)} logs read, {len(missing)} not")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--terms", required=True)
    ap.add_argument("--conventions", required=True)
    ap.add_argument("--ref", required=True)
    ap.add_argument("--hits", required=True)
    ap.add_argument("--only", choices=["tree"])
    args = ap.parse_args()
    kinds, under = kinds_build(args)
    counts, hits = Counter(), []
    if args.only != "tree":
        print("history: origin/main", run("git", "rev-parse", "origin/main").strip(), "commits",
              run("git", "rev-list", "--count", "--remotes=origin", "--tags").strip())
        history(kinds, counts, hits)
    tree(kinds, under, args.ref, counts, hits)
    if args.only != "tree":
        github(kinds, counts, hits)
        actions(kinds, counts, hits)
    with open(args.hits, "w") as f:
        for h in hits:
            f.write("\t".join(h) + "\n")
    surfaces = ["history", "history_commits", "tree", "claude_above", "claude_below", "github",
                "github_revisions", "actions"]
    if args.only == "tree":
        surfaces = ["tree", "claude_above", "claude_below"]
    print("kind\t" + "\t".join(surfaces))
    for k in kinds:
        print(k + "\t" + "\t".join(str(counts[(k, s)]) for s in surfaces))


if __name__ == "__main__":
    main()
