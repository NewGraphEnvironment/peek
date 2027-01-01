"""Write review-enumeration.md, beside this directory: every unit sentences_list.py lists, with what it rests on.

usage, from the package root, with <here> this script's directory:
  python3 <here>/sentences_list.py <units.tsv>
  python3 <here>/enumeration_write.py <units.tsv> <out.md>

Written for the read of richness and sample coverage (#80) on the plan of the list that closed the read of
activity overlap (its archive, enumeration/). Each unit takes the first entry of E whose key it starts with; a row
of the richness file's table is given what it rests on from its own cells and a note. The run stops unless every
unit has an entry and every entry is used. What can be counted, or computed from a CSV, a bundle or a run of the
code, is counted and computed here (the R side by enumeration_facts.R) and held to the words of the file, not
typed: a number is held at every copy of it, inside a phrase that says what it is of. Which round's readers read
a unit as it stands is read from git: the first of the commits a round read at which the unit is in its file
word for word.
"""
import csv
import os
import re
import subprocess
import sys

units = [ln.rstrip("\n").split("\t") for ln in open(sys.argv[1], encoding="utf-8")]
BASE = os.environ.get("BASE") or subprocess.run(["git", "merge-base", "origin/main", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
RI = "research/bayesian_alignment_richness.md"
PT = "research/bayesian_alignment.md"
OV = "research/bayesian_alignment_overlap.md"
RF = "research/references.md"
RM = "research/README.md"
here = os.path.dirname(os.path.abspath(__file__))
md = open(RI, encoding="utf-8").read()
flat = " ".join(md.split())
body = flat[:flat.index("## The pages read")]
pt = open(PT, encoding="utf-8").read()
problems = []


def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True, check=True).stdout


def hold(ok, what):
    if not ok:
        problems.append(what)


# ---- which round read a unit as it stands: the commit each round's readers read at, in order
ROUNDS = [
    ("16f6129", "as it stood at `16f6129`, where round 1's two readers read it"),
    ("f6f42de", "written in round 1's fixes and read as it stands by round 2's reader at `f6f42de`"),
    ("c88eb14", "written in round 2's fixes and read as it stands by round 3's reader at `c88eb14`"),
    ("4e16a37", "written in round 3's fixes and read as it stands by round 4's reader at `4e16a37`"),
]
LAST = "written after the last round's reader read; no reader has read it as it stands, and its entry says what it rests on"
files = sorted({u[1] for u in units})
at = {}
for c, _ in ROUNDS:
    for f in files:
        try:
            text = git("show", f"{c}:{f}")
        except subprocess.CalledProcessError:
            text = ""
        at[(c, f)] = re.sub(r"\s+", " ", " ".join(re.sub(r"^\s*- ", "", ln).strip() for ln in text.split("\n")))


def stage(f, kind, text):
    probe = re.sub(r"\s+", " ", text)   # a row's whole line: its `file:line` and its verdict with its text
    for n, (c, _) in enumerate(ROUNDS, 1):
        if probe in at[(c, f)]:
            return n
    return len(ROUNDS) + 1


def stage_words(st):
    return ROUNDS[st - 1][1] if st <= len(ROUNDS) else LAST


# ---- the R side: the bundle's cells, the spreads, the runs made again
facts_run = subprocess.run(["Rscript", "--vanilla", os.path.join(here, "enumeration_facts.R")], capture_output=True, text=True)
if facts_run.returncode != 0:
    sys.exit("enumeration_facts.R failed: " + facts_run.stderr[-400:])
F = dict(ln.split("=", 1) for ln in facts_run.stdout.strip().split("\n") if "=" in ln)


# ---- what can be counted
rows = [ln for ln in md.split("\n") if ln.startswith("| `")]
cells = [[c.strip() for c in ln.strip("|").split("|")] for ln in rows]
ids = [c[0].strip("`") for c in cells]
row_text = {c[0].strip("`"): c[2] for c in cells}
verdict = {c[0].strip("`"): c[-1] for c in cells}
check = open("data-raw/bayesian_alignment_check.R", encoding="utf-8").read()
entry = check[check.index("# entry: richness\n"):check.index("# end entry: richness\n")]
pattern = re.findall(r"\"(\w+)\"", re.search(r"  pattern <- c\((.*?)\n  \)", entry, re.S).group(1))
hold(set(pattern) <= set(ids), "a name in the entry's `pattern` is no row")
tally = {}
for v in verdict.values():
    tally[v] = tally.get(v, 0) + 1
pattern_ids = [ln.split("`")[1] for ln in pt.split("\n") if ln.startswith("| `")]
hold(set(pattern) <= set(pattern_ids), "a name in the entry's `pattern` is no row of the pattern file")
hold(sorted(k for k in ids if k in pattern_ids) == sorted(pattern), "the rows under a pattern's name are not the entry's `pattern`")
cite = re.compile(r"(Rethinking|BDA3) ch\. ([0-9]+), pp?\. ([0-9]+)(?:-([0-9]+))?")
quote_rx = re.compile(r'"([^"]+)"\s*\((mcelreath2020StatisticalRethinking|gelman_etal2013Bayesiandata), pp?\. ([0-9]+)\)')
quotes = quote_rx.findall(body)
theirs = {q for f_ in (PT, OV) for q, _, _ in quote_rx.findall(" ".join(open(f_, encoding="utf-8").read().split()))}
hold(quotes and theirs and not ({q for q, _, _ in quotes} & theirs), "a quotation of this file is also the pattern file's or the overlap file's")


def pages_of(text):
    out = set()
    for b, _, p1, p2 in cite.findall(text):
        out |= {(b, n) for n in range(int(p1), int(p2 or p1) + 1)}
    for _, key, page in quote_rx.findall(text):
        out.add(("BDA3" if key.startswith("gelman") else "Rethinking", int(page)))
    return out


page_chapter = {}
for b, c, p1, p2 in cite.findall(body):
    for n in range(int(p1), int(p2 or p1) + 1):
        page_chapter[(b, n)] = int(c)
sections = re.split(r"\n(?=### )", md[md.index("## The questions, one at a time"):md.index("## The choices")])[1:]
for s in sections:
    head = s.split("\n", 1)[0]
    named = set()
    for book, chs in re.findall(r"(Rethinking|BDA3) ch\. ([0-9, ]+)", head):
        named |= {(book, int(x)) for x in chs.replace(" ", "").split(",") if x}
    text = " ".join(s.split("\n")[1:])
    cited = {(b, int(c)) for b, c, _, _ in cite.findall(text)}
    for _, key, page in quote_rx.findall(text):
        book = "BDA3" if key.startswith("gelman") else "Rethinking"
        cited.add((book, page_chapter.get((book, int(page)))))
    hold(named == cited, f"{head}: names {sorted(named)} and cites {sorted(cited, key=str)}")
listed = {(b, int(n)) for b, ns in re.findall(r"^- (Rethinking|BDA3): ([0-9, ]+)$", md, re.M) for n in ns.split(",")}
hold(listed == pages_of(body), f"the pages listed are not the pages cited: {sorted(listed ^ pages_of(body))}")
n_cites = len(cite.findall(body)) + len(quotes)
pin = int(re.search(r"n_pages <- (\d+)L", entry).group(1))
hold(n_cites == pin, f"{n_cites} page citations counted here and {pin} pinned")
hold(len(quotes) == int(re.search(r"n_quotes <- (\d+)L", entry).group(1)), "the quotes counted here are not the pin")

# Who opened which page. Every page listed was read on the page in Phase 2 of the read (BDA3 p. 301 at the end of
# it) and read whole by round 1b's reader, who read all 34 against the sentences that stood at round 1. A unit
# written since is credited by what is recorded, not by its round: a page I printed whole and read again for a
# fix (AGAIN, each recorded in the read's findings under its round), or a clause that cites the page and is word
# for word the one round 1b's reader read. A changed clause on a page not read again stops the run.
AGAIN = {   # the round of the read, and the commit that holds the words written from it
    ("BDA3", 211): ("round 1's", "f6f42de"), ("BDA3", 349): ("round 1's", "f6f42de"), ("BDA3", 350): ("round 1's", "f6f42de"),
    ("BDA3", 233): ("round 3's", "4e16a37"),
}
one_cite = re.compile(r"(Rethinking|BDA3) ch\. [0-9]+, pp?\. ([0-9]+)(?:-([0-9]+))?|\((mcelreath2020StatisticalRethinking|gelman_etal2013Bayesiandata), pp?\. ([0-9]+)\)")


def clauses(text):
    """Each citation of `text` with the pages it names and the words that lead to it, from the end of the sentence
    or citation before."""
    out, last = [], 0
    for m in one_cite.finditer(text):
        pre = text[last:m.start()]
        cut = pre.rfind(". ")   # the whole sentence up to the citation: a colon or a semicolon does not end it
        clause = (pre[cut + 2:] if cut >= 0 else pre).lstrip(");,.:; ") + m.group(0)
        if m.group(1):
            pages = {(m.group(1), n) for n in range(int(m.group(2)), int(m.group(3) or m.group(2)) + 1)}
        else:
            pages = {("BDA3" if m.group(4).startswith("gelman") else "Rethinking", int(m.group(5)))}
        out.append((clause, pages))
        last = m.end()
    return out


def prov(f, text, st):
    text = re.sub(r"\s+", " ", text)
    held, again = set(), {}
    for clause, pages in clauses(text):
        for pg in pages:
            if st == 1 or clause in at[(ROUNDS[0][0], f)]:
                held.add(pg)
            elif pg in AGAIN and clause in at[(AGAIN[pg][1], f)]:
                again.setdefault(AGAIN[pg][0], set()).add(pg)
            else:
                problems.append(f"{pg[0]} p. {pg[1]} is cited in words changed since round 1b's reader read it, and no read of it again is recorded: {clause[-110:]}")
    name = lambda ps: ", ".join(f"{b_} p. {n}" for b_, n in sorted(ps))
    out = []
    if held:
        out.append(name(held) + ": read on the page in Phase 2 and read whole by round 1b's reader, the words that cite it unchanged since")
    for when, ps in sorted(again.items()):
        out.append(name(ps) + f": the words that cite it written since; printed whole and read again by me for {when} fixes")
    return "; ".join(out)


# ---- what can be computed from the CSVs, held to the words of the file
def table(f):
    return list(csv.DictReader(open(os.path.join("research", f), encoding="utf-8")))


rec = {(x["design"], x["parameter"]): x for x in table("recovery.csv") if x["model"] == "richness"}
flag = {(x["design"], x["check"]): float(x["share"]) for x in table("recovery_flags.csv") if x["model"] == "richness" and x["share"] not in ("", "NA")}
rng = {(x["spread"], int(x["size"])): x for x in table("recovery_range.csv")}
th = table("recovery_range_theirs.csv")
designs = sorted({d for d, _ in rec})
kind = {d: rec[(d, "richness")]["kind"] for d in designs}
standard = [d for d in designs if kind[d] == "standard"]
hard = [d for d in designs if kind[d] == "hard"]


# the file with its citations of chapters and pages taken out, so a chapter's or a page's number is not counted as a
# copy of a measured one
numbody = re.sub(r"(Rethinking|BDA3) ch\. [0-9]+(, [0-9]+)*(, pp?\. [0-9]+(-[0-9]+)?)?", " ", body)
numbody = re.sub(r"`[^`]*:[0-9]+`", " ", numbody)   # a row's `file:line`
numbody = re.sub(r"\((mcelreath2020StatisticalRethinking|gelman_etal2013Bayesiandata), pp?\. [0-9]+\)", " ", numbody)


def said(token, *phrases):
    """Every copy of `token` in the file, above its lists of pages and as a number of its own (not inside a longer
    one), is inside one of `phrases`, each of which the file has once and which says what the number is of."""
    rx = re.compile(r"(?<![0-9.,])" + re.escape(token) + r"(?![0-9%]|[.,][0-9])")
    for p in phrases:
        hold(body.count(p) == 1, f"the file has this {body.count(p)} times, not once: {p}")
        hold(rx.search(p) is not None, f"the phrase does not hold {token}: {p}")
    inside = sum(len(rx.findall(p)) for p in phrases)
    n = len(rx.findall(numbody))
    hold(n == inside, f"{token} is in the file {n} times, and {inside} of them are held")


def r(x, d):
    return f"{abs(float(x)):.{d}f}"


camera = [rng[("camera", n)] for n in (60, 100, 150, 250, 400, 600, 1000, 2000)]
hold(len(camera) == 8 and len({k[1] for k in rng}) == 8 and len({k[0] for k in rng}) == 4 and len(rng) == 32, "the range run's cells")
lo, hi = min(float(c["cover_inext"]) for c in camera), max(float(c["cover_inext"]) for c in camera)
hold((lo, hi) == (0.6105, 0.913), "iNEXT's interval over the camera spread")
P_INEXT = ("Over the eight sizes of the range run it held the truth in 0.6105 to 0.913 of the camera spread's surveys",
           "Over the range run's eight sizes of the camera spread it held the truth in 0.6105 to 0.913 of surveys, and the interval reported in 0.865 to 0.9735")
said("0.6105", *P_INEXT)
said("0.913", *P_INEXT)
lo, hi = min(float(c["cover"]) for c in camera), max(float(c["cover"]) for c in camera)
hold((lo, hi) == (0.865, 0.9735), "the reported interval over the camera spread")
P_OURS = ("The fit starts the interval at the species observed, which the community cannot be below, and keeps iNEXT's upper end: that interval held the truth in 0.865 to 0.9735", P_INEXT[1])
said("0.865", *P_OURS)
said("0.9735", *P_OURS)
hold(all(abs(float(c["cover"]) + float(c["upper_below"]) - 1) < 1e-9 and float(c["no_interval"]) == 0 for c in rng.values()),
     "a miss of the reported interval that is not an upper end below the truth, or a fit with no interval, in the range run")
hold(body.count("in the range run every interval that missed the truth ended below it") == 1
     and body.count("and in no survey of the range run") == 1, "the two sentences on the range run's misses")
hold(len(th) == 3 and {t["reps"] for t in th} == {"500"} and {t["resamples"] for t in th} == {"50"}
     and [t["size"] for t in th] == ["60", "150", "600"], "the smaller run's three sizes")
own = sorted(float(t["holds_own"]) for t in th)
exp = sorted(float(t["holds_expected"]) for t in th)
hold((own[0], own[-1], exp[0], exp[-1]) == (0.70, 0.78, 0.884, 0.962), "iNEXT's interval for coverage")
P_TH = ("held a survey's own coverage in 0.700 to 0.780 of surveys and the coverage expected in 0.884 to 0.962",
        "it held a survey's own coverage in 0.700 to 0.780 of them and the coverage expected in 0.884 to 0.962")
for t in ("0.700", "0.780", "0.884", "0.962"):
    said(t, *P_TH)
said("500", "over 500 surveys at each of three sizes it held", "500 surveys at each of three sizes with iNEXT's interval for coverage at 50 resamples")
said("50", "500 surveys at each of three sizes with iNEXT's interval for coverage at 50 resamples")
gaps = [abs(float(rec[(d, "coverage")]["bias"])) for d in designs]
hold(len(designs) == 13 and r(max(gaps), 3) == "0.013" and all(rec[(d, "coverage")]["scale"] == "point" for d in designs), "the coverage estimate's mean over the designs")
said("0.013", "over the thirteen designs the estimate's mean was within 0.013 of the surveys' own")
hold(len(standard) == 3 and len(hard) == 10, "three standard designs and ten hard")
many600 = rng[("many_rare", 600)]
hold(r(many600["off"], 4) == "0.1042" and float(many600["bias"]) > 0 and many600["inside"] == "FALSE"
     and [n for (s_, n), c in rng.items() if s_ == "many_rare" and c["inside"] == "TRUE"] == [2000]
     and rng[("camera_62", 600)]["inside"] == "TRUE", "the other spreads at 600 units")
said("0.1042", "at 600 units the spread with many rare species is 0.1042 of its truth above it",
     "at 600 units the second camera survey's is inside, and the one with many rare species is 0.1042 of its truth above it and inside only at 2,000")
few = rec[("repeat_few", "richness")]
hold(r(few["mean"], 1) == "24.2" and few["coverage"] == "0.7715" and flag[("repeat_few", "any")] == 0.076
     and rec[("repeat_visits", "richness")]["meets_bar"] == "TRUE", "the two designs that visit sites again")
P_FEW = "With 60 sites the design meets the bar's numbers, since nearly every species is at one of them; with 15 the mean is 24.2 of 30 species, the interval holds the truth in 0.7715 of fits, and 0.076 of fits are flagged"
for t in ("24.2", "0.7715", "0.076"):
    said(t, P_FEW)
u = lambda d, form, col: float(F[f"units.{d}.{form}.{col}"])
hold([F[f"units.{d}.{f_}.cover"] for d, f_ in (("repeat_visits", "site"), ("repeat_few", "site"), ("repeat_visits", "visit"), ("repeat_few", "visit"))]
     == ["0.956", "0.905", "0.9215", "0.775"] and F["units.surveys"] == "2000", "the units bundle's coverage")
P_UC = "fits the same 2,000 surveys of each of those two designs both ways. With a site as the unit the interval holds the truth in 0.956 of them at 60 sites and 0.905 at 15, against 0.9215 and 0.775 with a visit"
for t in ("0.956", "0.905", "0.9215", "0.775"):
    said(t, P_UC)
hold([f"{u(d, f_, 'sd'):.1f}" for d, f_ in (("repeat_visits", "site"), ("repeat_few", "site"), ("repeat_visits", "visit"), ("repeat_few", "visit"))]
     == ["6.0", "11.3", "4.7", "6.7"], "the units bundle's standard deviations")
# the root mean square error the row gave beside it was cut at round 2: it was offered for the spread at round 1 and
# for distance from the truth at round 2, and with 15 sites the bundle's mean is the closer with a site as the unit
hold(u("repeat_few", "site", "mean") > u("repeat_few", "visit", "mean") and "root mean square" not in body, "the root mean square error is back in the file")
P_SD = "and the estimates lie further apart, a standard deviation of 6.0 and 11.3 species against 4.7 and 6.7"
for t in ("6.0", "11.3", "4.7", "6.7"):
    said(t, P_SD)
fu = rec[("few_units", "richness")]
hold(r(fu["mean"], 1) == "15.7" and fu["coverage"] == "0.5895" and r(fu["bias_rest"], 1) == "17.9" and r(fu["bias"], 1) == "14.3"
     and float(fu["bias"]) < 0 and r(fu["coverage_rest"], 3) == "0.290" and 0.45 < flag[("few_units", "any")] < 0.55, "the design of 15 units")
said("15.7", "with 15 units the mean is 15.7 of 30 species and the interval holds the truth in 0.5895 of fits")
said("0.5895", "with 15 units the mean is 15.7 of 30 species and the interval holds the truth in 0.5895 of fits")
P_FU = "With 15 units half the fits fail a check, and the fits that pass both are further from the truth than all fits are: 17.9 species below it against 14.3, their interval holding it in 0.290"
for t in ("17.9", "14.3", "0.290"):
    said(t, P_FU)
ev = rec[("even", "richness")]
hold(ev["meets_bar"] == "TRUE" and flag[("even", "coverage")] == 0.8845, "the design with every species detected alike")
said("0.8845", "with every species detected alike the estimate meets the bar's numbers while 0.8845 of fits fail the coverage check")
mr = rec[("many_rare", "richness")]
hold(r(mr["mean"], 1) == "15.1" and flag[("many_rare", "coverage")] == 0 and float(mr["bias_rest"]) < float(mr["bias"])
     and 0.45 < float(mr["mean"]) / float(mr["truth"]) < 0.55, "the design with many rare species at 60 units")
said("15.1", "on the design with many rare species at 60 units the mean is 15.1 of 30 species, no fit is under the coverage floor, and the fits that pass both checks average lower than all fits do")
hold(body.count("With many rare species and 60 units the mean is half the community and no fit is under the coverage floor") == 1, "the section's sentence on many rare species")
above = sorted(100 * float(rec[(d, "richness")]["bias"]) / float(rec[(d, "richness")]["truth"]) for d in standard)
hold(all(a > 0 for a in above) and f"{above[0]:.1f}" == "0.2" and f"{above[-1]:.1f}" == "3.5", "the mean above the truth on the standard designs")
P_AB = "The live test asserts the mean is above the truth on each standard design; in the logged run it is 0.2 to 3.5% above"
said("0.2", P_AB)
said("3.5%", P_AB)
shares = [flag[(d, "seen_twice")] for d in ("six_hundred", "thousand", "two_thousand")]
hold(min(shares) == 0.028 and max(shares) == 0.057 and all(flag[(d, "coverage")] == 0 for d in standard), "the standard designs' flags")
P_ST = "fewer than 0.1 of fits may fail `seen_twice`, where the pattern has one limit of 0.05 for any check. The line that holds the first is a whole line of its file four times, so the check holds only the second. In the logged run 0.028 to 0.057 of fits fail it"
said("0.028", P_ST)
said("0.057", P_ST)
flagged, rest = [], []
for d in ("six_hundred", "thousand", "two_thousand"):
    x = rec[(d, "richness")]
    n, n_rest = float(x["n"]), float(x["n_rest"])
    flagged.append((float(x["bias"]) * n - float(x["bias_rest"]) * n_rest) / (n - n_rest))
    rest.append(float(x["bias_rest"]))
hold([f"{v:.1f}" for v in flagged] == ["5.9", "1.7", "1.3"] and [f"{rest[0]:.1f}", f"{rest[1]:.1f}", f"{rest[2]:.2f}"] == ["0.9", "0.5", "0.02"],
     f"the mean among the fits a check flags: {flagged} and the rest {rest}")
P_FL = "the fits it flags average 5.9, 1.7 and 1.3 species above the truth of 30 at the three sizes, where the rest average 0.9, 0.5 and 0.02 above"
for t in ("5.9", "1.7", "1.3", "0.5", "0.02"):
    said(t, P_FL)
said("0.9", P_FL, "`coverage` fails where estimated sample coverage is under 0.9")
c400, c600 = rng[("camera", 400)], rng[("camera", 600)]
short400 = (float(c400["off"]) + 2 * float(c400["off_mcse"]) - 0.05) / float(c400["off_mcse"])
inside600 = (0.05 - float(c600["off"])) / float(c600["off_mcse"])
hold(float(c400["off"]) < 0.05 and 0.4 < short400 < 0.6 and f"{inside600:.1f}" == "3.5" and c400["inside"] == "FALSE"
     and rng[("camera", 150)]["inside"] == "TRUE" and rng[("camera", 250)]["inside"] == "TRUE"
     and all(rng[("camera", n)]["inside"] == "TRUE" for n in (600, 1000, 2000)), f"the floor's margins: {short400}, {inside600}")
said("3.5", "so the floor is 600, 3.5 errors inside on the mean")
hold(body.count("400 units is inside the bar and half an error short of the two to spare") == 1
     and body.count("the rule's own table has 150 and 250 inside, and 400 units, half a Monte Carlo error short of its margin, put the floor at 600") == 1
     and body.count("four times the size earlier runs had pointed to") == 1, "the sentences on the floor")
hold(F["no_interval.of_4000"] == "16" and F["no_interval.most_in_one_unit"] == "0", "the fits with no interval among 4,000 small surveys")
said("16", "in 16 of 4,000 small surveys drawn for this read, a count that moves with how they are drawn, each with no species detected in exactly one unit")
hold(F["form.none_in_one"] == "5" and F["form.one_in_one_none_in_two"] == "5" and float(F["form.one_in_one_two_in_two"]) > 5
     and float(F["form.three_in_one_none_in_two"]) > 6, "the three forms of the estimate")
hold(len(set(F["level.lower"].split(","))) == 1 and len(set(F["level.upper"].split(","))) == 3, "the level moves the upper end alone")
hold(float(F["inext.lower.adds"]) > 7 and F["inext.lower.none_added_50"] == "5", "iNEXT's own lower end")
hold(F["inext.edge.observed_estimate_lower"] == "28,28.02,28" and F["inext.edge.by_hand_above_observed"] == "TRUE", "iNEXT's lower end where the estimate adds little")
hold(body.count("before iNEXT rounds it") == 1 and body.count("wherever its estimate adds any, before that rounding") == 1
     and body.count("wholly above the truth") == 1
     and body.count("a survey that has found every one gets an iNEXT interval wholly above the truth, which that rounding breaks where little is added: a survey of 28 species with an estimate of 28.02 gets a lower end of 28") == 1,
     "the sentences on where iNEXT's interval starts")
said("28.02", "a survey of 28 species with an estimate of 28.02 gets a lower end of 28")
hold(F["seed_unchanged"] == "TRUE", "a fit draws a random number")
hold(F["spreads"] == "camera,camera_62,many_rare,even" and F["spread.camera.species"] == "30" and F["spread.camera.largest"] == "0.504"
     and F["spread.camera.smallest"] == "0.002" and F["spread.camera.at_smallest"] == "6" and F["spread.camera_62.species"] == "62"
     and F["spread.camera_62.largest"] == "0.718" and F["spread.camera_62.smallest"] == "0.001" and F["spread.camera_62.at_smallest"] == "20"
     and F["spread.many_rare.top_ten_are_cameras"] == "TRUE" and F["spread.many_rare.rest_at_cameras_smallest"] == "TRUE"
     and F["spread.even.species"] == "30" and F["spread.even.largest"] == "0.03" and F["spread.even.at_smallest"] == "30", "the four spreads")
hold(F["range.sizes"] == "60,100,150,250,400,600,1000,2000" and F["range.reps"] == "2000" and F["range.chooses"] == "camera"
     and F["range.theirs"].startswith("60,150,600,500,50,"), "what the range run was given")
hold(F["rule"] == "units_low 600,units_high 2000,visits 1" and F["floor"] == "coverage 0.9,seen_twice 1" and F["inext"] == "3.0.0", "the rule, the floors and the version")
hold(F["checks"] == "optimiser not_run,hessian not_run,standard_errors not_run,coverage run,seen_twice run,gof not_run", "the six checks")
hold(F["refuse.a_two"] == F["refuse.missing"] == F["refuse.one_unit"] == F["refuse.no_detection"] == "refused", "a refusal")
hold(F["fit.loglik_aic"] == "NA,NA", "loglik and aic")
# the hard designs: two visit sites again, eight do not
code = open("R/recovery-richness.R", encoding="utf-8").read()
hard_lines = re.findall(r"^\s+(\w+) = plain\(\"hard\", .*\)", code, re.M)
visits_again = re.findall(r"^\s+(\w+) = plain\(\"hard\", .*visits = 10\)", code, re.M)
hold(sorted(hard_lines) == sorted(hard) and sorted(visits_again) == ["repeat_few", "repeat_visits"], f"the hard designs in the code: {hard_lines}")
# The pattern's 60 rows, sorted for a richness fit (the read's findings, Phase 2, with the two rows this read added):
# made again in the estimate's own code (the entry's `pattern`), made in code every model shares and read on a fit
# or its logged run, shared with nothing to read, and nothing to hold. Typed here once; held to be the pattern's
# rows, each once, and to the counts the two files write.
SHARED_READ = ["diag_pass_fail", "diag_with_every_fit", "bar", "bar_count", "bar_mean_error", "bar_coverage", "bar_mc_error",
               "bar_errors_left_out", "bar_among_the_rest", "bar_refuses", "recovery_logged", "recovery_no_gof", "checks_no_optimiser",
               "boundary_reads_headline", "interval_follows_parameter", "bar_point", "backend_version"]
SHARED_NONE = ["optimiser_code", "hessian_limit", "se_finite", "boundary_limit"]
NOTHING = ["interval_wald_logit", "se_delta", "interval_coefficient", "estimate_at_mean", "likelihood_no_prior", "two_starts",
           "start_from_data", "search_form", "gof_statistic", "gof_simulate_plugin", "gof_keeps_missing", "gof_refit", "gof_p_value",
           "gof_alpha", "gof_chat", "recovery_gof_off", "covariate_place", "design_from_kept_data", "offset_refused",
           "missing_covariate", "state_summed_out", "no_site_state", "no_false_positive", "closure_case", "heterogeneity_case",
           "falling_p_case", "no_pooling"]
sorted_all = pattern + SHARED_READ + SHARED_NONE + NOTHING
hold(len(pattern_ids) == 60 and sorted(sorted_all) == sorted(pattern_ids) and len(set(sorted_all)) == 60,
     f"the sorting is not the pattern's 60 rows, each once: {sorted(set(sorted_all) ^ set(pattern_ids))}")
hold((len(pattern), len(SHARED_READ), len(SHARED_NONE), len(NOTHING)) == (12, 17, 4, 27), "the sorting's counts")
for phrase in ("Of the pattern's 60 rows, 12 are made again in this estimate's own code", "Seventeen are made in code every model shares",
               "Two of the seventeen were added by this read", "Four are shared and have nothing to read here",
               "The other 27 have nothing to hold", "Thirty-six choices were each tied to the line that makes them: twelve are the pattern's made again here, under its names, and twenty-four are its own"):
    hold(body.count(phrase) == 1, f"the file does not have, once: {phrase}")
hold(len(rows) == 36 and len(ids) - len(pattern) == 24, "thirty-six rows, twenty-four the estimate's own")
# the same sorting for an overlap fit: its entry's `pattern`, the shared rows read on a fit less the bar for a count,
# and the seven with nothing to read
ov_entry = check[check.index("# entry: overlap\n"):check.index("# end entry: overlap\n")]
ov_pattern = re.findall(r"\"(\w+)\"", re.search(r"  pattern <- c\((.*?)\n  \)", ov_entry, re.S).group(1))
ov_read = [k for k in SHARED_READ if k not in ("bar_count", "bar_point", "backend_version")]
ov_none = SHARED_NONE + ["bar_count", "bar_point", "backend_version"]
ov_flat = " ".join(open(OV, encoding="utf-8").read().split())
ov_rest = [k for k in pattern_ids if k not in set(ov_pattern + ov_read + ov_none)]
hold(len(ov_pattern) == 11 and set(ov_pattern) <= set(pattern_ids) and len(ov_read) == 14 and len(ov_none) == 7
     and not (set(ov_pattern) & set(ov_read + ov_none)) and len(ov_rest) == 28, f"the sorting for an overlap fit: {len(ov_rest)} left")
for phrase in ("Of the pattern's 60 rows, 11 are made again", "Fourteen are made in code every model shares", "Seven are shared with nothing to read",
               "The other 28 have nothing to hold"):
    hold(ov_flat.count(phrase) == 1, f"the overlap file does not have, once: {phrase}")
pt_flat = " ".join(pt.split())
pt_tally = {}
for ln in pt.split("\n"):
    if ln.startswith("| `"):
        v = ln.strip("|").split("|")[-1].strip()
        pt_tally[v] = pt_tally.get(v, 0) + 1
hold(pt_flat.count("Sixty choices in that pattern") == 1 and pt_tally.get("differs by design") == 5
     and pt_flat.count("Five differences are decisions on the record") == 1, f"the pattern file's counts: {pt_tally}")

# ---- words beside a number, and counts in words, each held to what is computed
test_code = open("tests/testthat/test-recovery-richness.R", encoding="utf-8").read()
WORDS = [
    ("by a run of 2,000 surveys at each of eight sizes, 60 to 2,000 units, of four spreads from one seed",
     F["range.reps"] == "2000" and F["range.sizes"].split(",")[0] == "60" and F["range.sizes"].split(",")[-1] == "2000"
     and len(F["range.sizes"].split(",")) == 8 and len(F["spreads"].split(",")) == 4),
    ("each clear their bar with 2 Monte Carlo errors to spare", "table$off + 2 * table$off_mcse" in code),
    ("One spread chooses, the camera spread, named before the run", F["range.chooses"] == "camera"),
    ("Two hard designs visit each site ten times", len(visits_again) == 2),
    ("With 60 sites the design meets the bar's numbers",
     'repeat_visits = plain("hard", "The same sites visited again", "camera", 60, visits = 10)' in code and rec[("repeat_visits", "richness")]["meets_bar"] == "TRUE"),
    ("Ten hard designs. Eight change the number of units or the spread of detection among species", len(hard) == 10 and len(hard) - len(visits_again) == 8),
    ("the share of its units that detected each of its 30 species, to 3 decimals, from `0.504` down to `0.002` for the last six", True),
    ("a second camera survey's 62 species, from `0.718` of units down to `0.001` for the last 20; the first spread's ten largest shares with twenty species at its smallest; and thirty species detected alike, each in `0.03` of units", True),
    ("fits the same 2,000 surveys of each of those two designs both ways", F["units.surveys"] == "2000"),
    ("and the estimates lie further apart, a standard deviation of", u("repeat_visits", "site", "sd") > u("repeat_visits", "visit", "sd") and u("repeat_few", "site", "sd") > u("repeat_few", "visit", "sd")),
    ("the interval then holds the truth more often, and the estimates lie further apart",
     u("repeat_visits", "site", "cover") > u("repeat_visits", "visit", "cover") and u("repeat_few", "site", "cover") > u("repeat_few", "visit", "cover")),
    ("On a standard design no fit may be under the coverage floor and fewer than 0.1 of fits may fail `seen_twice`",
     'expect_lt(flag_share(r, "seen_twice"), 0.1)' in test_code),
    ("which does not round it where the second rounds it to 4 decimals", F["rounding.datainfo_to_4"] == "TRUE" and F["rounding.estimated_not_to_4"] == "TRUE"),
    ("the estimate and the upper end are iNEXT's, rounded to 3 decimals", F["rounding.chao_to_3"] == "TRUE"),
    ("A design is standard on the camera spread with 1 visit to each site and from 600 to 2,000 units", F["rule"] == "units_low 600,units_high 2000,visits 1"),
    ("The three standard designs are the choosing spread at 600, 1,000 and 2,000 units",
     all(f'"camera", {n}),' in code for n in (600, 1000, 2000)) and len(standard) == 3),
    ("And a fit can pass both checks while its estimate is half the community", True),
    ("Inside the range the fits the second check flags do run higher than the rest", all(a_ > b_ for a_, b_ in zip(flagged, rest))),
    ("With 15 units the fits that pass both checks are further from the truth than all fits are", abs(float(fu["bias_rest"])) > abs(float(fu["bias"]))),
    ("Two break the independence of units", len(visits_again) == 2),
    ("Two designs break this on purpose", len(visits_again) == 2),
    ("the two designs that visit sites again are read at this one", len(visits_again) == 2),
    ("The range run holds three other spreads, which chose nothing", len(F["spreads"].split(",")) - 1 == 3),
    ("Three more spreads are run and choose nothing", len(F["spreads"].split(",")) - 1 == 3),
    ("but for one that is a whole line of its file five times", [ln_.strip() for ln_ in open("R/recovery-richness.R", encoding="utf-8").read().split("\n")].count("list(") == 5),
    ("with 30 species each detected in two of 200 units and five in twenty, it runs from 35 to 43.5 with both checks passing",
     F["none_added.wide"] == "35,35,43.547" and F["none_added.wide.checks_pass"] == "TRUE"),
    ("a test holds the first form's variance between the same expression with no factor for the units, by that factor and by its square",
     "expect_true(est$se^2 < plain * 19 / 20 && est$se^2 > plain * (19 / 20)^2)" in open("tests/testthat/test-pk_fit_richness.R", encoding="utf-8").read()),
]
for phrase, fact in WORDS:
    hold(body.count(phrase) == 1, f"the file does not have, once: {phrase}")
    hold(fact, f"what is computed does not bear: {phrase}")
said("43.5", "it runs from 35 to 43.5 with both checks passing")
sweep = [int(x) for x in F["inext.lower.sweep"].split(",")]
hold(sweep[0] > 2000 and sweep[0] == sweep[1] == sweep[2] and sweep[3] > 100, f"the sweep of iNEXT's lower end: {sweep}")
# no unit holds two sentences: a full stop, a question mark or a closing quote, then a space and a lower-case letter
for i_, f_, kind_, text_ in units:
    if kind_ == "sentence":
        t_ = re.sub(r"\b(ch|p|pp|ed|al|vs)\. ", "", text_)
        hold(re.search(r"[.?] [a-z]", t_) is None, f"unit {i_} may hold two sentences: {text_[:70]}")
const = subprocess.run(["Rscript", "--vanilla", os.path.join(here, "constants_anchored.R")], capture_output=True, text=True)
const_lines = const.stdout.strip().split("\n")
hold(const.returncode == 0 and any(ln.endswith(" 1 not cited") for ln in const_lines), "constants_anchored.R: " + const_lines[-1])
pools = subprocess.run(["Rscript", "--vanilla", os.path.join(here, "numbers_pools.R")], capture_output=True, text=True).stdout.strip().split("\n")
only_range = next(ln for ln in pools if ln.startswith("only in recovery_range.csv:")).split(":", 1)[1].strip()
only_theirs = next(ln for ln in pools if ln.startswith("only in recovery_range_theirs.csv:")).split(":", 1)[1].strip()
no_pool = next(ln for ln in pools if ln.startswith("in no pool:")).split(":", 1)[1].strip()
hold(only_range != "" and only_theirs != "", "a file of `csvs_own` holds no number of the file that no other pool has")
other = re.findall(r"\"([0-9.]+)\"", re.search(r"numbers_other <- c\((.*?)\)", entry).group(1))
hold(sorted(other) == sorted(x.strip() for x in no_pool.split(",")), f"`numbers_other` {other} is not the numbers in no pool: {no_pool}")

# ---- the 17 settings, each with the phrase of its owner's row that states it
owners = dict(re.findall(r"\"([^\"]+)\" = \"([^\"]+)\"", entry[entry.index("  owners <- c("):]))
pt_text = {ln.split("`")[1]: ln for ln in pt.split("\n") if ln.startswith("| `")}
PHRASE = {
    "pk_fit_richness(level)": "The interval defaults to 0.95 and `level` is an argument",
    "pk_sim_richness(n_visit)": "The defaults are 1 visit to each site",
    "pk_sim_richness(psi)": "a presence of 1, every species at every site",
    "pk_diag_gof(nsim)": "from 199 by default",
    "pk_diag_gof(alpha)": "`gof` passes at 0.05 or above",
    "pk_diag_boundary(distance)": "`boundary` fails an estimate within 0.01 of 0 or 1",
    "recovery_bar[bias]": "a mean error within 0.02",
    "recovery_bar[coverage]": "a 95% interval covering in at least 0.90 of fits",
    "recovery_rule_richness[units_low]": "from 600 to 2,000 units",
    "recovery_rule_richness[units_high]": "from 600 to 2,000 units",
    "recovery_rule_richness[visits]": "with 1 visit to each site",
    "check: optimiser": "`optimiser`, `hessian` and `standard_errors` come back as rows that are not run",
    "check: hessian": "`optimiser`, `hessian` and `standard_errors` come back as rows that are not run",
    "check: standard_errors": "`optimiser`, `hessian` and `standard_errors` come back as rows that are not run",
    "check: gof": "`gof` comes back not run, with the estimator's own reason",
    "check: coverage": "`coverage` fails where estimated sample coverage is under 0.9",
    "check: seen_twice": "`seen_twice` where the estimate rests on the species detected once alone, against a floor of one species detected in exactly two units",
}
hold(len(owners) == 17 and set(owners) == set(PHRASE), f"the settings are not the 17 this script has a phrase for: {set(owners) ^ set(PHRASE)}")
settings_lines = []
for name, owner in owners.items():
    if owner.startswith("pattern:"):
        where, text = "the pattern file's row `" + owner[8:] + "`", pt_text.get(owner[8:], "")
    else:
        where, text = "row `" + owner + "`", next((ln for ln in rows if ln.startswith("| `" + owner + "`")), "")
    hold(PHRASE[name] in text, f"the phrase for {name} is not in {where}")
    settings_lines.append(f"| `{name}` | {where} | {PHRASE[name].replace('|', '/')} |")

NUM = "computed here from the cells and held to these words"
RUN = "run here (`enumeration_facts.R`)"
R1 = "walked to its source by round 1's reader (its file, Checked and holding)"
R1B = "round 1b's reader"
ANCHOR = "its anchor lines, each one whole line of its file once (the check)"
P14 = "#14's archived plan and findings"
ORDER = "the order of #14's commits (Phase 2; made again by round 1's reader)"
# (the words a unit starts with, what it rests on); an entry that credits a page is a function of the round the
# unit was written in, so a sentence written after round 1b's reader read the page is not credited to that read
E = [
 # ---- the richness file: header and In brief
 ("# Richness and sample coverage against the two books", "the title"),
 ("**Verified:** 2027-01-01", "the date of the read (UTC); each issue named opened (#14, #18, #83, #187 to #189); the text of both books taken by page in Phase 2; the check passes on this file and holds each quote, page and row"),
 ("The two books are McElreath", "the two PDFs the check opens"),
 ("Pages are the printed ones, and each quote carries its citekey", f"the {len(quotes)} quotes, each in the check's form and found on its page by it"),
 ("A principle the pattern file or the overlap file quotes is cited here by its page", f"counted here: none of this file's {len(quotes)} quotations is among the {len(theirs)} of the pattern file and the overlap file"),
 ("A number written to three or more decimals is a cell", f"the check holds each of the 21 to its pool; `numbers_pools.R` lists the pool of each; {no_pool} are the two the sentences give to the bundle; " + R1),
 ("## In brief", "a heading"),
 ("**What was read.**", "the help and code of `pk_fit_richness()`; rows `unseen_counted` and `coverage_no_interval`; the coverage's definition is the simulator's truth (`sim_truth`: the expected detections of the species detected over those of all)"),
 ("Both are computed by the iNEXT package", "row `wrapped_package`: the three calls"),
 ("It keeps the pattern's shell around an estimate with no model behind it", "the check's small fit: a `pk_fit` with six checks; rows `estimator_no_model`, `interval_from_observed` and `coverage_no_interval` for the two set aside"),
 ("Thirty-six choices were each tied", f"counted here: {len(rows)} rows, {len([k for k in ids if k in pattern])} named in the entry's `pattern` and {len([k for k in ids if k not in pattern])} not"),
 ("**What stands.**", "the bar is one for every model (`recovery_bar`, owned by the pattern's row); the section \"Can an estimate with no model be judged at all?\" has the page"),
 ("The package is checked and not trusted", "row `wrapped_package`: the code of `chao2_by_hand()` and `coverage_by_hand()` in `tests/testthat/test-pk_fit_richness.R` is the two forms of the estimate, the log-normal interval and the two forms of coverage, each a formula with a row of `research/references.csv`, and the tests hold a fit to them"),
 ("The truth is stated, the community", "rows `estimand_parameter` and `second_truth`"),
 ("The range was set by a rule in code before its run", ORDER + "; four times is 600 over 150 (" + NUM + "); the 150 is " + P14),
 ("Where the plan changed, the change and its reason are on the record", P14 + ": decisions 19 and 20, the designs' table, and the range run's finding on the second check"),
 ("The one assumption a design breaks", "row `units_not_independent`: the two designs that visit sites again; \"both ways\" was cut at round 2, when the row on the second way had become `differs`"),
 ("**Where it differs.** By design", "rows `estimator_no_model`, `interval_from_observed`, `coverage_no_interval`, each `differs by design`"),
 ("BDA3 sets the same problem as an exercise, with a model", "written again at round 1 from BDA3 pp. 349 and 350, printed whole: the exercise gives the model and asks for the interval, the check and the sensitivity; the section and the row `unseen_counted` cite the pages; rows `gof_none`, `sample_checks` for the second half"),
 ("The interval was kept on coverage", "row `interval_from_observed`; decision 19 of " + P14),
 ("The standard designs are the cells of the range run that set the range", "row `designs_on_chosen_cells`: the three designs' sizes are the three sizes the rule found inside from the floor up (" + NUM + ")"),
 ("Sites visited again are fitted at one level", "written at round 2, when round 2's reader found the brief said nothing of the row `unit_is_visit` once it was `differs`; the row's words, on BDA3 p. 211 printed whole for round 1's fixes; held by round 3's reader"),
 ("And a fit can pass both checks while its estimate is half the community", "`many_rare`: mean 15.1 of 30, and its fits that pass both checks average lower (" + NUM + "); #188"),
 ("**What should change.**", "#187's body, each claim and number walked by round 1's reader; row `visits_independent`"),
 ("Two questions are filed", "#188 and #189, each claim and number walked by round 1's reader"),
 ("**What this is not.**", "nothing under `R/` or `tests/` is in the branch's diff; the choices made in shared code are the 17 and 4 rows of the pattern file sorted here"),
 ("## The questions, one at a time", "a heading"),
 ("Each part gives the principle", "says how the parts are laid out"),
 ("What the code does, and the line that does it", "the table under The choices"),
 # ---- can it be judged
 ("### Can an estimate with no model be judged at all?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("BDA3 sets methods that avoid a probability model beside its own", lambda st: prov(f_unit, text_unit, st)),
 ("The bar is such an evaluation, at the sizes a survey has", "the designs' sizes are 15 to 2,000 units (`R/recovery-richness.R`); the bar is `recovery_bar`"),
 ("It is the bar a count from a model meets, with one test fewer", lambda st: "richness's rows have `scale` `count`, as removal's abundance has; the goodness-of-fit row is not run (`gof_none`; " + RUN + "); " + prov(f_unit, text_unit, st)),
 ("A fit comes back with its goodness-of-fit row and three convergence rows not run", RUN + ": six checks, `gof` and the three convergence rows not run; each with its reason by the check's small fit and round 1's reader"),
 ("What stands in for trust in the package is a second derivation", "written again at round 3, and at round 4 when its reader found the second form of coverage is iNEXT's too: which is a paper's is the rows of `research/references.csv` (the two forms of the estimate, the log-normal interval, coverage with a species in exactly two units), and the rest is the code of the tests' by-hand functions"),
 ("The book asks the same of a gradient programmed by hand", lambda st: prov(f_unit, text_unit, st)),
 # ---- never seen
 ("### Is counting what was never seen in the books?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("The first read (#18) said it was outside both", "#14's body keeps #18's paragraph, with the sentence"),
 ("It is not.", "the passages below"),
 ("Rethinking names the number of species in a place", lambda st: prov(f_unit, text_unit, st)),
 ("BDA3 sets the problem as an exercise.", lambda st: "BDA3 p. 349, exercise 5 of chapter 13; " + prov(f_unit, text_unit, st)),
 ("Its data are the number of species observed exactly once, twice and so on", lambda st: "the page's words: the number of times an animal from species i is caught, and the number of species observed exactly k times (written at round 1 from the page, after round 1b's reader found the sentence before it said the data were of this estimate's kind); row `incidence_only` for what this estimate counts; " + prov(f_unit, text_unit, st)),
 ("It gives a model, a rate for each species", lambda st: "the page's Poisson rate for each species and Gamma distribution for the rates, then parts (d), (e) and (f) in that order (written at round 1 from the page); the quote is found on BDA3 p. 350 by the check; " + prov(f_unit, text_unit, st)),
 ("Rates drawn from one distribution are the partial pooling", lambda st: "the pattern's row `no_pooling`; " + prov(f_unit, text_unit, st)),
 ("The estimate here gives no rate to any species", "row `estimator_no_model`; the estimate is of the community (`estimand_parameter`); part (d) of the exercise asks for the additional species of a further catch"),
 ("So the verdict is a difference, not an absence", "row `unseen_counted` is `differs`"),
 ("Other passages found are of one unknown count given a prior", lambda st: "opened at round 1, when round 1b's reader found one more of the kind (BDA3 pp. 227-228), so the list is not closed; " + prov(f_unit, text_unit, st)),
 # ---- the estimand
 ("### What is the estimate of?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("BDA3 separates two kinds of estimand", lambda st: prov(f_unit, text_unit, st)),
 ("Richness is of the second kind, by decision", "rows `estimand_parameter` and `second_truth`; the decision is " + P14 + " (owner, 2026-11-23)"),
 ("Sample coverage is of the first kind", "`estimand_parameter`: held to each survey's own coverage (`R/recovery-richness.R`, its second anchor)"),
 ("The estimate takes each unit as drawn on its own", "the help of `pk_fit_richness()` (row `visits_independent`)"),
 ("Sites visited again are the book's cluster sample", lambda st: prov(f_unit, text_unit, st)),
 ('"The general principle of modeling for cluster sampling', "the check finds it on BDA3 p. 211"),
 ("The estimate has one level.", "row `estimator_no_model`: one matrix of species by units"),
 ("Two designs break this on purpose", "`repeat_visits` and `repeat_few` (counted here in the code); the bundle of the later run: coverage and standard deviation larger with a site as the unit at both (" + NUM + ")"),
 # ---- the interval
 ("### Is the interval a fair summary?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("Richness's interval is its package's above and peek's below", "row `interval_from_observed`: the lower end is the species observed and the upper end iNEXT's fifth value (the anchor); its own unit since round 3, when round 3's reader found the splitter had joined it to the sentence after it"),
 ("iNEXT takes the species not observed as log-normal", lambda st: "row `interval_from_observed`; that the lower end is above the species observed wherever the estimate adds rests on iNEXT's source, where both branches that add give the species observed plus the species added over the exponential of a finite number (its lines read by round 3's reader and printed by me), and on two sweeps: the papers' form in both forms, " + f"{sweep[1]:,} of {sweep[0]:,} above and each iNEXT's to its 3 decimals, {sweep[3]} of them in the second form (" + RUN + "), and round 3's reader's of iNEXT with its rounding taken out, 26,768 of 26,768; where it adds little the lower end iNEXT returns is the species observed (round 2's reader's survey, " + RUN + "): \"before iNEXT rounds it\" written at round 2; a clause on a survey that found every species was found short at round 1 and again at round 2 and cut; " + prov(f_unit, text_unit, st)),
 ("Over the eight sizes of the range run it held the truth in 0.6105 to 0.913", NUM + ": the least and the most of `cover_inext` over the eight `camera` rows"),
 ("The fit starts the interval at the species observed", "the fit reads iNEXT's first and fifth values (row `interval_from_observed`); " + NUM + ": the least and the most of `cover` over the eight `camera` rows"),
 ("The choice was made on coverage, which BDA3 holds", lambda st: "decision 19 of " + P14 + "; " + prov(f_unit, text_unit, st)),
 ("Sample coverage has no interval.", "row `coverage_no_interval`; " + RUN),
 ("The one iNEXT offers held a survey's own coverage in 0.700 to 0.780", lambda st: NUM + ": `holds_own` and `holds_expected` over the three rows of the smaller file; " + prov(f_unit, text_unit, st)),
 ("Given that, the fit reports none", "row `coverage_no_interval`; the two quotes after it"),
 ('"In addition to point summaries', lambda st: "the check finds it on BDA3 p. 33; " + prov(f_unit, text_unit, st)),
 ("The decision is on the record; over the thirteen designs", "decision 20 of " + P14 + "; " + NUM + ": the largest of the 13 designs' `bias` of the coverage estimate is 0.01299"),
 # ---- the range
 ("### Was the range set to pass?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("The first standard designs missed the bar set at the gate", "written again at round 1 from #14's archived findings: the prototype's three standard designs missed decision 7's bar, a lower bound's, by its coverage half (0.848, 0.896, 0.489 against 0.90); decision 19 then set the interval, the bar and a range chosen by a rule"),
 ("Rethinking's warning is of a model adjusted", lambda st: "`data-raw/richness_range.R` simulates every survey it reads; " + prov(f_unit, text_unit, st)),
 ("The book's remedy is a plan made first and kept", lambda st: prov(f_unit, text_unit, st)),
 ("The record has changes made after results", "written at round 1, when round 1's reader found the count of three that stood here short of " + P14 + "; the list that follows is not said to be all of them"),
 ("After the prototype: a count's bar in place of a lower bound's", P14 + ": decisions 19 and 20 (by the owner, after Phase 1's prototype) and the rule for a standard design written again after it"),
 ("After the range run: the second row of the sample check", "#14's commits: the check's second row changed in the commit after the first file of the range run (round 1's reader)"),
 ("After the first recovery run: a hard design added", "#14's archived plan: `repeat_few`, added after the first recovery run and said as that; the commit that adds it follows the commit of the designs"),
 ("The rule that then chose the range was in code before the file of its run", ORDER + ": the rule, its spreads, sizes, seed and choosing spread in one commit, the first file of the run in a later one; `recovery_range_richness` (" + RUN + ")"),
 ("It was read as written where that was costly", NUM + ": 150 and 250 inside, 400 not, short by 0.46 of a Monte Carlo error; the floor of about 150 is " + P14),
 ("Every cell is in the table", lambda st: "counted here: 32 rows, four spreads by eight sizes; " + prov(f_unit, text_unit, st)),
 ("What the rule leaves is what activity overlap's left", "the overlap file's row `tuned_on_patterns`"),
 ("The three standard designs are the cells the rule found inside from the floor up", lambda st: "`six_hundred`, `thousand`, `two_thousand` on the camera spread (the code, counted here); the seeds differ (`recovery_range_richness` and the logged run's); " + prov(f_unit, text_unit, st)),
 ("The run itself shows the range is one community's", NUM + ": `many_rare` at 600 units, `off` 0.10417 with its bias above the truth"),
 # ---- the checks
 ("### What do the checks see?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("Two checks can fail", RUN + ": `coverage` and `seen_twice` are the two rows that run; row `sample_checks`"),
 ("The pattern's sample checks mark where no estimate exists", lambda st: prov(f_unit, text_unit, st) + "; round 1b's reader: the page is cited for what the pattern's checks mark, as the overlap file's row does"),
 ("These mark a survey short of detections", "rows `sample_checks` and `check_changed`"),
 ("With many rare species and 60 units the mean is half the community", NUM + ": `many_rare`, mean 15.12 of 30 and no fit under the coverage floor; the 60 units were added at round 1, since `many_rare_400` is on the same spread"),
 ("With 15 units the fits that pass both checks are further from the truth", lambda st: NUM + ": `few_units`, `bias_rest` against `bias`; " + prov(f_unit, text_unit, st)),
 ("Inside the range the fits the second check flags do run higher", NUM + ": 5.9, 1.7 and 1.3 against 0.9, 0.5 and 0.02, from `bias`, `bias_rest`, `n` and `n_rest`"),
 ("What could mark the misses is #188", "#188's title and body"),
 # ---- what it takes as given
 ("### What does the estimate take as given?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("Three things, by the article", "`vignettes/richness.Rmd`, the list under \"The estimate takes three things as given\", read by me at round 3's fixes (round 3's reader: the article does say them)"),
 ("The help has the first two (#187)", "`R/pk_fit_richness.R`, the help's sentence at the row `visits_independent`'s anchor; #187"),
 ("The third is the one a single record breaks", "#187's survey: one detection renamed takes 15 observed to 16 and the estimate from 18.047 to 20.387 (Phase 2's run; made again by round 1's reader)"),
 ("Rethinking has the case in a sighting of a species thought extinct", "the quote after it"),
 ('"There are mistaken confirmations', "the check finds it on Rethinking p. 8"),
 ("BDA3 leaves a rare group out of an analysis", "the check finds it on BDA3 p. 420; round 1b's reader: used for what the passage is about"),
 ("No design has such a record (#189)", "row `hard_designs`; `pk_sim_richness()` draws each species apart (`sim_limits`)"),
 ("A cell that could not be assessed is refused", lambda st: RUN + ": a missing value is refused; row `missing_visit`; " + prov(f_unit, text_unit, st)),
 # ---- which rows hold
 ("### Which of the pattern's rows hold here?", "a heading"),
 ("Of the pattern's 60 rows, 12 are made again", f"counted here: the pattern's table has {len(pattern_ids)} rows and the entry's `pattern` names {len(pattern)}, each a row of both files; the sorting of the 60 is typed in this script and held to the pattern's rows, each once: 12, 17, 4 and 27 (made again by hand by round 1's reader)"),
 ("Seventeen are made in code every model shares", "counted here from the sorting typed in this script: the 15 of Phase 2 (`findings.md`) and the two rows this read added"),
 ("Two of the seventeen were added by this read", "the pattern file's diff: rows `bar_point` and `backend_version` added, a sentence added to `bar` and to `bar_coverage`"),
 ("Four are shared and have nothing to read here", "counted here from the sorting; " + RUN + ": the three convergence rows are not run; `pk_diag_boundary()` gives a richness fit no row (Phase 2's run)"),
 ("The other 27 have nothing to hold", "counted here from the sorting; a richness fit has no likelihood (`aic`), no search (`convergence_none`), no formula and no state table"),
 ("Should any of them hold?", "a question the next sentence answers"),
 ("One is filed as a question", "#189; the pattern's rows `no_false_positive` and `closure_case`"),
 ("## The choices", "a heading"),
 ("## What should change", "a heading"),
 ("`visits_independent`: the help of `pk_fit_richness()` should state the third thing", "#187; the check holds that the item names the row and the issue"),
 ("No change to what a fit computes.", "#187 asks for a sentence of help"),
 # ---- limits
 ("## Limits of this read", "a heading"),
 ("It fits nothing new.", "no file under `R/`, `tests/` or `inst/` is in the branch's diff"),
 ("The runs made for it are small", "`planning/active/findings.md`, Phase 2; archived with the plan"),
 ("That a thing was written before a run rests on the order of #14's commits", "says what the order rests on"),
 ("That a prototype and exploratory runs came before the range rule", "says what rests on " + P14),
 ("What a paper says rests on its rows of `research/references.csv`", "the rows of Chao (1987) and the other papers of #14"),
 ("For counting what was never seen, both whole texts were searched by word", "the word families of Phase 2 (`findings.md`); round 1b's reader searched both books again with its own words and found nothing that changes a verdict"),
 ("Neither book has the words sample coverage, or richness", "searched in Phase 2 and again by round 1b's reader over both whole texts, words broken at a line end included"),
 ("What a search of words does not find it cannot rule out", "a limit of the method"),
 ("The sentence of #18's found short here is kept where it was written down", "#14's body, not edited by this branch"),
 ("The numbers of the run of a visit against a site are from its bundle", f"`numbers_other` holds {', '.join(sorted(other))}; the other two are in the pool by other cells (round 1's reader named the cells); all four and the eight of one decimal are computed here from the bundle"),
 ("The check holds no number of fewer than three decimals", "the check's pattern for a number; narrowed at round 3 to what this list does: its summary says which numbers it computes"),
 ("The pattern's `bar_refuses` keeps its verdict", "#83 is open with no answer (read in Phase 3); rows `range_rule` and `designs_on_chosen_cells` are this read's verdicts"),
 ("`pk_history_matrix()`, which makes a site the unit from records", "`R/records-columns.R` lists it among the steps outside every model's digest"),
 ("The meaning of a page cited without a quote rests on this read", "the check holds a page to its chapter's running head; round 1b's reader read each of the 34 whole"),
 ("Statements about the code hold at this file's commit", "a limit of any such file"),
 ("The check fails when a line a row cites moves or changes", "the check's anchors and its 17 settings; each of the four tried as a planted defect by the runner's cases for a model beside the pattern"),
 ("It asks no row for a constant", "`constants_anchored.R`: " + const_lines[-2].strip() + "; " + const_lines[-1].strip()),
 ("## The pages read", "a heading"),
 ("Every page cited above, as the check enumerates them", f"counted here: the {len(listed)} pages listed are the pages cited"),
 # ---- the pattern file
 ("a sentence on a fit with no design, and two on 2027-01-01", "the pattern file's diff"),
 ("Sixty choices in that pattern", f"counted here: the pattern's table has {len(pattern_ids)} rows"),
 ("**Where it differs.** Five differences are decisions on the record", "the check's tally for the pattern: 5 rows `differs by design`; round 1's reader"),
 ("bar on coverage that is a floor below the level the interval claims", "the fifth named is the row `bar_point`"),
 ("The recovery tests", "the rest of a paragraph the diff's hunk ends in; unchanged words"),
 ("Richness and sample coverage:", "the list of the models read"),
 ("`research/bayesian_alignment_richness.md` (#80).", "the file exists"),
 ("built.", "the end of a sentence the diff's hunk splits; unchanged words"),
 ("One sentence of #14's, that counting species never seen is outside both books", "row `unseen_counted` of the richness file; #14's body"),
 # ---- the overlap file
 ("Of the pattern's 60 rows, 11 are made again", "counted here: the overlap entry's `pattern` has 11 names, the shared rows read on a fit less the bar for a count are 14, and 7 have nothing to read (made again by hand by round 1's reader: 11, 14, 7 and 28)"),
 ("and the four that say what a fit with no optimiser", "unchanged words the hunk carries"),
 ("Seven are shared with nothing to read", "the five that stood and the two rows this read added: no overlap row has the scale `point`, and the overlap fit calls `check_backend()` nowhere (a grep of `R/pk_fit_overlap.R`)"),
 ("The other 28 have nothing to hold", "60 less 11, 14 and 7; unchanged words after the count"),
 # ---- references.md
 ("One of the three topics is in the two books after all", "the topic `species never seen` of the table above it"),
 ("The read of richness (#80) found that *Bayesian Data Analysis* sets", "written again at round 1 from BDA3 p. 349, printed whole: an exercise with a model, not an answer; the richness file's row cites the page"),
 ("`research/bayesian_alignment_richness.md` reads it", "row `unseen_counted`"),
 ("The topic's row above stays as it is", "the row cites Chao (1987), and `research/references.csv`'s anchor on it is unchanged (the references test passes)"),
 # ---- CLAUDE.md
 ("multi-scale occupancy (peek#39), removal (peek#52), activity overlap (peek#56) and richness", "the check's `models` has five names, and `recovery_sources` five models"),
]
ROW_NOTE = {
 "estimator_no_model": "`richness_core()` computes both estimates from the number of units that detected each species; `loglik` and `aic` are `NA` (" + RUN + "); the plan of #14 approved 2026-11-23",
 "unseen_counted": "the three forms " + RUN + " (the third form's condition restored at round 1 from the code); the exercise written again at round 1 from the page",
 "undetected_species": "a row of zeros changes nothing (Phase 2's run); the simulator's truth counts species with some chance of detection",
 "wrapped_package": "the three calls are the row's anchors; iNEXT's 3 and 4 decimals " + RUN + "; what the tests write out is read from their code (`chao2_by_hand()`, `coverage_by_hand()`, `no_trace_by_hand()`), and the papers' formulas are the rows of `research/references.csv`; the sentence on the variance written again at round 3 from the test's own assertion, held here to its line, and at round 4 without the paper's name, which in the repository is the test's comment alone (round 4's reader read the paper and found the sentence true); coverage where no species is in exactly two units given to iNEXT at round 4, since `research/references.csv` has a row for the other form alone",
 "inext_version": RUN + ": `3.0.0`; `tests/testthat/test-utils.R` holds it to DESCRIPTION",
 "aic": RUN + ": `NA` and `NA`",
 "convergence_none": RUN + ": the three rows not run",
 "gof_none": "the fit asks for 1 simulated survey (its second anchor); `nsim = 0` gives another reason (Phase 2's run, and round 1's reader); its last clause written again at round 1 from BDA3 p. 350, parts (e) and (f)",
 "interval_level": RUN + ": one lower end and three upper ends at three levels; its last clause added at round 1 and " + NUM + " over the 32 cells",
 "interval_from_observed": "the positions read are the anchor's; " + NUM + "; \"before that rounding\" written at round 2 and held as the section's sentence is (iNEXT's source in both branches that add; " + f"{sweep[1]:,} of {sweep[0]:,}" + " by the papers' form, " + RUN + "; the lower end iNEXT returns is the species observed where the estimate adds 0.02); what is a whole number written again at round 3 (" + RUN + ": an estimate of 5 where none is added); the help's sentence is at the fit's help, and #187 has it since round 3",
 "interval_none_added": RUN + ": the estimate is the species observed in both cases; its clause on iNEXT's lower end written again at round 1 from a run (at the species observed at a level of 0.5); the centre written again at round 3 from the code of the tests' `no_trace_by_hand()`, when round 3's reader found \"short\" and \"a little above\" true of the surveys run and not in general; a clause on when the formula gives them was found short at round 4 and cut; the survey of 35 species " + RUN + "; the help's words are at the fit's help, and #187 has them since round 3",
 "interval_missing": RUN + ": 16 of 4,000 from the seed and the draws the findings record, none with a species in exactly one unit; no cell of the range run has a fit with no interval",
 "coverage_no_interval": NUM + "; decision 20 of " + P14,
 "sample_checks": RUN + ": the two floors; " + NUM + "; the floors at the gate by decision 14 of #14's plan (round 1's reader)",
 "check_changed": "the anchor's condition; that the row was two rows at first, and why it changed, is decision 27 of " + P14 + "; the change is " + ORDER,
 "lower_bound": "the bound's bar and its withdrawal are decisions 7 and 19 of " + P14 + "; " + NUM,
 "standard_rule": RUN + ": 600, 2,000 and 1 visit",
 "range_rule": RUN + " for what the run was given; " + NUM + " for the floor's margins; the prototype, the exploratory runs and the floor of 150 left to the owner are " + P14,
 "designs_on_chosen_cells": NUM + ": the three sizes inside from the floor up, `camera_62` inside at 600, `many_rare` inside only at 2,000",
 "spread_published": RUN + ": 30 shares from `0.504` to `0.002`, six at the smallest; that it is a published survey's is " + P14,
 "spreads_reported": RUN + ": 62 species with 20 at `0.001`, ten and twenty, thirty at `0.03`; four hard designs are on the three spreads (round 1's reader)",
 "share_split": "the anchor's two square roots",
 "estimand_parameter": "the two anchors: richness held to `truth$richness`, coverage to `truth$coverage`; decision of " + P14,
 "second_truth": "the anchor's closed form; `richness_sites` in the simulator's truth",
 "units_not_independent": NUM + ": `repeat_visits` meets the bar, `repeat_few` does not",
 "unit_is_visit": NUM + " from the bundle (the standard deviation put in at round 1, when round 1's reader found the root mean square error offered for the spread; the root mean square error cut at round 2, found short a second time); the verdict changed at round 1 from aligned to differs, on BDA3 p. 211 read again",
 "hard_designs": "counted here in the code: ten hard designs, two with sites visited again; " + NUM + "; that none has units of two kinds, a misnamed detection or a changing community is the simulator's code, which draws each species apart and every unit alike (row `sim_limits`), and the ten designs' lines, which change only units, visits and the spread",
 "hard_case_measured": "the anchor's assertion against `at_sites`",
 "recovery_live": "the anchor's 1,000 and its seed, which is not the logged run's; " + RUN + ": a fit leaves the seed as it was",
 "recovery_false_alarm": NUM + "; the limit-0 line is a whole line of its file four times (Phase 3's count)",
 "unflagged_worse": NUM,
 "sim_truth": "the simulator's formals and its truth list (the anchors); the check holds the two defaults",
 "sim_limits": "the anchors: one draw for each species at each site, and the refusal of a survey too large",
 "incidence_only": RUN + ": a 2, one unit and no detection each refused (its first sentences written again at round 1 from the code); the two kinds of data are iNEXT's own `datatype` values, abundance and incidence (its source's `TYPE` line)",
 "missing_visit": RUN + ": a missing value refused",
 "visits_independent": "#187; the help's sentence is the anchor",
}
PT_NOTE = {
 "backend_version": "`check_backend()` refuses an older package, naming both versions (Phase 2's run; round 1's reader)",
 "bar": "the sentence added names `bar_count` and `bar_point`, both rows of this file",
 "bar_point": "`recovery_scales` and the arm that holds a `point` to its bias alone (the anchors); decision 20 of " + P14 + "; BDA3 p. 270 read whole by round 1b's reader, who held the row",
 "bar_coverage": "a `point` row's coverage is 0 in `recovery.csv` (the 13 coverage rows) and its `meets_bar` is read from the bias alone",
 "recovery_logged": "the four anchors added in `data-raw/recovery_run.R`: the versions printed, the bar's words, the two versions the bundle records",
}
out, used, by_stage = [], set(), {}
for i, f, kind_, text in units:
    st = stage(f, kind_, text)
    by_stage[st] = by_stage.get(st, 0) + 1
    if kind_ == "row" and f == RI:
        k = text.split("`")[1]
        if k not in ROW_NOTE:
            sys.exit(f"the row {k} has no note of what its text rests on")
        pages = pages_of(text)
        nums = re.findall(r"(?<![0-9A-Za-z.#`])[-+]?[0-9]+\.[0-9]{3,}(?![0-9])", re.sub(r"`[^`]*`", "", text))
        ev = ANCHOR + "; " + ROW_NOTE[k] + (f"; {prov(f, text, st)}" if pages else "") + (
            f"; {', '.join(nums)}: each held by the check to its pool and " + NUM if nums else "")
        used.add("row:" + k)
        out.append((i, f, f"row `{k}` ({verdict[k]})", ev, st))
        continue
    if kind_ == "row" and f == PT:
        k = text.split("`")[1]
        if k not in PT_NOTE:
            sys.exit(f"the pattern row {k} has no note")
        used.add("pt:" + k)
        out.append((i, f, f"row `{k}`", ANCHOR + "; " + PT_NOTE[k], st))
        continue
    if kind_ == "row" and f == RM:
        name = text.split("`")[1]
        n_rows = len([ln for ln in open("research/" + name, encoding="utf-8").read().split("\n") if ln.startswith("| `")])
        m = re.search(r": (\d+) choices", text)
        hold(m is not None and int(m.group(1)) == n_rows, f"the index gives {name} a count of choices that is not its table's {n_rows}")
        if name == "bayesian_alignment_richness.md":
            m2 = re.search(r"(\d+) of them the pattern's made again in this estimate's own code and (\d+) its own", text)
            hold(m2 is not None and (int(m2.group(1)), int(m2.group(2))) == (len(pattern), len(ids) - len(pattern)), "the index's split of the richness file's rows")
        out.append((i, f, f"the index's row for `{name}`", f"counted here: its table has {n_rows} rows" + ("; its parts are the file's sections and rows" if "richness" in name else ""), st))
        continue
    hit = next(((key, ev) for key, ev in E if text.startswith(key)), None)
    if hit is None:
        sys.exit(f"no entry for unit {i}: {text[:90]}")
    used.add(hit[0])
    f_unit, text_unit = f, text
    out.append((i, f, text if len(text) <= 150 else text[:147] + "...", hit[1](st) if callable(hit[1]) else hit[1], st))
unused = [key for key, _ in E if key not in used]
if unused:
    sys.exit("entries no unit matched: " + " | ".join(unused))
if set(ROW_NOTE) != set(ids):
    sys.exit(f"the row notes are not the rows: {set(ROW_NOTE) ^ set(ids)}")
if problems:
    sys.exit("a count or a number does not hold:\n  " + "\n  ".join(problems))
short = {RI: "richness", PT: "pattern", OV: "overlap", RF: "references", RM: "index", "CLAUDE.md": "CLAUDE.md"}
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(f"""# The list that ends the review of #80

Every sentence, quotation, heading and table row the branch wrote or changed in the research files, the research
index and `CLAUDE.md`: {len(out)} units, taken from the branch's diff against its base `{BASE[:7]}` with no filter
on words (`enumeration/sentences_list.py`), each with what it rests on and the round whose readers read it as it
stands (`enumeration/enumeration_write.py`, which stops unless every unit has an entry and every entry is used).
An entry is found by the words its unit opens with, so a unit changed after the last round keeps its entry and is
marked as read by no one: the last column is what says a unit was read as it stands. What the script holds is
what it names: a number given to `said()` is held at every copy in the file, inside a phrase that says what it is
of, and a phrase of `WORDS` or of the sorting is held to be in the file once and true of what is computed. Other
words, a count in words that no phrase holds among them, rest on their unit's entry and on the readers. No entry
is meant to rest on a comment in the code or on the prose of `research/recovery.md` alone; round 4's reader found
one that did, since corrected.

## What was counted and computed from the files

- {len(rows)} rows: {len([k for k in ids if k in pattern])} under names the entry's `pattern` lists, {len([k for k in ids if k not in pattern])} the estimate's own; {", ".join(f"{k} {v}" for k, v in sorted(tally.items()))}.
- {len(quotes)} quotes and {n_cites} page citations, the check's two pins; {len(listed)} pages listed, which are the pages cited.
- Each of the {len(sections) - 1} parts that cite a page names in its heading the chapters it cites, and no other.
- The pattern file's table has {len(pattern_ids)} rows.
- From `recovery_range.csv` (32 cells, four spreads by eight sizes): over the camera spread iNEXT's interval held the truth in {min(float(c["cover_inext"]) for c in camera)} to {max(float(c["cover_inext"]) for c in camera)} and the reported one in {min(float(c["cover"]) for c in camera)} to {max(float(c["cover"]) for c in camera)}; in every cell `cover + upper_below` is 1 and `no_interval` 0; at 400 units the mean is {short400:.2f} of a Monte Carlo error short of two to spare, and at 600 {inside600:.2f} inside; `many_rare` at 600 is {many600["off"]} of its truth above it.
- From `recovery_range_theirs.csv`: iNEXT's interval for coverage held a survey's own in {own[0]} to {own[-1]} and the coverage expected in {exp[0]} to {exp[-1]}.
- From `recovery.csv` and `recovery_flags.csv`, richness's rows: 13 designs, 3 standard and 10 hard; the standard designs' means {", ".join(f"{a:.2f}%" for a in above)} above the truth; the fits `seen_twice` flags average {", ".join(f"{v:.3f}" for v in flagged)} species above it and the rest {", ".join(f"{v:.3f}" for v in rest)}; the coverage estimate's mean is within {max(gaps):.5f} of the surveys' own.
- From the bundle of a visit against a site as the unit: coverage {F["units.repeat_visits.site.cover"]} and {F["units.repeat_few.site.cover"]} with a site, {F["units.repeat_visits.visit.cover"]} and {F["units.repeat_few.visit.cover"]} with a visit; standard deviations {u("repeat_visits", "site", "sd"):.2f} and {u("repeat_few", "site", "sd"):.2f} against {u("repeat_visits", "visit", "sd"):.2f} and {u("repeat_few", "visit", "sd"):.2f}; root mean square errors {u("repeat_visits", "site", "rmse"):.2f} and {u("repeat_few", "site", "rmse"):.2f} against {u("repeat_visits", "visit", "rmse"):.2f} and {u("repeat_few", "visit", "rmse"):.2f}.
- Run again by `enumeration_facts.R`: the three forms of the estimate; the level moving the upper end alone; iNEXT's own lower end; a fit leaving the seed as it was; {F["no_interval.of_4000"]} of 4,000 small surveys with no interval, none with a species in exactly one unit; the four refusals; the six checks and which run; the four spreads; what the range run was given.
- Words beside a number and counts in words, each held to what is computed: {len(WORDS)} phrases of `WORDS`, among them the range run's surveys, sizes and spreads, the hard designs and the two that visit sites again, the spreads' species and smallest shares, and what iNEXT rounds.
- The sorting of the pattern's 60 rows, typed in the script and held to the pattern's table, each row once: 12, 17, 4 and 27 for a richness fit and 11, 14, 7 and 28 for an overlap fit, with ten phrases of the two files held to those counts.
- iNEXT's lower end where the estimate adds a species, by the papers' log-normal form in both forms of the estimate: above the species observed in {sweep[1]:,} of {sweep[0]:,} random small surveys, each iNEXT's own to its 3 decimals, {sweep[3]} of them in the second form.
- `constants_anchored.R`: {const_lines[-2].strip()}; {const_lines[-1].strip()}.
- Units by the round that read them as they stand: {"; ".join(f"{by_stage[k]} {stage_words(k)}" for k in sorted(by_stage))}.

## The settings the check asks of richness, each with the phrase of its owner's row that states it

| setting | owner | the phrase |
|---|---|---|
{chr(10).join(settings_lines)}

## The files named in the entry's `csvs_own`

Each is kept only if the finished file has a number in it and in no other pool (`enumeration/numbers_pools.R`).

- `recovery_range.csv`: {only_range}.
- `recovery_range_theirs.csv`: {only_theirs}.
- In no pool, and named in the entry's `numbers_other` with their producer: {no_pool}.

## The units

| # | file | unit | what it rests on | read as it stands |
|---|---|---|---|---|
""")
    for i, f, text, ev, st in out:
        fh.write(f"| {i} | {short[f]} | {text.replace('|', '/')} | {ev.replace('|', '/')} | {stage_words(st)} |\n")
print(len(out), "units written;", {stage_words(k)[:40]: v for k, v in sorted(by_stage.items())})
