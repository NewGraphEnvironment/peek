# Review round 3 of #18: the check, its runner and their log (code)

Reviewed at a0d145e (`git diff e329e17...a0d145e`), 2026-11-16, 17:25 to 17:52 UTC, in a detached
worktree and a clone of my own under the session scratchpad, both removed when done. Line numbers
are a0d145e's. The main checkout's copy of the check gained uncommitted edits while this ran
(`numbers_other`, three more values); those are not reviewed here.

Nine findings, all `fragile`, none a `bug`: nothing found makes the real research file pass wrongly
or fail wrongly today. Seven sit inside a round-2 fix.

## Checklist read

- `code-check-python.md`: in full (8 headings).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped); under the other
  H2s, "An assertion that matches an interpolated value cannot see the claim around it",
  "Documentation Staleness" and "Extracted PDF text carries corrupted glyphs, and a tolerant parser
  turns them into wrong numbers". 21 headings not read.
- `code-check-r.md`: 13 of 122 read: "A `data-raw/` script must load the source tree, not the
  installed package"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, ...";
  "`deparse(body(f))` excludes formal defaults, ..."; "`tryCatch()` nests its handlers, ...";
  "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "`strsplit()` drops a
  trailing empty field, ..."; "`paste()` with a zero-length argument returns length ONE, not zero";
  "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script"; "Rscript
  reads a script as it runs, ..."; "`c()` dispatches on its first argument, ..."; "`as.integer("NaN")`
  is `0`, ..."; "`\<` and `\>` are word boundaries in R's default regex, ..."; "`sort()` and
  `order()` collate by `LC_COLLATE`, ...". 109 not read.
- `code-check-shell.md`: 3 of 72 read: "Git plumbing calls whose default answers a different
  question"; "`git worktree prune` deregisters every missing worktree in the repo, not only yours";
  "Put cleanup on the EXIT trap, not RETURN: ...". 69 not read.
- `code-check-spatial.md`: none of 94 (the diff uses no spatial tool).

## The mechanism

**The author's statement is right and one level too shallow.** "A guard that recognises a thing by
a list of the ways it can be written is as wide as the list" describes the recogniser. What the
three rounds share is one step under it: **each leaking guard takes its denominator from its own
recogniser, so nothing counts what the recogniser did not see.** The evidence is which guards have
never leaked. `n_quotes` has held through three rounds, and the settings have held since round 2,
and both have the same shape: a population produced by something other than the pattern that
reads it (a declared count; the loaded namespace), compared both ways. Every guard that leaked in
round 1, in round 2 and again below lets one pattern decide both "what is one" and "how many there
are".

Judged against that, the three answers:

1. **Ask the thing itself: closes it, where it was applied.** `formals()` over the namespace's
   exports, `owners` held both ways. I could not get a default of an `export()`ed function past it.
   It holds because the namespace is a producer the author's patterns cannot influence, not because
   nothing is parsed. Its edges are still lists (below, and findings 3 and 4).
2. **Read one form and fail everything that looks like the thing: does not close it.** It moves the
   list from "the forms read" to "the forms recognised as looking like a page" (`wide`, `more_rx`,
   `stray`). Round 3 found the next nine forms off that list in one probe (finding 1), exactly as
   round 2 found the next off round 1's. What would close it is what closes quotes: a count from a
   second producer. The both-ways list under "## The pages read" is half of that already, but it
   compares sets of pages, so it catches an unread citation only when that page is listed and cited
   readably nowhere else. A declared number of page citations read (as `n_quotes` is for quotes)
   would hold the rest. And failing everything else has its own cost: finding 2.
3. **Say it is a tripwire: honest for three guards, not said for five** (finding 9).

**The runner repeats the mechanism.** It was built to end the class by enumeration, and it
enumerates "every failure the check can report" by one way a failure can be written: a `bad(` call
with a string literal inside its parentheses, known by its longest literal (finding 5).

### Every place the mechanism still reaches, at a0d145e

| where | the list | what is off it | stated? |
|---|---|---|---|
| `wide`, check.R:396 | `pp?`, `pg`, `pages?` x optional dot x `[\s\p{Z}]*` x an ASCII digit | finding 1 | no: header says "Anything else that looks like a page fails" |
| `more_rx`, :402 | `,` `;` `and` `or` `to` `&` `also` `through`, a dash class, `/`, `ff` | `p. 357f`, `p. 357 (and 900)`, `p. 357 + 900` | mostly ("apart from any p."); `357f` is not |
| `stray`, :360 | a digit, or a leading `#` | a page in words | yes |
| `mentions`, :148 | four word lists; `list.files("R", pattern = "\\.R$")` at :561 | other words; a file `R/x.r`, which `load_all()` sources | words yes; the file extension no |
| `every`, :163 | the fixed text `pk_fit_occupancy(` on one line of one file | a fit reached by an alias or `do.call`, or in another file | inline comment yes; header's WHAT IT CANNOT SEE no |
| exports, :604 | `export()` in `NAMESPACE` | a registered S3 method's defaults (`predict.pk_fit(level = object$level)`); an exported non-function; a `NULL` default | header says "every default of every exported function"; `NULL` aside is said at :590 only |
| recovery objects, :616 | names matching `^recovery_(bar|rule_)`, then `names(v)` | finding 3; `recovery_designs_occupancy`, `recovery_gof_occupancy` | the name pattern yes; the unnamed case no |
| check names, :621 | one fit of one survey (`nsim = 0`), one CSV column | a check row added only under some data or arguments (none exists today: the rows are an unconditional `rbind`) | no |
| chapter heads, :416 | four head forms | a head in a fifth form is `NA`, unheld, and passes | yes in the header; finding 8 |
| ids under "What should change", :677 | `` `[a-z_]+` `` | an id with a digit or capital would never be "named with another verdict" | no (no such id today) |
| issue in an item, :673 | `#N` anywhere in the item's text | finding 7 | no |
| git state, :205 | tracked and untracked, not ignored | finding 4 | no: comment says "the whole tree" |
| quote count, :342 | held only when the file is named `bayesian_alignment.md` | any other file name passes with any count, and the run does not say the count was not held | no |
| runner, mutate.py:301 | `bad(` with a literal inside the call | finding 5 | no |

### Each guard, by kind

Kind 1 asks the thing; kind 2 reads one form and fails the rest; kind 3 is a tripwire; "count" is a
population from a second producer, which is what has actually held.

| guard | kind | does its statement hold? |
|---|---|---|
| quote on its page; folio in head or foot (copied half) | 1 (asks the PDF) | yes |
| quote mark near a citation, outside the form (copied half) | 2 | yes, because `n_quotes` backs it |
| `n_quotes` | count | yes |
| one page form read (`cite_rx`) | 2 | yes |
| other page forms fail (`wide`) | 2 claimed, 3 in fact | **no**: finding 1 |
| more after a citation (`more_rx`) | 3 | yes, bar `357f` |
| the page exists (folio) | 1 | yes |
| the page is in its chapter | 1 through four head forms | yes in the header; no floor: finding 8; the research file's Limits drops the qualifier |
| pages cited = pages listed | count (sets) | yes |
| last section holds only lists | 2 | yes |
| fenced block, odd backticks on a line | 2 | yes; fails closed on a span wrapped over two lines |
| numbers in the CSV pool | 3 | header yes; silent that a number in a code span is unread; Limits silent |
| every id one row, four cells, one verdict | exact, against `choices` | yes |
| anchors, `file:line` | 1 (asks the file) | yes |
| `mentions` | 3 | yes, header and Limits |
| `every` | 3 | not named as one in the header: finding 9 |
| a verdict about the books cites a page | 3 (presence) | yes ("cites a page") |
| should change: issue in the row; item; nothing else listed | row: exact form; item: 3 | item arm: finding 7 |
| starting list count | count | yes |
| defaults of exported functions | 1 | yes for `export()`ed functions |
| `recovery_bar`, `recovery_rule_*` elements | 1 by name | **no** for unnamed elements: finding 3 |
| check names | 1, from one instance | header says "every check a fit comes back with": finding 9 |
| owners both ways | exact | yes |
| a row holds its value | 3 | yes, header |
| git state line | 1 | **no** for ignored files: finding 4 |

## What held when attacked

- **The three guards taken out, as asked** (in a clone; each run about 95 s): the "lines for
  <book>, not one" failure (tuple case), "the package could not be loaded" (`at_least`), and the
  heading failure inside `section()` (`at_least`). The runner went red each time, on the case meant
  for it. Two more went red: `flag_checks` dropped from the denominator, and `page_chapter()` made
  to return `NA` always (red by the case and by the enumeration: "is in chapter (NO REASON GIVEN)").
- The runner unmodified: exit 0, 89 defects, 49 `bad()` calls, 48 seen; nothing left behind (no
  temp directory, its worktree deregistered, `git status` clean). Its output is byte-identical to
  the committed log below the two header lines.
- The check on the real file: exit 1 on exactly the six "names no issue" lines; with every "Issue
  to be filed." replaced by "Issue #25." it passes (the wrapped items read correctly).
- Loading the package: run outside the package root it stops ("run this from the package root");
  with `unmarked` unusable (a stand-in package first on `R_LIBS`) it fails with "the small fit of
  occupancy failed"; code that will not load fails with 24 lines (planted case). `load_all()` wrote
  nothing into the tree (pkgload 1.5.0, no `src/`, no `update_collate`; `git status` clean after
  every run). `getNamespaceExports()` after `load_all()` is the six real exports, not every object,
  so `export_all = TRUE` does not widen the denominator. Nothing the script calls after the load is
  masked by an attached internal or by testthat today.
- `set.seed(1)` in `tiny_fit`: the check rows are an unconditional `rbind` of four functions, so
  the names cannot differ run to run. Under `LC_ALL=C` the run stops in `chartr()` (fails closed).
- A default that deparses to two lines is compared with its continuation indent kept (`"a",     "b"`):
  it fails until the row holds that exact text, so it fails closed, awkwardly. A negative number,
  `TRUE` and `c(a = 1)` are compared as text, as the comment at :590 says.
- `more_rx` on the real file: I read what follows all 123 `p.`/`pp.` citations; none is a second
  page, and none is flagged. `list_rx` accepts one page and a trailing space; a list with no pages
  fails as cited-and-not-listed. All 39 distinct pages cited with a chapter are held to their
  running head (99 citations), none unheld.

## Findings

1. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:396-401` (and the header, lines
   28-31) — INSIDE ROUND-2 FIX 3 (page forms). "Anything else that looks like a page fails" is
   still as wide as a list. Planted above "## The choices" in the fixture, each of these gave
   exit 0, `PASS`, with page 900 (which the book lacks) neither checked nor listed:
   `p.<U+200B>900` and `p.<U+2060>900` (zero-width space and word joiner are category Cf, outside
   `[\s\p{Z}]`), `p.&nbsp;900`, `p.~900`, `p. *900*`, `pgs. 900`, `p. xii`, `p. ９００`
   (full-width digits), and `p. 357f` (read as page 357, the `f` dropped). None is "written in
   words" or "apart from any p.", the two limits the header states. The both-ways list catches one
   of these only when its page is listed and cited readably nowhere else. To close it rather than
   lengthen it: hold the number of page citations read to a declared count, as `n_quotes` holds the
   quotes; or key the wide pattern on the marker alone (any `p.`, `pp.`, `pg.`, `pgs.`, `page`,
   `pages` outside a code span that is not the start of a read citation fails, whatever follows it).
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

2. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:381-382`, read at `:393-409` and
   `:480-481` — INSIDE ROUND-2 FIXES 3 AND 4 (the text preparation). `body` and `body_n` are built
   from the file with code blanked but with checked quotations left in, so the page and number
   checks read the book's own words as the author's. Reproduced: a third quote added to the fixture,
   verbatim and on its page, `"see the discussion on page 96." (gelman_etal2013Bayesiandata, p. 150)`
   (BDA3 p. 150 says exactly that), with `n_quotes` set to 3 and 150 listed. The quote is not the
   failure; the run fails with "a page is cited in a form this check does not read, at: ... "see the
   discussion on page 96."". The remedy the message and the header give ("so that it is rewritten in
   that form") would make the quotation false; the only honest repair is to cut it with an ellipsis.
   A quoted three-decimal number meets the number check the same way, with `numbers_other` (described
   as the review's own probes) as its only home. The quote half already has the answer: it blanks
   each checked passage (`masked`, :273-276) before it looks for stray marks. Build `body` from
   text with the checked passages blanked, citations kept.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:616-619` — INSIDE ROUND-2 FIX 7
   (the denominator asked of the package). "Every element of `recovery_bar` and of a
   `recovery_rule_*`" iterates `names(v)`, so an unnamed vector contributes no setting and no
   failure. Reproduced: `recovery_rule_newmodel <- c(100, 0.5)` appended to `R/utils.R` in my copy;
   the fixture run printed "settings: 23 asked of the package" and `PASS`. (A partly named vector
   stops the run at `v[[""]]`, which is closed.) A zero-length loop is the pass path; fail when
   `names(v)` is `NULL` or holds an empty name, or key the setting on position.
   - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" ; code-check.md "A guard that fails toward pass"

4. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:203-212` — INSIDE ROUND-2 FIX 5
   (the git state). The comment says the whole tree is asked about "since the check reads ... every
   file under R/", and since round 2 the check also runs `pkgload::load_all()`, which sources every
   file under `R/` and `tests/testthat/helper*.R`, ignored ones included. `git status --porcelain
   --untracked-files=all` does not list ignored files. Reproduced: with `zz_*.R` in a
   `core.excludesFile` (set for the process only) and an `R/zz_ign.R` that prints a line, the run
   printed that line, then "the working tree is as committed", then `PASS`. The repo's own
   `.gitignore` has no pattern that reaches `R/` today, so this needs a user-level ignore or a later
   line; the log would then name a commit for code the commit does not hold. Add `--ignored` (keeping
   `--untracked-files=all`, which that flag needs), and `--no-optional-locks` while there.
   - **Rule:** code-check-r.md "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script" ; code-check-shell.md "Git plumbing calls whose default answers a different question"

5. **[severity: fragile]** `data-raw/bayesian_alignment_mutate.py:299-321` (and its docstring,
   lines 16-17; the check's header, line 54; the log README) — INSIDE ROUND-2 FIX 6 (the
   enumeration). "Every `bad(...)` in the check, which is every failure it can report, is held to
   the cases" is narrower than it reads, three ways.
   - *The signature is the call's longest literal, and three of the 49 are a fragment another
     failure also prints:* `:338` is known by `line`, `:461` by `The pages read:`, `:501` by
     `the heading "##`. Each is "seen red" whenever its neighbour fires (`:462`/`:463`, `:356`, any
     quote line).
   - *A reason passed in a variable is not in the call:* the four reasons built in `why` (`:333-336`)
     are one `bad()` to the count, so three failures are not enumerated at all.
   - Reproduced together: I deleted three cases from the runner ("a quote that is only an ellipsis",
     "the choices heading gone", "a book's list of pages gone"), each the only case that expects its
     failure. The runner exited 0: "49 `bad()` calls; 48 seen red", "86 defects, 86 failed as
     expected; ALL AS EXPECTED". Today every call does have an expecting case, so the hole is in
     the backstop, not yet in the coverage.
   - *An arm of a condition or of a pattern is held by nothing.* Three deletions left the runner
     green with all 89 as expected: the `(?![0-9])` after the issue number at `:673` (the check
     itself does refuse `#990` for `#99`; no case plants it); `or`, `&`, `also`, `through` taken out
     of `more_rx` at `:402`; and `p2 < p1 || p2 > p1 + 20L` taken out of `:436`. The second is the
     list round 2 added (a0d145e); the other two predate that commit.
   - Also outside the count: the four `stop()` calls (`:64`, `:184`, `:245`, `:248`) and any R error.
   To ask the thing rather than parse it: give each `bad()` an id as its first argument and print
   it, then hold the set of ids in the script (from `getParseData()`) to the ids seen, one case per
   id; and add a case per arm, or say in the docstring that arms are not held.
   - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

6. **[severity: fragile]** `data-raw/bayesian_alignment_mutate.py:46-48`,
   `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_planted-defects.txt:1-2`,
   `data-raw/logs/bayesian_alignment/README.md` ("Why they are kept") — INSIDE ROUND-2 FIX 9 (the
   runner prints its own header). Round 1's fix, a log that says whether the tree is its commit's,
   landed in the check and not in the runner. The committed log reads `HEAD 9c7c472...` beside
   `md5 0e13c1a1...`; `git show 9c7c472:data-raw/bayesian_alignment_check.R` has md5 `c3f2d272...`,
   and `0e13c1a1...` is a0d145e's script. So the log names a commit that does not hold the script it
   ran, and has no line saying so, while the README says "only a log that says they were is evidence
   for that commit". The runner's own docstring says the non-`code` cases read the working tree's
   code. The content is sound: my run at a0d145e reproduces the log line for line below the header.
   Print the same state line in the runner (it can call the same `git status`), and regenerate the
   log from a committed tree.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

7. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:662-676` — INSIDE ROUND-2 FIX 1
   (a list item is its lines together). An item ends only at the next line that starts `- `, and the
   issue is any `#N` in it. Reproduced on the fixture, each exit 0 and `PASS`: the item's `(#99)`
   replaced by `(the conventions repo's issue 99)`; and the number taken out of the item and written in a paragraph after
   the list ("Unrelated: see #99 for the hex sticker."), which is folded into the last item. The
   real file's list is followed directly by a heading, so neither bites today. End an item at a
   blank line as well, and look for `Issue #N` (the row's own form) or refuse a `#` preceded by a
   word character.
   - **Rule:** code-check.md "A guard that fails toward pass"

8. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:411-424`, `:440-448`, `:466` — in
   round 1's chapter check, not rewritten in round 2. A page whose running head matches none of the
   four head forms is `NA` and is not held, and the number held is printed but has no floor, unlike
   its siblings at `:453` and `:493` ("read nothing"). Reproduced: with `page_chapter()` made to
   return `NA` always, the clean fixture passes (the runner's "a page in the wrong chapter" then came
   back exit 0, `PASS`). So a `pdftotext` whose layout differs would log "the chapter of 0 page
   citations held" under `PASS` on the real file, where today it holds 99 of 99. Print held of
   tried, and fail when a chapter was named and none was held.
   - **Rule:** code-check.md "A guard that fails toward pass"

9. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:1-62` and
   `research/bayesian_alignment.md:592-610` — the statements round 2 wrote for fix 8. `mentions`, the
   number pool and "a row holds its value" are said honestly in the header. Five statements are still
   wider than their guard:
   - header 28-31, "Anything else that looks like a page fails": finding 1.
   - header 35-37, NUMBERS: a number inside a code span is not read (the comment at :350 says code is
     blanked "with spaces for the number check"; the header does not). The real file has `0.001`
     three times in code, all the code's own constant.
   - header 41-42, "A row about every one of several lines is held by `every`": it holds the lines of
     one file that contain the text `pk_fit_occupancy(`. WHAT IT CANNOT SEE names only the `mentions`
     tripwire.
   - header 46-48, "every default of every exported function ... the name of every check a fit comes
     back with": a `NULL` default is left out (said at :590, not here); a registered S3 method is not
     an export, so `predict.pk_fit(level = object$level)` is not asked; and the names are one fit's.
   - Limits, line 602: "checked to exist, to be in the chapter named" drops the header's "where the
     page's running head gives one". The Limits also says nothing of the numbers: a reader of the
     research file is not told that a three-decimal number is held only to being some cell of four
     CSVs, and a number to one or two decimals to nothing.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Not findings, for the record

- The log directory holds no run of the check on the real file yet (it fails by design until the
  issues are filed), so the README's "the record that the quotes were on their pages" describes a
  log still to come.
- A second run on one day finds the first run's log uncommitted and says "NOT as committed" for a
  file the check does not read. The order commit, run, commit the log avoids it.
- Pandoc's `[@key, p. N]` passes the quote half and fails the page half ("names no book and
  chapter"). Closed, and the research file does not use the form.
- "settings: 23 asked of the package, each owned by a row" prints after failures too.
