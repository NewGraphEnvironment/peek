"""Write review-enumeration.md, beside this directory: every unit sentences_list.py lists, with what it rests on.

usage, from the package root, with <here> this script's directory (planning/active/enumeration while the branch
was built, the issue's archive since):
  python3 <here>/sentences_list.py <units.tsv>
  python3 <here>/enumeration_write.py <units.tsv> <out.md>

Each unit takes the first entry of E whose key is in it. The run stops unless every unit has an entry and every
entry is used. What can be counted is counted here from the files and printed, not typed.
"""
import os
import re
import subprocess
import sys

units = [ln.rstrip("\n").split("\t") for ln in open(sys.argv[1], encoding="utf-8")]
RM = "research/bayesian_alignment_removal.md"
md = open(RM, encoding="utf-8").read()
check = open("data-raw/bayesian_alignment_check.R", encoding="utf-8").read()
entry = check[check.index("# entry: removal\n"):check.index("# end entry: removal\n")]

# ---- what can be counted
rows = [ln for ln in md.split("\n") if ln.startswith("| `")]
cells = [[c.strip() for c in ln.strip("|").split("|")] for ln in rows]
ids = [c[0].strip("`") for c in cells]
verdict = {c[0].strip("`"): c[-1] for c in cells}
pat_block = re.search(r"  pattern <- c\((.*?)\n  \)", entry, re.S).group(1)
pattern = re.findall(r"\"(\w+)\"", pat_block)
tally = {}
for v in verdict.values():
    tally[v] = tally.get(v, 0) + 1
diff_rows = [k for k in ids if verdict[k] in ("differs", "differs by design")]
own_diff = [k for k in diff_rows if k not in pattern]
# missing_visit carries a pattern's name and differs in a way the pattern's row does not
cite = re.compile(r"(Rethinking|BDA3) ch\. ([0-9]+), pp?\. ([0-9]+)")
problems = []
page_chapter = {(b, int(p_)): int(c) for b, c, p_ in cite.findall(" ".join(md.split("\n")))}
sections = re.split(r"\n(?=### )", md[md.index("## The questions, one at a time"):md.index("## The choices")])[1:]
for s in sections:
    head = s.split("\n", 1)[0]
    named = set()
    for book, chs in re.findall(r"(Rethinking|BDA3) ch\. ([0-9, ]+)", head):
        named |= {(book, int(x)) for x in chs.replace(" ", "").split(",") if x}
    flat = " ".join(s.split("\n")[1:])
    cited_ch = {(b, int(c)) for b, c, _ in cite.findall(flat)}
    # a quote's citation gives its page and no chapter: the chapter is the one a row of this file names for the page
    for key, page in re.findall(r"\((\w+), p\. ([0-9]+)\)", flat):
        book = "BDA3" if key.startswith("gelman") else "Rethinking"
        cited_ch.add((book, page_chapter[(book, int(page))]))
    if named != cited_ch:
        problems.append(f"{head}: names {sorted(named)} and cites {sorted(cited_ch)}")
outside = [ln for ln in md.split("\n") if not ln.startswith("|") and re.search(r"`?[\w/.-]+\.(R|py|md):[0-9]+", ln)]
if outside:
    problems.append(f"{len(outside)} lines outside the table cite a file and line")
counts = {
    "rows": len(rows), "pattern": len([k for k in ids if k in pattern]), "own": len([k for k in ids if k not in pattern]),
    "tally": ", ".join(f"{k} {v}" for k, v in sorted(tally.items())),
    "diff": len(diff_rows), "own_diff": ", ".join(own_diff),
    "cites": len(cite.findall(" ".join(md[:md.index("## The pages read")].split("\n")))) + len(re.findall(r"\(\w+, p\. [0-9]+\)", md)),
    "quotes": len(re.findall(r"^> \"", md, re.M)), "sections": len(sections),
}
assert set(pattern) <= set(ids), set(pattern) - set(ids)

# who opened which page, said page by page: round 3 found one string credited to every page a row cites
PHASE2 = {("Rethinking", n) for n in (44, 56, 61, 161, 219, 408)} | {("BDA3", n) for n in (
    63, 80, 84, 89, 90, 91, 92, 99, 115, 146, 172, 201, 202, 233, 261, 270, 311, 312, 313, 412, 450)}
LATER = {("Rethinking", 365): "read by me after round 1b's reader named it, and opened by round 2's and round 3's",
         ("Rethinking", 546): "read by me while round 2 ran, and opened by round 3's reader"}
listed = {(b, int(n)) for b, ns in re.findall(r"^- (Rethinking|BDA3): ([0-9, ]+)$", md, re.M) for n in ns.split(",")}
assert listed == PHASE2 | set(LATER), listed ^ (PHASE2 | set(LATER))


def prov(pages):
    """What the reading of these pages rests on, each page by who opened it."""
    early = sorted(x for x in pages if x in PHASE2)
    out = []
    if early:
        out.append(", ".join(f"{b} p. {n}" for b, n in early) + ": read on the page in Phase 2 and opened again by round 1b's reader")
    out += [f"{b} p. {n}: {LATER[(b, n)]}" for b, n in sorted(pages) if (b, n) in LATER]
    return "; ".join(out)


P2 = "read on its page in Phase 2 and opened again by round 1b's reader"
# the quotes of this file and of the pattern file, for the sentence that says none is quoted twice
quote_rx = re.compile(r'"([^"]+)"\s*\((?:mcelreath2020StatisticalRethinking|gelman_etal2013Bayesiandata), pp?\. [0-9]+')
mine = set(quote_rx.findall(" ".join(md.split("\n"))))
theirs = set(quote_rx.findall(" ".join(open("research/bayesian_alignment.md", encoding="utf-8").read().split("\n"))))
assert mine and theirs and not (mine & theirs), mine & theirs
# which rows round 1's reader read as they now stand: the table at the commit it read, against the table now
ROUND1 = "8265083"
at_round1 = subprocess.run(["git", "show", f"{ROUND1}:{RM}"], capture_output=True, text=True, check=True).stdout
then = {ln.split("`")[1]: ln.strip("|").split("|")[2].strip() for ln in at_round1.split("\n") if ln.startswith("| `")}
now = {c[0].strip("`"): c[2] for c in cells}
changed_rows = {k for k in now if then.get(k) != now[k]}
ANCHOR = "its anchor lines, each one line of its file once (the check)"
ROW_SAME = ANCHOR + f"; read against the function around the line by round 1's reader at `{ROUND1}`, and its text unchanged since"
ROW_CHANGED = ANCHOR + "; its text changed after round 1's reader read it"
# (key, what it rests on)
E = [
 # ---- the removal file's header and In brief
 ("# Removal against the two books", "the title"),
 ("**Verified:** 2026-11-27", "the date of the last read; #12, #18, #38, #95, #96, #97 each opened; cred's function was run for Phase 2 (`findings.md`); the check passes on this file and holds each quote, page, row and number named"),
 ("The two books are McElreath", "the two PDFs the check opens"),
 ("Pages are the printed ones, and each quote carries its citekey", f"the {counts['quotes']} quotes, each in the check's form and passed by it"),
 ("A principle the pattern file quotes is cited here by its page", f"counted here: none of this file's {len(mine)} quotations is among the pattern file's {len(theirs)}"),
 ("A measured number is from removal's rows", "round 1b's reader: each number the cell of the design and quantity its sentence names; 0.447 is said to be #12's prototype"),
 ("## In brief", "a heading"),
 ("**What was read.**", "`removal_core()`: one parameter is fitted, and `n_hat` is computed from it and each site's catch"),
 ("It copies the pattern occupancy set, with three differences in kind", "the rows `likelihood_conditional`, `abundance_from_p`, `abundance_interval`"),
 ("Thirty-five choices were each tied", f"counted here: {counts['rows']} rows, {counts['pattern']} named in the entry's `pattern` and {counts['own']} not"),
 ("**What stands.** The abundance is the kind of estimand", "BDA3 pp. 201 and 202; the row `abundance_from_p`"),
 ("carries the uncertainty in p by the delta method", "BDA3 p. 99; `var_n`'s second term in `removal_core()`; BDA3 pp. 84 and 91 for the log (reworded while this list was first made: the standard error has two parts)"),
 ("The search has one parameter and at most one maximum", "one call of `stats::optimize()`; at most one maximum held on round 3's 3,000 random surveys; round 2's 3,600 surveys: two checks fail on every fit whose catch did not fall, with no interval (reworded while this list was first made: at most one)"),
 ("The two hard designs each say what the estimate means", "the rows `two_pass_case` and `falling_p_case`; `recovery_designs_removal()` has two designs of kind hard"),
 ("**Where it differs.** As the pattern does", f"counted here: {counts['diff']} rows differ or differ by design; the four named are `likelihood_no_prior`, `interval_level`, `gof_simulate_plugin`, `gof_statistic`"),
 ("Three differences are this model's own.", f"counted here, the differing rows not in `pattern`: {counts['own_diff']}; and `missing_visit`, which has a pattern's name and differs where the pattern's row is aligned"),
 ("A parameter for every site is conditioned away", "the row `likelihood_conditional`; BDA3 p. 63 (average over), Rethinking p. 408 and BDA3 p. 115 (a distribution for the units)"),
 ("One capture probability is shared by every site, which is complete pooling", "the row `shared_p`; Rethinking p. 408"),
 ("And a missing catch is refused", "`removal_data()`: `anyNA(y)`; the pattern's `missing_visit` row"),
 ("**What should change.** Two rows", "the table's two `should change` rows, which the check counts"),
 ("The `optimiser` check passes on every removal fit, because", "`code = 0L` in `removal_core()`; `pk_diag_convergence()`; #95"),
 ("And at two passes the goodness-of-fit row of a fit whose", "my run of eight cases and round 4's reader's: the two-pass reason at `nsim` above 0 whatever the catch did, `not run (nsim = 0)` with the check off; 50 sites of 4 and 6 give 200 and 300 against 250 and 250 expected; #98 (scoped at round 4)"),
 ("**What this is not.**", "the ten settings the entry hands to the pattern's rows, each made in a file every model's sources list (round 1's reader); the pattern's `bar_count`"),
 ("Neither book has a removal model.", "word families over the whole text of both books, by Phase 2, round 1b (about 25 families) and round 2 (with a positive control)"),
 ("## The questions, one at a time", "a heading"),
 ("Each part gives the principle first", f"the {counts['sections']} parts, each with both paragraphs"),
 ("What the code does, and the line that does it, is in the table", "counted here: no line outside the table cites a file and line"),
 # ---- a parameter for every site
 ("### What becomes of a parameter for every site?", "counted here: the heading names the chapters its section cites"),
 ("BDA3 lists, among the cases where its large-sample results fail", "BDA3 p. 89, under 4.3, Counterexamples to the theorems; " + P2),
 ("\"sometimes a parameter is assigned for each sampling unit", "the check: on BDA3 p. 89"),
 ("Such parameters cannot in general be estimated consistently", "BDA3 p. 89, the sentence after the quote; " + P2),
 ("The book's way with a parameter that the model needs", "BDA3 p. 63, nuisance parameters; " + P2),
 ("And it separates a parameter from a quantity of the units in hand", "BDA3 p. 201, finite-population and superpopulation inference; " + P2),
 ("\"It is usually convenient to divide our analysis", "the check: on BDA3 p. 201"),
 ("The first step is inference for the parameters", "BDA3 p. 201, the same sentence"),
 ("Where most of what could be observed was, the second is the more robust", "BDA3 p. 202, its first lines; " + P2),
 ("*Where it stands.* The fish at a site are a parameter for every site.", "a statement of the model, as the simulator draws it (`pk_sim_removal()`: a number of fish for each site); not a thing a run can test"),
 ("peek removes them by conditioning", "`removal_nll()`: the catches enter through their sum and their sum weighted by pass, with no term for the fish a site held; round 3's reader tested the unit it was merged in"),
 ("Fitted beside p they gave a p of 0.447", "#12's archive, `findings.md`, the row 30 x 3, N 40, p 0.4 (round 1b's reader found it at its line 141)"),
 ("That **differs by design** from the book's averaging", "the row `likelihood_conditional`"),
 ("It is not far from it: with the fish at each site given a Poisson", "Rethinking p. 365, the box on the multinomial-Poisson transformation, read by me after round 1b named the page and opened by round 2's reader; the test in `tests/testthat/test-pk_fit_removal.R` that holds p and its standard error to `multinomPois()`'s"),
 ("What follows is **aligned**", "the two rows named"),
 ("An abundance is the catch plus the fish missed", "`removal_core()`: `n_hat`, `var_n`"),
 # ---- pooling
 ("### Is one p for every site a choice about pooling?", "counted here: the heading names the chapters its section cites"),
 ("Estimating one value for every cluster is one end of a range", "Rethinking p. 408, the three perspectives; " + P2),
 ("\"the same as estimating a common intercept for all ponds\"", "the check: on Rethinking p. 408"),
 ("That is complete pooling, and the same page says it assumes", "Rethinking p. 408: equivalent to assuming that the variation among ponds is zero"),
 ("The other end, no pooling, learns nothing", "Rethinking p. 408, the sentence the pattern file quotes at its line 332; BDA3 p. 115 (reworded at round 1)"),
 ("BDA3 sets the problem of a binomial count whose size is unknown", "BDA3 p. 80, exercise 6 (reworded at round 1: what is hard is the prior)"),
 ("\"partly because of the discreteness of N\"", "the check: on BDA3 p. 80"),
 ("The approach it then describes gives N a Poisson distribution", "BDA3 p. 80: Raftery (1988) (cut back at round 1)"),
 ("A second exercise asks for the number of fish in a pond", "BDA3 p. 233, exercise 11; " + P2),
 ("The model sits at both ends at once", "the row `shared_p`"),
 ("Capture probability is pooled completely", "`removal_design()`; round 3's reader: a site of 5, 9 and 14 among 29 that fall is fitted, with an interval"),
 ("Abundance is not pooled", "`n_hat <- total / caught`, site by site"),
 ("The cost of the first is measured only through the goodness-of-fit check", "`research/recovery_gof.csv`, removal, `p_differs`: 0.18; `recovery_designs_removal()` has no design with p by site; #96"),
 # ---- the interval
 ("### Is abundance's interval a fair summary?", "counted here: the heading names the chapters its section cites"),
 ("A normal curve at the peak is better on a scale", "the two sentences after it, with their pages"),
 ("BDA3's own example takes it on the log of a standard deviation", "BDA3 pp. 84 and 91; " + P2),
 ("Where the true value is at the edge of its range", "BDA3 p. 90, convergence to the edge of parameter space (reworded while this list was first made: the page is of the true value)"),
 ("An estimand computed from fitted values can be given a normal approximation", "BDA3 p. 99, exercise 3; " + P2),
 ("And a confidence region is one that holds the truth at least", "BDA3 p. 92, confidence coverage; " + P2),
 ("*Where it stands.* **Aligned** (`abundance_interval`", "the two rows named"),
 ("The fish missed must be positive, so their log is taken as normal", "`removal_core()`: `spread`, `lower`, `upper`; lower is the floor of the catch plus a positive number"),
 ("It is then widened to whole fish", "`floor()` and `ceiling()` on the ends"),
 ("Its coverage on the three standard designs is 0.966, 1.000 and 0.973", "`research/recovery.csv`, removal, N: 0.96565, 0.9999, 0.9729; the pattern's row `bar_coverage`"),
 ("At four passes and a p of 0.7 nearly every fish is caught", "`four_pass`: coverage 0.9999; the chance a fish is missed there is 0.3 to the fourth, 0.0081 (reworded while this list was first made, and cut at round 3: never narrower than a fish is false at many passes, #99)"),
 ("A site with no catch is at the edge", "`no_interval(abundance, !is.finite(spread))`; round 2's reader ran sites with no catch"),
 ("The level **differs** only in its default", "the row `interval_level`"),
 # ---- the search
 ("### Is the search believed?", "counted here: the heading names the chapters its section cites"),
 ("*The principle.* Compute with logarithms", "BDA3 p. 261; " + P2),
 ("Any numerical method may find a mode", "BDA3 pp. 312 and 311 (cut back at round 1: the page's bounds are for starting points)"),
 ("A mode at the edge is a poor summary", "BDA3 pp. 313 and 412; " + P2),
 ("*Where it stands.* **Aligned** (`log_scale`", "the five rows named"),
 ("The likelihood has one parameter and at most one maximum, so one search", "one call of `stats::optimize()`; round 3's reader: at most one maximum on 3,000 random surveys with a catch"),
 ("Where the catch summed over the sites did not fall, that maximum is at a p of 0", "round 3's reader: 232 of 232 such surveys fall all the way to the lower edge on a grid, and by algebra at two passes; BDA3 p. 412 (reworded while this list was first made: the book's case, not exactly it)"),
 ("The search runs toward the lower edge of its interval", "round 2's reader: 3,600 surveys whose pooled catch did not fall, `catch_declines` and `boundary` failing on each, no standard error or interval for p or any abundance; ten sites of 5, 5 and 5 stop at a logit of -16.3"),
 ("On the design with two passes and a p of 0.2 that is 0.130 of fits", "`research/recovery_flags.csv`, removal, `two_pass_low_p`: `catch_declines`, `boundary: p` and `hessian` each 0.1295 (cut back at round 2 to the cells)"),
 ("That check does not fail on every such fit", "run by me and by both later readers: `pk_fit_removal()` on 50 sites of 20, 25, 30 fails `boundary` and `catch_declines` only"),
 ("One row **should change** (`optimiser_code_fixed`, #95).", "the row"),
 ("peek's rule is that a check not run is a row that says so", "`CLAUDE.md`, the pattern every model follows: a check not run is a row that says so; `pk_diag_convergence()`'s rows for `convergence$none`"),
 ("The `optimiser` check reads a code the fit writes as 0", "`code = 0L`; `pk_diag_convergence()`; `recovery_flags.csv`: `optimiser` at 0 on each of the five designs; the run of 50 sites above"),
 # ---- the check
 ("### Can the check see what breaks the model?", "counted here: the heading names the chapters its section cites"),
 ("*The principle.* A test statistic is chosen for an aspect of the data", "BDA3 p. 146, as the pattern and multi-scale files cite it (round 1b: the plain statement is on p. 145; accepted)"),
 ("The same page says a classical p-value substitutes", "BDA3 p. 146, its first paragraph; " + P2),
 ("*Where it stands.* The statistic **differs**", "`removal_chisq()`: `colSums(y)` against the total shared by `pi`"),
 ("the fit reproduces the mean pass on which fish were caught", "round 3's reader: among 1,222 random surveys of 2 to 6 passes with a maximum inside, the fitted mean pass is the observed one to 5e-08 (scoped at round 3 to a maximum inside)"),
 ("Not running the check at two passes is **aligned**", "the row `gof_not_run`"),
 ("The\nreason its row gives".replace("\n", " "), "my run of eight cases and round 4's reader's; #98 (scoped at round 4 to a fit whose check is asked for)"),
 ("With three passes one comparison is left.", "round 3's reader: three pooled catches, one total, one parameter"),
 ("It holds its level, rejecting 0.045", "`research/recovery_gof.csv`, removal: 0.045, 0.115, 0.18"),
 ("Summed over sites, the statistic cannot tell sites apart", "`colSums(y)`; #96"),
 ("The simulation is from the fitted values", "`gof_simulate.pk_removal()`: `round(fit$fitted$N)`"),
 # ---- the data
 ("### What may the data hold?", "counted here: the heading names the chapters its section cites"),
 ("*The principle.* Data that are missing for reasons that depend only on what was observed", "BDA3 p. 450, missing at random and ignorability; " + P2),
 ("Simulating data as observed depends on how they were collected", "BDA3 p. 202, posterior predictive distributions; " + P2),
 ("*Where it stands.* **Differs** (`missing_visit`).", "the row"),
 ("Every site needs a catch for every pass", "`removal_data()`; the pattern's `missing_visit` row"),
 ("So a site that got fewer passes than the others cannot be fitted", "`removal_data()` refuses any `NA`"),
 ("And no design or scenario stops its passes", "`recovery_designs_removal()`; `stop = FALSE` in `recovery_gof_removal()`; #12's body, the paragraph from #18's read; #97, #38"),
 # ---- the rule
 ("### Does the rule name where the model works?", "counted here: the heading names the chapters its section cites"),
 ("*The principle.* Whether a design can work is found by simulating it", "Rethinking p. 61, which the pattern file quotes at its lines 240 and 254; BDA3 p. 270; " + P2),
 ("Selecting on a result distorts what the selected show", "Rethinking p. 161; " + P2),
 ("*Where it stands.* **Aligned** (`standard_rule`", "the four rows named"),
 ("The rule was written before any result of this code", "#12's archive, read by round 3's reader (the rule in its Phase 1, the prototype in its Phase 3; git cannot show it, the rule and its first run being one commit): this rests on the archive and cannot be run; `research/recovery.csv`: `meets_bar` TRUE on the six standard rows"),
 ("Every fit counts: on the two-pass design", "`research/recovery.csv`, `two_pass_low_p`, N: bias 94729404 over all fits, `bias_rest` 4.47393, truth 10"),
 ("Where p falls by pass no check the recovery fits run flags anything", "`recovery_flags.csv`, `falling_p`: every share 0; `recovery.csv`: mean 0.68042, coverage 0.58578"),
 # ---- the table's lead-in
 ("## The choices", "a heading"),
 ("One row per choice, with the line of code that makes it", "the check holds each row's line; counted here: no line outside the table cites one"),
 ("A row whose name is one of the pattern file's", "the entry's `pattern`, held both ways by the check"),
 ("A verdict of aligned, differs by design or differs cites a page", "the check; each of the four `differs by design` rows names an owner's decision with its date and issue"),
 # ---- what should change, limits, pages
 ("## What should change", "a heading"),
 ("Two rows.", "the table's two `should change` rows"),
 ("Each is an issue, so it is planned and reviewed on its own.", "#95 and #98, open"),
 ("`optimiser_code_fixed`: the `optimiser` row passes on every removal fit", "the row; the check holds this item to #95"),
 ("Whether it is reported as not run, reads what the search can show", "#95's three options, read"),
 ("`gof_reason_two_passes`: at two passes the goodness-of-fit row", "the row; the check holds this item to #98 (scoped at round 4)"),
 ("Test the catch before the passes (#98).", "#98's proposed solution; `gof_skip.pk_removal()` tests the passes first"),
 ("## Limits of this read", "a heading"),
 ("It reads the choices this model makes in its own code.", "round 1's reader: no row of this file is anchored in a file every model shares"),
 ("A choice made in a file every model shares is read once", "the entry's ten `pattern:` owners; the pattern's two new rows"),
 ("It refits no design.", "the diff: no file under `R/`, `tests/` or the logged-run script (rewritten at round 3: the file reports fits made for it)"),
 ("Two fits were made for it", "the two lines that follow"),
 ("`pk_fit_removal(matrix(c(20, 25, 30), 50, 3, byrow = TRUE), nsim = 0)`, whose", "both lines run by me as written: `hessian` passes on the first, and the second's `gof` note is the two-pass reason with 250 and 250 expected; round 3's reader ran both surveys"),
 ("The prototype with a parameter for every site is #12's", "0.447 is in the entry's `numbers_other`; every other number to three decimals is a cell of the CSVs (round 1b), and the catches of 200, 300, 250 and 250 are the second fit's (reworded at round 3's fix: the file has those fits' numbers too)"),
 ("A page cited without a quote is checked to exist", "the check's body, its section on pages, and the runner's cases of a page the PDF lacks, a page in another chapter and a page cited and not listed, each seen red in the runs of rounds 1, 2 and 4"),
 ("Each page listed was read for this file", "counted here: the pages listed are the 27 read in Phase 2 and the two read after (Rethinking pp. 365, 546), each by whom is in this script's two sets (reworded at round 4: one page is cited by no row)"),
 ("Statements about the code hold at this file's commit.", "the check fails when a cited line moves"),
 ("The papers the help page cites for the model were not read", "Chao (1987), Carle and Strub, the catch floor's paper: each said here as the code's comment, the tests or `research/recovery.md` say it"),
 ("No page of either book matches `removal`", "Phase 2's search; re-run by round 1b's reader with white space removed and by round 2's with a positive control (cut back at round 2 to the removal model alone)"),
 ("## The pages read", "a heading"),
 ("Every page cited above, as the check enumerates them.", "the check holds the two lists to the pages cited, both ways"),
 # ---- the pattern file, the README, CLAUDE.md
 ("goodness-of-fit rows as read again on 2026-11-18 after #21; two rows were added", "the diff of the pattern file: two rows added on this branch"),
 ("#52) · **Issues:** #18", "the same header line, its unchanged part"),
 ("Fifty-five choices in that pattern", "the check: 55 rows for 55"),
 ("Removal:", "the list item under The models"),
 ("`research/bayesian_alignment_removal.md` (#52).", "the file is there, and is the entry's `file`"),
 ("| `bar_count` |", "`R/recovery.R` lines 34, 56, 57 and 170 (mean error) with 56 (over the mean truth); `R/recovery-richness.R`: scale count; BDA3 p. 270 is the page the pattern quotes for the check; #3's gate as the code's comment and #12's decision 4 say (round 1's and 1b's readers: holds)"),
 ("| `interval_follows_parameter` |", "`fit_checked()`: `derived`; overlap and richness fits have `designs = list()` (scoped at round 1; round 2's reader: true of all five models' fits); BDA3 p. 412"),
 ("| [`bayesian_alignment.md`]", "the check: 55 rows"),
 ("| [`bayesian_alignment_removal.md`]", f"counted here: {counts['rows']} rows, {counts['pattern']} and {counts['own']}; two `should change`; #96 and #97"),
 ("covers occupancy, multi-scale occupancy", "`models` in the check: three names"),
]
ROW_NOTE = {
 "catch_did_not_fall": ": rewritten at rounds 1 and 2; as it stands, round 3's reader held its sentences on `hessian` and the 50 sites, and round 4's found `catch_declines` and `boundary` failing with no interval on 963 of 963 surveys whose catch did not fall; the flags' cells",
 "optimiser_code_fixed": ": the share said of the right fits at round 2; round 3's reader: the row holds; `recovery_flags.csv`: `optimiser` 0 on each design, `catch_declines` 0.1295 on the two-pass",
 "passes_needed": ": Rethinking p. 546 added at round 2, read by me; round 3's reader: the page says it, and the same is fair",
 "abundance_no_catch": ": reworded at round 1 (BDA3 p. 90 is of the true value); round 2's reader: true of the code, with sites of no catch run",
 "one_start": ": BDA3 p. 312's bounds cut at round 1; round 2's reader held the page sentences as reworded; round 3's: at most one maximum on 3,000 random surveys with a catch",
 "sample_checks": ": the note's count said as the code counts it at round 1, reproduced on two sites of four passes; round 2's reader: true of the code",
 "gof_statistic": ": scoped at round 3 to a likelihood with a maximum inside 0 and 1; round 4's reader: with a maximum inside, the fitted mean pass is the observed one to 5.4e-08 on 2,037 surveys",
 "gof_not_run": ": anchored on the test of the catch and scoped at round 3; round 4's reader: at two passes with a maximum inside the catch is matched to 6e-05 of a fish, and the third reason is reachable",
 "gof_reason_two_passes": ": added at round 3 and scoped at round 4 to a fit whose check is asked for; my run of eight cases on 2026-11-27 (two passes with a catch that fell, rose, tied, with none, and with `nsim = 0`; three passes that rose, fell, and with `nsim = 0`) and round 4's reader's of four surveys at `nsim` 0 and 19",
 "log_scale": "; round 3's reader: finite over the interval searched",
 "abundance_interval": "; round 3's reader: no lower end below its catch in any fit run",
 "standard_rule": "; that the rule was written before any result rests on #12's archive, read by round 3's reader, and cannot be run",
}
out, used = [], set()
for i, f, kind, text in units:
    if kind == "row" and f == RM:
        k = text.split("`")[1]
        pages = {(b, int(p_)) for b, _, p_ in cite.findall(text)}
        nums = re.findall(r"(?<![0-9A-Za-z.#`])[-+]?[0-9]+\.[0-9]{3,}(?![0-9])", re.sub(r"`[^`]*`", "", text))
        if k in changed_rows and k not in ROW_NOTE:
            sys.exit(f"the row {k} changed after round 1 read it and has no note of who tested it as it stands")
        ev = (ROW_CHANGED if k in changed_rows else ROW_SAME) + (f"; {prov(pages)}" if pages else "") + (f"; {', '.join(nums)}: cells of removal's rows of the recovery CSVs, each the design's (round 1b)" if nums else "") + ROW_NOTE.get(k, "")
        used.add("row:" + k)
        out.append((i, f, f"row `{k}` ({verdict[k]})", ev))
        continue
    hit = next(((key, ev) for key, ev in E if key in text), None)
    if hit is None:
        sys.exit(f"no entry for unit {i}: {text[:90]}")
    used.add(hit[0])
    out.append((i, f, text if len(text) <= 150 else text[:147] + "...", hit[1]))
first_made = [key for key, ev in E if "while this list was first made" in ev]
if len(first_made) != 5:
    sys.exit(f"{len(first_made)} entries say they were tightened while the list was first made, not five")
unused = [key for key, _ in E if key not in used]
if unused:
    sys.exit("entries no unit matched: " + " | ".join(unused))
if set(ROW_NOTE) - set(ids):
    sys.exit(f"a row note names no row: {set(ROW_NOTE) - set(ids)}")
if problems:
    sys.exit("a count does not hold: " + " | ".join(problems))
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "head.md"), encoding="utf-8").read().rstrip("\n").replace("{UNITS}", str(len(out))) + "\n\n")
    fh.write("## What was counted from the files\n\n")
    fh.write(f"- {counts['rows']} rows: {counts['pattern']} under names the entry's `pattern` lists, {counts['own']} the model's own; {counts['tally']}.\n")
    fh.write(f"- {counts['diff']} rows differ or differ by design; those not under a pattern's name: {counts['own_diff']}.\n")
    fh.write(f"- {counts['quotes']} quotes and {counts['cites']} page citations as this script reads them (the check's own count is the pin).\n")
    fh.write(f"- {counts['sections']} parts under \"The questions\", each heading naming exactly the chapters its section cites.\n")
    fh.write("- No line outside the table cites a file and line.\n\n")
    fh.write(f"## The {len(out)} units\n\n| unit | file | the sentence, heading or row | what it rests on |\n|---|---|---|---|\n")
    for i, f, text, ev in out:
        fh.write(f"| {i} | `{f.split('/')[-1]}` | {text.replace('|', '/')} | {ev.replace('|', '/')} |\n")
print(len(out), "units, each with what it rests on;", len(E), "entries and", sum(1 for x in out if x[2].startswith('row `')), "rows")
