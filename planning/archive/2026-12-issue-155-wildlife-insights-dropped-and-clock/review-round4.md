## Checklist read

- code-check-python.md: in full (no Python in the resolution).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" and "Do not edit files a long test run is reading". 22 of 39 headings not read.
- code-check-r.md, 12 headings: "Inserting a helper between a roxygen block and its function rebinds `@export`", "A duplicate knitr chunk label fails the build, and reading the diff will not find it", "Moving prose into a code chunk hides it from tools that scan the document", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone", "as.POSIXct on character infers ONE format for the whole vector", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other". 126 of 138 not read.
- code-check-shell.md, 2 headings: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question". 75 of 77 not read.
- code-check-spatial.md: none of 103; the resolution touches no spatial code.

index, diff and changed files read from file

## Clean

No issues found.

## What was checked

Measured at 2545409, in a clone.

- **Only the four conflicted files differ from git's own merge.** No conflict marker is left in them.
- **Nothing added by either side is missing.** Each side's added lines were compared by count with the result. Five are absent, all explained:
  - the two header lines of `data-raw/recovery_mutate.R` and the two `**Verified:**` lines of `research/records.md`, each pair joined into one line that carries both sides' content;
  - the branch's "and count the same without an offset", in the bullet where main's text was taken whole.
  - No line of more than 12 characters that a side removed has come back.
- **NEWS.md:** against main it only gains the branch's two bullets, under the development heading. The 0.7.0 section is main's, unchanged.
- **Mutation table:** 921 rows, which is 849 at the base plus 40 from the branch and 32 from main. Ids are unique and none is missing. Every edit's source is found exactly once in its merged file, every planted file parses, and every row names a test file that exists. There are 116 `wi-*` rows, 40 of them `wi-dropped-*` or `wi-shift-*`, as the log README says. The section order matches the header comment. The rows were not run.
- **man/ and NAMESPACE:** regenerating them with roxygen2 7.3.3 changes nothing.
- **Names:** no top-level name is defined twice in `R/` or in the test helpers, no test title repeats in the reader's test file, and no chunk label repeats in the article.
- **The article's code** runs from top to bottom against the merged source, every `stopifnot()` included. The one error is the one it shows on purpose (`pk_history_times()` on a table with no offset). The article was not rendered.
- **The two features together:** with the reset clock fixed, the weekly history is the same with an offset of -6, without one, and from the untouched bundle. The dropped rows keep their reason, side and gap; their times move by the offset, except the orphan's, as documented.
- **Sentences on UTC days, the cameras' clock, the offset and the dropped rows** in NEWS.md, `research/records.md`, `research/lessons.md`, both articles, the roxygen text and code comments were read against the merged code. None is false. "Read with the offset, histories, units and effort count UTC days" is in the released 0.6.0 section, where it was true.
- **Private text** in the resolved passages: searched by reading for home paths, host names and private repository names. Nothing found.

Not run, by instruction: the test suite, the mutation rows and the article render.
