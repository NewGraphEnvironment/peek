# Code-check round 2 (#26), branch against 101d1b7

## Checklist read

- code-check-python.md: headings only. The diff has no Python, so none of the nine applies.
- code-check-r.md, by heading. Read in full: `ifelse()` with an all-NA test; `data.frame()` recycles a scalar against a zero-length column; `paste()` with a zero-length argument; `match()` treats NA as a matchable VALUE; CSV whitespace; `read.delim()` quotes by default; as.POSIXct on character infers ONE format; `sort()` and `order()` collate by `LC_COLLATE` (including the radix and unmarked-encoding paragraph); A `pkg::` call in a test; `nzchar(NA)` is TRUE. Checked against the index line only: A `data-raw/` script must load the source tree; Under `R CMD check`, tests run from a temp dir; Tests that silently do not run; Inserting a helper between a roxygen block and its function. About 115 headings not read (none names a tool this diff uses).
- code-check-shell.md and code-check-spatial.md: not read. The diff has no shell, git or spatial code.
- code-check.md: read the prose of the Mechanisms H3s ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property" in full; the rest by first paragraph). Rules that stand alone and Security: index only.

## What was checked, and found sound

- **Round 1's zero-length fixes are complete.** Every `data.frame()` in `R/pk_records_fdis.R` either has columns all derived from `p`, `pc` or `empty` (built with `rep()`), or is reached only after a guard that makes them non-empty: `fdis_hidden()`'s `units` (`catch_status = "fish"`) sits after `if (!length(fish) ...) return(none)`, and its final frame (`detected = NA_integer_`) after `if (!nrow(hid)) return(none)`. A non-empty `fish` forces a non-empty `pc`, because the refusals require a catch row on every fish pass. All three `ifelse()` calls have tests that cannot be NA (`point`; `is.na(...)`; `pass_status`, which is refused when NA) and are wrapped in `as.character()` / `as.integer()`. `paste()` for `at_point` returns `character(0)` when every argument is zero-length, because `sprintf()` does too.
- **Date fix.** The anchored `^[0-9]{4}-[0-9]{2}-[0-9]{2}$` together with the `is.na(as.POSIXct(...))` test refuses trailing text and impossible days (`2010-02-30`, `2010-13-01`). The only other date parse is `day <- as.POSIXct(..., format=)`, which comes after the refusal and returns NA (never an error) for a junk-flagged string. Numbers: `as.numeric()` takes surrounding whitespace and hex (`"0x10"` reads as 16). knowledge never writes either, so this is not a defect.
- **Measured on the logged province files** (sha256 925c7156… for passes, the same as the log): no pass outside a junk-flagged visit has a year outside 1950 to 2022, so the visit-level `flag_junk_date` lets no junk pass date through. 211 visits have more than one pass date, and their passes keep their own dates.
- **Numbering refusal.** It sorts the same way knowledge's `knw_fdis_passes()` does (radix, by `site_visit`, then `method_number`, then `haul_or_pass`, NA last), so a missing `method_number` numbers the same on both sides.
- **No duplicate (pass, taxon) rows.** knowledge marks a taxon `blocked` only where it is not `present`, and with `pooled = NULL` it is present only where its own code was caught. So the hidden rows cannot repeat a caught row, and the `claimed` guard cannot fire on knowledge's current rules.
- **Repository checks.** `records-columns.R` is in `recovery_sources_none`, so the new `records_readers` moves no digest. `_pkgdown.yml` selects `starts_with("pk_records_")`. knowledge is a public repo. stats and utils are in Imports. Probes run in a scratch worktree, since removed: `taxa = character(0)`, an NA date in a visit that is not junk, all passes without fish, and a zone written as "11.0" are each read correctly.

## Findings

- **[severity: fragile]** data-raw/records_fdis_compare.R:163-164 and :172-180 — The script is meant to count and name each difference it finds. Two comparisons can produce NA instead, and the script then stops on `if (NA > 0)` inside `explain()`, or on `if (any(...))` at line 178, with "missing value where TRUE/FALSE needed".
  - **Section 2 (line 163).** For a pass that is only in the reader, `theirs_status` is NA. Then `ours_status == theirs_status | (ours_status == "no_record" & theirs_status == "unknown")` is `NA | FALSE`, which is NA. So "passes only in the reader", which line 115 counts and names, can never reach the summary: the script dies in section 2 first.
  - **Section 3 (lines 175-176).** For a catch whose count is known on one side and NA on the other (a sentinel one pipeline kept and the other did not), `m$count_ours == m$count_theirs | (is.na(...) & is.na(...))` is NA. `ifelse()` then sets `cause` to NA, `table()` drops it, and lines 178-180 stop on that NA rather than reporting "count differs".
  - **Effect.** The script fails loudly, never toward a pass, but with a message that names no pass and no cause. The logged ELKR run met neither case.
  - **Fix.** Make both comparisons NA-safe, as `differ()` at line 128 already is (`d[is.na(d)] <- TRUE`): `%in%`, or `!is.na(x) & x == y`.
  - **Rule:** none

Nothing else found in R/pk_records_fdis.R, R/records-columns.R, R/recovery.R, the tests, the helper or the new mutation rows.

## Triage (session, 2026-11-25)

Real. Fixed: section 2 compares status only on passes both sides hold (the others are counted
in section 1), and section 3's count comparison is NA-safe. Shown red on planted copies of the
inputs: an Elk River catch made unknown on one side ends the run with "1 catch rows that differ
on a pass both hold"; a pass renamed so only the reader holds it ends it with "1 passes only in
the reader" and "1 passes only in the first-user repo, still in the group". Not inside round 1's fix.
