## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "## Mechanisms" (table rows skipped). Of "Rules that stand alone", Security and Spreadsheets: 0 read, 24 not (no tool or shape in this diff).
- code-check-r.md: "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". 5 read, the rest not.
- code-check-shell.md: 0 read (the diff has no shell).
- code-check-spatial.md: 0 read (nothing spatial in the diff).

Method: the mutation list parsed (not grepped) at the merge base `7a9f862`, `93a36af`, `8b2998a`, `115ab9c` and HEAD; the full-run log and the by-id log at `51552a4` read line by line; `tests/testthat/test-recovery-bundle.R` read in full. Nothing was run in the checkout. `recovery_mutate.R` was not sourced.

## Findings

- **[fragile]** data-raw/recovery_mutate.R:3720-3721 and research/recovery.md:1921-1922: both describe the test the widened row exists to turn red by a paraphrase, "the richness bundle's record of its standard designs". That paraphrase fits a different test better than the right one.
  - The test that was white at `115ab9c`, and that the row now turns red, is "the richness bundle was built from the designs, the fit and the checks as they are now" (test-recovery-bundle.R:70, the fingerprint test). It is in the full log's list of 16 and on a `red:` line in the by-id log.
  - The test whose name is about the bundle's standard designs is "the richness bundle says where it came from, and every standard design in it meets the bar" (test-recovery-bundle.R:147). That test was **not** white in the full run: it is not among the 16, so some other row held it. That makes "the bundle's record of its standard designs was held by none" false if read as this test.
  - The widened row does **not** turn the line-147 test red: it is on the by-id log's list of 28 tests that stayed white.
  - The comment tells the next reader to judge this row by its `red:` lines, because three digest tests go red whatever is planted. A reader who looks there for the test about "standard designs" finds it missing and decides the row failed. A reader who accepts any red bundle line takes the digest tests as proof.
  - The fix: name the test by the exact name the `red:` line prints. `progress.md` already says it rightly: "the fingerprint of the standard designs".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a remedy is code the caller will run; a restatement names its population by what a sibling assertion catches).

- **[fragile]** research/recovery.md:1922: "since any edit to a source reddens the digest test" is wrong twice, as the evidence shows.
  - The edit turns two digest tests red, not one. The by-id log at `51552a4` has red lines for both "the richness bundle was built from the code as it is now" and "the range bundle was built from the richness estimate and its script as they are now". The range digest is `recovery_code_digest("richness", ..., script = richness_range.R)` (test-recovery-bundle.R:330).
  - Not every edit moves the digest. test-recovery-bundle.R:43-45 holds that "a comment and a blank line do not move it".
  - For a mutation row, whose edit always changes code, the conclusion still stands. The sentence's "the" and "any" do not.
  - The comment at recovery_mutate.R:3720 ("Any edit ... moves the code digest") copies the wording of #35's comment at :1965. It is true of any code edit, and every mutation edit is one.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement names its population by count and by universal quantifier).

## Mechanism

Round 6's two findings have one source. The mutation table was edited after the measurement that reports on it: `51552a4` added a row and widened another after the `115ab9c` run. The paragraph then described both states in one place without checking each count and each verdict again against the final tree.

- A count taken from the old table ("70 rows") stayed in the text after the table grew.
- A row's NOTICED stood in for "a test catches this defect". NOTICED is only "some test in the named files failed", and `test-recovery-bundle.R` holds tests that fail on every code edit to a source.

The rules are code-check.md "The probe is broken before the world is" ("Write the numbers last, against the final tree") and "A proxy is not the property".

Round 7's finding repeats the mechanism one step on. The fix identifies the test by a paraphrase rather than by the name the harness prints. The paraphrase is a stand-in that a neighbouring test, line 147, matches better.

## Enumeration

| # | place | claim | verdict | evidence |
|---|---|---|---|---|
| 1 | research/recovery.md:1895 | Richness added 71 rows | holds | parse: 466 rows at the merge base, 537 at HEAD, 71 ids new |
| 2 | :1895 | 70 before the whole table, one after | holds | parse: 70 new at `8b2998a` and at `115ab9c`, 71 at HEAD; the one is `rich-range-theirs-resamples` |
| 3 | :1896-1898 | rows on what it added to every model's code | holds | the 4 non-`rich-` ids inside the block (rows 366-436): `backend-version-unasked`, `point-held-to-coverage`, `point-any-bias`, `scale-unknown` |
| 4 | :1902 | 66 of the first 67 noticed at `93a36af` | holds only counting the earlier model's row | parse: 532 rows at `93a36af`, 66 new. No committed log. `progress.md:52` says "67 rows for richness ... and the one stale row", which the parse contradicts (66 + 1). Not in this diff |
| 5 | :1909 | 7 of 7 at `8b2998a` | unverified | no committed log; recorded in `progress.md:75`; 4 rows were added between `93a36af` and `8b2998a`, plus changed rows, so 7 is consistent |
| 6 | :1912 | at `115ab9c`, all 536 noticed | holds | log header commit `115ab9c`, 536 mutations; log line 2701 "536 of 536" |
| 7 | :1912 | NOTICED proves the defect (the mechanism's second axis) | holds for all 21 rows that run `recovery-bundle` | full log: 20 of the 21 have at least one red test that is not a digest test. `bundle-hard-moved` is red only by the occupancy digest, which is its intended guard (test-recovery-bundle.R:120-121, "A change only a hard design ... exercises is the digest's to catch") |
| 8 | :1913 | 4 hours 10 minutes | holds | 17:19:57Z to 21:30:28Z = 4:10:31 |
| 9 | :1913 | on the Apple M4 Max | holds by record | the log carries no machine; `progress.md:175` records it |
| 10 | :1915 | 420 of 436 tests | holds | log line 2703 |
| 11 | :1915-1918 | 16 white; 14 = 2 + 2 + 1 + 8 + 1; richness's simulator among the eight | holds | the 16 listed at log lines 2704-2719; the eight same-seed tests counted |
| 12 | :1918 | the other two richness's, each got a row | holds | white: the richness fingerprint test and "the smaller run draws the resamples..." |
| 13 | :1919 | No richness row ran the bundle's tests | holds at `115ab9c` | parse at HEAD: the only richness row with `recovery-bundle` is `rich-design-coverage-truth`, widened in this diff |
| 14 | :1919-1920 | the bundle's record of its standard designs was held by none | **finding 1** | the line-147 test was not white; the white one is line 70 |
| 15 | :1921 | any edit to a source reddens the digest test | **finding 2** | two digest tests go red; a comment or blank-line edit moves neither (test :43-45) |
| 16 | :1921 | as #35's first row is | holds | `machine-no-cpu`, first after the #35 header (recovery_mutate.R:1965-1970), tests `recovery$\|recovery-bundle` |
| 17 | :1922-1923 | nothing changed the resamples; a test holds it to iNEXT's default | holds | R/recovery-richness.R:75; test-recovery-richness-designs.R:47-50; full log, white |
| 18 | :1924 | at `51552a4` both turn their test red | holds | by-id log: `rich-range-theirs-resamples` turns "the smaller run draws..." red; `rich-design-coverage-truth` turns the line-70 test red. The log is not committed, like the earlier by-id claims |
| 19 | recovery_mutate.R:3549-3554 | new row's edit and `what` | holds | `resamples = 50L,` occurs once (line 75; the harness's uniqueness check passed at `51552a4`); `what` matches the edit |
| 20 | recovery_mutate.R:3720-3721 | comment: the `red:` lines must name the record of the standard designs | **finding 1** | as row 14 |
| 21 | recovery_mutate.R:3731 | filter `recovery-richness-designs\|recovery-bundle` | holds | among the test stems, it matches only those two files; the by-id baseline ran 34 tests = 10 + 24 |
| 22 | planning/active/task_plan.md:355 | box ticked: the list was read, each test has a reason or a row | holds | rows 11-12 |
| 23 | task_plan.md (other) | "the four mutation rows that quote ... R/recovery.R" | not reached by this diff | a decision text, not re-measured |
| 24 | planning/active/progress.md:173-185 (in the diff) | "now runs the bundle tests (the fingerprint of the standard designs)"; counts | holds | names the right test; the counts match the log |
| 25 | NEWS.md | no count of rows, tests or mutations | not reached | folded-line grep |
| 26 | CLAUDE.md | "211 minutes at 338 rows" | not reached; tied to peek#11 | historical |
| 27 | CLAUDE.md | "a row ... names the tests that must notice it" | holds as written | it does not claim NOTICED proves the `what` |
| 28 | vignettes/richness.Rmd | counts of designs and surveys | not reached | each is computed from the bundle under `stopifnot()`; the article makes no mutation-table claim |
