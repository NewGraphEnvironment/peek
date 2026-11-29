"""List the earlier revisions the owner deletes by hand before the flip (#110), and fail while any remain.

    python3 data-raw/public_revisions_list.py --terms <terms.json>

The owner's remedy (2026-11-27, #103) keeps the earlier revisions of issue and pull-request text,
with three exceptions, deleted in GitHub's web UI ("edited" menu, "Delete revision from history"):
every earlier revision of #8 and of #6 whose text matches the terms file's `course` kind, and every
earlier revision of #27's body, which holds a survey design that stays private. GitHub's API cannot
delete a revision, so this script only reads them: GraphQL `userContentEdits` of each item's body
and comments. An edit whose text is the current text is not an earlier revision (GitHub lists the
newest edit with the current body), and an edit with `deletedAt` set is gone. Prints one line per
revision still to delete and exits 1 while there is one; exits 0 when none is left. The terms file
names what must not be published, so it is kept outside the repository (`public_scan.py`).
"""

import argparse
import json
import re
import subprocess
import sys

OWNER, NAME = "NewGraphEnvironment", "peek"
RULES = ((8, "course"), (6, "course"), (27, "all"))
EDITS = "userContentEdits(first: 100) { totalCount nodes { editedAt deletedAt diff } }"
NODE = "body " + EDITS + " comments(first: 100) { totalCount nodes { url body " + EDITS + " } }"
QUERY = ("query($n: Int!) { repository(owner: \"%s\", name: \"%s\") { issueOrPullRequest(number: $n) {"
         " ... on Issue { %s } ... on PullRequest { %s } } } }") % (OWNER, NAME, NODE, NODE)


def fetch(n):
    p = subprocess.run(["gh", "api", "graphql", "-f", f"query={QUERY}", "-F", f"n={n}"],
                       capture_output=True, text=True)
    if p.returncode:
        sys.exit(f"#{n}: GraphQL failed: {p.stderr[:300]}")
    item = json.loads(p.stdout)["data"]["repository"]["issueOrPullRequest"]
    if item is None:
        sys.exit(f"#{n}: not found")
    return item


def remaining(node, where, rule, course):
    edits = node["userContentEdits"]
    if edits["totalCount"] > len(edits["nodes"]):
        sys.exit(f"{where}: more edits than one page holds")
    now = node["body"] or ""
    for e in edits["nodes"]:
        text = e["diff"] or ""
        if e["deletedAt"] or text == now:
            continue
        if rule == "all" or course.search(text):
            yield f"{where} revision of {e['editedAt']}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--terms", required=True)
    args = ap.parse_args()
    course = re.compile(json.load(open(args.terms))["course"]["pattern"])
    left = []
    for n, rule in RULES:
        item = fetch(n)
        if item["comments"]["totalCount"] > len(item["comments"]["nodes"]):
            sys.exit(f"#{n}: more comments than one page holds")
        left += remaining(item, f"#{n} body", rule, course)
        for c in item["comments"]["nodes"]:
            # #27's rule is its body's; its comments, like #8's and #6's, lose what names the course
            left += remaining(c, f"#{n} comment {c['url'].rsplit('#', 1)[-1]}", "course", course)
    for line in left:
        print(line)
    print(f"{len(left)} revision(s) still to delete")
    sys.exit(1 if left else 0)


if __name__ == "__main__":
    main()
