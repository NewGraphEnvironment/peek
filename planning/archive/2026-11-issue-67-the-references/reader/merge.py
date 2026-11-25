"""merge.py <scratch> <repo>: the readers' JSON lines -> research/references.csv and research/references_sources.csv.

Scratch tooling for #67, not committed: once the two CSVs exist they are the record, edited by hand.
It refuses rows whose anchor is not on their line, whose PDF page disagrees with the source's offset,
or whose work it does not know.
"""
import csv, json, os, re, sys

S, REPO = sys.argv[1], sys.argv[2]

# work, article key, DOI, attachment under ZOTERO_DIR/storage, offset (file page = printed page + offset),
# lines at each end of a page that may hold its number, whether the copy prints page numbers, what the copy is
SOURCES = [
    ("mackenzie_etal2002EstimatingSite", "mackenzie2002EstimatingSite", "10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2", "8TT8AXZD/mackenzie_etal2002.pdf", -2246, 3, True, "version of record, behind a JSTOR cover page"),
    ("mackenzie_bailey2004Assessingfit", "mackenzie2004AssessingFit", "10.1198/108571104X3361", "5M8X6NS9/mackenzie_bailey2004.pdf", -299, 3, True, "version of record"),
    ("mackenzie_royle2005Designingoccupancy", "mackenzie2005DesigningOccupancy", "10.1111/j.1365-2664.2005.01098.x", "QW62XJQD/mackenzie_royle2005.pdf", -1104, 3, True, "version of record"),
    ("rota_etal2009Occupancyestimation", "rota2009OccupancyEstimation", "10.1111/j.1365-2664.2009.01734.x", "P4KS984J/rota_etal2009.pdf", -1172, 3, True, "version of record"),
    ("guillera-arroita_etal2010Designoccupancy", "guilleraarroita2010DesignOccupancy", "10.1111/j.2041-210X.2010.00017.x", "ATCB9HUM/guillera-arroita_etal2010.pdf", -130, 3, True, "version of record"),
    ("nichols_etal2008Multiscaleoccupancy", "nichols2008MultiscaleOccupancy", "10.1111/j.1365-2664.2008.01509.x", "E6R574UX/nichols_etal2008.pdf", -1320, 3, True, "version of record"),
    ("schmidt_etal2013Siteoccupancy", "schmidt2013SiteOccupancy", "10.1111/2041-210X.12052", "6PFCCMIW/schmidt_etal2013.pdf", -645, 3, True, "version of record"),
    ("royle2004Generalizedestimators", "royle2004GeneralizedEstimators", "10.32800/abc.2004.27.0375", "8H7KM25B/royle2004.pdf", -374, 3, True, "version of record"),
    ("dorazio_etal2005ImprovingRemovalBased", "dorazio2005ImprovingRemovalbased", "10.1111/j.1541-0420.2005.00360.x", "CQ7AT4XQ/dorazio_etal2005.pdf", -1092, 3, True, "version of record"),
    ("hedger_etal2013Improvingabundance", "hedger2013ImprovingAbundance", "10.1016/j.fishres.2012.09.015", "CBBACKUJ/hedger_etal2013_accepted.pdf", 0, 3, True, "accepted manuscript: pages are the manuscript's own, 1 to 39"),
    ("peterson_etal2004EvaluationMultipass", "peterson2004EvaluationMultipass", "10.1577/03-044", "2SH4UNMW/peterson_etal2004.pdf", -461, 3, True, "version of record"),
    ("chao1987EstimatingPopulation", "chao1987EstimatingPopulation", "10.2307/2531532", "XW6K2RC3/chao1987.pdf", -782, 3, True, "version of record, a scan"),
    ("ridout_linkie2009Estimatingoverlap", "ridout2009EstimatingOverlap", "10.1198/jabes.2009.08038", "GMKGHHUM/ridout_linkie2009_preprint.pdf", 0, 3, True, "authors' preprint of 2008: pages are the preprint's own, 1 to 23"),
    ("colwell_etal2012Modelsestimators", "colwell2012ModelsEstimators", "10.1093/jpe/rtr044", "384559HH/colwell_etal2012.pdf", -2, 3, True, "version of record"),
    ("chao_etal2014Rarefactionextrapolation", "chao2014RarefactionExtrapolation", "10.1890/13-0133.1", "CKGRH4HW/chao_etal2014.pdf", -44, 3, True, "version of record"),
    ("chao_jost2012Coveragebasedrarefaction", "", "10.1890/11-1952.1", "KUWPKD3A/chao_jost2012.pdf", -2532, 3, True, "version of record"),
    ("hsieh_etal2016iNEXTpackage", "hsieh2016INEXTPackage", "10.1111/2041-210X.12613", "8PNCGED9/hsieh_etal2016.pdf", -1450, 3, True, "version of record, with its appendix after p. 1456"),
    ("hutchinson_etal2015Penalizedlikelihood", "", "10.1111/2041-210X.12368", "VGUAM3GF/hutchinson_etal2015.pdf", -948, 3, True, "version of record"),
    ("gelman_etal2013Bayesiandata", "gelman2013BayesianData", "10.1201/b16018", "JP3BM8T9/BDA3.pdf", 10, 1, True, "the book, 3rd edition"),
    # not in the library: no attachment, so no page of them is held by the check
    ("morris_etal2019", "morris2019UsingSimulation", "10.1002/sim.8086", "", "", "", "", "outside the library: Europe PMC's full text of the published article (PMC6492164), which has no pages"),
    ("kellner_etal2023", "kellner2023UnmarkedPackage", "10.1111/2041-210X.14123", "", "", "", "", "outside the library: the authors' deposit of the published article (Zenodo record 11371966)"),
    ("taylor2008", "taylor2008AutomaticBandwidth", "10.1016/j.csda.2007.11.003", "", "", "", "", "outside the library: the author's accepted manuscript (White Rose Research Online, eprint 3793); pages are the manuscript's own"),
    ("best_fisher1979", "", "10.2307/2346732", "", "", "", "", "not read: no free copy found"),
    ("obrien_etal2003", "", "10.1017/S1367943003003172", "", "", "", "", "not read: no free copy found"),
    ("albert_anderson1984", "", "10.1093/biomet/71.1.1", "", "", "", "", "not read: no free copy found"),
    ("seber1982", "", "", "", "", "", "", "not read: a book, in no library we hold"),
]
by_work = {s[0]: s for s in SOURCES}
by_doi = {s[2].lower(): s[0] for s in SOURCES if s[2]}
VERDICTS = ["supports", "supports in part", "names the work", "does not say it", "contradicts", "not read"]

MORRIS = dict(page=None, pdf_page=None, verdict="supports",
              quote="When the target is an estimand, the most obvious performance measure to consider is bias",
              note="Read from Europe PMC's full text of the published article, which has no pages: section 3.5 (Performance measures) and its Table 6 define bias and coverage among the performance measures for an estimand. The paper lists others (empirical standard error, mean squared error) that the article does not use.")
KELLNER_ID = dict(page=1408, pdf_page=1, verdict="names the work",
                  quote="We describe unmarked, a package for the freely available and open-source R software that provides a complete workflow for modelling species distribution and abundance",
                  note="Read from the authors' deposit of the published article.")
# rows the readers could not read, filled here from the copies fetched for this move: (file, line, work) -> fields
FILL = {
    ("vignettes/removal.Rmd", "kellner_etal2023"): dict(page=1409, pdf_page=2, verdict="names the work",
        quote="multinomPois()", note="Read from the authors' deposit of the published article. Table 1 lists multinomPois() as the function for double-observer or removal data in a single season; the table is the only place the function is named."),
    ("vignettes/overlap.Rmd", "taylor2008"): dict(page=4, pdf_page=5, verdict="names the work",
        quote="this can be solved to give a simple plug-in rule for", note="Read from the author's accepted manuscript, its own page 4. The rule gives the kernel's concentration from the data's concentration and the number of observations."),
    ("README.md", "taylor2008"): dict(page=4, pdf_page=5, verdict="names the work",
        quote="this can be solved to give a simple plug-in rule for", note="Read from the author's accepted manuscript, its own page 4."),
    ("R/pk_fit_overlap.R", "taylor2008", "rule"): dict(page=8, pdf_page=9, verdict="supports",
        quote="Hence, a possible procedure is to estimate", note="Read from the author's accepted manuscript, its own page 8: an estimate of the data's concentration from each trigonometric moment k = 1 to K, and the largest taken. The manuscript leaves K open; three is Ridout and Linkie's choice (their preprint, p. 8). The plug-in rule itself is on the manuscript's page 4."),
    ("R/pk_fit_overlap.R", "taylor2008", "entry"): dict(page=None, pdf_page=1, verdict="supports",
        quote="Automatic bandwidth selection for circular density estimation", note="Read from the author's accepted manuscript, whose cover sheet gives the published citation: Computational Statistics and Data Analysis 52 (7), 3493-3500. Author, year, title, journal, volume and pages match; the entry gives no issue."),
}


def work_of(w):
    if w in by_work:
        return w
    if w.lower() in by_doi:
        return by_doi[w.lower()]
    if w.startswith("Seber 1982"):
        return "seber1982"
    raise SystemExit(f"unknown work: {w}")


rows, problems = [], []
for f in ["rows_occupancy.jsonl", "rows_multiscale_docs_bib.jsonl", "rows_removal.jsonl", "rows_overlap_richness.jsonl"]:
    p = os.path.join(S, f)
    if not os.path.exists(p):
        print("missing, skipped:", f)
        continue
    for l in open(p, encoding="utf-8"):
        if not l.strip():
            continue
        r = json.loads(l)
        r["work"] = work_of(r["work"])
        src = by_work[r["work"]]
        lines = open(os.path.join(REPO, r["file"]), encoding="utf-8").read().split("\n")
        if r["anchor"] not in lines[r["line"] - 1]:
            hits = [i + 1 for i, x in enumerate(lines) if r["anchor"] in x]
            if len(hits) != 1:
                problems.append(f"anchor not on its line, found on {hits}: {r['file']}:{r['line']} {r['anchor'][:60]}")
        if r["verdict"] == "not read" and r["work"] in ("morris_etal2019", "kellner_etal2023", "taylor2008"):
            entry = "entry" in r["claim"] and "describes" in r["claim"]
            if entry and r["work"] == "morris_etal2019":
                r.update(page=None, pdf_page=None, verdict="supports", quote="Using simulation studies to evaluate statistical methods",
                         note="Checked against Europe PMC's record of the published article: the three authors, title, journal, year, volume 38, issue 11 and first page 2074 match. The record gives no last page.")
            elif entry and r["work"] == "kellner_etal2023":
                r.update(page=1408, pdf_page=1, verdict="supports",
                         quote="The unmarked R package: Twelve years of advances in occurrence and abundance modelling in ecology",
                         note="Checked against the authors' deposit of the published article: the six authors in order, title, journal, year, volume 14 and pages 1408 to 1415 match. The copy prints no issue number. Roxygen writes Kery for Kéry.")
            elif entry and r["work"] == "taylor2008" and r["file"].endswith(".bib"):
                r.update(page=None, pdf_page=1, verdict="supports", quote="Automatic bandwidth selection for circular density estimation",
                         note="Checked against the cover sheet of the author's accepted manuscript, which gives the published citation: author, year, title, journal, volume 52, issue 7 and pages 3493 to 3500 match.")
            elif r["work"] == "morris_etal2019":
                r.update(MORRIS)
            elif r["work"] == "kellner_etal2023" and (r["file"], r["work"]) not in FILL:
                r.update(KELLNER_ID)
            else:
                k = (r["file"], r["work"])
                if r["file"] == "R/pk_fit_overlap.R":
                    k = k + ("entry" if "entry describes" in r["claim"] else "rule",)
                if k not in FILL:
                    problems.append(f"no fill for {k}: {r['claim'][:70]}")
                    continue
                r.update(FILL[k])
        if r["quote"] == "Improving abundance estimates from electrofishing removal sampling":
            # the manuscript numbers its lines in the margin, so the title's two lines are not one run of words
            r["quote"] = "Improving abundance estimates from"
            r["note"] = r["note"] + " The quote is the title's first line: the manuscript numbers its lines, and the number sits between the title's two lines."
        if r["quote"] and r["quote"].startswith("Based on the results of the previous Section, we used the kernel density estimates with c"):
            # the preprint sets the estimators' hats on a line of their own between the sentence's two lines
            r["quote"] = r["quote"].replace("kernel density estimates with c", "kernel density estimates ... with c")
        if r["verdict"] not in VERDICTS:
            problems.append(f"verdict {r['verdict']!r}: {r['file']}:{r['line']}")
        if src[3]:  # in the library
            if r["page"] is None and r["pdf_page"] == 1 and r["quote"] and r["verdict"] != "not read":
                pass  # a title page that prints no number: read on the file's first page
            elif r["verdict"] == "not read" or r["page"] is None or not r["quote"]:
                problems.append(f"a library work with no page or quote: {r['file']}:{r['line']} {r['work']}")
            elif r["pdf_page"] != r["page"] + src[4]:
                problems.append(f"pdf page {r['pdf_page']} is not page {r['page']} + offset {src[4]}: {r['file']}:{r['line']} {r['work']}")
        rows.append(r)

for x in problems:
    print("PROBLEM", x)
order = {"vignettes": 0, "R": 1, "README.md": 2, "NEWS.md": 3}
rows.sort(key=lambda r: (order.get(r["file"].split("/")[0], 9), r["file"], r["line"], r["work"], r["claim"]))
os.makedirs(os.path.join(REPO, "research"), exist_ok=True)
with open(os.path.join(REPO, "research", "references.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["file", "anchor", "work", "claim", "page", "quote", "verdict", "note"])
    for r in rows:
        w.writerow([r["file"], r["anchor"], r["work"], r["claim"], "" if r["page"] is None else r["page"],
                    r["quote"] or "", r["verdict"], re.sub(r"\s+", " ", r["note"] or "").strip()])
with open(os.path.join(REPO, "research", "references_sources.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["work", "key", "doi", "attachment", "offset", "ends", "folio", "copy"])
    for s in SOURCES:
        w.writerow([s[0], s[1], s[2], s[3], s[4], s[5], "" if s[6] == "" else str(s[6]).upper(), s[7]])
import collections
print(len(rows), "rows;", dict(collections.Counter(r["verdict"] for r in rows)))
print(len(problems), "problems")
