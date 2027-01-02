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

At the end every `bad(...)` call in the check is held to the cases: a call counts as seen red when one FAIL line
of some case holds every piece of text the call writes, and the four reasons a quote can fail, which reach `bad()`
through a variable, are held by name. A call no case produced is listed, and the run fails unless `UNREACHED`
gives the reason it cannot be planted. What this shows is that each failure can be produced. It does not show that
every arm of every condition or pattern is needed (an arm taken out of the check can leave every case red for
another arm's reason), and the `stop()` calls that end a run that cannot start (four in the check: not the
package root, no pdftotext, an argument that is no model, `MD=` without one model named; three in
data-raw/pages_read.R, which the check sources for its reading of a page) are outside it.

Where each defect is planted is in its line: `file` in the fixture research file, `script` in the copy of the check
(its settings, never its logic), `code` in the package's code, in a detached worktree of HEAD that is removed at
the end. The repo's own files are not touched. The check is two files: its settings and the loop over models
(data-raw/bayesian_alignment_check.R, which each case copies), and the body it sources once a model
(data-raw/bayesian_alignment_check-model.R, which no case edits). Every run uses a copy of the first with the
pattern's `n_quotes` set to the fixture's 2 (and its `n_pages` to the count the fixture makes in that case; a run
of another model does not read the pattern's pins), and names one model. Most name the pattern's (`MODEL`) and pass the fixture as `MD=`, which stands in for its file; one of
those passes a path that is not there. The cases of a model beside the pattern name that model and pass its own
research file, as it stands in the tree the case runs in: every such model has a run of its own file and of each
of its two pins, and the first of them has the cases of what the check asks of any model beside the pattern;
the five cases of a file of a model's own run (`csvs_own`) are planted in overlap's entry, the first to name one, and not again in
richness's, which names two. The cases of the walk of constants plant in the package's code (a constant added
to a model's file, a line held by its constant's name changed, an opening line that wraps its values in a
function, three top-level expressions the walk cannot read, and a constant added to a shared file on a run of a
model beside the pattern, which must pass) and in an entry's settings (an anchor of a constant's line taken out,
and each item of `constants` and of `constants_excused` that the walk refuses). A setting is changed inside the entry
of the model it is that model's, between the entry's two marker lines, and must be there once: a string that is
in two models' entries cannot be changed in the wrong one. The copy is of the script as it stands; the body, the
page reader and the package's code are the working tree's, except in the `code` cases, where they are HEAD's.
So run it from a tree as committed.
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
BODY = os.path.join("data-raw", "bayesian_alignment_check-model.R")
MODEL = "occupancy"   # the model the fixture stands in for: the pattern's
FIXTURE = os.path.join("data-raw", "bayesian_alignment_fixture.R")
if not os.path.exists(SCRIPT) or not os.path.exists("DESCRIPTION"):
    sys.exit("run this from the package root")

# failures the check can report that no defect can produce, each with why
UNREACHED = {
    " could not be read": "the pattern that finds a number only matches text R reads as a number",
    "no page's running head gave a chapter": "both books' running heads give a chapter on nearly every page",
}
# the reasons a quote fails are built in a variable and passed to one `bad()` call, so they are held by name
ALSO = ["the page's head or foot does not carry its number", "the passage has no word in it", "a fragment under",
        "passage not on the page"]

script = open(SCRIPT, encoding="utf-8").read()
body = open(BODY, encoding="utf-8").read()
head = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
print("bayesian_alignment_mutate " + datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))
print(f"{SCRIPT} md5 {hashlib.md5(script.encode('utf-8')).hexdigest()}; HEAD {head}")
print(f"{BODY} md5 {hashlib.md5(body.encode('utf-8')).hexdigest()}")
# the check sources its page reader, which no case edits: a copy of the check reads the working tree's, and
# HEAD's in the `code` cases
READER = "data-raw/pages_read.R"
print(f"{READER} md5 {hashlib.md5(open(READER, 'rb').read()).hexdigest()}")
dirty = subprocess.run(["git", "status", "--porcelain", "--untracked-files=all"], capture_output=True, text=True)
print("the working tree is " + ("of unknown state (git status failed)" if dirty.returncode else
                                "NOT as committed: " + " ".join(dirty.stdout.split("\n")).strip()
                                if dirty.stdout.strip() else "as committed"))

TMP = tempfile.mkdtemp(prefix="bayesian_alignment_mutate.")
MD = os.path.join(TMP, "bayesian_alignment.md")   # the fixture: the pattern's file, for the runs that name it
WT = os.path.join(TMP, "wt")
COPY = "check_copy.R"
results = []
seen = []        # every FAIL line any case produced
clean_names = []


def in_entry(text, model, change):
    """`text` with `change` applied to the entry of `model`, the lines between its two markers, and to nothing else."""
    a, b = f"# entry: {model}\n", f"# end entry: {model}\n"
    assert text.count(a) == 1 and text.count(b) == 1, model
    i, j = text.index(a), text.index(b)
    assert i < j, model
    return text[:i] + change(text[i:j]) + text[j:]


def pin(text, name, value):
    """The pattern's entry with one pinned count set: there once, or the run stops."""
    def change(entry):
        out, n = re.subn(rf"{name} <- \d+L", f"{name} <- {value}L", entry)
        assert n == 1, (name, n)
        return out
    return in_entry(text, MODEL, change)


def main():
    base_script = pin(pin(script, "n_quotes", 2), "n_pages", 4)   # the fixture has two quotes and cites four pages
    subprocess.run(["Rscript", "--vanilla", FIXTURE, SCRIPT, MD], check=True)
    clean = open(MD, encoding="utf-8").read()

    def run(name, expect=None, md=None, scr=None, cwd=ROOT, where="file", at_least=None, pages=4, md_at=MD,
            model=MODEL):
        """`pages` is the count of page citations the fixture makes in this case, as its author would have pinned
        it: the pattern's `n_pages` is set to it, and is read only when the pattern is the model run.
        `md_at` is the path passed as `MD=`: the fixture's, unless the case is a file that is not there, or a
        case of a model beside the pattern, which is run on its own file as it stands. `model` is the one model run."""
        open(MD, "w", encoding="utf-8").write(clean if md is None else md)
        copy = pin(base_script if scr is None else scr, "n_pages", pages)
        open(os.path.join(TMP if cwd == ROOT else cwd, COPY), "w", encoding="utf-8").write(copy)
        path = os.path.join(TMP, COPY) if cwd == ROOT else COPY
        r = subprocess.run(["Rscript", "--vanilla", path, model], env={**os.environ, "MD": md_at},
                           capture_output=True, text=True, cwd=cwd)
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

    def setting(old, new, entry=MODEL):
        """The check's text with one setting changed: inside the entry of the model whose setting it is, or, with
        `entry=None`, a setting that is in no entry. The old text must be there once."""
        def change(text):
            assert text.count(old) == 1, (old, text.count(old))
            return text.replace(old, new)

        def absent(text):
            assert old not in text, old
            return text
        if entry is not None:
            return in_entry(base_script, entry, change)
        for m in re.findall(r"^# entry: (\w+)$", base_script, re.M):
            in_entry(base_script, m, absent)
        return change(base_script)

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
        above("The book calls this \"a sceptical prior\" in Rethinking ch. 11, p. 357 and moves on."), pages=5)
    run("a wrong page offset", at_least="does not carry its number",
        scr=setting("offset = 16L", "offset = 17L", entry=None), where="script")
    run("a quote sharing a checked quote's citation", "a quote mark within",
        sub("> \"You can also put", "> \"a made-up line about priors\" and \"You can also put"))
    run("a citation before its quote", "a quote mark within",
        above("As (mcelreath2020StatisticalRethinking, p. 357) has it, \"the rate is never constant\"."), pages=5)
    run("a checked quote dropped, the count unchanged", "quotes checked where 2 are expected",
        sub(quote2, "A penalised fit is a mode (BDA3 ch. 13, p. 311)."))
    run("a checked quote added, the count unchanged", "quotes checked where 2 are expected",
        above("\"The quadratic approximation, either with a uniform prior or with a lot of data, is often "
              "equivalent to a maximum likelihood estimate (MLE) and its standard error.\" "
              "(mcelreath2020StatisticalRethinking, p. 44)").replace("- Rethinking: 357", "- Rethinking: 44, 357"), pages=5)
    run("a quote from a book the check does not hold", ("is not a book this check holds", "names no book and chapter"),
        sub("(gelman_etal2013Bayesiandata, p. 311).", "(wood2017Generalized, p. 311)."))
    run("a quote whose citation opens ( and closes ]", "the citation opens with",
        sub("(gelman_etal2013Bayesiandata, p. 311).", "(gelman_etal2013Bayesiandata, p. 311]."))
    run("a quote cited over four pages", ("are not one page or two running on", "is cited and not listed"),
        sub("(gelman_etal2013Bayesiandata, p. 311).", "(gelman_etal2013Bayesiandata, pp. 311-314)."))
    # --- pages
    run("a page cited and not listed as read", "is cited and not listed", above("See also Rethinking ch. 2, p. 44."), pages=5)
    run("a page listed as read and cited nowhere", "is listed and cited nowhere",
        sub("- Rethinking: 357", "- Rethinking: 56, 357"))
    run("a page citation that names no book", "names no book and chapter", above("The point is made again on p. 44."), pages=5)
    run("a page the book does not have", "no page carrying that number",
        above("See also Rethinking ch. 2, p. 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"), pages=5)
    run("a narrow no-break space after p., and a page the book lacks", "no page carrying that number",
        above("See also Rethinking ch. 2, p. 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"), pages=5)
    run("a citation wrapped inside a blockquote, and a page the book lacks", "no page carrying that number",
        above("> See also Rethinking ch. 2, p.\n> 900.").replace("- Rethinking: 357", "- Rethinking: 357, 900"), pages=5)
    run("one page after pp.", "not one page after p.", sub(cite, "(Rethinking ch. 11, pp. 357)"))
    run("a range after p.", ("not one page after p.",),
        sub(cite, "(Rethinking ch. 11, p. 357-358)"))
    for label, tail in [("a second page after a comma", ", 999"), ("a second page after a semicolon", "; 999"),
                        ("a second page after and", " and 999"), ("a second page after to", " to 999"),
                        ("a second page after or", " or 999"), ("a second page after an ampersand", " & 999"),
                        ("a second page after also", " also 999"), ("a second page after through", " through 999"),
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
    run("a page in a form nothing here recognises, the count raised for it", "page citations read where 5 are expected",
        above("See also Rethinking ch. 2, p.&nbsp;44."), pages=5)
    # the row that loses its citation is `aligned`, so it also cites no page now
    run("a citation taken out, the count unchanged", ("page citations read where 4 are expected", "cites no page"),
        sub(cite, "(Rethinking ch. 11)"))
    run("a range written backwards", "not one page after p.", sub(cite, "(Rethinking ch. 11, pp. 357-356)"))
    run("a range of fifty pages", "not one page after p.", sub(cite, "(Rethinking ch. 11, pp. 357-407)"))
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
        sub(quote2, "A penalised fit is a mode.").replace("(BDA3 ch. 13, p. 311)", "(Rethinking ch. 11, p. 357)"), pages=3)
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
    run("the choices heading gone", at_least="no single section \"## The choices\": it is there 0 times",
        md=sub("## The choices\n", ""))
    # --- what the code does not do, and what every line does
    run("a count of mentions that is not the code's", "lines of this model's code match /aic/",
        scr=setting("aic = c(\"aic\", 4)", "aic = c(\"aic\", 3)"), where="script")
    run("a tripwire for an id that is no choice", "`mentions` names",
        scr=setting("  aic = c(\"aic\", 4),", "  aic = c(\"aic\", 4),\n  old_choice = c(\"zzzz\", 0),"), where="script")
    run("one of several lines that differs", "without nsim = 1",
        scr=setting("\"pk_fit_occupancy(\", \"nsim = 0\")", "\"pk_fit_occupancy(\", \"nsim = 1\")"), where="script")
    run("no line holding what every line should", "no line of R/recovery-occupancy.R holds",
        scr=setting("\"pk_fit_occupancy(\", \"nsim = 0\")", "\"pk_fit_nothing(\", \"nsim = 0\")"), where="script")
    # the check's `models` line, read from the script and not typed here, so that a model added to the check
    # changes no case (peek#52 found the vector typed in two of them)
    models_line = re.search(r"^models <- c\(.*\)$", base_script, re.M).group(0)
    named = re.findall(r"\"(\w+)\"", models_line)
    assert named[0] == MODEL and len(named) >= 2, models_line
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
    # a name no model has: `multiscale` stood here until the package listed it (peek#11), and the case then
    # failed for other reasons than the one it plants (found at peek#67). A model in `models` with no entry of
    # its own is not run, so one failure says so (peek#69); a model the package does not list is a `code` case
    run("a model named that has no entry", "is in `models` and has no entry in `reviews`",
        scr=setting(models_line, models_line[:-1] + ", \"nomodel\")", entry=None), where="script")
    run("a model whose file is not there", "has no file at", md_at=os.path.join(TMP, "no_such_file.md"))
    # the other way (peek#69's review, round 1): an entry that `models` does not name passed, read by no run
    run("an entry that the list of models does not name", "of `reviews` is not in `models`, so no run reads it",
        scr=setting(models_line, f"models <- \"{MODEL}\"", entry=None), where="script")
    run("a model with no small fit to ask", "has no entry in `tiny_fit`",
        scr=setting("    occupancy = function(ns) {\n      set.seed(1)",
                    "    occupancy_old = function(ns) {\n      set.seed(1)"), where="script")
    run("a small fit that fails", "the small fit of occupancy failed",
        scr=setting("      set.seed(1)\n", "      stop(\"planted\")\n"), where="script")
    # --- a model read beside the pattern (peek#69): each is run on its own file as it stands, and the first of
    # them, multi-scale occupancy, with one setting of its entry changed a case. The fixture is not read in these runs: it stands in for the
    # pattern's file only when the pattern is the model run, and here the pattern's rows are read from the
    # pattern's own file in the tree
    def entry_of(model):
        return script[script.index(f"# entry: {model}\n"):script.index(f"# end entry: {model}\n")]

    def file_of(model):
        return os.path.join(ROOT, re.search(r"^  file <- \"([^\"]+)\"$", entry_of(model), re.M).group(1))

    def theirs(name, expect, old, new, where="script", model=None):
        model = second if model is None else model
        run(name, expect, scr=setting(old, new, entry=model), where=where, md_at=file_of(model), model=model)

    def pinned(name, model):
        return int(re.search(rf"{name} <- (\d+)L", entry_of(model)).group(1))
    # each model beside the pattern passes on its own file, and each of its two pins is seen red: these three
    # read what is that model's alone (peek#52). The cases after them plant in the code every such model's run
    # shares, so they are made once, on the first of those models
    for beside in named[1:]:
        run(f"{beside}'s own file", md_at=file_of(beside), model=beside)
        q, p = pinned("n_quotes", beside), pinned("n_pages", beside)
        theirs(f"a pin of {beside}'s quotes that is not its file's", f"quotes checked where {q + 1} are expected",
               f"n_quotes <- {q}L", f"n_quotes <- {q + 1}L", model=beside)
        theirs(f"a pin of {beside}'s page citations that is not its file's",
               f"page citations read where {p + 1} are expected", f"n_pages <- {p}L", f"n_pages <- {p + 1}L",
               model=beside)
    second = named[1]
    assert second == "multiscale", second   # the cases below plant in multi-scale's entry and code by their text
    theirs("a setting of the second model that no row owns", "no row owns it",
           ", \"pk_sim_multiscale(missing)\" = \"sim_truth\"", "")
    theirs("a setting owned by a row the pattern's file does not have", "and the pattern's file has no such row",
           "\"pk_diag_gof(alpha)\" = \"pattern:gof_alpha\"", "\"pk_diag_gof(alpha)\" = \"pattern:old_choice\"")
    theirs("a setting owned by a row of the pattern's that holds another value",
           "and the pattern's row aic does not hold it",
           "\"recovery_bar[bias]\" = \"pattern:bar\"", "\"recovery_bar[bias]\" = \"pattern:aic\"")
    theirs("a name listed as the pattern's that is no choice of anyone's",
           ("which is not a choice of the pattern's", "which is not a choice of this model's"),
           "  pattern <- c(\n    \"interval_level\",", "  pattern <- c(\n    \"old_choice\", \"interval_level\",")
    theirs("a pattern's choice listed that this model does not make", "which is not a choice of this model's",
           "  pattern <- c(\n    \"interval_level\",", "  pattern <- c(\n    \"gof_chat\", \"interval_level\",")
    # one row's words written twice (peek#69's review, round 2): the pattern's tripwires are not counted over a
    # model's own files for a name that model carries, so the two copies of its words must be the same
    theirs("a tripwire under a pattern's name whose words are not the pattern's",
           "one row's words, written twice, that differ",
           "likelihood_no_prior = c(\"penal|prior|occuPEN\", 0)", "likelihood_no_prior = c(\"penal|prior\", 0)")
    theirs("a row with a pattern's name that the list leaves out",
           "has the name of a choice of the pattern's, and `pattern` does not list it", "\"missing_visit\",", "")
    # a file of a model's own run, named in its entry and read whole into its number pool (peek#56): overlap's
    # entry names the run that chose its interval. Named and not there, by a path, with a name that is no CSV's,
    # or with a `model` column, the file is not read, so the numbers it held fail beside the setting; taken out of the entry, they fail alone
    own = "overlap"
    assert own in named[1:], named
    named_file = "csvs_own <- \"recovery_interval.csv\""
    not_named = ("which is not the name alone of a CSV file under research/", "is in no recovery CSV")
    theirs("a file of a model's own run that is not there", not_named,
           named_file, "csvs_own <- \"recovery_no_such_run.csv\"", model=own)
    # the file itself, named by a path: read, it would pass, so only the refusal of a path makes this red
    theirs("a file of a model's own run named by a path", not_named,
           named_file, "csvs_own <- \"../research/recovery_interval.csv\"", model=own)
    theirs("a file named as a model's own run that is no CSV", not_named,
           named_file, "csvs_own <- \"README.md\"", model=own)
    theirs("a file of a model's own run that has a column of models",
           ("which has a `model` column", "is in no recovery CSV"),
           named_file, "csvs_own <- \"recovery.csv\"", model=own)
    theirs("a model's own run taken out of its entry", "is in no recovery CSV",
           named_file, "csvs_own <- character()", model=own)

    # --- the walk of constants (#198): the entry's side. An anchor of a constant's line taken out of its row, and
    # each item of `constants` the walk refuses, planted beside the two good items of multi-scale's entry
    grids = "R/recovery-multiscale.R"
    theirs("an anchor of a constant's line taken out of its row", "cited by no row",
           ", \"psi = c(0.6, 0.7), detection = c(0.93, 0.96, 0.98), samples = c(3, 5), sites = c(35, 40, 60), "
           "margin = 2\")", ")")
    held = "  constants <- list(\n"
    for label, expect, parts in [
            ("a held line for a row that is no choice", "which is not a choice",
             ("old_choice", grids, "recovery_form_multiscale", "margin = 2")),
            ("a held line in a file that is not its row's", "whose file is",
             ("rule_grids", "R/pk_fit_multiscale.R", "recovery_form_multiscale", "margin = 2")),
            ("a held line of a constant the file does not set", "`constants` names",
             ("rule_grids", grids, "recovery_no_such", "margin = 2")),
            ("a held line that is no line of its constant", "no line of it that holds a value",
             ("rule_grids", grids, "recovery_form_multiscale", "margin = 3")),
            ("a held line that is in its file once", "once, which an anchor holds",
             ("rule_grids", grids, "recovery_floor_multiscale", "fallback = 0.96, context = 2")),
            ("more held lines than the constant has", "items for a line that",
             ("rule_grids", grids, "recovery_form_multiscale", "margin = 2"))]:
        theirs(label, expect, held, held + "    c(" + ", ".join(f"\"{x}\"" for x in parts) + "),\n")
    # and each item of `constants_excused` it refuses, in the pattern's entry, where the three excuses are
    excused = "  constants_excused <- list(\n"
    run("an excuse for a constant the file does not set", "`constants_excused` names",
        scr=setting(excused, excused + "    c(\"R/recovery.R\", \"recovery_no_such\", \"a reason\"),\n"),
        where="script")
    run("an excuse with no reason", "gives no reason",
        scr=setting("\"a second name for the function recovery_gof_simulate, by which data-raw/recovery_run.R finds "
                    "the simulator\"", "\"\""), where="script")
    run("an excuse for a constant a row cites", "and a row cites a line of it",
        scr=setting(excused, excused + "    c(\"R/recovery.R\", \"recovery_bar\", \"a reason\"),\n"),
        where="script")

    # --- what should change
    run("a should change that names no issue", "names no issue", sub(aic, aic.replace(" Issue #99.", "")))
    run("a should change that cites another issue only in passing", "names no issue",
        sub(aic, aic.replace(" Issue #99.", " Kept since #3.")))
    run("a should change whose item under What should change names another issue", "does not name its issue",
        sub(item, "- `aic`: compare fits or drop\n  it (#98)."))
    run("a should change whose item names its issue with a digit more", "does not name its issue",
        sub(item, "- `aic`: compare fits or drop\n  it (#990)."))
    run("a should change whose item names another repo's issue of that number", "does not name its issue",
        sub(item, "- `aic`: compare fits or drop\n  it (other#99)."))
    run("a should change whose issue is named only in a paragraph after the list", "does not name its issue",
        sub(item, "- `aic`: compare fits or drop\n  it.\n\nSee #99."))
    run("a should change not listed", "no mention of aic", sub(item, "- nothing."))
    run("listed under What should change with another verdict", "whose verdict is not should change",
        sub(item, item + "\n- `bar`: loosen it."))

    # --- defects in the package's code, in a worktree of HEAD
    subprocess.run(["git", "worktree", "add", "--detach", "-q", WT, "HEAD"], check=True)

    def code(name, expect=None, path=None, old=None, new=None, at_least=None, **which):
        """Plant one change in the worktree's copy of `path`, run the check there, and put the file back.
        `which` names another model and its file, for a case of a model beside the pattern."""
        full = os.path.join(WT, path)
        text = open(full, encoding="utf-8").read()
        assert old is None or text.count(old) == 1, (path, old)
        open(full, "w", encoding="utf-8").write(text + new if old is None else text.replace(old, new))
        try:
            run(name, expect, cwd=WT, where="code", at_least=at_least, **which)
        finally:
            open(full, "w", encoding="utf-8").write(text)

    run("the clean fixture, in the worktree", cwd=WT)

    # an occupancy export built from text, so no file is recorded for it: it must stay in scope
    diag_r, ns_path = os.path.join(WT, "R", "pk_diag_sample.R"), os.path.join(WT, "NAMESPACE")
    diag_text, ns_text = open(diag_r, encoding="utf-8").read(), open(ns_path, encoding="utf-8").read()
    open(diag_r, "w", encoding="utf-8").write(
        diag_text + "\npk_diag_text <- eval(parse(text = \"function(fit, limit = 0.3) limit\"))\n")
    open(ns_path, "w", encoding="utf-8").write(ns_text + "export(pk_diag_text)\n")
    try:
        # the export is a top-level `name <- value` whose value is not a `function`: the walk asks a row of its line
        run("an occupancy export built from text, with a default", ("no row owns it", "cited by no row"), cwd=WT,
            where="code")
    finally:
        open(diag_r, "w", encoding="utf-8").write(diag_text)
        open(ns_path, "w", encoding="utf-8").write(ns_text)

    # another model's export, in a file that is not one of occupancy's, with a default, a prior and an AIC in it:
    # the check is scoped to occupancy, so this must pass
    other_r, ns_path = os.path.join(WT, "R", "pk_other.R"), os.path.join(WT, "NAMESPACE")
    ns_text = open(ns_path, encoding="utf-8").read()
    open(other_r, "w", encoding="utf-8").write(
        "pk_other <- function(x, tol = 0.5) {\n  prior <- x\n  aic <- tol\n  prior + aic\n}\n")
    open(ns_path, "w", encoding="utf-8").write(ns_text + "export(pk_other)\n")
    try:
        run("another model's export in a file of its own asks for no row, in the worktree", cwd=WT)
    finally:
        os.remove(other_r)
        open(ns_path, "w", encoding="utf-8").write(ns_text)
    code("a value changed, the old line kept in a comment", "0 times, not once", "R/pk_diag_convergence.R",
         "  limit_hessian <- 1e-6\n", "  limit_hessian <- 1e-8 # was limit_hessian <- 1e-6\n")
    code("a value changed to one the old text is part of", "0 times, not once", "R/pk_fit_occupancy.R",
         "  margin <- 1e-3\n", "  margin <- 1e-30\n")
    code("a function that compares two fits by aic", "lines of this model's code match /aic/", "R/utils.R",
         None, "\npk_compare <- function(a, b) a$aic - b$aic\n")
    code("a function that fits with a penalty", "lines of this model's code match /penal", "R/utils.R",
         None, "\nfit_pen <- function(f, u) unmarked::occuPEN(f, u)\n")
    code("a line that uses c-hat", "lines of this model's code match /c.?hat/", "R/utils.R",
         None, "\ninflate <- function(se, c_hat) se * sqrt(c_hat)\n")
    # the same line in a file that is the second model's alone: no model's own tripwire counts it, and it
    # passed until the pattern's tripwires were counted over such files (peek#69's review, round 1)
    code("a line that uses c-hat, in a file of the second model's alone",
         "lines of this model's own files match /c.?hat/", "R/pk_fit_multiscale.R",
         None, "\ninflate_ms <- function(se, c_hat) se * sqrt(c_hat)\n",
         model=second, md_at=os.path.join(WT, "research", "bayesian_alignment_multiscale.md"))
    code("an exported function gains a default that is a variable", "no row owns it", "R/pk_diag_sample.R",
         "pk_diag_sample <- function(fit) {", "pk_diag_sample <- function(fit, floor = floor_default) {")
    # a new row in the middle of the table also moves the line of the row after it, which its anchor sees
    code("a fit comes back with a check whose name is built", ("no row owns it", "but its anchor is at"),
         "R/pk_diag_convergence.R",
         "      diagnostics_row(\"hessian\", eig, limit_hessian, !is.na(eig) && eig > limit_hessian)\n    },\n",
         "      diagnostics_row(\"hessian\", eig, limit_hessian, !is.na(eig) && eig > limit_hessian)\n    },\n"
         "    diagnostics_row(paste0(\"sepa\", \"ration\"), 0, 0, TRUE),\n")
    # the rule is redefined at the end of its file, so its anchored line stands; its four owners then own nothing,
    # and the second rule is a constant whose line no row cites
    code("a recovery rule with an element that has no name", ("has an element with no name",
                                                              "which the code no longer has", "cited by no row"),
         "R/recovery-occupancy.R", None, "\nrecovery_rule_occupancy <- c(100, 0.5)\n")
    # the rule's line is an anchor, so renaming it is seen four ways: no rule, no anchor, owners of nothing, and a
    # constant's line that no row cites
    code("a model whose recovery rule is not named for it",
         ("has no `recovery_rule_occupancy`", "0 times, not once", "which the code no longer has", "cited by no row"),
         "R/recovery-occupancy.R", "recovery_rule_occupancy <- c(", "recovery_rule_occ <- c(")
    # two guards see it: the flags cannot be read, and so a check only the logged run shows (one a fit has with
    # covariates, which the small fit lacks) has an owner and no setting
    code("the logged run's flags with no model column",
         ("has no `model` or no `check` column", "which the code no longer has"),
         "research/recovery_flags.csv", "\"model\",", "\"mod\",")
    # the package's own list of a model's files no longer names the model: nothing is then the model's, so its
    # tripwires count no line, its exports' defaults are settings no longer, and the walk of constants has no file
    code("a model the package's list of sources does not name",
         ("which the package's `recovery_sources` does not list", "lines of this model's code match",
          "which the code no longer has", "the walk of constants read no file"),
         "R/recovery.R", "recovery_sources <- list(\n  occupancy = c(", "recovery_sources <- list(\n  occupancy_x = c(")
    # --- the walk of constants (#198): what a model's files set at their top level
    code("a constant added to a model's file", "cited by no row", "R/recovery-occupancy.R",
         None, "\nrecovery_new_floor <- 0.5\n")
    # `margin = 2` is a whole line of multi-scale's file twice, so each is held by its constant's name. Changed
    # in one constant, its item holds no line of it, the other's line is now in the file once, and both lines
    # are cited by no row: every line is the walk's
    code("a line held by its constant's name, changed",
         ("no line of it that holds a value", "once, which an anchor holds", "cited by no row"),
         "R/recovery-multiscale.R", "rest = c(2, 1), p = c(0.6, 0.9),\n  margin = 2\n",
         "rest = c(2, 1), p = c(0.6, 0.9),\n  margin = 3\n",
         model=second, md_at=os.path.join(WT, "research", "bayesian_alignment_multiscale.md"))
    # a line that only opens is passed, so one that wraps its values in another function must not count as one
    code("an opening line that wraps its values in a function", "cited by no row", "R/recovery-multiscale.R",
         "recovery_floor_multiscale <- list(\n  detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), "
         "samples = 3, margin = 2,\n  fallback = 0.96, context = 2\n)\n",
         "recovery_floor_multiscale <- rev(list(\n  detection = c(0.84, 0.87, 0.90, 0.93, 0.96), "
         "sites = c(35, 40, 60), samples = 3, margin = 2,\n  fallback = 0.96, context = 2\n))\n",
         model=second, md_at=os.path.join(WT, "research", "bayesian_alignment_multiscale.md"))
    # three ways to make a constant that the walk does not read as one: each is refused
    for label, line in [("a constant made with =", "recovery_new_floor = 0.5"),
                        ("a constant made with assign()", "assign(\"recovery_new_floor\", 0.5)"),
                        ("an element of a constant set again", "recovery_rule_occupancy[[\"sites\"]] <- 60")]:
        code(label, "cannot read a top-level expression", "R/recovery-occupancy.R", None, "\n" + line + "\n")
    # a file every model shares is walked on the pattern's run alone, so a model beside it must pass
    code("a constant added to a shared file, on a run of a model beside the pattern", None, "R/utils.R",
         None, "\nrecovery_new_floor <- 0.5\n",
         model=second, md_at=os.path.join(WT, "research", "bayesian_alignment_multiscale.md"))
    code("code that will not load", at_least="the package could not be loaded", path="R/utils.R",
         old=None, new="\nbroken <- function( {\n")

    # --- every failure the check can report, held to the cases
    # the check's code is in two files, and a failure can be reported from either
    whole = script + "\n" + body
    sites = []
    for m in re.finditer(r"(?<![A-Za-z_.])bad\(", whole):
        depth, i, lits, in_str, start = 1, m.end(), [], False, None
        while depth and i < len(whole):
            ch = whole[i]
            if in_str:
                if ch == "\\":
                    i += 1
                elif ch == "\"":
                    lits.append(whole[start:i].replace("\\\"", "\""))
                    in_str = False
            elif ch == "\"":
                in_str, start = True, i + 1
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            i += 1
        lits = tuple(x.strip() for x in lits if len(x.strip()) >= 4)   # every piece of text the call writes
        if lits:
            sites.append(lits)
    sites += [(x,) for x in ALSO]
    unseen = [s_ for s_ in sites if not any(all(x in ln for x in s_) for ln in seen)]
    planted = len(results) - len(clean_names)
    print(f"failures the check can report: {len(sites)} ({len(sites) - len(ALSO)} `bad()` calls and {len(ALSO)} reasons "
          f"a quote fails); {len(sites) - len(unseen)} seen red in a case")
    unexplained = []
    for s_ in unseen:
        text = " ... ".join(s_)
        why = next((v for k, v in UNREACHED.items() if k.strip() in text), None)
        print(f"    not seen red: \"{text}\" " + (f"(cannot be planted: {why})" if why else "(NO REASON GIVEN)"))
        if why is None:
            unexplained.append(text)
    wrong = [name for name, ok in results if not ok]
    print(f"{planted} defects, {planted - len([w for w in wrong if w not in clean_names])} failed as expected; "
          + ("ALL AS EXPECTED" if not wrong and not unexplained else "NOT AS EXPECTED: " + ", ".join(
              wrong + [f"unexplained failure: {x}" for x in unexplained])))
    return 0 if not wrong and not unexplained else 1


try:
    status = main()
finally:
    if os.path.isdir(WT):
        subprocess.run(["git", "worktree", "remove", "--force", WT], check=False)
    shutil.rmtree(TMP, ignore_errors=True)
sys.exit(status)
