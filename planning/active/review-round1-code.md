# Code review, round 1: `data-raw/bayesian_alignment_check.R` and its evidence

Diff `e329e17...715cd8d`, reviewed 2026-11-16 (16:22 to 16:40 UTC). Everything below was run in a
detached worktree of `715cd8d` with `MD=` set, on copies of the research file or of the code; the
checkout was not touched and no log was written. Baseline in the copy: exit 1 on exactly the six
"should change and names no issue" lines, 28 quotes, 17 + 23 pages, 24 numbers, 50 rows, 21 settings.

## Checklist read

- `CHECKLIST_INDEX.md`: lines 1-29 and 903-1031 read; its R, shell and spatial heading lists
  (286 headings) compared by script with the index already in `CLAUDE.md`: identical, none missing.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), plus
  "An assertion that matches an interpolated value cannot see the claim around it",
  "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers"
  and "Documentation Staleness". The other 22 headings: index line only.
- `code-check-r.md`: 8 headings read (the rule and its first 20 to 45 lines, not every evidence
  block): "`system2(stdout = TRUE)` warns on a non-zero exit…", "`strsplit()` drops a trailing empty
  field…", "`[[` on a named ATOMIC vector with an absent key…", "`$` on a list partial-matches…",
  "`deparse(body(f))` excludes formal defaults…", "`paste()` with a zero-length argument…",
  "`\<` and `\>` are word boundaries…", "`as.integer("NaN")` is `0`…". 113 not read past the index line.
- `code-check-shell.md`: no section read past the index line (71 headings); the diff holds no shell
  script, and the runner that wrote the planted-defects log is not in the diff.
- `code-check-spatial.md`: none (94 headings); nothing spatial.

## Findings

What held when attacked (so the list below is read against it): deleting any of the four headings
the check reads, or emptying the choices table, fails loudly (78, 48, 14, 8 and 79 problems), so
none of those passes vacuously; a literal numeric default added to an exported function fails
("no row owns it"); `missing = 0 -> 0.1` fails on its row; `margin <- 1e-3 -> 1e-4` fails on its
anchor; no quote mark is left outside the checked form in the present file (0 marks after masking,
113 page citations enumerated); under `LC_ALL=C` the script stops with an error, it does not
mis-read.

1. **[severity: bug]** `data-raw/bayesian_alignment_check.R:362` and `:367` — the class `[+-−]` is a
   range, U+002B to U+2212, not the three signs. Shown by evaluating the script's own `num_rx` on
   sample strings.
   - `signed` (`:367`) is TRUE for every number, because `0` and `1` are inside the range. The
     `abs(csv_values)` arm at `:368` is never taken, so a number written without a sign is held to
     the signed values. Reproduced: adding "A bias of 0.066 in size." (the CSV holds only -0.066)
     gives `FAIL the number 0.066 is in no recovery CSV`, which is false, and the nearest way to
     quiet it is `numbers_other`.
   - The optional "sign" swallows any character in the range that follows a space or an opening
     bracket: `<0.2815`, `=0.2815`, `~0.123`, `±0.020`, `|0.942`, an en dash used as a minus.
     `as.numeric()` then returns NA and `:369` stops with
     `Error in if (...) : missing value where TRUE/FALSE needed`. Reproduced with
     "with <0.2815 of fits" and with "a share =0.2815": the run halts there, with no FAIL line, no
     count, and none of the coverage, settings or should-change checks run.
   - It also swallows a digit, so `10.345` and `20.123` are read as numbers to check, while `2.345`
     and `12.345` are not (below, 8).
   - Planted defect 15 ("a number with the wrong sign") stays red for either reading, so the log
     does not show the sign logic works.
   - **Rule:** none (candidate: inside a regex class, a hyphen between two characters is a range;
     put it first or last, or escape it)

2. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:312-313` — the pages check enumerates
   only `p.` or `pp.` followed by one number or one hyphen/en-dash range, and the quote half's
   enumeration (`:250`: `pp?|pg|pages?`, dot optional) is wider than it. A page in any other form
   is not checked to exist and need not be listed. Each of these, made on a copy, left the check
   with no new FAIL:
   - `pp. 161, 185` -> `pp. 161, 999` (the second page of a list). This form is in the file now
     (line 438): 185 counts as cited only because line 320 cites it again.
   - `pp. 90-91` -> `pp. 90 and 991`; `pp. 150-151` -> `pp. 150—951` (em dash).
   - `p. 43` -> `page 943`; `p. 84` -> `p 984`; `p. 270` -> `P. 970`.
   An en dash range (`pp. 150–151`) is read correctly. The chapter number is not compared with
   anything (`ch. 10` -> `ch. 99` passes), which the header's "names its book and chapter" allows.
   - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

3. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:314-315`, `:343`, `:363` — the pages and
   numbers checks read only the text above `## The pages read`, nothing asserts that heading is the
   last one, and neither count has a floor. Reproduced: appending
   `## Afterword` with "Rethinking ch. 2, p. 999 and BDA3 p. 5, with a bias of 0.999 and 0.4321"
   leaves the check with no new FAIL (a page the book lacks, a citation naming no chapter, two
   numbers in no CSV). Moving the heading to the top with empty list lines gives
   `pages: Rethinking 0 cited, 0 listed`, `numbers: 0`, and no FAIL. The header says "the pages the
   file cites"; the file's own line says "cited above". A file revised in place gains sections at
   its end.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A guard that fails toward pass"

4. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:412-414` — an anchor is matched as a
   substring of any line of the file, comments included, so the row keeps passing after the code
   it names changed. Reproduced in the copy:
   - `limit_hessian <- 1e-6` -> `limit_hessian <- 1e-8 # was limit_hessian <- 1e-6`: no new FAIL,
     and the `hessian_limit` row still says `1e-6`.
   - `margin <- 1e-3` -> `margin <- 1e-30`: no new FAIL (the anchor is a prefix of the new line);
     the `two_starts` row still says `0.001`.
   - commenting the old line out and writing the new value under it fails only on the two
     neighbours whose lines moved, not on `hessian_limit`.
   `limit_hessian` and `margin` are local constants, so the settings check does not hold them
   either: the anchor is the only thing tying those rows' values to the code. The header (`:35`,
   `:73`) calls an anchor "a line of code as written".
   - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A fixture that cannot reach the failure mode"

5. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:129-134` — an `absent` pattern is
   narrower than the sentence its row makes. `aic = "(fit|x|object)\\$aic"` stands for "nothing
   compares two fits". Reproduced: appending
   `pk_compare <- function(a, b) a$aic - b$aic` and a `which.min()` over `f[["aic"]]` to `R/utils.R`
   leaves the check with no new FAIL. The same holds by reading for `no_site_state`
   (`ranef|conditional`: a function that returns the probability under another name) and
   `gof_chat` (`c_hat|chat`, case-sensitive). No pattern has a positive control in the script:
   planted defect 27 swapped the pattern for one that matches, which shows the loop fires, not that
   these patterns can.
   - **Rule:** code-check.md "A proxy is not the property"

6. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:467`, `:474` — the denominator is
   narrower than "a setting the code gains later fails here until a row owns it" (header `:40-43`;
   `research/bayesian_alignment.md:534-536` says the same of the check).
   - `is.numeric(fm[[a]])` sees a literal only. Reproduced:
     `pk_diag_sample <- function(fit, floor = -1, cuts = c(0.1, 0.2), tol = 1 / 1000)` gives
     `settings: 21`, no FAIL; `floor = 1` gives `the code has the setting pk_diag_sample(floor) (1)
     and no row owns it`. A negative, a vector and a computed default are calls in the parse tree.
   - Check names are read from `research/recovery_flags.csv`, the last logged run, not from the
     code. Reproduced: a tenth row, `diagnostics_row("separation", 0, 0, TRUE)`, added to
     `pk_diag_convergence()` gives `settings: 21`, no FAIL. It would be seen only after
     `data-raw/recovery_run.R` is run again and this check after it.
   - **Rule:** code-check.md "A proxy is not the property"

7. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:504` — "names an issue" is `#[0-9]+`
   anywhere in the row, so an issue cited for another reason satisfies it. Reproduced: in the
   `gof_alpha` row, replacing "Issue to be filed." with "kept since #3" takes the run from 6
   problems to 5. Three rows already cite `#3` or `#18` for where a decision was made; the six
   rows that must gain a number are the ones this guard exists for. The bullets under
   `## What should change` (each "Issue to be filed.") are not read for a number at all.
   - **Rule:** code-check.md "A proxy is not the property"

8. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:356-369` — what the numbers check
   holds is narrower than the header's "a number written to three or four decimals must be in
   research/recovery*.csv".
   - It is membership in one pool of every numeric cell of four files (bias, mcse, coverage,
     shares, truths, rejected, kept_from_data): 90 of the 1,001 three-decimal values in [0, 1] are
     in it. One of the file's 24 numbers passes that way now: line 90, "a standard error under
     0.001", is from the one-off fit (0.00088, `findings.md`), not from a CSV, and matches because
     cells of `bias`, `mcse`, `bias_rest` and `kept_from_data` round to 0.001.
     `Coverage 0.942 to 0.966` -> `0.500 to 1.000` leaves the check with no new FAIL.
   - Forms it does not see, each reproduced with no new FAIL: a number with five decimals
     (`0.94212`), a number of 2 or more (`2.345`, `12.345`), a number directly after a code span
     (`` `psi`0.999 ``), any number in backticks.
   - `research/recovery_designs.csv` matches the header's glob and is not read (`:356`).
   - **Rule:** code-check.md "A proxy is not the property"

9. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:174` and
   `data-raw/logs/bayesian_alignment/README.md` ("Why they are kept") — a dated log names
   `git rev-parse HEAD` and nothing says whether the tree was clean. The check is run on a research
   file before that file is committed, so the commit a log names is the parent of the one that
   holds the file; the file's md5 is logged, the code files the anchors read are not. "The record
   that the quotes were on their pages and the rows on their lines at the commit it names" is
   therefore not what the log can show. By reading; no dated log exists yet to compare.
   - **Rule:** none

10. **[severity: fragile]** `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_planted-defects.txt`
    — the log shows what the README says (a clean fixture, then 36 defects, each failing with the
    expected text and no other), with three limits the README does not state:
    - its script md5, `837588e7…`, is the script at `0840ccf`; the script at `715cd8d` is
      `9056c30d…` (`needs_page` lost `should change`, `n_quotes` 0 -> 28, `numbers_other` filled).
      `task_plan.md` has the re-run as an open box, so this is owed, not missed;
    - the runner and the fixture are in no commit ("on copies in the scratchpad", `findings.md`),
      so the re-run the plan owes has nothing to run from, and the README's "what produced these"
      names only the check;
    - several defects were planted in the copy of the script (its `absent`, `every`, `owners` and an
      anchor), where the header line says only "n_quotes set to the fixture's 2".
    - **Rule:** code-check.md "Restore the bug and prove the guard fires"

11. **[severity: fragile]** statements about the check or the file that the code does not bear out:
    - `planning/active/review-plan.md:33`: "The check requires a page on the first four" verdicts.
      Since `715cd8d` it is three (`:62`); `should change` needs none.
    - `planning/active/task_plan.md:213`: "each of the nine planted defects exits 1". The log holds 36.
    - `research/README.md` (new row): "fifty choices, each tied to its line of code, with a verdict
      and a page". Six of the fifty rows cite no page (`optimiser_code`, `gof_chat`,
      `bar_errors_left_out`, `recovery_gof_off`, `design_from_kept_data`, `no_false_positive`), as
      their verdicts allow.
    - `research/bayesian_alignment.md:534-536`: "The check fails when … the code gains a setting no
      row owns, or when a row about what the code does not do stops being true". Findings 5 and 6
      are cases where it does not.
    - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Not findings, for the record

- Guarantee 1 (quotes) held in every form tried here; the quote half was not re-audited beyond its
  use (28 checked, pinned; 0 stray marks).
- Guarantee 4's line and count checks, guarantee 7's listing both ways, and the twelve-row count
  behaved as the log says.
- The settings check's "its row states the value" can be met by any number in the row, but every
  setting it holds today is also pinned by an anchor that is the defining line or by a row with no
  competing number, so no accidental pass was found.
