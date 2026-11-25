# Code check, round 1: branch 26-read-electrofishing-passes-into-detectio (diff against 101d1b7)

## Checklist read

- code-check-python.md: in full (none of it applies: the diff has no Python).
- code-check-r.md: read by heading. Sections read: "`data.frame()` recycles a scalar against a zero-length column", "as.POSIXct on character infers ONE format for the whole vector", "`read.delim()` quotes by default, so a `"` in a field silently swallows rows", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other". The rest (about 200 headings) checked against the index lines only. From the index alone, these were checked against the code and found not to apply: paste zero-length, `$` partial match, local_mocked_bindings floor (no `.package =`, and testthat >= 3.1.7 is declared), data-raw loads the source tree (the comparison script calls `pkgload::load_all()`), and pkg:: in tests (knowledge is in Suggests).
- code-check-shell.md: read by heading. No sections read in full: the diff has no shell code beyond a usage comment.
- code-check-spatial.md: read by heading. No sections read in full: UTM numbers are only pasted into a site name. None of the spatial tools are used.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the table rows. "Rules that stand alone" checked against the index only.

## Findings

- **[severity: bug]** R/pk_records_fdis.R:175 (and :161 for the no-pass case). The reader dies inside `data.frame()` on valid knowledge-shaped input when nothing in it was caught.
  - **Case (a):** `fdis_pass_catch.csv` has no rows and every pass is `nfc` or `no_record`. Then `caught <- data.frame(row = at, taxon = pc$species_code, detected = 1L, count = pc$n_caught, ...)` puts the scalar `detected = 1L` beside zero-length columns.
  - **Case (b):** `fdis_passes.csv` is header-only. Then `unit <- data.frame(survey = survey, ...)` puts the scalar `survey` beside zero-length columns. The `time = as.POSIXct(NA_real_)` scalar in the final `cbind()` at :186 would fail the same way.
  - **Reproduced:** in a detached worktree at HEAD. The helper's tables, cut to visits 2_1_1, 3_1_1 and 6_1_1 (no fish), with `pass_catch` emptied, give `Error in data.frame(row = at, taxon = pc$species_code, detected = 1L, ...): arguments imply differing number of rows: 0, 1`. A header-only passes file gives `arguments imply differing number of rows: 1, 0` from the `unit` constructor.
  - **Why it matters:** knowledge's per-pass files cut to a watershed group or a set of visits, as `data-raw/records_fdis_compare.R` itself does, can hold passes with no catch at all. The reader should return those passes' no-taxon rows (0 or NA). Instead it stops with a message that names none of the reader's own rules. The whole-province run cannot reach this case, so the Elk River comparison does not test it.
  - **Fix:** build `caught` with `detected = rep(1L, length(at))`, `survey = rep(survey, nrow(p))` in `unit`, and `time = rep(as.POSIXct(NA_real_, tz = "UTC"), nrow(rows))` in the final bind. Alternatively, return an explicit 0-row table first.
  - **Rule:** code-check-r.md "`data.frame()` recycles a scalar against a zero-length column" ; code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** R/pk_records_fdis.R:250 (also :159). The refusal of "a `date` that is not a date" uses `as.POSIXct(p$date, tz = "UTC", format = "%Y-%m-%d")`. `strptime` ignores trailing characters, so the guard does not refuse a value like `"2010-08-01junk"` or a typo such as `"2010-08-011"`; it reads both as 2010-08-01. Reproduced on the helper's tables: with `date[1] <- "2010-08-01junk"` the reader returns a table with start 2010-08-01 and no refusal. knowledge's `write_csv` of a `Date` always writes plain ISO, so files knowledge wrote are not affected. The refusal is what stands between a hand-edited or other-tool file and a wrong date, and it fails toward pass. Anchoring the shape (`grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", p$date)`) before parsing closes it.
  - **Rule:** code-check-r.md "as.POSIXct on character infers ONE format for the whole vector" ; code-check.md "A guard that fails toward pass"

No other issues. Checked and found sound:
- passes are numbered the way `knw_fdis_passes()` numbers them: radix order, NA last.
- `stray` and the missing-catch refusals.
- knowledge's `present` status needs the code caught on the pass, so hidden rows cannot repeat a caught row, given no pooling.
- no flag can be NA, both in knowledge's output and after `fdis_typed()`.
- `ifelse()` tests that cannot be NA once the refusals have run.
- the comparison script's `paste(only_peeking, rep(sp, each = ...))` crossing, and its empty case.
- the new mutation rows.
- the bundle test's `records_readers` listing.
- no private repo is named in public text (man page, NEWS, vignette; knowledge is public).
