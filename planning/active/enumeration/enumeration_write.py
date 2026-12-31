"""Write review-enumeration.md, beside this directory: every unit sentences_list.py lists, with what it rests on.

usage, from the package root, with <here> this script's directory:
  python3 <here>/sentences_list.py <units.tsv>
  python3 <here>/enumeration_write.py <units.tsv> <out.md>

Each unit takes the first entry of E whose key it starts with; a row of the overlap file's table is given what it
rests on from its own cells. The run stops unless every unit has an entry and every entry is used. What can be
counted, or computed from a CSV, is counted and computed here and held to the text, not typed. Which round's
readers read a unit as it stands is read from git: the first of the three commits a round read at which the unit
is in its file word for word.
"""
import csv
import math
import os
import re
import subprocess
import sys

units = [ln.rstrip("\n").split("\t") for ln in open(sys.argv[1], encoding="utf-8")]
OV = "research/bayesian_alignment_overlap.md"
PT = "research/bayesian_alignment.md"
md = open(OV, encoding="utf-8").read()
flat = " ".join(md.split())
problems = []


def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True, check=True).stdout


def hold(ok, what):
    if not ok:
        problems.append(what)


# ---- which round read a unit as it stands
ROUND1, ROUND2 = "b4050e3", "22b0168"
at = {(c, f): " ".join(re.sub(r"^\s*- ", "", ln).strip() for ln in git("show", f"{c}:{f}").split("\n"))
      for c in (ROUND1, ROUND2) for f in sorted({u[1] for u in units})}
at = {k: re.sub(r"\s+", " ", v) for k, v in at.items()}


def stage(f, kind, text):
    probe = text.split("|")[3].strip() if kind == "row" and f != "research/README.md" else text
    probe = re.sub(r"\s+", " ", probe)
    if probe in at[(ROUND1, f)]:
        return 1
    return 2 if probe in at[(ROUND2, f)] else 3


STAGE = {
    1: f"as it stood at `{ROUND1}`, where round 1's two readers read it",
    2: f"written in round 1's fixes and read as it stands by round 2's reader at `{ROUND2}`",
    3: "written in round 2's fixes or while this list was made, and read by round 3's reader, who was asked to break this list",
}

# ---- what can be counted
rows = [ln for ln in md.split("\n") if ln.startswith("| `")]
cells = [[c.strip() for c in ln.strip("|").split("|")] for ln in rows]
ids = [c[0].strip("`") for c in cells]
verdict = {c[0].strip("`"): c[-1] for c in cells}
check = open("data-raw/bayesian_alignment_check.R", encoding="utf-8").read()
entry = check[check.index("# entry: overlap\n"):check.index("# end entry: overlap\n")]
pattern = re.findall(r"\"(\w+)\"", re.search(r"  pattern <- c\((.*?)\n  \)", entry, re.S).group(1))
hold(set(pattern) <= set(ids), "a name in the entry's `pattern` is no row")
tally = {}
for v in verdict.values():
    tally[v] = tally.get(v, 0) + 1
pt = open(PT, encoding="utf-8").read()
pattern_rows = len([ln for ln in pt.split("\n") if ln.startswith("| `")])
cite = re.compile(r"(Rethinking|BDA3) ch\. ([0-9]+), pp?\. ([0-9]+)")
body = flat[:flat.index("## The pages read")]
page_chapter = {(b, int(p_)): int(c) for b, c, p_ in cite.findall(body)}
quote_rx = re.compile(r'"([^"]+)"\s*\((mcelreath2020StatisticalRethinking|gelman_etal2013Bayesiandata), pp?\. ([0-9]+)\)')
quotes = quote_rx.findall(body)
theirs = {q for q, _, _ in quote_rx.findall(" ".join(pt.split()))}
hold(quotes and theirs and not ({q for q, _, _ in quotes} & theirs), "a quotation of this file is also the pattern file's")
sections = re.split(r"\n(?=### )", md[md.index("## The questions, one at a time"):md.index("## The choices")])[1:]
for s in sections:
    head = s.split("\n", 1)[0]
    named = set()
    for book, chs in re.findall(r"(Rethinking|BDA3) ch\. ([0-9, ]+)", head):
        named |= {(book, int(x)) for x in chs.replace(" ", "").split(",") if x}
    text = " ".join(s.split("\n")[1:])
    cited = {(b, int(c)) for b, c, _ in cite.findall(text)}
    for _, key, page in quote_rx.findall(text):
        book = "BDA3" if key.startswith("gelman") else "Rethinking"
        cited.add((book, page_chapter.get((book, int(page)), {("Rethinking", 555): 17}.get((book, int(page))))))
    hold(named == cited, f"{head}: names {sorted(named)} and cites {sorted(cited)}")
listed = {(b, int(n)) for b, ns in re.findall(r"^- (Rethinking|BDA3): ([0-9, ]+)$", md, re.M) for n in ns.split(",")}
n_cites = len(cite.findall(body)) + len(quotes)
pin = int(re.search(r"n_pages <- (\d+)L", entry).group(1))
hold(n_cites == pin, f"{n_cites} page citations counted here and {pin} pinned")
hold(len(quotes) == int(re.search(r"n_quotes <- (\d+)L", entry).group(1)), "the quotes counted here are not the pin")

# who opened which page, said page by page
PHASE2 = {("Rethinking", n) for n in (54, 56, 61, 97, 213, 319, 408, 499, 555)} | {("BDA3", n) for n in (
    89, 90, 92, 94, 95, 96, 115, 145, 261, 267, 270, 535)}
LATER = {
    ("BDA3", 301): "named by round 1b's reader, then read whole by me and by round 2's reader",
    ("BDA3", 505): "found by round 1b's reader's search; the passage read by me in my own search's output, and the page read whole by round 2's reader",
    ("BDA3", 506): "named by round 2's reader, who read it whole; the passage read by me in my own search's output",
    ("Rethinking", 114): "found by round 2's reader's search for a day of the year; its account of the data read by me on the page",
}
hold(listed == PHASE2 | set(LATER), f"the pages listed are not the pages this script credits: {sorted(listed ^ (PHASE2 | set(LATER)))}")
SIX = {("BDA3", 90), ("BDA3", 92), ("BDA3", 267), ("Rethinking", 97)}   # of round 1b's six pages found short, the four still cited


def prov(pages):
    out = []
    early = sorted(x for x in pages if x in PHASE2 and x not in SIX)
    if early:
        out.append(", ".join(f"{b} p. {n}" for b, n in early) + ": read on the page in Phase 2, and read whole by round 1b's reader, who found it carries its sentence")
    short = sorted(x for x in pages if x in SIX)
    if short:
        out.append(", ".join(f"{b} p. {n}" for b, n in short) + ": read in Phase 2; round 1b's reader read it whole and found the sentence wider than the page, and the sentence was brought back to the page's words, read again by me")
    out += [f"{b} p. {n}: {LATER[(b, n)]}" for b, n in sorted(pages) if (b, n) in LATER]
    return "; ".join(out)


# ---- what can be computed from the CSVs, held to the words of the file
def table(f):
    return list(csv.DictReader(open(os.path.join("research", f), encoding="utf-8")))


rec = {r["design"]: r for r in table("recovery.csv") if r["model"] == "overlap"}
flag = {r["design"]: float(r["share"]) for r in table("recovery_flags.csv") if r["model"] == "overlap" and r["check"] == "any"}
iv = table("recovery_interval.csv")
sm = [r for r in table("recovery_smoothing.csv")]
for r in sm:
    r["in"] = r["in_range"] == "TRUE"


def said(text, where=None):
    hold(text in (flat if where is None else where), f"the file does not say: {text}")


def f3(x, d=3):
    return f"{abs(float(x)):.{d}f}"


said("the estimate averages " + f3(rec["identical"]["mean"]))
hold(rec["identical"]["coverage"] == "0.0035" and float(rec["identical"]["truth"]) == 1, "identical: coverage or truth")
hold([f3(rec[d]["bias"]) for d in ("hundred", "two_hundred")] == ["0.043", "0.024"] and float(rec["hundred"]["bias"]) < 0
     and flag["hundred"] == 0 and flag["two_hundred"] == 0, "hundred and two_hundred: bias or flags")
said("ran 0.043 and 0.024 low with no fit flagged")
hold(f3(rec["few"]["bias"]) == "0.018" and rec["few"]["coverage"] == "0.9145" and flag["few"] == 1, "few")
said("the mean is 0.018 high and coverage 0.9145, every fit flagged")
hold(all(flag[d] == 0 for d in flag if d != "few"), "a design other than few has a fit flagged")
sharp = rec["sharp_peaks"]
hold(abs(float(sharp["bias"])) < 0.02 and float(sharp["coverage"]) >= 0.90, "sharp_peaks does not meet the bar's numbers")
moved200 = {r["design"]: r for r in iv if r["interval"] == "moved" and r["resamples"] == "200"}
basic200 = {r["design"]: r for r in iv if r["interval"] == "basic" and r["resamples"] == "200"}
low = min(moved200.values(), key=lambda r: float(r["coverage"]))
hold(low["coverage"] == "0.908" and f"{max(float(r['coverage']) for r in moved200.values()):.3f}" == "0.930", "the moved interval's range of coverage")
said("0.908 to 0.930 on the standard designs")
above = (float(low["coverage"]) - 0.90) / float(low["mcse"])
misses = sorted(((0.90 - float(r["coverage"])) / float(r["mcse"]), r["coverage"]) for r in basic200.values() if float(r["coverage"]) < 0.90)
hold(f"{above:.1f}" == "1.2" and [m[1] for m in misses] == ["0.8885", "0.8865"] and [f"{m[0]:.1f}" for m in misses] == ["1.6", "1.9"], "the interval's margins")
said("1.2 Monte Carlo errors above 0.90 at its lowest, and the basic interval's two misses, 0.8865 and 0.8885, are 1.9 and 1.6 below")
again = [r for r in iv if r["interval"] == "moved" and r["resamples"] == "999"]
hold(len(again) == 1 and again[0]["design"] == "one_two_peaks" and again[0]["coverage"] == "0.934" and moved200["one_two_peaks"]["coverage"] == "0.9155", "the design made again at 999")
said("coverage 0.934 against 0.9155 at 200")
at400 = [r for r in sm if r["in"] and r["size"] == "400"]
pairs = {(r["a"], r["b"]) for r in sm}
hold(len(pairs) == 45 and len({(r["a"], r["b"]) for r in at400}) == 25, "the smoothing run's pairs")
spread = {}
worst = {}
for c in ("1", "1.25", "1.5", "2"):
    these = [r for r in at400 if r["smooth"] == c]
    spread[c] = sum(float(r["mcse"]) * math.sqrt(1000) for r in these) / len(these)
    worst[c] = max(these, key=lambda r: abs(float(r["bias"])))
hold(f"{100 * spread['1']:.2f}" == "2.77" and f"{100 * spread['1.5']:.2f}" == "2.79", "the spread at the paper's constant and at the one chosen")
said("the spread was 2.77 points of overlap at the paper's value and 2.79 at the one chosen")
said("grew by 0.02 of a point with the sharper kernel")
hold(f"{100 * (spread['1.5'] - spread['1']):.2f}" == "0.02", "the growth of the spread")
# the rule's tie line: the best value's worst pair plus two of the larger of the two Monte Carlo errors
larger = max(float(worst["1.25"]["mcse"]), float(worst["1.5"]["mcse"]))
margin = (abs(float(worst["1.25"]["bias"])) - (abs(float(worst["1.5"]["bias"])) + 2 * larger)) / larger
hold(f"{margin:.2f}" == "0.58", f"the margin from the CSV's rounded cells is {margin:.3f}")
said("where the file's rounded cells give 0.58")
for size in ("100", "200", "400"):
    these = [r for r in sm if r["in"] and r["size"] == size and r["smooth"] == "1"]
    w = max(these, key=lambda r: abs(float(r["bias"])))
    hold(abs(float(w["bias"])) + 2 * float(w["mcse"]) > 0.02, f"the paper's constant is inside the bar at {size}")
code = open("R/recovery-overlap.R", encoding="utf-8").read()
designs = dict((m[0], (m[1], m[2])) for m in re.findall(
    r"(\w+) = plain\(\"standard\", \"[^\"]*\",\s*c\([0-9, ]+\), pattern\$(\w+), pattern\$(\w+)\)", code))
hold(len(designs) == 4 and all(p in pairs or p[::-1] in pairs for p in designs.values()), f"the standard designs' pairs: {designs}")
far = {c: (worst[c]["a"], worst[c]["b"]) for c in ("1.25", "1.5")}
hold(all(far[c] in designs.values() or far[c][::-1] in designs.values() for c in far), f"the pairs furthest from their truth are not designs: {far}")
floor_error = math.sqrt(0.025 * 0.975 / 40)
hold(f"{floor_error:.3f}" == "0.025", "the error of a tail's share at the floor")
const = subprocess.run(["Rscript", "--vanilla", os.path.join(os.path.dirname(os.path.abspath(__file__)), "constants_anchored.R")],
                       capture_output=True, text=True)
const_line = const.stdout.strip().split("\n")[-1]
hold(const.returncode == 0 and const_line.endswith(" 0 not cited"), "constants_anchored.R: " + const_line)

NUM = "computed here from the CSV and held to these words"
RUN1B = "run by round 1b's reader across sizes, levels and unequal samples"
ANCHOR = "its anchor lines, each one whole line of its file once (the check)"
# (the words a unit starts with, what it rests on)
E = [
 # ---- the overlap file: header and In brief
 ("# Activity overlap against the two books", "the title"),
 ("**Verified:** 2026-12-31", "the date of the read; each issue named opened (#13, #18, #83, #179 to #182); `cred::crd_pdf_ext_txt()` run on both PDFs in Phase 2; the check passes on this file and holds each quote, page, row and number of three or more decimals"),
 ("The two books are McElreath", "the two PDFs the check opens"),
 ("Pages are the printed ones, and each quote carries its citekey", f"the {len(quotes)} quotes, each in the check's form and found on its page by it"),
 ("A principle the pattern file quotes is cited here by its page", f"counted here: none of this file's {len(quotes)} quotations is among the pattern file's {len(theirs)}"),
 ("A measured number is from this estimate's rows", "round 1's reader walked each of the 12 numbers of three or more decimals to a cell of overlap's own rows or of the interval file; the numbers of other forms are computed here (below)"),
 ("## In brief", "a heading"),
 ("**What was read.**", "the help and code of `pk_fit_overlap()`; the ends of the scale by Phase 2's runs and round 1b's (the same data twice came to 1 less a rounding)"),
 ("It keeps the pattern's shell", "the check's small fit: a `pk_fit` with six checks; rows `estimator_no_model`, `convergence_none`, `gof_none`"),
 ("Each species' detections are smoothed into a pattern", "rows `kernel_rule`, `two_estimators`, `bootstrap`; " + RUN1B),
 ("Thirty-three choices were each tied", f"counted here: {len(rows)} rows, {len([k for k in ids if k in pattern])} named in the entry's `pattern` and {len([k for k in ids if k not in pattern])} not"),
 ("**What stands.**", "the bar is one for every model (`recovery_bar`, owned by the pattern's row); BDA3 p. 92's sentence read again by me at round 1, with its words large-sample; round 2's reader found `estimator_no_model` sound"),
 ("Its two tuned choices, the smoothing and the interval", "the order of #13's commits (Phase 2; made again by round 1b's reader); every candidate is a row of `recovery_smoothing.csv` or `recovery_interval.csv`; the change of plan is in #13's archive"),
 ("The spread of the estimates, which the smoothing's rule read only", "`recovery_smoothing_choose()` reads `mcse` at both of its steps (round 2's reader ran it with the column scaled; read again by me); 0.02 of a point " + NUM),
 ("The case no check can see", "`recovery.csv`, `identical`; `tests/testthat/test-recovery-overlap-hard.R` asserts it; no fit of it flagged (" + NUM + ")"),
 ("**Where it differs.** By design", "row `estimator_no_model`"),
 ("BDA3 would build one and check it against the data.", "the quote of BDA3 p. 96 below, found on its page by the check"),
 ("From that the rest follows.", "it joins the four sentences after it, each with its own entry"),
 ("Nothing in a fit tests what the estimate takes as given", "rows `gof_none` and `sample_checks`; " + RUN1B + ": no other row can fail; 400 is the rule's, a setting the check holds"),
 ("The smoothing is a constant set on simulated bias", "rows `smoothing_constant` and `tuned_on_patterns`; the four standard designs are pairs of the run's patterns (" + NUM + ")"),
 ("The interval is a bootstrap's, kept on coverage alone.", "rows `bootstrap`, `interval_moved`, `interval_rule`; `recovery_interval_choose()` reads `coverage` and its `mcse` and nothing else"),
 ("And the times a species was detected are read as the times it is active", "rows `detection_even` and `pooled_pattern`; the fit takes the two vectors of times, a level and a number of resamples, and nothing of effort or place"),
 ("**What should change.**", "#179's body, each sentence held by round 1b's reader (the help of the two functions has no such sentence, the article has three)"),
 ("Two questions are filed and change nothing here", "#180 (two sentences corrected at round 1, held by round 2's reader) and #181 (its six numbers and three counts held by round 1b's reader)"),
 ("**What this is not.**", "the pattern file's rows `bar`, `checks_no_optimiser`, `boundary_reads_headline`, `interval_follows_parameter`; a sentence on times on a circle that closed this paragraph was cut at round 2"),
 ("## The questions, one at a time", "a heading"),
 ("Each part gives the principle first", "says how the parts are laid out"),
 ("What the code does, and the line that does it", "the table under The choices"),
 # ---- can it be judged
 ("### Can an estimate with no model be judged at all?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("BDA3 sets methods that avoid a probability model beside its own", prov({("BDA3", 96)})),
 ('"we find it more satisfactory', "the check finds it on BDA3 p. 96"),
 ("It grants such methods a use", prov({("BDA3", 96), ("BDA3", 92)})),
 ("The bar is an evaluation of that kind", "the bar is measured at the designs' sizes; BDA3 p. 94's sentence on unbiasedness quoted by round 1b's reader and read by me in my own search's output; " + prov({("BDA3", 94)})),
 ("It is the same bar a model with a likelihood meets", "`recovery_bar` is one vector, and the check holds its two elements to the pattern's row `bar` for this estimate"),
 ("It is judged by one fewer.", "the goodness-of-fit row is not run (`gof_none`; the check's small fit)"),
 ("The book's own check compares the data with data replicated", prov({("BDA3", 145)})),
 ('"Without a specified probability model', "the check finds it on BDA3 p. 96"),
 ("A fit comes back with its goodness-of-fit row not run", "the check's small fit and round 1's reader's: six checks, `gof` and the three convergence rows not run, each with its reason"),
 # ---- the smoothing
 ("### Was the smoothing tuned to pass?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("It was tuned, and the question is how.", "it opens the part"),
 ("The paper's constant missed the bar", "computed here: at c = 1 the worst pair in range plus two Monte Carlo errors is outside 0.02 at 100, 200 and 400 detections; `overlap_smooth` holds 1.5"),
 ("Rethinking's warning is of a model adjusted in light of the observed data", prov({("Rethinking", 97)}) + "; round 2's reader read the page whole and held the reading"),
 ("This constant was set to reach a result, the bar", "`data-raw/overlap_smoothing.R` simulates every survey it reads (round 1b's reader, its lines); the page's other side read by round 2's reader"),
 ("Its remedy for the rest is a plan made first and kept", prov({("Rethinking", 555)})),
 ('"But document the changes and justify them."', "the check finds it on Rethinking p. 555"),
 ("The rule that chose the constant was committed before the run it reads", "#13's commits: the rule, the patterns, the sizes and the four values at `061330fe`, the run's CSV at `f6ccbd15` (Phase 2; round 1b's reader: the first log names the first commit); the CSV has the four values"),
 ('"In sensitivity analysis, many justifiable analyses are tried', "the check finds it on Rethinking p. 319"),
 ("The margin is narrow and is said", "0.59 is the smoothing bundle's, from its unrounded values (round 1b's reader: 0.594); the CSV's rounded cells give 0.58 (" + NUM + "); the other reading of a tie is round 1b's reader's: the gap over the standard error of the difference is 1.85, under 2"),
 ("The rule as committed was followed.", "round 1b's reader ran `recovery_smoothing_choose()` on the CSV's table: 1.5 and 400; its body at `061330fe` differs from the one now only in what it returns (Phase 2)"),
 ("Two things the rule did not do.", "it joins the two paragraphs after it"),
 ("It did not weigh the spread of the estimates", "the rule's code: `worst + 2 * mcse` against the bar, and a tie within two of the best's `mcse`; round 2's reader found the sentence this replaces false of that code"),
 ('"In sampling theory terms, minimizing bias', "the check finds it on BDA3 p. 94"),
 ("Computed for this read from the run's own table", NUM + ": the mean over the 25 pairs in range at 400 detections of a pair's Monte Carlo error times the square root of 1,000; round 1b's reader and round 2's got the same"),
 ("And the designs that then test the estimate", NUM + f": the four standard designs' pairs are among the run's 45, and the pair furthest from its truth at 400 detections is {' with '.join(far['1.5'])} at 1.5 and {' with '.join(far['1.25'])} at 1.25, both designs"),
 ("The surveys are new; the patterns are not.", "the seeds differ (the smoothing run's in `recovery_smoothing_overlap`, the logged run's in `recovery.csv`); the patterns are read from one list"),
 ("Rethinking measures a fit on a sample other than the one it was tuned on", prov({("Rethinking", 213), ("BDA3", 270)})),
 ("One hard design holds a pattern the tuning did not", "`sharp_peaks`: a pattern of concentration 30, not among the ten; its bias is inside 0.02 and its coverage at least 0.90 (" + NUM + ")"),
 # ---- the interval
 ("### Is the interval a fair summary?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("The interval is a bootstrap's: each species' detections drawn again", "rows `bootstrap` and `interval_moved`; " + RUN1B),
 ("BDA3 puts the bootstrap among the methods with no probability model", prov({("BDA3", 96)}) + "; a clause on BDA3 p. 548 that followed was cut at round 2, found short of the book twice"),
 ("Rethinking has no bootstrap.", "searched by me, by round 1b's reader and by round 2's: the word is in Rethinking once, on p. 478, as a figure of speech"),
 ("A percentile interval is how Rethinking summarises samples", prov({("Rethinking", 54)})),
 ("Three intervals were candidates", "the three are the CSV's; the rule in words is in #13's plan at its baseline commit, before the commit that holds the first prototype's numbers (round 1b's reader, by the two commits)"),
 ("BDA3 is plain that this is a thin basis", "the quote after it"),
 ('"coverage alone is not a sufficient basis', "the check finds it on BDA3 p. 95"),
 ("The rule was applied three times and its answer changed once", "the first two are #13's archived plan's record and were not run again (the file's limit says so); the third is `recovery_interval.csv`; the fit's code took the moved interval at `a40b262f`, before the coded rule (`391d72a5`) and the run's CSV (`b0acc341`)"),
 ("Its margin is narrow both ways", "0.908 " + NUM + f"; it is {above:.2f} Monte Carlo errors above the bar"),
 ("A fit refuses fewer resamples than put one in each tail", "run by round 1b's reader: refused at 39 and fitted at 40 at a level of 0.95, and one resample a tail at each of seven levels"),
 ("That floor is where an interval can be read at all", prov({("BDA3", 267)}) + f"; the square root of p(1 - p)/S at p = 0.025 and S = 40 is {floor_error:.4f} (computed here); round 2's reader held the verdict of `nboot_floor` against the page read whole"),
 # ---- the edge
 ("### What happens at the edge, and below the floor?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("Where two species have one pattern the true overlap is 1", NUM + "; the held end by the code (the end is the smaller of 1 and the moved quantile) and by round 1b's reader, who made the design again from its seed: the 7 intervals of 2,000 that hold 1 are the 7 whose end was held"),
 ("An estimate that cannot pass 1 can only fall short of it.", "`overlap_inside()` holds the estimate at 1"),
 ("The book's nearest case is a model's posterior", prov({("BDA3", 90)}) + "; round 2's reader found `edge_truth` sound"),
 ("No check fires, because the truth is at the edge", "no fit of `identical` flagged (" + NUM + "); `pk_diag_boundary()` gives an overlap fit no row (round 1's reader)"),
 ("That is measured, asserted in a test and said in the article", "`recovery.csv`; `tests/testthat/test-recovery-overlap-hard.R`; `vignettes/overlap.Rmd` reads the design's row"),
 ("Below the floor it is less settled.", "it opens the paragraph"),
 ("The standard range starts at 400 detections", "`recovery_rule_overlap` (a setting the check holds to `standard_rule`); the two checks pass from 50 (" + RUN1B + ")"),
 ("Between them, near the top of the range", NUM + ": `hundred` and `two_hundred`, truth 0.794 where the range ends at 0.8, no fit flagged"),
 ("The pattern's sample checks mark where no estimate exists", prov({("BDA3", 89)})),
 ("Whether a row should is #181.", "the issue"),
 # ---- detected and active
 ("### Is detected the same as active?", "a heading; counted here: the chapters it names are the chapters its part cites"),
 ("Every other model in peek separates what was there from what was seen", "occupancy, multi-scale occupancy and removal each fit a probability of detection or capture, and richness estimates the species not seen; " + prov({("Rethinking", 499)})),
 ("This estimate does not.", "row `detection_even`"),
 ("The times a species was detected are read as the times it is active", "the fit's arguments: two vectors of times, a level and a number of resamples"),
 ("Neither the fit's help nor the article says so (#179).", "round 1b's reader: no text a user reads says detection is taken as even through the day"),
 ("Every detection of a species also carries the same weight", "the code: each detection's kernel weighs 1 over the number of detections"),
 ("That is complete pooling", prov({("Rethinking", 408), ("BDA3", 115)})),
 ("The article says what pooling places with different patterns does", "`vignettes/overlap.Rmd`; the nine designs, none of which pools two places"),
 # ---- the pattern's rows
 ("### Which of the pattern's rows hold here?", "a heading; it cites no page"),
 ("Of the pattern's 58 rows, 11 are made again", f"counted here: the pattern's table has {pattern_rows} rows, and {len(pattern)} names are in the entry's `pattern`"),
 ("Fourteen are made in code every model shares", "round 1b's reader placed each of the 58 once: 11, 14, 5 and 28"),
 ("Five are shared and have nothing to read here", "the same placing; a fit's three convergence rows are not run and `pk_diag_boundary()` gives it no row (round 1's reader)"),
 ("The other 28 have nothing to hold", "the same placing; 58 less 11, 14 and 5"),
 ("Should any of them hold?", "a question"),
 ("Three, each a question filed and none a change here", "rows `detection_even`, `hard_designs` and `pooled_pattern`; #180's second part asks for a design for each of the three"),
 ("## The choices", "a heading"),
 ("## What should change", "a heading"),
 ("`visits_independent`: the help of `pk_fit_overlap()`", "#179; the check holds the row's issue to this item"),
 ("No change to what a fit computes.", "the branch changes no file under `R/` (its diff against the base)"),
 # ---- limits
 ("## Limits of this read", "a heading"),
 ("It reads the estimate; it fits nothing new.", "the branch adds no run and no bundle"),
 ("The runs made for it are small", "the read's findings, Phase 2's code runs"),
 ("Their output is in the read's findings", "`findings.md`, archived with the plan"),
 ("A sentence that says a rule was written before its run", "the commits named above, and #13's archived plan at its baseline commit (round 1b's reader)"),
 ("The rule's first two applications", "#13's archived plan"),
 ("The spread by smoothing constant is computed from", NUM + "; 0.59 is the bundle's (round 1b's reader: 0.594)"),
 ("The check does not hold a number of fewer than three decimals", "the check's pattern for a number; with the smoothing file the pool covers 0.52 of the three-decimal values from 0 to 1 (measured at round 1 by me, and by round 1's and round 2's readers)"),
 ("No passage that treats a time as circular was found", "the searches of the next sentence; the flat sentence this replaces was found wider than its search twice and cut at round 2"),
 ("Both whole texts were searched by word", "searches run by me on the text of both books by page, each family named; round 1b's reader's and round 2's found what theirs added (periodic, a day of the year)"),
 ("The searches found BDA3's births by date", prov({("BDA3", 505), ("BDA3", 506), ("Rethinking", 114)})),
 ("Neither has the words parametric bootstrap", "searched by me and by both readers; the one use of the word in Rethinking is on p. 478"),
 ("What a search of words does not find it cannot rule out.", "a limit"),
 ("The verdict on a rule written before its results is this read's", "#177's body held no answer when this list was made (read then); #83 opened"),
 ("A page cited without a quote is checked to exist", "the check's body"),
 ("Statements about the code hold at this file's commit.", "a limit"),
 ("The check fails when a line a row cites moves or changes", "the planted cases: a line moved, a default changed, a rule's element changed, a check no row owns"),
 ("It asks for no row for a constant the estimator's files set at their top level", "`constants_anchored.R`, beside this script, run here: " + const_line + "; shown red on round 1's commit, where 19 were not"),
 ("## The pages read", "a heading"),
 ("Every page cited above, as the check enumerates them.", "the check holds the pages cited to the two lists, both ways"),
 # ---- the pattern file
 ("multi-scale occupancy (`search_form`, #93), and two on 2026-12-31", "the two rows below, and the two sentences added to rows that were there"),
 ("Fifty-eight choices in that pattern", f"counted here: {pattern_rows} rows"),
 ("| `boundary_reads_headline`", "the sentence added: round 1's reader ran an overlap and a richness fit, and `pk_diag_boundary()` gave each no row; its second anchor is the line that returns none"),
 ("| `interval_follows_parameter`", "the sentence added: round 1's reader ran `predict()` on both fits and each was refused; its second anchor is the line that refuses"),
 ("| `checks_no_optimiser`", "round 1's reader ran the five models' fits: overlap and richness come back with three rows not run, removal with one; a row not run has no verdict (`pass` is `NA`)"),
 ("| `recovery_no_gof`", "`recovery_gof.csv` has no row of overlap or richness and `recovery_fingerprint()` returns them no statistic (round 1's reader); the reason reworded at round 1 to each fit's own, and found sound by round 2's reader, who ran both fits"),
 ("Activity overlap:", "the line of The models"),
 ("`research/bayesian_alignment_overlap.md` (#56).", "the file exists, and the check reads it as overlap's"),
 # ---- research/README.md, research/lessons.md, CLAUDE.md
 ("| [`bayesian_alignment.md`]", f"counted here: {pattern_rows} rows"),
 ("| [`bayesian_alignment_multiscale.md`]", "round 1's reader: 36 rows, 24 under the pattern's names and 12 not (the count before was stale)"),
 ("| [`bayesian_alignment_removal.md`]", "round 1's reader: 36 rows, 17 under the pattern's names and 19 not (the count before was stale)"),
 ("| [`bayesian_alignment_overlap.md`]", f"counted here: {len(rows)} rows, {len([k for k in ids if k in pattern])} and {len([k for k in ids if k not in pattern])}; each thing it lists is a row; one row should change, and #180 and #181 are the two questions"),
 ("**Verified:** 2026-12-29 against the old text", "#56 added to the line's list of issues"),
 ("**Run each sentence of an issue the read files", "the read's findings, Phase 3: two of the four drafts were narrowed before filing; round 1b's reader then found two more sentences of #180 short"),
 ('**"Written before its run" rests on the order of the commits**', "the read's findings, Phase 2: the coded rule for the interval came after the code held its answer"),
 ("**Anchor no row at a line that holds a failure call:**", "the planted-defects runner's first run of this branch, which reported one failure with no case"),
 ("**A run's file with no `model` column joins a model's numbers", "the pool shares measured (0.158, 0.176, 0.517)"),
 ("multi-scale occupancy (peek#39), removal (peek#52) and activity overlap (peek#56)", "`models` in the check's settings names overlap, and the check passes on it"),
 ("entry's `pattern`.", "the end of a sentence that was there, moved by the line's wrap"),
 ("A run of the model's own that is logged in a file with no `model` column", "the body's guard, each arm of which round 2's reader took out in turn and saw its planted case turn"),
]
# what a row's text rests on beyond its anchors and its pages
ROW_NOTE = {
 "estimator_no_model": "the code has no likelihood and nothing maximised (" + RUN1B + ": `loglik` and `aic` are `NA`); large-sample added at round 1",
 "peek_own_code": "the oracle tests run from the source tree in Phase 3 (23 tests, 175 expectations); verdict changed to aligned at round 1, held by round 2's reader against the page",
 "convergence_none": "the check's small fit; the entry's owners for the three checks",
 "two_estimators": RUN1B + ": the first estimator below 50 of the scarcer species at every pair of sizes tried",
 "resamples_in_designs": "all nine designs draw 200 (round 1b's reader); 0.934 and 0.9155 " + NUM + "; verdict changed to aligned at round 1, held by round 2's reader against the page",
 "estimate_inside": "run by me at round 1: the same data twice, the upper end before the hold 1.21, 1.08, 1.08 and 1.03 at 10, 49, 50 and 400 detections; round 2's reader: 1.027 to 1.030 over five seeds at 400",
 "sim_limits": RUN1B + ": one detection, three and four peaks, a concentration of 1e5 taken and 2e5 refused",
 "gof_none": "the fit's row and `pk_diag_gof(fit, nsim = 0)`'s, run by round 1b's reader",
 "kernel_rule": "the code of `overlap_nu()` and where it is called; the births sentence rewritten at round 2 to cite each pattern at its page",
 "smoothing_constant": "`overlap_smooth`; only `few` has a species under 50 detections; the rule's code reads `mcse` (round 2's reader); 2.77 and 2.79 " + NUM,
 "tuned_on_patterns": NUM + f": 45 pairs, the four designs among them; `sharp_peaks` holds a pattern of its own",
 "bootstrap": RUN1B + ": `se` is the resamples' standard deviation, and one generator serves the surveys and the resamples; the clause on BDA3 p. 548 and the citation of Rethinking p. 11 cut at rounds 2 and 1",
 "interval_moved": "the code's line; 0.908 to 0.930 " + NUM,
 "hard_designs": "the nine designs and `recovery.csv` (" + NUM + "); a closing clause found wrong at round 1 and again at round 2 was cut",
 "detection_even": "the fit's arguments and the article",
 "pooled_pattern": "the code: one pattern a species from every detection",
 "smoothing_rule": "the order of #13's commits; the rule's code",
 "nboot_floor": "refused at 39 and fitted at 40 (round 1b's reader); a fit at 40 resamples warned of nothing (run by me at round 1 and by round 2's reader); the error at the floor computed here; verdict changed to differs at round 1",
 "interval_rule": "the margins " + NUM + "; the order of #13's commits and its archived plan",
 "edge_truth": "`recovery.csv`, `identical` (" + NUM + "); the held end by the code and by round 1b's reader's run of the design from its seed",
 "truth_by_sum": "the code of the simulator's truth",
 "arithmetic": "measured by me at round 1 over kernel concentrations from 1e-4 to 1e5: the first term left out is 4.9e-10 at most (round 2's reader: 5.1e-10); Newton's method starts from the table (the code read)",
 "aic": "the check's count of lines that hold the word",
 "hard_case_measured": "`tests/testthat/test-recovery-overlap-hard.R`, read in Phase 3",
 "recovery_false_alarm": "`tests/testthat/test-recovery-overlap.R`, read in Phase 3; no fit of a standard design flagged (" + NUM + ")",
 "missing_visit": RUN1B + ": a missing, an infinite and an outside time refused, a vector wholly below 1 warned of",
 "sample_checks": RUN1B + "; 0.043 and 0.024 " + NUM,
 "interval_level": "the default of `level`, a setting the check holds to this row",
 "standard_rule": "the rule's five elements, each a setting the check holds to this row; what was written at #13's gate rests on its archived plan",
 "recovery_live": "the live seed is not the logged run's (round 1b's reader)",
 "estimand_parameter": "the fit's `estimates` has one row, `overlap`",
 "sim_truth": "the simulator returns the truth as an attribute (Phase 2's runs)",
 "visits_independent": "#179; the article's three sentences and the help's none (round 1b's reader)",
}
out, used, by_stage = [], set(), {1: 0, 2: 0, 3: 0}
for i, f, kind, text in units:
    st = stage(f, kind, text)
    by_stage[st] += 1
    if kind == "row" and f == OV:
        k = text.split("`")[1]
        pages = {(b, int(p_)) for b, _, p_ in cite.findall(text)}
        nums = re.findall(r"(?<![0-9A-Za-z.#`])[-+]?[0-9]+\.[0-9]{3,}(?![0-9])", re.sub(r"`[^`]*`", "", text))
        if k not in ROW_NOTE:
            sys.exit(f"the row {k} has no note of what its text rests on")
        ev = ANCHOR + "; " + ROW_NOTE[k] + (f"; {prov(pages)}" if pages else "") + (
            f"; {', '.join(nums)}: each a cell of overlap's own rows or of the interval file (round 1's reader)" if nums else "")
        used.add("row:" + k)
        out.append((i, f, f"row `{k}` ({verdict[k]})", ev, st))
        continue
    hit = next(((key, ev) for key, ev in E if text.startswith(key)), None)
    if hit is None:
        sys.exit(f"no entry for unit {i}: {text[:90]}")
    used.add(hit[0])
    out.append((i, f, text if len(text) <= 150 else text[:147] + "...", hit[1], st))
unused = [key for key, _ in E if key not in used]
if unused:
    sys.exit("entries no unit matched: " + " | ".join(unused))
if set(ROW_NOTE) != set(ids):
    sys.exit(f"the row notes are not the rows: {set(ROW_NOTE) ^ set(ids)}")
if problems:
    sys.exit("a count or a number does not hold: " + " | ".join(problems))
here = os.path.dirname(os.path.abspath(__file__))
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(open(os.path.join(here, "head.md"), encoding="utf-8").read().rstrip("\n").replace("{UNITS}", str(len(out))) + "\n\n")
    fh.write("## What was counted and computed from the files\n\n")
    fh.write(f"- {len(rows)} rows: {len([k for k in ids if k in pattern])} under names the entry's `pattern` lists, {len([k for k in ids if k not in pattern])} the estimate's own; " + ", ".join(f"{k} {v}" for k, v in sorted(tally.items())) + ".\n")
    fh.write(f"- {len(quotes)} quotes and {n_cites} page citations, the check's two pins; {len(listed)} pages listed, each credited in the units below to who opened it.\n")
    fh.write(f"- Each of the {len(sections) - 1} parts that cite a page names in its heading the chapters it cites, and no other.\n")
    fh.write(f"- The pattern file's table has {pattern_rows} rows.\n")
    fh.write(f"- From `recovery.csv` and `recovery_flags.csv`: `identical` mean {rec['identical']['mean']}, coverage {rec['identical']['coverage']}; `hundred` and `two_hundred` bias {rec['hundred']['bias']} and {rec['two_hundred']['bias']}; `few` bias {rec['few']['bias']}, coverage {rec['few']['coverage']}; a fit flagged on `few` alone.\n")
    fh.write(f"- From `recovery_interval.csv`: the moved interval's coverage at 200 resamples, {', '.join(r['coverage'] for r in moved200.values())}; its lowest {above:.2f} Monte Carlo errors above 0.90; the basic interval's misses {misses[1][1]} and {misses[0][1]}, {misses[1][0]:.2f} and {misses[0][0]:.2f} below.\n")
    fh.write(f"- From `recovery_smoothing.csv`: 45 pairs, 25 in range; the spread at 400 detections {', '.join(f'{spread[c]:.5f}' for c in spread)} at c of 1, 1.25, 1.5 and 2; the margin from the rounded cells {margin:.3f}.\n")
    fh.write(f"- The error of a tail's share at the floor of resamples: {floor_error:.4f}.\n")
    fh.write(f"- `constants_anchored.R`: {const_line}.\n")
    fh.write(f"- Units by the round that read them as they stand: {by_stage[1]} at round 1, {by_stage[2]} at round 2, {by_stage[3]} at round 3.\n\n")
    fh.write("## The units\n\n| # | file | unit | what it rests on | read as it stands |\n|---|---|---|---|---|\n")
    short = {OV: "overlap", PT: "pattern", "research/README.md": "README", "research/lessons.md": "lessons", "CLAUDE.md": "CLAUDE.md"}
    for i, f, text, ev, st in out:
        fh.write(f"| {i} | {short[f]} | {text.replace('|', '/')} | {ev.replace('|', '/')} | {STAGE[st]} |\n")
print(len(out), "units written;", by_stage)
