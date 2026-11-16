# Code review, round 2: the fixes of `9c7c472` to `data-raw/bayesian_alignment_check.R` and its evidence

Diff `e329e17...9c7c472`, reviewed 2026-11-16 (16:51 to 17:10 UTC). Everything was run in two
detached worktrees of `9c7c472` (both removed), with `MD=` set, on copies of the research file or
with one change planted in the worktree's code and put back with `git checkout`. The checkout
was not touched apart from this file. When I finished, the checkout showed
`M planning/active/findings.md`, `M research/bayesian_alignment.md` and an untracked
`review-round2-meaning.md`: none of those is mine, and every result below is against `9c7c472`.

Baseline in the copy: exit 1 on exactly the five "should change and names no issue" lines;
27 quotes, 15 + 24 pages, 97 chapters held, 30 numbers, 53 rows, 23 settings.
`python3 data-raw/bayesian_alignment_mutate.py` in the copy: exit 0, "55 defects, 55 failed as
expected", about 35 seconds, its output identical line for line to the committed log from line 3
on, no worktree, temp dir or file left behind.

## Checklist read

- `CHECKLIST_INDEX.md`: lines 1 to 150 and 905 to 1037 read (the FULL TEXT lines, the python
  index, the head of the R index, the `code-check.md` index); the R, shell and spatial heading
  lists between them are the index already in `CLAUDE.md`.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), plus
  "An assertion that matches an interpolated value cannot see the claim around it" and
  "Documentation Staleness". The other 22 headings: index line only.
- `code-check-r.md`: 10 headings read: "`system2(stdout = TRUE)` warns on a non-zero exit…",
  "`as.integer("NaN")` is `0`…", "`deparse(body(f))` excludes formal defaults…" (with its
  paragraph on the empty symbol), "`deparse()` re-encodes non-ASCII…", "`\<` and `\>` are word
  boundaries…", "Rscript reads a script as it runs…", "`match()` treats NA as a matchable VALUE…",
  "`[[` on a named ATOMIC vector…", "`paste()` with a zero-length argument…", "`strsplit()` drops
  a trailing empty field…". About 111 not read past the index line.
- `code-check-shell.md`: 3 headings read: "Git plumbing calls whose default answers a different
  question", "`git worktree prune` deregisters every missing worktree…", "`mktemp` template needs
  enough X's…". 69 not read past the index line.
- `code-check-spatial.md`: none (94 headings); nothing spatial.

## What held when attacked

So the findings are read against it:

- **Fix 1** (the number class). `[-+−]` is three signs; an unsigned number is held to
  magnitudes; `<0.2815` reads. Reverting the class would fail the clean fixture, which now holds
  `0.066` unsigned and `<0.2815`. The "could not be read" branch can no longer be reached: harmless.
- **Fix 2, the chapter.** `page_chapter()` was run over every printed page 1 to 560 of Rethinking
  and 1 to 640 of BDA3. It returned a chapter on 549 and 556 pages, never a folio, and the
  chapters rise in order with one exception that no citation reaches (Rethinking p. 557, the
  endnotes' "Chapter 1" heading). The NA pages are chapter openers, part pages and back matter.
  All 97 pages cited with a chapter are held (39 distinct book/chapter/page), none NA. The 27
  quote citations name no chapter and are not held to one, as the header says.
- `pp.161`, `Ch.` and `chapter` each fail loudly (run), and a citation wrapped across a line
  break is read (the file has several, and all 97 are held). By reading only, not run: a
  no-break space after `p.` is in `sp_rx`, a backwards range fails at `:404`, and `Pp.` is caught
  by the case-insensitive enumeration.
- **Fix 4** (anchors). A trailing comment fails, trailing spaces pass, a roxygen line anchors
  as a whole line, a changed value kept in a comment fails.
- **Fix 6, the walker.** `walk()` ran over all 37 `.R` files under `R/`, `tests/` and
  `data-raw/` with no error; it reaches a `diagnostics_row("x", …)` inside `rbind()`, `list()`,
  `if` and a formal's default. `1L`, `c(a = 1)` and `Inf` were each reported as a setting when
  planted, and `-1` and `c(0.1, 0.2)` are the runner's case 55.
- The dated log's state line is taken before the log is written, and names a modified anchored
  file and an untracked research file under the default git config.

## Findings

1. **[severity: bug]** INSIDE ROUND-1 FIX 7. `data-raw/bayesian_alignment_check.R:634-637` — the
   "same number on its line under What should change" test reads the physical line that holds the
   id in backticks, and the research file's bullets are wrapped: the id is on the bullet's first
   or second line and "Issue to be filed." on its last. Reproduced on a copy: writing `Issue #25.`,
   `#26`, `#27`, `#28` where "Issue to be filed." stands, in the five rows and in the four
   bullets, with rows and bullets agreeing, gives
   `FAIL What should change: the line naming se_delta does not name its issue, #25` and the same
   for `boundary_reads_headline`, `gof_keeps_missing` and `recovery_gof_off`. Only `no_site_state`
   passes, because its bullet is one line. So the step the plan has next (file the issues, write
   their numbers) fails on a correct file. The fixture's bullet is one line
   (``- `aic`: compare fits or drop it (#99).``), so cases 44 to 48 cannot reach it. The same
   test is also loose the other way: any line naming the id with the number passes, so a second
   line `` `se_delta` (#25) and `no_site_state` (#25) `` satisfied `no_site_state` whatever its
   own bullet said.
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A guard that fails toward pass"

2. **[severity: fragile]** INSIDE ROUND-1 FIX 3. `data-raw/bayesian_alignment_check.R:336-343`,
   `:352`, `:419-427` — "must be the last section" is tested against `^## ` headings only, and
   the lines under `## The pages read` are searched only for the two `- <book>: ` lines.
   Reproduced, each with no new FAIL:
   - appending, with no heading, `See also Rethinking ch. 2, p. 999 and BDA3 ch. 4, p. 5, with a
     bias of 0.999 and 0.4321.` after the two lists (a page the book lacks, a page in another
     chapter, two numbers in no CSV);
   - the same under `### Afterword`, and under `# Afterword`.
   Case 20 plants `## Afterword`, the one spelling the fix reads. The header (`:31-32`) says "the
   page and number checks read everything above it"; what is below it is still read by neither.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** INSIDE ROUND-1 FIX 2. `data-raw/bayesian_alignment_check.R:362-377` — the
   comment at `:357-359` says any other way of writing a page fails, "so no page can be cited
   unread". The second page of each of these is unread; each was added above `## The choices` on a
   copy and left no new FAIL (the page 991 is not in BDA3 and not listed):
   - a dash in neither literal set: `p. 90‑991` (U+2011), `p. 90‐991` (U+2010), `p. 90−991`
     (U+2212). The range reads `-` and U+2013, the list test reads U+2012, U+2014 and U+2015; the
     copied half's `clean()` folds U+2010 to U+2015 and U+2212, so the two halves disagree on what
     a dash is;
   - `p. 90; 991`, `p. 90 to 991`, `p. 90 or 991`, `p. 90/991`, `p. 90ff.`, `p. 90, also 991`,
     `pp. 90-91 and also 991`;
   - nothing read at all: a narrow no-break space or a thin space after `p.` (U+202F, U+2009;
     `sp_rx` holds only `\s` and U+00A0), a citation in backticks, and a blockquote wrapped between
     `p.` and its number (`p. > 991` once the lines are joined). A row's "cites a page" test
     (`:495-499`) reads the unblanked cell, so a citation in backticks satisfies it and is read by
     no page check.
   - `p. 99999999999` stops the run: `as.integer()` gives NA and `:404` raises
     `missing value where TRUE/FALSE needed`, with no FAIL line and nothing after it checked. The
     same shape as round 1's finding 1, on the page side.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

4. **[severity: fragile]** New (the blanking is older; the fix leans on it twice, `:344-354`).
   `blank_code()` pairs backticks over the whole text as one string, where markdown ends a code
   span at its paragraph. One unpaired backtick hides everything up to the next backtick from the
   page and number checks and shifts every pairing after it. Reproduced:
   - in "Limits of this review", the first bullet rewritten as "It reads the pattern" + one
     backtick + "s rows; it fits nothing new (see BDA3 ch. 4, p. 991, with a bias of 0.999).":
     no new FAIL. The same sentence without the backtick
     gives three (`no page carrying that number`, `cited and not listed`, `is in no recovery CSV`).
   - a stray backtick above `## The choices`: the chapters held fall from 97 to 31 and the
     numbers from 30 to 28, and the only FAIL is one page that happened to be cited nowhere before
     it. Neither count is pinned, so the drop itself fails nothing.
   The file has 430 backticks today, an even number, so nothing is hidden now.
   - **Rule:** code-check.md "A guard that fails toward pass"

5. **[severity: fragile]** INSIDE ROUND-1 FIX 9. `data-raw/bayesian_alignment_check.R:182-197` and
   `data-raw/logs/bayesian_alignment/README.md` ("only a log that says they were is evidence for
   that commit") — the state line asks git about the research file, the anchored files,
   `research` and `NAMESPACE`. The check reads more than that. Reproduced, each printing "the file
   and the code it is held to are as committed":
   - the check script itself modified (its `choices`, `mentions`, `numbers_other` and `n_quotes`
     are the expectations, and the log carries no md5 of it), together with `R/pk_diag_sample.R`
     modified: an exported function's file, read by the denominator and by `mentions`, anchored by
     no row. `R/peek-package.R` is the other;
   - a new untracked `R/extra.R`, which the run did read (it raised the `aic` count to 5);
   - an untracked research file with `status.showUntrackedFiles=no` in the git config;
   - a research file at a path with a space (`MD="my dir/bayesian_alignment.md"`): `system2()`
     pastes the arguments unquoted, so git is asked about two other paths.
   With git not installed, `system2()` raises ("error in running command") and the script stops
   at `:187`; the "of unknown state" branch covers git failing, not git missing.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-shell.md "Git plumbing calls whose default answers a different question" ; code-check.md "A wrapper's exit is not the work"

6. **[severity: fragile]** INSIDE ROUND-1 FIX 10. `data-raw/bayesian_alignment_mutate.py:48-53`,
   `:93`, `:112`, `:122` — an expectation that is a tuple passes when every FAIL line holds any one
   of its texts, so three cases cannot show one guard red, and four guards the fix added have no
   case of their own. Reproduced by deleting one guard from the script in my copy and running the
   runner; each run ended "55 defects, 55 failed as expected; ALL AS EXPECTED":
   - the `,|and|&` arm of the list-of-pages test (`:374`): case 14 still fails on "not one page
     after p.";
   - "one page after p., one range after pp." (`:404`): case 14 still fails on "a list of pages";
   - the floor "no page of <book> is cited" (`:422`) and the floor "no number … was found"
     (`:462`), one at a time: case 21 still fails on "is not the last section" and "lines for".
   The control (the chapter comparison disabled) gave "NOT AS EXPECTED: 19", so the runner does
   see a deleted guard where a case names one message. By reading: `likelihood_no_prior` and
   `gof_chat` in `mentions` have no planted case, nor has a backwards or over-long range. The
   README's "must fail with the message expected of it and no other" holds for 52 of the 55 cases.
   - **Rule:** code-check.md "Restore the bug and prove the guard fires"

7. **[severity: fragile]** INSIDE ROUND-1 FIX 6. `data-raw/bayesian_alignment_check.R:563-590` — the
   header (`:44-47`) and the research file's "Limits" say every default that holds a number and
   every check name the code writes. Reproduced, each planted in the copy's code, with
   `settings: 23` and no new FAIL:
   - check names: `diagnostics_row(nm, …)` with the name in a variable,
     `do.call(diagnostics_row, list("overdispersion", …))`, `diagnostics_row(paste0("sep", "_psi"), …)`,
     and `diagnostics_row(value = 0, check = "named_second", …)`. By reading the walker's test,
     `lapply(nm, diagnostics_row, …)` and `peek:::diagnostics_row("x", …)` are unseen too;
   - defaults: `floor = floor_default` (a named constant), `tol = sqrt(.Machine$double.eps)`,
     `cut = getOption("peek.cut")`, `lo = -Inf`, `strict = TRUE`, `method = "0.05"`. Of seven
     planted on `pk_diag_sample()`, only `big = Inf` was reported. A default that names a constant
     is how this repo writes a fact once.
   - **Rule:** code-check.md "A proxy is not the property"

8. **[severity: fragile]** INSIDE ROUND-1 FIX 5. `data-raw/bayesian_alignment_check.R:141-146`,
   `:532-541` — a count of lines matching a word list is still narrower than the rows' sentences.
   Reproduced, each appended to `R/utils.R` in the copy, no new FAIL:
   - `pk_fit_pen <- function(formula, umf, lambda) unmarked::occuPEN(formula, data = umf, lambda = lambda)`:
     `penal|prior` does not match `occuPEN`, the function `findings.md` and "What to measure"
     name as the route to a penalised fit;
   - `site_state <- function(fit) unmarked::bup(fit$m)` and a one-line Bayes rule
     (`psi * lik / (psi * lik + 1 - psi)`): none of `ranef|conditional|posterior|occupied|z_hat`.
   A count also stays level when a mention is added on a line that already has one. And the
   message names the wrong line: it prints the last match in file order, so with a new
   `R/extra.R` the FAIL quoted `R/pk_fit_occupancy.R: aic = 2 * m@negLogLike …`. Case 53 shows
   the new line only because `R/utils.R` sorts last.
   - **Rule:** code-check.md "A proxy is not the property"

9. **[severity: fragile]** INSIDE ROUND-1 FIX 10.
   `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_planted-defects.txt`
   lines 1-2 and `data-raw/bayesian_alignment_mutate.py` — the log shows what the README says for
   the script as committed: its md5, `c3f2d272…`, is the committed script's, and a rerun
   reproduces lines 3 to 119 exactly. But the runner prints neither header line: it computes no
   time, no md5 and no commit (it imports no `hashlib` and calls no `rev-parse`). The two lines
   that make the log evidence were written outside the committed runner, so the next rerun has
   them typed again, which is how round 1 found a stale md5. Two smaller things in the runner:
   - its docstring says "The code under R/ is read as committed at HEAD". That is true of cases
     50 to 56. Cases 0 to 49 and the fixture read the working tree's `R/`;
   - the temp dir is cleaned only inside the `try` around the code cases. Reproduced: with the
     fixture script made to stop, the run ends in `CalledProcessError` and leaves
     `…/T/bayesian_alignment_mutate.8eifz8bx` holding the fixture. An assertion in cases 0 to 49,
     or a failed `git worktree add`, leaves it the same way. Nothing is left in the repo.
   - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A guard that fails toward pass"

10. **[severity: fragile]** Asked for ("find a wrong row that passes"); round 1 recorded the
    mechanism as not a finding because no accidental pass was found.
    `data-raw/bayesian_alignment_check.R:614-615` — the row's numbers are every digit run in the
    cell, page and chapter numbers included, and a thousands comma splits one. Reproduced on a copy:
    - `sim_truth`: "missing visits and turnover default to a half, over 1,000 surveys" passes for
      both settings whose value is 0, because `1,000` reads as `1` and `000`. Without "1,000" the
      same sentence fails twice;
    - `gof_p_value`: "from 200 by default" passes for `nsim = 199` once the cell holds any `199`.
    - **Rule:** code-check.md "A proxy is not the property"

## Not findings, for the record

- Fixes 1, 4 and 8 do what `findings.md` says. Fix 11's four statements read correctly now, apart
  from the "Limits" sentence that findings 7 and 8 bear on.
- The numbers check reads a fragment of `1,234.567` (as `234.567`) and of `9.123e-4` (as
  `9.123`); both fail loudly, so they refuse rather than pass.
- `every` (`:545-553`) is a text test of lines; a call wrapped over two lines fails loudly, and a
  call through `do.call()` is unseen. Not planted.
