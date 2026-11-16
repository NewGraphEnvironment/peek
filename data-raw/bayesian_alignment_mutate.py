"""Show data-raw/bayesian_alignment_check.R red: one planted defect a run, on copies.

usage, from the package root:  python3 data-raw/bayesian_alignment_mutate.py

A fixture the check passes is written first (data-raw/bayesian_alignment_fixture.R) and must exit 0 with no FAIL
line. Then each defect must exit 1 and say what is expected of it:

  expect="text"          every FAIL line holds the text: the defect has one cause and the check names it
  expect=("a", "b")      every FAIL line holds one of them AND each of them appears: a defect two guards see, so
                         taking either guard out of the check turns the case red
  at_least="text"        a FAIL line holds the text and others may follow: only for a defect that cannot be planted
                         alone (a heading deleted takes its rows with it)

A run that fails for another reason, or stops with an error, is not a guard seen red.

At the end every `bad(...)` in the check, which is every failure it can report, is held to the cases: a failure no
case produced is listed, and the run fails unless `UNREACHED` gives the reason it cannot be planted.

Where each defect is planted is in its line: `file` in the fixture research file, `script` in the copy of the check
(its settings, never its logic), `code` in the package's code, in a detached worktree of HEAD that is removed at
the end. The repo's own files are not touched. Every run uses a copy of the check with `n_quotes` set to the
fixture's 2. The check script is read as it stands; the code is read from the working tree, except in the `code`
cases, where it is HEAD's.
"""
import datetime
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.getcwd()
SCRIPT = os.path.join("data-raw", "bayesian_alignment_check.R")
FIXTURE = os.path.join("data-raw", "bayesian_alignment_fixture.R")
if not os.path.exists(SCRIPT) or not os.path.exists("DESCRIPTION"):
    sys.exit("run this from the package root")

# failures the check can report that no defect can produce, each with why
UNREACHED = {
    " could not be read": "the pattern that finds a number only matches text R reads as a number",
}

script = open(SCRIPT, encoding="utf-8").read()
head = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
print("bayesian_alignment_mutate " + datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))
print(f"{SCRIPT} md5 {hashlib.md5(script.encode('utf-8')).hexdigest()}; HEAD {head}")

TMP = tempfile.mkdtemp(prefix="bayesian_alignment_mutate.")
MD = os.path.join(TMP, "bayesian_alignment.md")   # named as the real file, so the quote count is held
WT = os.path.join(TMP, "wt")
COPY = "check_copy.R"
results = []
seen = []        # every FAIL line any case produced
clean_names = []


def main():
    base_script, n = re.subn(r"n_quotes <- \d+L", "n_quotes <- 2L", script, count=1)
    assert n == 1
    subprocess.run(["Rscript", "--vanilla", FIXTURE, SCRIPT, MD], check=True)
    clean = open(MD, encoding="utf-8").read()

    def run(name, expect=None, md=None, scr=None, cwd=ROOT, where="file", at_least=None):
        open(MD, "w", encoding="utf-8").write(clean if md is None else md)
        open(os.path.join(TMP if cwd == ROOT else cwd, COPY), "w", encoding="utf-8").write(
            base_script if scr is None else scr)
        path = os.path.join(TMP, COPY) if cwd == ROOT else COPY
        r = subprocess.run(["Rscript", "--vanilla", path], env={**os.environ, "MD": MD}, capture_output=True,
                           text=True, cwd=cwd)
        out = r.stdout.strip().splitlines()
        fails = [ln for ln in out if ln.startswith("FAIL ")]
        seen.extend(fails)
        last = out[-1] if out else "(no output)"
        failed = r.returncode == 1 and len(fails) >= 1 and last.startswith("FAILED")
        if expect is None and at_least is None:
            ok = r.returncode == 0 and not fails and last == "PASS"
            clean_names.append(name)
        elif at_least is not None:
            ok = failed and any(at_least in ln for ln in fails)
        elif isinstance(expect, str):
            ok = failed and all(expect in ln for ln in fails)
        else:
            ok = failed and all(any(w in ln for w in expect) for ln in fails) and all(
                any(w in ln for ln in fails) for w in expect)
        results.append((name, ok))
        planted = "" if name in clean_names else f" [{where}]"
        print(f"{'as expected' if ok else 'NOT AS EXPECTED'} | {name}{planted}: exit {r.returncode}; "
              f"{len(fails)} FAIL; {last}")
        for ln in fails[:2]:
            print("    " + ln[:170].replace(TMP, "<tmp>"))
        if not ok and not fails:
            print("    " + (r.stderr.strip()[-300:] or "(nothing on stderr)"))

    def sub(old, new, text=None):
        text = clean if text is None else text
        assert text.count(old) >= 1, old
        return text.replace(old, new, 1)

    def row_of(k):
        return next(ln for ln in clean.splitlines() if ln.startswith(f"| `{k}`"))

    def above(text):
        return sub("## The choices", text + "\n\n## The choices")

    def setting(old, new):
        return sub(old, new, base_script)

    row = row_of("se_delta")
    aic = row_of("aic")
    quote2 = ("A penalised fit is a mode: \"the posterior mode is often used in statistical practice as a point "
              "estimate ... in the guise of a penalized likelihood estimate\" (gelman_etal2013Bayesiandata, p. 311).")
    assert quote2 in clean
    item = "- `aic`: compare fits or drop\n  it (#99)."
    assert item in clean
    cite = "(Rethinking ch. 11, p. 357)"
    assert cite in clean

    run("the clean fixture")
    # --- quotes
    run("a wrong page", "passage not on the page",
        sub("Rethinking, p. 357)", "Rethinking, p. 358)").replace("- Rethinking: 357", "- Rethinking: 357, 358"))
    run("a made-up word in a quote", "passage not on the page",
        sub("is not constant with time", "is always constant with time"))
    run("a one-word fragment after an ellipsis", "a fragment under 4 words",
        sub("... in the guise of a penalized likelihood estimate", "... estimate"))
    run("a quote that is only an ellipsis", "the passage has no word in it",
        sub("\"the posterior mode is often used in statistical practice as a point estimate ... in the guise of a "
            "penalized likelihood estimate\"", "\"...\""))
    run("a quote outside the checked form", "a quote mark within",
        above("The book calls this \"a sceptical prior\" in Rethinking ch. 11, p. 357 and moves on."))
    run("a wrong page offset", at_least="does not carry its number",
        scr=setting("offset = 16L", "offset = 17L"), where="script")
    run("a quote sharing a checked quote's citation", "a quote mark within",
        sub("> \"You can also put", "> \"a made-up line about priors\" and \"You can also put"))
    run("a citation before its quote", "a quote mark within",
        above("As (mcelreath2020StatisticalRethinking, p. 357) has it, \"the rate is never constant\"."))
    run("a checked quote dropped, the count unchanged", "quotes checked where 2 are expected",
        sub(quote2, "A penalised fit is a mode (BDA3 ch. 13, p. 311)."))
    run("a checked quote added, the count unchanged", "quotes checked where 2 are expected",
        above("\"The quadratic approximation, either with a uniform prior or with a lot of data, is often "
              "equivalent to a maximum likelihood estimate (MLE) and its standard error.\" "
              "(mcelreath2020StatisticalRethinking, p. 44)").replace("- Rethinking: 357", "- Rethinking: 44, 357"))
    run("a quote from a book the check does not hold", ("is not a book this check holds", "names no book and chapter"),
        sub("(gelman_etal2013Bayesiandata, p. 311).", "(wood2017Generalized, p. 311)."))
    run("a quote whose citation opens ( and closes ]", "the citation opens with",
        sub("(gelman_etal2013Bayesiandata, p. 311).", "(gelman_etal2013Bayesiandata, p. 311]."))
    run("a quote cited over four pages", ("are not one page or two running on", "is cited and not listed"),
        sub("(gelman_etal2013Bayesiandata, p. 311).", "(gelman_etal2013Bayesiandata, pp. 311-314)."))
    # --- pages
    run("a page cited and not listed as read", "is cited and not listed", above("See also Rethinking ch. 2, p. 44."))
    run("a page listed as read and cited nowhere", "is listed and cited nowhere",
        sub("- Rethinking: 357", "- Rethinking: 56, 357"))
    run("a page citation that names no book", "names no book and chapter", above("The point is made again on p. 44."))
    run("a page the book does not have", "no page carrying that number",
        above("See also Rethinking ch. 2, p. 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"))
    run("a narrow no-break space after p., and a page the book lacks", "no page carrying that number",
        above("See also Rethinking ch. 2, p. 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"))
    run("a citation wrapped inside a blockquote, and a page the book lacks", "no page carrying that number",
        above("> See also Rethinking ch. 2, p.\n> 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"))
    run("one page after pp.", "not one page after p.", sub(cite, "(Rethinking ch. 11, pp. 357)"))
    run("a range after p.", ("not one page after p.",),
        sub(cite, "(Rethinking ch. 11, p. 357-358)"))
    for label, tail in [("a second page after a comma", ", 999"), ("a second page after a semicolon", "; 999"),
                        ("a second page after and", " and 999"), ("a second page after to", " to 999"),
                        ("a second page after a slash", "/999"), ("ff after a page", "ff."),
                        ("a range with a non-breaking hyphen", "‑951"), ("a range with an em dash", "—951"),
                        ("a range with a minus sign", "−951")]:
        run(label, "more follows a page citation", sub(cite, "(Rethinking ch. 11, p. 357" + tail + ")"))
    run("a page number of eleven digits", ("more follows a page citation", "no page carrying that number",
                                           "is cited and not listed"),
        sub(cite, "(Rethinking ch. 11, p. 35799999999)"))
    run("a page written as a word", "in a form this check does not read", above("See also Rethinking ch. 11, page 943."))
    run("a page with no dot after p", "in a form this check does not read", above("See also Rethinking ch. 11, p 984."))
    run("a page with a capital P", "in a form this check does not read", above("See also Rethinking ch. 11, P. 970."))
    run("a page in the wrong chapter", "is in chapter 11, not chapter 9", sub(cite, "(Rethinking ch. 9, p. 357)"))
    run("a section after the pages read", "a line is neither a list of pages nor free of numbers and headings",
        clean + "\n## Afterword\n")
    run("a sentence with a page and a number after the lists", "a line is neither a list of pages nor free of numbers",
        clean + "\nRethinking ch. 2, p. 999, with a bias of 0.999.\n")
    run("the pages read heading gone", at_least="the heading \"## The pages read\" appears 0 times",
        md=sub("## The pages read\n", ""))
    run("a book's list of pages gone", ("lines for BDA3, not one", "BDA3 p. 311 is cited and not listed"),
        sub("- BDA3: 311\n", ""))
    run("no page of one book cited", ("no page of BDA3 is cited", "is listed and cited nowhere",
                                      "quotes checked where 2 are expected"),
        sub(quote2, "A penalised fit is a mode.").replace("(BDA3 ch. 13, p. 311)", "(Rethinking ch. 11, p. 357)"))
    run("a stray backtick", "has an odd number of backticks", above("A stray ` mark and nothing after it."))
    run("a fenced code block", "a fenced code block", above("```\nx <- 1\n```"))
    # --- numbers
    run("a number that is in no CSV", "is in no recovery CSV", sub("+0.122", "+0.123"))
    run("a number with the wrong sign", "is in no recovery CSV", sub("+0.122", "-0.122"))
    run("a number to five decimals that is in no CSV", "is in no recovery CSV", sub("a bias of 0.066", "a bias of 0.94212"))
    run("a number of two or more that is in no CSV", "is in no recovery CSV", sub("a bias of 0.066", "a bias of 12.345"))
    run("a number directly after a code span", "is in no recovery CSV", sub("a bias of 0.066", "a bias of `x`0.123"))
    run("no number to three decimals anywhere", "no number to three or more decimals was found",
        sub("Numbers the check must read without a sign of their own: a bias of 0.066 in size, in <0.2815 of fits.",
            "No numbers here.").replace("+0.122", "upward"))
    # --- rows
    run("an anchor cited on the wrong line", "but its anchor is at", sub("`R/utils.R:12`", "`R/utils.R:14`"))
    run("a second cell that is not file:line", "its second cell is not `file:line`", sub("`R/utils.R:12`", "`R/utils.R`"))
    run("an anchor that is no line of the code", "0 times, not once",
        scr=setting("\"se = se_eta * est * (1 - est),\"", "\"se = se_eta * est * (1 - est) ,\""), where="script")
    run("an anchor that is a whole line twice", "2 times, not once",
        scr=setting("\"se = se_eta * est * (1 - est),\"", "\"z <- stats::qnorm(1 - (1 - level) / 2)\""), where="script")
    run("an anchor that is only part of a line", "0 times, not once",
        scr=setting("\"se = se_eta * est * (1 - est),\"", "\"se = se_eta * est\""), where="script")
    run("a missing row", "no row for se_delta", sub(row + "\n", ""))
    run("a duplicate row", "has more than one row", sub(row + "\n", row + "\n" + row + "\n"))
    run("a stale id", "is not a choice this check holds",
        sub(row + "\n", row + "\n| `old_choice` | `R/utils.R:1` | What it did. | no bearing |\n"))
    run("a verdict only in a row's prose", "last cell is not one verdict",
        sub(row, row.replace("What it does. | no bearing |", "Aligned, as the book has it. | see text |")))
    run("a verdict word the check does not hold", "last cell is not one verdict",
        sub(row, row.replace("| no bearing |", "| defensible |")))
    run("a | inside a cell", "cells, not 4", sub(row, row.replace("What it does.", "Refuses (1 | g) by name.")))
    run("a verdict about the books with no page", "cites no page", sub(row, row.replace("| no bearing |", "| aligned |")))
    run("a verdict about the books whose only page is in a code span", "cites no page",
        sub(row, row.replace("What it does. | no bearing |", "See `Rethinking ch. 11, p. 357`. | aligned |")))
    run("the choices heading gone", at_least="the heading \"## The choices\" appears 0 times",
        md=sub("## The choices\n", ""))
    # --- what the code does not do, and what every line does
    run("a count of mentions that is not the code's", "lines of code under R/ match /aic/",
        scr=setting("aic = c(\"aic\", 4)", "aic = c(\"aic\", 3)"), where="script")
    run("a tripwire for an id that is no choice", "`mentions` names",
        scr=setting("  aic = c(\"aic\", 4),", "  aic = c(\"aic\", 4),\n  old_choice = c(\"zzzz\", 0),"), where="script")
    run("one of several lines that differs", "without nsim = 1",
        scr=setting("\"pk_fit_occupancy(\", \"nsim = 0\")", "\"pk_fit_occupancy(\", \"nsim = 1\")"), where="script")
    run("no line holding what every line should", "no line of R/recovery-occupancy.R holds",
        scr=setting("\"pk_fit_occupancy(\", \"nsim = 0\")", "\"pk_fit_nothing(\", \"nsim = 0\")"), where="script")
    # --- the denominator
    run("a setting the package has that no row owns", "no row owns it",
        scr=setting("  \"pk_diag_boundary(distance)\" = \"boundary_limit\",\n", ""), where="script")
    run("a setting owned by a choice with no row", "which has no row",
        scr=setting("\"pk_diag_boundary(distance)\" = \"boundary_limit\"", "\"pk_diag_boundary(distance)\" = \"old_choice\""),
        where="script")
    run("a setting whose row holds another value", "does not hold it", sub("Bias within 0.02", "Bias within 0.03"))
    run("a zero default whose row holds only 1,000", "does not hold it",
        sub("Missing 0 and turnover 0 by default.", "Missing and turnover are off by default, over 1,000 surveys."))
    run("a check name its row does not hold", "does not hold it", sub("`hessian` above a limit.", "The Hessian, above a limit."))
    run("an owner for a setting the package does not have", "which the code no longer has",
        scr=setting("  \"recovery_bar[bias]\" = \"bar\",", "  \"recovery_bar[bias]\" = \"bar\", \"recovery_bar[width]\" = \"bar\","),
        where="script")
    run("a model with no small fit to ask", "has no entry in `tiny_fit`",
        scr=setting("  occupancy = function(ns) {\n    set.seed(1)", "  occupancy_old = function(ns) {\n    set.seed(1)"),
        where="script")
    run("a small fit that fails", "the small fit of occupancy failed",
        scr=setting("    set.seed(1)\n", "    stop(\"planted\")\n"), where="script")
    # --- what should change
    run("a should change that names no issue", "names no issue", sub(aic, aic.replace(" Issue #99.", "")))
    run("a should change that cites another issue only in passing", "names no issue",
        sub(aic, aic.replace(" Issue #99.", " Kept since #3.")))
    run("a should change whose item under What should change names another issue", "does not name its issue",
        sub(item, "- `aic`: compare fits or drop\n  it (#98)."))
    run("a should change not listed", "no mention of aic", sub(item, "- nothing."))
    run("listed under What should change with another verdict", "whose verdict is not should change",
        sub(item, item + "\n- `bar`: loosen it."))
    run("eleven starting rows", "11 rows, not 12", sub("| 12 | a row | what the code does |\n", ""))

    # --- defects in the package's code, in a worktree of HEAD
    subprocess.run(["git", "worktree", "add", "--detach", "-q", WT, "HEAD"], check=True)

    def code(name, expect=None, path=None, old=None, new=None, at_least=None):
        """Plant one change in the worktree's copy of `path`, run the check there, and put the file back."""
        full = os.path.join(WT, path)
        text = open(full, encoding="utf-8").read()
        assert old is None or text.count(old) == 1, (path, old)
        open(full, "w", encoding="utf-8").write(text + new if old is None else text.replace(old, new))
        try:
            run(name, expect, cwd=WT, where="code", at_least=at_least)
        finally:
            open(full, "w", encoding="utf-8").write(text)

    run("the clean fixture, in the worktree", cwd=WT)
    code("a value changed, the old line kept in a comment", "0 times, not once", "R/pk_diag_convergence.R",
         "  limit_hessian <- 1e-6\n", "  limit_hessian <- 1e-8 # was limit_hessian <- 1e-6\n")
    code("a value changed to one the old text is part of", "0 times, not once", "R/pk_fit_occupancy.R",
         "  margin <- 1e-3\n", "  margin <- 1e-30\n")
    code("a function that compares two fits by aic", "lines of code under R/ match /aic/", "R/utils.R",
         None, "\npk_compare <- function(a, b) a$aic - b$aic\n")
    code("a function that gives the state back", "lines of code under R/ match /ranef", "R/utils.R",
         None, "\nsite_state <- function(fit) unmarked::ranef(fit)\n")
    code("a function that fits with a penalty", "lines of code under R/ match /penal", "R/utils.R",
         None, "\nfit_pen <- function(f, u) unmarked::occuPEN(f, u)\n")
    code("a line that uses c-hat", "lines of code under R/ match /c.?hat/", "R/utils.R",
         None, "\ninflate <- function(se, c_hat) se * sqrt(c_hat)\n")
    code("an exported function gains a default that is a variable", "no row owns it", "R/pk_diag_sample.R",
         "pk_diag_sample <- function(fit) {", "pk_diag_sample <- function(fit, floor = floor_default) {")
    # a new row in the middle of the table also moves the line of the row after it, which its anchor sees
    code("a fit comes back with a check whose name is built", ("no row owns it", "but its anchor is at"),
         "R/pk_diag_convergence.R",
         "    diagnostics_row(\"hessian\", eig, limit_hessian, !is.na(eig) && eig > limit_hessian),\n",
         "    diagnostics_row(\"hessian\", eig, limit_hessian, !is.na(eig) && eig > limit_hessian),\n"
         "    diagnostics_row(paste0(\"sepa\", \"ration\"), 0, 0, TRUE),\n")
    code("code that will not load", at_least="the package could not be loaded", path="R/utils.R",
         old=None, new="\nbroken <- function( {\n")

    # --- every failure the check can report, held to the cases
    sites = []
    for m in re.finditer(r"(?<![A-Za-z_.])bad\(", script):
        depth, i, lits, in_str, start = 1, m.end(), [], False, None
        while depth and i < len(script):
            ch = script[i]
            if in_str:
                if ch == "\\":
                    i += 1
                elif ch == "\"":
                    lits.append(script[start:i].replace("\\\"", "\""))
                    in_str = False
            elif ch == "\"":
                in_str, start = True, i + 1
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            i += 1
        lits = [x for x in lits if x.strip()]
        if lits:
            sites.append(max(lits, key=len))
    unseen = sorted({s for s in sites if not any(s.strip() in ln for ln in seen)})
    planted = len(results) - len(clean_names)
    print(f"failures the check can report: {len(sites)} `bad()` calls; {len(sites) - len([s for s in sites if s in unseen])}"
          " seen red in a case")
    unexplained = []
    for s in unseen:
        why = next((v for k, v in UNREACHED.items() if k.strip() in s), None)
        print(f"    not seen red: \"{s.strip()}\" " + (f"(cannot be planted: {why})" if why else "(NO REASON GIVEN)"))
        if why is None:
            unexplained.append(s)
    wrong = [name for name, ok in results if not ok]
    print(f"{planted} defects, {planted - len([w for w in wrong if w not in clean_names])} failed as expected; "
          + ("ALL AS EXPECTED" if not wrong and not unexplained else "NOT AS EXPECTED: " + ", ".join(
              wrong + [f"unexplained failure: {s.strip()}" for s in unexplained])))
    return 0 if not wrong and not unexplained else 1


try:
    status = main()
finally:
    if os.path.isdir(WT):
        subprocess.run(["git", "worktree", "remove", "--force", WT], check=False)
    shutil.rmtree(TMP, ignore_errors=True)
sys.exit(status)
