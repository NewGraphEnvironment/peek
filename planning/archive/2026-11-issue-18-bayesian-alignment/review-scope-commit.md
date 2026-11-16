# Review of 03a39e7, "Scope the alignment check to occupancy (#18)"

Reviewed 2026-11-16 (UTC) in a detached worktree of 03a39e7, since removed. Line numbers are the file's at
03a39e7. Nothing in /Users/airvine/Projects/repo/peek was changed but this file; `git status` there is clean.

Verdict: the scoping does what the commit says on today's tree and on a second model added the way the next
issue will. No finding is a wrong result today. Five are places where the scope can go quiet later, or where a
statement says more than the code does. All five are `fragile`, none is `bug`.

## Findings

- **[severity: fragile]** data-raw/bayesian_alignment_check.R:655-656 (and the comment at 653-654) — an
  occupancy export can slip out of scope with no failure, because scope is decided by the file the function's
  body was parsed from, and only a filename of length other than 1 is kept in scope. A length-1 name that is
  not a model's file is dropped. Reproduced twice, each ending `PASS`, 23 settings, exit 0, where a new
  default of 0.3 has no row:
  1. appended to R/pk_diag_sample.R (an occupancy file)
     `pk_diag_text <- eval(parse(text = "function(fit, limit = 0.3) limit"))` and `export(pk_diag_text)`:
     `getSrcFilename()` is `<text>`, length 1, so `R/<text>` is not in `model_files` and the export is skipped.
  2. `make_diag <- function() function(fit, limit = 0.3) limit` appended to R/peek-package.R (the file
     `recovery_sources_none` names) and `pk_diag_made <- make_diag()` appended to R/utils.R, exported:
     `getSrcFilename()` is `peek-package.R`, so the export assigned in an occupancy file is skipped.
  The length-0 case is fail-safe, as the comment says: `utils::removeSource(function(fit, limit = 0.3) limit)`
  in the same file gave `FAIL the code has the setting pk_diag_nosrc(limit) (0.3) and no row owns it`.
  So the comment "An export whose file cannot be told stays in scope, so it cannot slip out unowned" holds
  for an absent srcref and not for `<text>`. Narrow fix for case 1: skip only when
  `file.path("R", basename(src))` is a file under R/ and is not a model's; anything else stays in scope.
  Case 2 has no cheap fix and is a limit to state ("defined" means where the function's body is written).
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/bayesian_alignment_check.R:665 — a model named in `models` whose rule is
  not an object called exactly `recovery_rule_<model>` has its rule skipped with no failure:
  `intersect(c("recovery_bar", paste0("recovery_rule_", models)), ls(ns))` drops a name the package lacks.
  Reproduced: `models <- c("occupancy", "multiscale")`, a `tiny_fit` entry for multiscale returning the check
  `optimiser`, a `recovery_sources` entry, `pk_fit_multiscale <- function(y) y`, and the rule written as
  `recovery_rule_multi_scale <- c(sites = 40)`: `PASS`, 23 settings. With the rule named
  `recovery_rule_multiscale` the same tree gives `FAIL the code has the setting
  recovery_rule_multiscale[sites] (40) and no row owns it`, and the check as it stood before the commit
  failed on the misnamed rule too (`recovery_rule_multi_scale[sites] (40) and no row owns it`). For occupancy
  today a renamed rule is still caught, by the four `owners` entries. Fix: `bad()` when a model in `models`
  has no `recovery_rule_<model>`, as the loop below it does for a model with no `tiny_fit` entry.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** data-raw/bayesian_alignment_check.R:683-684 — the new filter
  `flags_csv$check[flags_csv$model %in% models]` reads nothing, silently, when recovery_flags.csv has no
  column called `model` (`NULL %in% models` is `logical(0)`), and the checks the logged run recorded are then
  not asked for. Reproduced: header changed to `"mod","design","check","share"` and one row added,
  `"occupancy","camera_weeks","separation",0`: `PASS`, 23 settings. With the column as it is, the same row
  gives `FAIL the code has the setting check: separation (`separation`) and no row owns it`. Before the
  commit the column was not read, so the row was always seen. Today the column exists (110 rows, all
  `occupancy`) and the small fit returns every check the CSV names, so nothing is missed now. Fix: `bad()`
  when the CSV has no `model` column (and, if wanted, when a model in `models` has no row in it).
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** data-raw/bayesian_alignment_check.R:50-52, 609-613, 621 — the statement of what
  `mentions` reads says more than the code. The header and the comment now say "the models' source files"
  and the failure text "lines of the models' code", but line 609 reads only the files under R/ that the
  model lists. `recovery_sources$occupancy` also lists data-raw/recovery_run.R, which is not read.
  Reproduced: `compare <- function(a, b) a$aic - b$aic` appended to data-raw/recovery_run.R: `PASS`; the same
  line appended to R/utils.R: `FAIL choice aic: 5 lines of the models' code match /aic/, where its row was
  written against 4`. Behaviour did not change with the commit (the old text, "under R/", was exact); the
  wording did. Say "the models' source files under R/", or read the script too (it holds none of the words
  today, so the counts would stand).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/bayesian_alignment_check.R:159-161, 170-171, 639-643 — three comments the
  commit left as they were now say the opposite of the code beside the three it rewrote.
  - 170-171: "An exported `pk_fit_<model>` with no entry here fails, so a new model adds its own." Not so
    now: with an exported `pk_fit_multiscale` and no `tiny_fit` entry the check ends `PASS` (point 2 below).
    It also contradicts the sentence added to CLAUDE.md, that a model's issue decides whether to add itself.
  - 639-643: "every default of every exported function ... of a `recovery_rule_*`". Now the models' exports
    and `recovery_rule_<model>` only.
  - 159-161: "counts the lines of code under R/". Now the models' files under R/.
  - **Rule:** code-check.md "Documentation Staleness"

## What each point showed

Baseline: `MD=research/bayesian_alignment.md Rscript --vanilla data-raw/bayesian_alignment_check.R` ends
`settings: 23 asked of the package, each owned by a row`, `PASS`, exit 0.

1. In scope slipping out. Under `Rscript --vanilla` with `pkgload::load_all()`, `getSrcFilename()` is one
   absolute path for each of the six exports (the session's `keep.source` is FALSE; pkgload keeps srcrefs
   anyway). Length 0 stays in scope and fails for want of an owner (fail-safe). A length-1 name that is not a
   file slips out (first finding). A file listed under another path form (`./R/pk_diag_boundary.R`) fails:
   `owners names the setting pk_diag_boundary(distance), which the code no longer has`, and the package's
   test fails on it too. No export can be defined in data-raw/recovery_run.R, since only R/ is loaded; the
   basename match cannot pull one in from there. An occupancy export in a new R/pk_diag_new.R that no list
   names passes the check (`PASS`, 23), and tests/testthat/test-recovery-bundle.R catches it: its first test
   went from 4 passed, 0 failed on the clean tree to 3 passed, 1 failed (the `expect_setequal` at line 14).
2. Out of scope staying out. R/pk_fit_multiscale.R with `pk_fit_multiscale <- function(y, level = 0.95,
   nsim = 199)` and lines holding `prior` and `aic`, `export(pk_fit_multiscale)`, R/recovery-multiscale.R
   with `recovery_rule_multiscale <- c(sites = 40)`, and a `multiscale = c(...)` entry in `recovery_sources`
   (three shared files and the two new ones): `PASS`, 23 settings. The anchors in R/recovery.R are all above
   line 140, so the new entry moves none. One limit: a second model's export put in a file occupancy also
   lists (R/utils.R) does ask for a row (`pk_fit_multiscale(level) (0.9) and no row owns it`), which is what
   the header says ("defined in one of the model's source files") and narrower than "another model's
   functions ask for no row here".
3. `models <- c("occupancy", "multiscale")`. On the package as it is: exit 1, two failures, each saying why
   (`models names multiscale, which the package's recovery_sources does not list`; `the model multiscale has
   no entry in tiny_fit`). On the tree of point 2: exit 1, six failures (the two tripwires now counting the
   new file, no `tiny_fit` entry, and three settings no row owns).
4. Unloadable (`broken <- function( {` appended to R/utils.R): exit 1, 26 failures, among them `the package
   could not be loaded, so its settings were not read`; nothing passes with an empty scope. `recovery_sources`
   renamed: exit 1, 12 failures, the first `models names occupancy, which the package's recovery_sources
   does not list`; every export is then out of scope and the nine function settings fail as ones "the code
   no longer has" (the bar, the rule and the checks are still read: 14 settings).
5. `python3 data-raw/bayesian_alignment_mutate.py`, run once from the copy (19:04:55 to 19:06:34 UTC): exit
   0, `102 defects, 102 failed as expected; ALL AS EXPECTED`, 55 of 57 failures seen red and the other two
   with their reasons. Afterwards: `git status` clean, `git worktree list` unchanged, no
   `bayesian_alignment_mutate.*` directory left. The two new cases test what they say. "A model named that
   the package does not list" produced both messages. The must-pass case was shown red by hand: the same
   planted tree (R/pk_other.R, exported) run against the check of 03a39e7^ fails three ways (`pk_other(tol)
   (0.5) and no row owns it`, and both tripwires counting R/pk_other.R) and passes at the commit. Its file is
   in no list, not in another model's; point 2 covers the listed form.
6. The statements. CLAUDE.md's sentence is true of the code (points 2 and 3). The sentence added to
   research/bayesian_alignment.md, and its "one of occupancy's exported functions" and "an occupancy fit",
   are true, with the shared-file limit in point 2. The header's THE DENOMINATOR paragraph is true but for
   the first two findings (a function whose body is written elsewhere; a rule not named
   `recovery_rule_<model>`). The header's `mentions` sentence is the fourth finding, and the comments left
   unchanged are the fifth.
