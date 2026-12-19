# Task: Backlog move 15: Latin-1 names in the history steps (#140)

**If we do it:** a history builds from a table whose visit or replicate labels are spelled in
Latin-1, and in a C locale a name spelled both in Latin-1 and in UTF-8 stays one name in every
step after the read. **If we never do:** such a label stops `pk_history_build()` with `invalid
multibyte string`, and in a C locale a two-spelling name gives an `NA` where the taxon was
detected and an effort tally that lists one site twice on each day, with no error.

One batch (batch 19) of move 15 of `planning/backlog.md`: one unit key shared by every step after
the read, and the steps' own text keys, fixed with one test-and-mutation chain. Closes #135 (the
measurements). No file here is in a model's recovery sources (they are in
`recovery_sources_none`, `R/recovery.R`), so no logged run. Comes after move 12 (merged, #138)
and before move 13, which edits some of the same steps. The open pull request #128 edits
`R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md`: merge `main` in
first wherever it has merged.

## Decided at the gate

No plan gate in this pane: the coordinator's plan gate (or the owner at the resume) takes the
one open decision below. Decided in the draft, by mechanism:

- **Keys by place, not by pasted text.** A key over several text columns is built from each
  column's `match(v, unique(v))` code, never from the text. `match()` holds a name's Latin-1 and
  UTF-8 spellings as one name in every locale, and `paste()` does not in a C locale. Not
  `enc2utf8()` on its own: it writes text beyond ASCII as escapes in a C locale, and the mutation
  table already plants that as a defect (`times-taxa-enc2utf8`). Same idea as move 12's
  `text_rank()`, which is where `R/pk_history_times.R` already holds two spellings as one rank.
- **A key is a number, built as `match()` of the pasted integer codes** of its columns (never a
  product, which can overflow). A column that can be `NA` gets a code like any value, so a unit
  with no replicate is still one unit. A unit with `replicate = NA` and one with the text `"NA"`
  in one visit were one unit under a pasted key and are two now; the check's
  mixed-replicate rule still reports the visit.
- **A label for a message or a returned name is the first row's own text, written in UTF-8.**
  Measured at the plan (C locale): `paste()` of a Latin-1 first spelling gives the literal text
  `Rivi<e8>re / x` (bytes `3c 65 38 3e`), and `enc2utf8()` of the same string gives the
  characters. So a label is made with `enc2utf8()` on the strings marked Latin-1 only (as
  `text_order()` does), then pasted; text of unknown encoding is left as given. This answers the
  issue's gate question: the first spelling's characters, as `unique()` keeps them, in UTF-8
  where a step pastes them (the `site` of `pk_history_units()`, the history's row names for a
  visit's replicates, a check's message). It is not a fork, since a Latin-1 and a UTF-8
  spelling of one name are the same characters; the owner can still overrule it at the resume.
  A name a step does not paste (the `site` of `visit = "visit"` rows, the dimnames of an array)
  stays as the table has it.
- **One PR, Phase 3 first.** The two mechanisms (a label's number, and a Latin-1 session) are
  independent of the keys, but they are one measured issue and one mutation chain; Phase 3 is
  built and committed first and touches other lines than Phase 2, so a split costs one cut if
  the review of the branch asks for it.
- **A test reaches each fix through the argument that reaches it, in a C locale** (`in_both_locales()`,
  `tests/testthat/helper-records.R`), and the Latin-1 session case in `en_US.ISO8859-1` where
  `Sys.setlocale()` takes it (installed on the machines this was built on; a test skips where it does not).
- **`text_order()` reads text of unknown encoding as Latin-1 where the session is Latin-1**
  (`l10n_info()[["Latin-1"]]`), before it converts to UTF-8. The flag is an argument with that
  default, so a test reaches the branch without the locale and the mutation row does not depend
  on it.
- **`history_order()` takes a label's number from ASCII text only**: `number[ascii] <-
  as.numeric(labels[ascii])` with `ascii <- !grepl("[^\001-\177]", labels, useBytes = TRUE)`; a
  label with a byte beyond ASCII is not a number, so it is `NA` without `as.numeric()` meeting it
  (probed to build the `été` label in a UTF-8 session).

## Phase 1: Tests first, red on `main`

Each test names what it compares: the test of a name's characters compares bytes
(`charToRaw(enc2utf8(x))`), not a message's regexp, which cannot see an escape.

- [x] `git fetch`; if #128 has merged, merge `main` in before touching `R/pk_history_times.R`
- [x] `tests/testthat/test-pk_history_build.R`: (a) a Latin-1 visit label and a Latin-1 replicate
      label build, in the session's own UTF-8 locale (`as.numeric()` errors only there, so
      `in_both_locales()` would make its C pass vacuous): `visit = "visit"`, `"replicate"`,
      `replicate = TRUE`; (b) in a C locale one site spelled both ways is one row with the
      detection kept (the measured `NA`) for `visit = "replicate"` (`key()`) and `replicate = TRUE`;
      (c) `visit = <days>` with `min_share > 0` and two spellings, one row each
      (`history_short()`'s key). Not a test of the `paste(i, period)` match in
      `history_by_days()`: it pastes two numbers, carries no encoding and cannot fail on `main`
- [x] `tests/testthat/test-pk_effort_tally.R`: in a C locale, one site spelled both ways is one site
      on each day (10 rows, not 20), by `day` and by `week` (4 rows on `main`, per the review)
- [x] `tests/testthat/test-pk_records_check.R`: in a C locale, two spellings of one unit count as one
      unit: rows that repeat a taxon at one `time`, a unit that disagrees with itself, a unit that
      says a taxon was both detected and not, and a visit with a `replicate` on some rows and not
      others are each reported, and each message names the unit by the first row's characters
      (compared as bytes of the UTF-8 text)
- [x] `tests/testthat/test-pk_history_units.R`: in a C locale, a site spelled both ways in one unit
      is one unit by every `by`; every returned `site` for one name is one spelling, in UTF-8, and
      a `by` column (`value`) spelled two ways gives one unit one `site`; a unit with two values is
      still refused, and the existing test of text clashes between labels (`"a / b"` and `"c"`
      against `"a"` and `"b / c"`, `test-pk_history_units.R:65`) still passes
- [x] `tests/testthat/test-pk_history_times.R`: in a C locale, one site spelled both ways is one
      `where`, so its detections with an `event` column (or the output of `pk_events_group()`) are
      one event group, with a `sites` table: without an `event` every detection is its own group and
      the test cannot fail. And the Latin-1 session case: `text_order(v, native_latin1 = TRUE)` of
      text made `Encoding<- "unknown"` (a literal `"\xe8"` is already marked Latin-1 in a Latin-1
      session) mixed with UTF-8 names beyond Latin-1 ranks the same in either table order; the same
      through `text_rank()` in `en_US.ISO8859-1`, skipped where `Sys.setlocale()` returns `""`
- [x] Run them on `main`'s code and read each fail for the cause named, not for a typo
      (`NOT_CRAN=true`, one file at a time)

## Phase 2: A Latin-1 label and a Latin-1 session (built first)

- [x] `R/pk_history_build.R`, `history_order()`: a label's number from ASCII text only
- [x] `R/pk_history_times.R`, `text_order(v, native_latin1 = l10n_info()[["Latin-1"]])`: where it is
      true, text of unknown encoding beyond ASCII is marked `latin1` before `enc2utf8()`; the
      comment above it says why and what stays as given. `text_sorted()` and `text_rank()` do not
      pass the flag: they take its default, so only a direct `text_order()` call reaches the
      branch without the locale
- [x] A visit label in Latin-1 sorts as the number-or-text rule says in a UTF-8 and a C locale
- [ ] Re-run the repro of #135's three cases against the branch (UTF-8, C, `en_US.ISO8859-1`) and
      put the three outputs in `findings.md`

## Phase 3: One key by place, for every step

- [x] `R/records-columns.R`: `records_unit_key()` returns each row's unit as a number (the
      `match()` of the pasted integer codes of survey, site, visit, replicate); `records_unit_label()`
      takes the table, a row and a column set (`c("survey", "site", "visit")` for a visit, with no
      replicate; all four for a unit), writes them from that row's text with `enc2utf8()` on
      the strings marked Latin-1, and prints a missing replicate as `NA`, as now
- [x] `R/pk_records_check.R`: `unit`, `pair` (unit and taxon code) and `visit` keys by number; the
      `sub("\002[^\002]*$", ...)` that takes a taxon off a pair goes with the text key; the names
      `differ()` and `mixed` read off `tapply()` are digit strings, so each goes through
      `as.integer()` and then to its first row; every message that names a unit goes through the
      new label (`pk_records_check.R:109,133`); the example unit of a message is now the first
      in table order, not in `tapply()`'s sorted text, so a test that pins an example is read again
- [x] `R/pk_history_build.R`: `ui`, `key()` (the position of the site and of the visit in the sorted
      distinct values, `match()` of the pair) and `history_short()`'s key by number; the `rownames`
      of a visit's replicates written from the first spelling in UTF-8 (`:255`). The
      `paste(i, period)` at `:291` is two numbers and stays
- [x] `R/pk_effort_tally.R`: the day key by the survey's and site's `match()` codes and the day
- [x] `R/pk_history_units.R`: `units_label()` pastes each site's first spelling and each `value`'s
      first spelling (`unique(v)[match(v, unique(v))]`, Latin-1-marked strings through `enc2utf8()`),
      and the `units_cut()` name (`:245`) does the same, so a name's two spellings return one `site`;
      the clash check keeps comparing the label text, now built from first spellings, so the
      clash of `"a / b"` with `"c"` and `"a"` with `"b / c"` stays refused
- [x] `R/pk_history_times.R`: `where` by the taxon's and the site's `match()` codes (`:133`)
- [x] The Phase 1 tests for these pass, and the earlier suites of these six files still do

## Phase 4: Mutation rows and the write-up

- [x] `data-raw/recovery_mutate.R`, re-anchor first: the rows whose exact source the keys rewrite
      stop the script (a source not found exactly once), so each is re-read and re-anchored or
      retired: `history-row-key` (the `key()` paste, meaningless once keys are numbers),
      `effort-surveys-merged`, `history-replicate-start`, and, depending on how the edit is laid
      out, `history-row-visit-label`, `times-event-text-keys` and `rank-latin1-bytes`
      (`effort-per-row` still matches). Then a row for each fix, each noticed by the test file it
      names: `records-unit-key-pasted`, `check-pair-pasted`, `history-key-pasted`,
      `history-short-key-pasted`, `history-order-as-numeric`, `effort-day-key-pasted`,
      `units-label-pasted`, `units-value-pasted`, `units-cut-label-pasted`, `times-where-pasted`,
      `text-order-latin1-branch-removed` (noticed by the flag test, which needs no locale),
      `text-order-flag-default-false` (noticed only where `en_US.ISO8859-1` exists: named in the
      row's `what`); a fix that has no way to be planted is named here and why
- [x] `Rscript data-raw/recovery_mutate.R` first with no id, to see the stale rows stop it, then with
      the ids (from a committed tree, with no run in flight), each noticed; the log to
      `data-raw/logs/recovery_run/<yyyymmdd>_i140_recovery_mutate_latin1.txt`
- [x] `NEWS.md`: a development heading with one bullet (a Latin-1 label builds; a name in two
      spellings is one name in a C locale; a Latin-1 session reads text of unknown encoding as
      Latin-1), derived from the measured outputs, not from the issue
- [x] `research/lessons.md`: the lessons (a key by place; a label from a row; a locale-reaching
      test), under the topic they fit, each ending `(#140, <date>)`; grep `research/` for a
      sentence this changes (`records.md`, `recovery.md`)
- [x] `devtools::document()` if a message or an `@section` changed; `pkgdown::check_pkgdown()`

## Owed at the end (reported, done after merge)

- [x] Say in the report whether move 13 (`planning/backlog.md`) edits any line these keys moved, so
      its plan merges `main` first

## Validation

- [x] Tests pass (`devtools::test()`, with `NOT_CRAN=true`), and `tests/testthat/test-recovery-bundle.R`
      still holds: no file here is in a model's digest
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [x] `python3 data-raw/public_scan.py --only tree` before the archive; the new lines name no host,
      private repo or course
