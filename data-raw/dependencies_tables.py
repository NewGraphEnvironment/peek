"""Write the measurement tables of research/dependencies.md from research/dependencies.csv.

The verdicts and reasons are hand-written below; every number in the tables is read from the CSV.
"""
import csv
import re
import sys

rows = list(csv.DictReader(open("research/dependencies.csv")))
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
    "unmarked": "wrap (provisional)",
    "spOccupancy": "wrap, second (provisional)",
    "ubms": "not taken",
    "flocker": "not taken",
    "occumb": "disqualified",
    "eDNAoccupancy": "disqualified",
    "msocc": "disqualified",
    "nimbleEcology": "not taken",
    "detect": "not taken",
    "Hmsc": "not taken",
    "FSA": "build, tested against it (provisional)",
    "overlap": "disqualified; build, tested against it (provisional)",
    "activity": "disqualified; build, tested against it (provisional)",
    "iNEXT": "wrap (provisional)",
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
    "own:fitting": "build, for removal and activity overlap",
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
}
missing = [r["package"] for r in rows if r["package"] not in VERDICT]
extra = [p for p in VERDICT if p not in by]
if missing or extra:
    sys.exit(f"verdicts out of step with the CSV: missing {missing}, extra {extra}")


def num(x):
    return "" if x == "" else f"{int(float(x)):,}"


def needs(r):
    text = " ".join([r["system_requirements"], r["system_requirements_deps"]])
    out = []
    for pat, label in [
        (r"JAGS", "JAGS"), (r"rstan|StanHeaders", "Stan toolchain"), (r"nimble \(", "nimble"),
        (r"GDAL", "GDAL"), (r"ExifTool", "ExifTool"), (r"Python", "Python"),
        (r"ImageMagick", "ImageMagick"),
    ]:
        if re.search(pat, text):
            out.append(label)
    compiled = r["needs_compilation"] == "yes" or r["has_src"] == "TRUE"
    if compiled:
        out.insert(0, "compiled")
    return ", ".join(out) if out else "none"


def line(r):
    p = r["package"]
    if p.startswith("own:"):
        return f"| our own | | | | | | | | {VERDICT[p]} |"
    if r["on_cran"] == "TRUE":
        cran = f"{r['cran_version']}, {r['cran_published']}; {r['cran_checks']}"
        use = f"{num(r['downloads_year'])}; {r['revdeps_strong']}"
        lic = r["licence"]
    else:
        cran = "not on CRAN"
        ru = r["r_universe_usedby"]
        use = f"r-universe: {ru} dependents" if r["r_universe"] == "TRUE" else "not on r-universe"
        lic = r["repo_licence"] or "not read"
    if r["gh_found"] != "TRUE":
        act = tests = resp = "no GitHub home read"
    else:
        act = f"{r['commits_people']} ({r['commit_authors']})"
        if int(r["commits_sweep"] or 0) or int(r["commits_bot"] or 0):
            act += f"; {r['commits_sweep']} sweep, {r['commits_bot']} bot"
        cov = f"{r['coverage_pct']}%" if r["coverage_pct"] else "not published"
        tests = f"{r['test_files']}; {cov}"
        n = int(r["outside_items"])
        resp = "none opened" if n == 0 else f"{r['outside_answered']} of {n}" + (
            f"; {r['response_days_median']} d" if r["response_days_median"] else "")
    weight = f"{r['deps_recursive'] or '?'}; {needs(r)}"
    lic = lic.replace("|", "or")
    return f"| {p} | {cran} | {use} | {lic} | {act} | {tests} | {resp} | {weight} | {VERDICT[p]} |"


HEAD = ("| package | CRAN: version, published; checks | downloads in a year; packages that import it "
        "| licence | commits by people (authors) in 12 months | test files; coverage "
        "| outside issues and pull requests answered; median days | packages it installs; needs "
        "| verdict |\n|---|---|---|---|---|---|---|---|---|")

for role in ["reading", "fitting", "simulation", "argument checks", "our own"]:
    print(f"<!-- table: {role} -->")
    print(HEAD)
    for r in rows:
        if r["role"] == role:
            print(line(r))
    print()
