"""Rewrite the tables in research/dependencies.md from research/dependencies.csv (peek#7).

Run from the repo root, after data-raw/dependencies_measure.R:

    python3 data-raw/dependencies_tables.py

Each table sits between `<!-- table: NAME -->` and `<!-- end table -->` in the document and is
replaced in place; the prose around it is not touched. Every number comes from the CSV. The
verdicts are the decisions, written by hand below. The script stops if a candidate has no
verdict, or if one marked "use" is barred from use by a clause of the rule (the CSV's
`rule_out` column, which the measuring script fills the same way for every candidate).
"""
import csv
import os
import re
import subprocess
import sys

DOC = "research/dependencies.md"
# `--rows` prints each row of a CSV as its table line and changes nothing: for
# data-raw/dependencies_fail_check.R, which names the CSV in DEPENDENCIES_CSV.
ROWS_ONLY = "--rows" in sys.argv
# The separator between entries is the rule file's, read from it and not typed again.
DEP_SEP = re.search(r'^dep_sep <- "([^"]+)"', open("data-raw/dependencies_rule.R").read(), re.M).group(1)
rows = list(csv.DictReader(open(os.environ.get("DEPENDENCIES_CSV", "research/dependencies.csv"))))
by = {r["package"]: r for r in rows}

VERDICT = {
    # reading
    "camtrapdp": "use, when peek#5 takes Camtrap DP",
    "frictionless": "comes with camtrapdp",
    "camtraptor": "build; read as a reference",
    "camtrapR": "build; read as a reference",
    "R2camtrapdp": "not taken",
    "wildrtrax": "out of peek: a fetch",
    "rgbif": "out of peek: a fetch",
    "naturecounts": "out of peek: a fetch",
    "bisonpictools": "not taken; read as a reference",
    "own:reading": "build",
    # fitting
    "unmarked": "wrap: confirmed for occupancy (peek#3); multi-scale is our own (peek#11)",
    "spOccupancy": "second, if a spatial or multi-species model is needed",
    "ubms": "not taken",
    "flocker": "not taken",
    "occumb": "not taken",
    "eDNAoccupancy": "not taken",
    "msocc": "not taken",
    "nimbleEcology": "not taken",
    "detect": "not taken",
    "Hmsc": "not taken",
    "FSA": "build, tested against it (peek#12; in Suggests as the oracle)",
    "overlap": "build, tested against it (peek#13; in Suggests as an oracle)",
    "activity": "build, tested against it (peek#13; in Suggests as an oracle)",
    "iNEXT": "wrap, its two intervals not as given (peek#14; in Suggests)",
    "iNEXT.3D": "not taken",
    "vegan": "not taken",
    "lme4": "not taken",
    "MuMIn": "not taken",
    "embr": "not taken now",
    "jmbr": "not taken now",
    "smbr": "not taken now",
    "smbr2": "not taken now",
    "tmbr": "not taken now",
    "mcmcr": "not taken now",
    "mcmcderive": "not taken now",
    "universals": "not taken now",
    "term": "not taken now",
    "nlist": "not taken now",
    "extras": "not taken now",
    "newdata": "not taken now",
    "rescale": "not taken now",
    "own:fitting": "build, for multi-scale occupancy, removal and activity overlap",
    # simulation
    "ssdsims": "not taken; read as a reference",
    "own:simulation": "build",
    # argument checks
    "chk": "use",
    "checkmate": "not taken",
    "rlang": "not taken",
    "own:argument checks": "not taken",
    # our own
    "crate": "use",
    "bag": "not a dependency",
    "flick": "not a dependency",
    "knowledge": "wrap: one call from the electrofishing reader (peek#26; in Suggests)",
}
missing = [r["package"] for r in rows if r["package"] not in VERDICT]
extra = [p for p in VERDICT if p not in by]
if not ROWS_ONLY and (missing or extra):
    sys.exit(f"verdicts out of step with the CSV: missing {missing}, extra {extra}")
if not ROWS_ONLY:
    # The rule columns in the CSV must be the current rule's: the check recomputes them.
    check = subprocess.run(["Rscript", "data-raw/dependencies_rule_check.R"], capture_output=True, text=True)
    if check.returncode != 0:
        sys.exit("data-raw/dependencies_rule_check.R failed, so no table was written:\n" + check.stderr[-600:])
# "Use" needs every clause tested and passed: an untested clause is not a pass.
barred = [p for p, v in VERDICT.items()
          if p in by and v.startswith("use") and (by[p]["rule_out"] or by[p]["rule_untested"])]
if barred and not ROWS_ONLY:
    sys.exit("marked 'use' but ruled out of use, or not fully tested: " + ", ".join(
        f"{p} (out: {by[p]['rule_out'] or 'nothing'}; untested: {by[p]['rule_untested'] or 'nothing'})"
        for p in barred))


def num(x):
    return f"{int(float(x)):,}"


def needs(r):
    # The labels are matched once, by the rule file, and stored in `needs_named`.
    out = [x for x in r["needs_named"].split("; ") if x]
    if r["on_cran"] == "TRUE":
        compiled = r["needs_compilation"] == "yes"
    elif r["tree_read"] == "TRUE":
        compiled = r["has_src"] == "TRUE"
    else:
        return ", ".join(["compiled: not read"] + out)
    if compiled:
        out.insert(0, "compiled")
    return ", ".join(out) if out else "nothing more"


def line(r):
    p = r["package"]
    if p.startswith("own:"):
        return f"| our own | | | | | | | | | {VERDICT[p]} |"
    if r["on_cran"] == "TRUE":
        cran = f"{r['cran_version']}, {r['cran_published']}; {r['cran_checks']}"
        use = f"{num(r['downloads_year'])}; {r['revdeps_strong']}" if r["downloads_year"] else "not read"
        lic = r["licence"]
    else:
        cran = "not on CRAN"
        if r["r_universe"] == "TRUE":
            use = f"r-universe: {r['r_universe_usedby'] or '?'} dependents"
        elif r["r_universe"] == "FALSE":
            use = "not on r-universe"
        else:
            use = "not read"
        lic = r["repo_licence"] or ("none stated" if r["description_read"] == "TRUE" else "not read")
    if r["gh_found"] != "TRUE":
        act = tests = resp = "no repo read"
    else:
        if r["repo_behind_cran"] == "TRUE":
            act = "repo is behind CRAN: not its home"
        elif r["commits_read"] != "TRUE":
            act = "not read"
        else:
            act = f"{r['commits_people']} ({r['commit_authors']})"
            if int(r["commits_sweep"]) or int(r["commits_bot"]):
                act += f"; {r['commits_sweep']} sweep, {r['commits_bot']} bot"
        if r["coverage_read"] != "TRUE":
            cov = "not read"
        else:
            cov = f"{r['coverage_pct']}%" if r["coverage_pct"] else "none published"
        tests = f"{r['test_files']}; {cov}" if r["test_files"] else f"not read; {cov}"
        if r["response_read"] != "TRUE":
            resp = "not read"
        elif int(r["outside_items"]) == 0:
            resp = "none opened"
        else:
            resp = f"{r['outside_answered']} of {r['outside_items']}"
            if r["response_days_median"]:
                resp += f"; {r['response_days_median']} d"
    if r["deps_installed"]:
        weight = f"{r['deps_installed']}; {needs(r)}"
        if r["deps_unresolved"]:
            other = r["deps_unresolved"].split(DEP_SEP)
            named = other[0] if len(other) == 1 else ", ".join(other[:-1]) + " and " + other[-1]
            weight += f"; plus whatever {named} would add"
    else:
        weight = "not read"
    lic = lic.replace("|", "or")
    return (f"| {p} | {cran} | {use} | {lic} | {act} | {tests} | {resp} | {weight} "
            f"| {ruled(r)} | {VERDICT[p]} |")


def ruled(r):
    out = r["rule_out"] or "nothing"
    return out + (f"; untested: {r['rule_untested']}" if r["rule_untested"] else "")


HEAD = ("| package | CRAN: version, published; checks | downloads in a year; CRAN packages that "
        "need it | licence | commits by people (authors) in 12 months | test files; coverage "
        "| outside issues and pull requests answered; median days | packages it installs; what "
        "else it needs | ruled out of use by | verdict |\n|---|---|---|---|---|---|---|---|---|---|")


def table(role):
    return "\n".join([HEAD] + [line(r) for r in rows if r["role"] == role])


def clauses():
    measured = [r for r in rows if not r["package"].startswith("own:")]
    seen = {}
    for r in measured:
        for clause in filter(None, r["rule_out"].split("; ")):
            seen.setdefault(re.sub(r"^needs .*", "needs a separate install", clause), []).append(r["package"])
    any_clause = sum(1 for r in measured if r["rule_out"])
    untested = [r["package"] for r in measured if r["rule_untested"]]
    out = ["| clause | candidates | which |", "|---|---|---|"]
    for clause, pkgs in sorted(seen.items(), key=lambda kv: -len(kv[1])):
        out.append(f"| {clause} | {len(pkgs)} | {', '.join(pkgs)} |")
    out.append(f"| **any clause** | **{any_clause} of {len(measured)}** | |")
    out.append(f"| a clause that could not be tested | {len(untested)} | {', '.join(untested)} |")
    return "\n".join(out)


if ROWS_ONLY:
    for r in rows:
        print(line(r))
    sys.exit(0)

doc = open(DOC).read()
names = ["reading", "fitting", "simulation", "argument checks", "our own", "clauses"]
for name in names:
    body = clauses() if name == "clauses" else table(name)
    # The block may be empty, and must end at its own end marker, not a later table's.
    pattern = re.compile(rf"(<!-- table: {name} -->\n)((?:(?!<!-- ).*\n)*)(<!-- end table -->)")
    if len(pattern.findall(doc)) != 1:
        sys.exit(f"{DOC} must hold exactly one `<!-- table: {name} -->` ... `<!-- end table -->`")
    doc = pattern.sub(lambda m: m.group(1) + body + "\n" + m.group(3), doc)
open(DOC, "w").write(doc)
print(f"rewrote {len(names)} tables in {DOC} from {len(rows)} rows")
