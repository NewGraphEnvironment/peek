"""Show data-raw/bayesian_alignment_check.R red: one planted defect a run, on copies.

usage, from the package root:  python3 data-raw/bayesian_alignment_mutate.py

A fixture the check passes is written first (data-raw/bayesian_alignment_fixture.R) and must exit 0 with no FAIL
line. Then each defect must exit 1 with a FAIL line holding the text expected of it, and no FAIL line that does
not hold it: a run that fails for another reason, or stops with an error, is not a guard seen red.

Where each defect is planted is in its line: `file` in the fixture research file, `script` in the copy of the
check (its settings, never its logic), `code` in the package's code, in a detached worktree of HEAD that is
removed at the end. The repo's own files are not touched. Every run uses a copy of the check with `n_quotes` set
to the fixture's 2. The code under R/ is read as committed at HEAD; the check script is read as it stands.
"""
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

TMP = tempfile.mkdtemp(prefix="bayesian_alignment_mutate.")
MD = os.path.join(TMP, "bayesian_alignment.md")   # named as the real file, so the quote count is held
COPY = "check_copy.R"

script = open(SCRIPT, encoding="utf-8").read()
base_script, n = re.subn(r"n_quotes <- \d+L", "n_quotes <- 2L", script, count=1)
assert n == 1
subprocess.run(["Rscript", "--vanilla", FIXTURE, SCRIPT, MD], check=True)
clean = open(MD, encoding="utf-8").read()
results = []


def run(name, expect, md=None, scr=None, cwd=ROOT, where="file"):
    """Run the check on a research file and a script copy, from `cwd`; hold the result to `expect`."""
    open(MD, "w", encoding="utf-8").write(clean if md is None else md)
    open(os.path.join(TMP if cwd == ROOT else cwd, COPY), "w", encoding="utf-8").write(base_script if scr is None else scr)
    path = os.path.join(TMP, COPY) if cwd == ROOT else COPY
    r = subprocess.run(["Rscript", "--vanilla", path], env={**os.environ, "MD": MD}, capture_output=True, text=True, cwd=cwd)
    out = r.stdout.strip().splitlines()
    fails = [ln for ln in out if ln.startswith("FAIL ")]
    last = out[-1] if out else "(no output)"
    if expect is None:
        ok = r.returncode == 0 and not fails and last == "PASS"
    else:
        want = (expect,) if isinstance(expect, str) else expect
        ok = (r.returncode == 1 and len(fails) >= 1 and all(any(w in ln for w in want) for ln in fails)
              and last.startswith("FAILED"))
    results.append((name, ok))
    planted = "" if expect is None else f" [{where}]"
    print(f"{'as expected' if ok else 'NOT AS EXPECTED'} | {name}{planted}: exit {r.returncode}; {len(fails)} FAIL; {last}")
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


def above_choices(text):
    return sub("## The choices", text + "\n\n## The choices")


row = row_of("se_delta")
aic = row_of("aic")
QUOTE2 = ("A penalised fit is a mode: \"the posterior mode is often used in statistical practice as a point estimate ... "
          "in the guise of a penalized likelihood estimate\" (gelman_etal2013Bayesiandata, p. 311).")
assert QUOTE2 in clean

run("0 the clean fixture", None)
# --- quotes
run("1 a wrong page", "passage not on the page",
    sub("Rethinking, p. 357)", "Rethinking, p. 358)").replace("- Rethinking: 357", "- Rethinking: 357, 358"))
run("2 a made-up word in a quote", "passage not on the page",
    sub("is not constant with time", "is always constant with time"))
run("3 a one-word fragment after an ellipsis", "a fragment under 4 words",
    sub("... in the guise of a penalized likelihood estimate", "... estimate"))
run("4 a quote outside the checked form", "a quote mark within",
    above_choices("The book calls this \"a sceptical prior\" in Rethinking ch. 11, p. 357 and moves on."))
run("5 a wrong page offset", ("does not carry its number", "no page carrying that number", "is in chapter"),
    scr=sub("offset = 16L", "offset = 17L", base_script), where="script")
run("6 a quote sharing a checked quote's citation", "a quote mark within",
    sub("> \"You can also put", "> \"a made-up line about priors\" and \"You can also put"))
run("7 a citation before its quote", "a quote mark within",
    above_choices("As (mcelreath2020StatisticalRethinking, p. 357) has it, \"the rate is never constant\"."))
run("8 a checked quote dropped, the count unchanged", "quotes checked where 2 are expected",
    sub(QUOTE2, "A penalised fit is a mode (BDA3 ch. 13, p. 311)."))
run("9 a checked quote added, the count unchanged", "quotes checked where 2 are expected",
    above_choices("\"The quadratic approximation, either with a uniform prior or with a lot of data, is often "
                  "equivalent to a maximum likelihood estimate (MLE) and its standard error.\" "
                  "(mcelreath2020StatisticalRethinking, p. 44)").replace("- Rethinking: 357", "- Rethinking: 44, 357"))
# --- pages
run("10 a page cited and not listed as read", "is cited and not listed", above_choices("See also Rethinking ch. 2, p. 44."))
run("11 a page listed as read and cited nowhere", "is listed and cited nowhere",
    sub("- Rethinking: 357", "- Rethinking: 56, 357"))
run("12 a page citation that names no book", "names no book and chapter", above_choices("The point is made again on p. 44."))
run("13 a page the book does not have", "no page carrying that number",
    above_choices("See also Rethinking ch. 2, p. 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"))
run("14 a list of pages after one pp.", ("a list of pages", "not one page after p."),
    sub("(Rethinking ch. 11, p. 357)", "(Rethinking ch. 11, pp. 357, 999)"))
run("15 a page written as a word", "in a form this check does not read", above_choices("See also Rethinking ch. 11, page 943."))
run("16 a page with no dot after p", "in a form this check does not read", above_choices("See also Rethinking ch. 11, p 984."))
run("17 a page with a capital P", "in a form this check does not read", above_choices("See also Rethinking ch. 11, P. 970."))
run("18 a range with an em dash", "a list of pages", sub("(Rethinking ch. 11, p. 357)", "(Rethinking ch. 11, p. 357—951)"))
run("19 a page in the wrong chapter", "is in chapter 11, not chapter 9",
    sub("(Rethinking ch. 11, p. 357)", "(Rethinking ch. 9, p. 357)"))
run("20 a section after the pages read", "is not the last section",
    clean + "\n## Afterword\n\nRethinking ch. 2, p. 999, with a bias of 0.999.\n")
run("21 the pages read moved to the top, its lists empty", ("is not the last section", "no page of", "lines for", "no number to three"),
    sub("# Fixture\n", "# Fixture\n\n## The pages read\n\n- Rethinking:\n- BDA3:\n").replace(
        "\n## The pages read\n\n- Rethinking: 357\n- BDA3: 311\n", "\n"))
# --- numbers
run("22 a number that is in no CSV", "is in no recovery CSV", sub("+0.122", "+0.123"))
run("23 a number with the wrong sign", "is in no recovery CSV", sub("+0.122", "-0.122"))
run("24 a number to five decimals that is in no CSV", "is in no recovery CSV", sub("a bias of 0.066", "a bias of 0.94212"))
run("25 a number of two or more that is in no CSV", "is in no recovery CSV", sub("a bias of 0.066", "a bias of 12.345"))
run("26 a number directly after a code span", "is in no recovery CSV", sub("a bias of 0.066", "a bias of `x`0.123"))
# --- rows
run("27 an anchor cited on the wrong line", "but its anchor is at", sub("`R/utils.R:12`", "`R/utils.R:14`"))
run("28 an anchor that is no line of the code", "0 times, not once",
    scr=sub("\"se = se_eta * est * (1 - est),\"", "\"se = se_eta * est * (1 - est) ,\"", base_script), where="script")
run("29 an anchor that is a whole line twice", "2 times, not once",
    scr=sub("\"se = se_eta * est * (1 - est),\"", "\"z <- stats::qnorm(1 - (1 - level) / 2)\"", base_script), where="script")
run("30 an anchor that is only part of a line", "0 times, not once",
    scr=sub("\"se = se_eta * est * (1 - est),\"", "\"se = se_eta * est\"", base_script), where="script")
run("31 a missing row", "no row for se_delta", sub(row + "\n", ""))
run("32 a duplicate row", "has more than one row", sub(row + "\n", row + "\n" + row + "\n"))
run("33 a stale id", "is not a choice this check holds",
    sub(row + "\n", row + "\n| `old_choice` | `R/utils.R:1` | What it did. | no bearing |\n"))
run("34 a verdict only in a row's prose", "last cell is not one verdict",
    sub(row, row.replace("What it does. | no bearing |", "Aligned, as the book has it. | see text |")))
run("35 a verdict word the check does not hold", "last cell is not one verdict",
    sub(row, row.replace("| no bearing |", "| defensible |")))
run("36 a | inside a cell", "cells, not 4", sub(row, row.replace("What it does.", "Refuses (1 | g) by name.")))
run("37 a verdict about the books with no page", "cites no page", sub(row, row.replace("| no bearing |", "| aligned |")))
# --- what the code does not do, and what every line does
run("38 a count of mentions that is not the code's", "lines of code under R/ match /aic/",
    scr=sub("aic = c(\"aic\", 4)", "aic = c(\"aic\", 3)", base_script), where="script")
run("39 one of several lines that differs", "without nsim = 1",
    scr=sub("\"pk_fit_occupancy(\", \"nsim = 0\")", "\"pk_fit_occupancy(\", \"nsim = 1\")", base_script), where="script")
# --- the denominator
run("40 a setting in the code that no row owns", "no row owns it",
    scr=sub("  \"pk_diag_boundary(distance)\" = \"boundary_limit\",\n", "", base_script), where="script")
run("41 a setting whose row states another value", "does not say so", sub("Bias within 0.02", "Bias within 0.03"))
run("42 a check name its row does not state", "does not say so", sub("`hessian` above a limit.", "The Hessian, above a limit."))
run("43 an owner for a setting the code does not have", "which the code no longer has",
    scr=sub("  \"recovery_bar[bias]\" = \"bar\",", "  \"recovery_bar[bias]\" = \"bar\", \"recovery_bar[width]\" = \"bar\",",
            base_script), where="script")
# --- what should change
run("44 a should change that names no issue", "names no issue", sub(aic, aic.replace(" Issue #99.", "")))
run("45 a should change that cites another issue only in passing", "names no issue",
    sub(aic, aic.replace(" Issue #99.", " Kept since #3.")))
run("46 a should change whose line under What should change names another issue", "does not name its issue",
    sub("- `aic`: compare fits or drop it (#99).", "- `aic`: compare fits or drop it (#98)."))
run("47 a should change not listed", "no mention of aic", sub("- `aic`: compare fits or drop it (#99).", "- nothing."))
run("48 listed under What should change with another verdict", "whose verdict is not should change",
    sub("- `aic`: compare fits or drop it (#99).", "- `aic`: compare fits or drop it (#99).\n- `bar`: loosen it."))
run("49 eleven starting rows", "11 rows, not 12", sub("| 12 | a row | what the code does |\n", ""))

# --- defects in the package's code, in a worktree of HEAD
WT = os.path.join(TMP, "wt")
subprocess.run(["git", "worktree", "add", "--detach", "-q", WT, "HEAD"], check=True)


def code(name, expect, path, old, new):
    """Plant one change in the worktree's copy of `path`, run the check there, and put the file back."""
    full = os.path.join(WT, path)
    text = open(full, encoding="utf-8").read()
    assert old is None or text.count(old) == 1, (path, old)
    open(full, "w", encoding="utf-8").write(text + new if old is None else text.replace(old, new))
    try:
        run(name, expect, cwd=WT, where="code")
    finally:
        open(full, "w", encoding="utf-8").write(text)


try:
    run("50 the clean fixture, in the worktree", None, cwd=WT)
    code("51 a value changed, the old line kept in a comment", "0 times, not once", "R/pk_diag_convergence.R",
         "  limit_hessian <- 1e-6\n", "  limit_hessian <- 1e-8 # was limit_hessian <- 1e-6\n")
    code("52 a value changed to one the old text is part of", "0 times, not once", "R/pk_fit_occupancy.R",
         "  margin <- 1e-3\n", "  margin <- 1e-30\n")
    code("53 a function that compares two fits by aic", "lines of code under R/ match /aic/", "R/utils.R",
         None, "\npk_compare <- function(a, b) a$aic - b$aic\n")
    code("54 a function that gives the state back", "lines of code under R/ match /ranef", "R/utils.R",
         None, "\nsite_state <- function(fit) unmarked::ranef(fit)\n")
    code("55 an exported function gains a default that is not a plain number", "no row owns it", "R/pk_diag_sample.R",
         "pk_diag_sample <- function(fit) {", "pk_diag_sample <- function(fit, floor = -1, cuts = c(0.1, 0.2)) {")
    code("56 the code gains a check the logged run never recorded", "no row owns it", "R/utils.R",
         None, "\nextra_check <- function() diagnostics_row(\"separation\", 0, 0, TRUE)\n")
finally:
    subprocess.run(["git", "worktree", "remove", "--force", WT], check=False)
    shutil.rmtree(TMP, ignore_errors=True)

wrong = [name for name, ok in results if not ok]
clean_runs = [name for name, _ in results if name.startswith(("0 ", "50 "))]
print(f"{len(results) - len(clean_runs)} defects, {len(results) - len(clean_runs) - len([w for w in wrong if w not in clean_runs])}"
      " failed as expected; " + ("ALL AS EXPECTED" if not wrong else "NOT AS EXPECTED: " + ", ".join(wrong)))
sys.exit(0 if not wrong else 1)
