# Review round 1: the branch's diff (#162)

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 20 of 142 headings read, 122 not read. Read: "Moving prose into a code chunk hides it
  from tools that scan the document"; "A duplicate knitr chunk label fails the build, and reading the diff
  will not find it"; "Base name shadowing in formal args"; "Cross-function consistency for label/string
  normalization"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one";
  "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "as.POSIXct on
  character infers ONE format for the whole vector"; "`nzchar(NA)` is TRUE — non-empty checks silently pass
  NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`identical()` on two reader
  results tests the reader, not the file"; "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests";
  "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()`
  treats NA as a matchable VALUE, so two unknowns join to each other"; "`expect_false(identical(x, y))`
  cannot fail when the two are different types"; "`data.frame()` recycles a scalar against a zero-length
  column"; "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about
  to delete"; "`c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number"; "`ifelse()`
  with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`sub()` takes one
  replacement, not one per element".
- `code-check-shell.md`: none of 79 headings read; the diff holds no shell.
- `code-check-spatial.md`: none of 103 headings read; the diff holds no spatial code.
- `code-check.md`: 18 of 39 headings read, 21 not read. Read: the prose of the 14 under "Mechanisms";
  "Documentation Staleness"; "An ordered dispatch makes severity ordering load-bearing, and nothing
  enforces it"; "An assertion that matches an interpolated value cannot see the claim around it"; "A
  pluralisation marker takes the quantity of whatever was substituted last".

index, diff and changed files read from file

## Findings

- **[severity: fragile]** NEWS.md:9 — the bullet says the check `time_shared_pictures` "names the pairs of
  deployments that hold a picture of one file name at one second". The code names the first five only
  (`utils::head(pairs$first, 5)`, `R/records-wi-checks.R`), and counts them all; the help says so ("names the
  first five"). A reader with more than five pairs who goes by NEWS would correct five and take the list for
  complete. Probe: a made-up bundle of five deployments that hold one picture reads `10 pairs: e1 / e2 ...,
  e1 / e3 ..., e1 / e4 ..., e1 / e5 ..., e2 / e3 ...`: ten counted, five named. Say that it counts the pairs and
  names the first five. This is a wrong sentence only: `n` and the verdict are right.
  - **Rule:** code-check.md "Documentation Staleness"

No defect was found in the code, the tests, the mutation rows, the help, the article or `research/records.md`.

## What was run

- `wi_shared_pairs()` against a pair-by-pair count written apart from it, on 4,000 random image tables (no
  rows, missing times and names, whole minutes, orphans, repeated rows): no difference; 1,052 had a pair.
- `wi_files_drop()` against a plain statement of decisions 2, 3 and 6, on 4,000 random deployments (mixed
  zeros, two series, missing times, steps back, one run each): the same runs taken and the same rows left
  (1,521), and the same runs refused (2,477). The refusals' messages were not compared there.
- By hand: names that are not ASCII, `%` and braces in a name, a name with no number, equal times, names that
  start again (refused as backwards), a name with a space before it.
- `tests/testthat/test-pk_records_wi.R` alone: 101 tests, none failed, none skipped. The whole suite was not
  run.
- The 159 mutation rows whose id starts `wi-`, not run but checked: no id is used twice, each source string
  stands once in its file, and each edited file parses. Whether each row turns a test red is not shown here.
- The article rendered from a copy with the working copy loaded: every `stopifnot()` held. The two
  comparisons of `again$timestamp`, which is text, with a deployment's `start` and `end` read the text in the
  machine's time zone; they held in every zone of `OlsonNames()`, so this is not a finding.
- The counts in `research/records.md` for #162 agree with `planning/active/findings.md`; the two surveys were
  not read again.
- The lines the diff adds were searched for home paths and host names: none found. Private repository names
  were not searched for.
