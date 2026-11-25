# Code-check round 2, #25 (branch at 5129620)

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; none of the
  24 headings under the other sections read (no shell, security, YAML or spreadsheet shape in the diff).
- code-check-r.md: 15 headings read: `read.delim()` quotes by default; CSV whitespace
  (`trim_ws`/`strip.white`); as.POSIXct on character; `nzchar(NA)`; `paste()` with a zero-length
  argument; `sort()` and `order()` collate by `LC_COLLATE`; `tryCatch(warning = )` DISCARDS the
  value; `match()` treats NA as a matchable VALUE; `data.frame()` recycles a scalar; `c()`
  dispatches on its first argument; `tryCatch()` nests its handlers; `ifelse()` with an all-NA
  test; `sub()` takes one replacement; `[[` on a named ATOMIC vector; Do not abort inside a
  handler for a warning raised from C++. 117 not read.
- code-check-shell.md: none read (the diff has no shell beyond usage comments); 75 not read.
- code-check-spatial.md: none read (no spatial library; the haversine is plain arithmetic); 98 not read.

Every finding below was reproduced in a clone (`/private/tmp/.../scratchpad/r2/peek`, at 5129620),
with `pkgload::load_all()` and the test helper `helper-wi.R`.

## Findings

- **[severity: bug]** R/records-wi.R:101-117 (`wi_csv_read()`): the round-1 fix (`fill = FALSE`)
  does not stop a file cut inside a quoted field, and the muffled warning hides a quote that
  swallows rows.
  1. A cut inside a quoted field: an `images.csv` from `wi_write()`, its last row cut inside a
     quoted `individual_animal_notes` (`..."1","seen, th`, no closing quote). `read.csv(fill = FALSE)`
     does not error. It warns `EOF within quoted string` and `number of items read is not a multiple
     of the number of columns`, `wi_csv_read()` lets both through as warnings, and the last row comes
     back padded with `NA` (its `fuzzed`, `deployment_fuzzed` and later columns empty).
     `pk_records_wi()` returns a table with that image's detection in it. `images.csv` has quoted
     free-text columns (notes, bounding boxes), so a download cut short often ends inside one. That
     is the case the comment says now stops ("a download or unzip cut short").
  2. A stray unbalanced quote: one `filename` written `IMG"4.JPG` unquoted in a 15-row
     `images.csv`. The reader returns 4 records where it returns 6, and `read_rows` says 10 images,
     not 15. Five rows are gone, and no warning reaches the caller, because the only warning
     `read.table` raises is `incomplete final line found by readTableHeader`, the one
     `wi_csv_read()` muffles. The file did end in a newline: here that message means the quote ran
     to the end of the file during the header scan. The handler matches on the message text, so it
     cannot tell this from the harmless small-table case it was written for.
  The read should stop in both cases: muffle "incomplete final line" only when the file's last
  byte is not `\n`, turn any other warning from the read into a `wi_abort()`, and, as the rule
  says, check the bytes for a stray quote, or check the row count against a quote-aware count of
  records.
  - **Rule:** code-check-r.md "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"

- **[severity: fragile]** R/records-wi-checks.R:170 (reached through R/records-wi.R:318): a
  `fixes` data frame that sets a non-ASCII place name stops the read with `Character encoding must
  be UTF-8, Latin-1 or bytes`. To reproduce: a fixes CSV with `to` = `Árbol` for d1 and d4, read
  with base `read.csv(f, colClasses = "character")` in a UTF-8 locale (`Encoding()` is
  `"unknown"`), passed as `fixes`. `trimws()` keeps the `unknown` mark. `order(at_place$placename,
  at_place$start, method = "radix")` checks only its first key's first non-missing element, so the
  stop depends on which place sorts first. A fixes path is safe, since `wi_fixes_read()` reads it
  with `encoding = "UTF-8"`. A data frame is a documented form of `fixes`, and base `read.csv()`
  is the usual way to make one. The read stops with a message that names neither fixes nor
  encoding. Mark the fixed values' encoding when they are applied (for example `enc2utf8()` on
  `fx$to` where the session is UTF-8), or order the place names from a copy marked `"bytes"`, as
  the rule says.
  - **Rule:** code-check-r.md "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"

- **[severity: fragile]** data-raw/records_wi_compare.R:110-111: the report side of the comparison
  is read through the reader's own code: `peek:::wi_trim()`, which round 1 added in place of
  `trimws()`, and `peek:::wi_blank_labels`. A defect in either moves both sides together. A
  `wi_trim()` that kept `""`, or a missing blank label, would leave `rec_no_name` and the blank
  counts agreeing with the report, and the log would still say "no difference without a cause".
  `research/public.md` and the article both cite that log as the reader's check against real
  tables. Write the report side's trim and blank labels as the script's own literals, with at
  least one value taken from the report's files.
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: fragile]** R/pk_records_wi.R:110: on a `deployments.csv` with a header and no rows,
  `ifelse(is.na(dep$placename), ...)` returns `logical(0)`, so `site` is logical. The read then stops
  in `pk_records_check()` with "`site` must be text", which points at peek's table, not at the
  bundle, which holds no deployment. A stop is right here; the message is not. A `wi_abort()` on a
  bundle with no deployments, or `site` built without `ifelse()`, would say which.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** R/records-wi.R:198 (`wi_is_blank()`): `as.integer(img$is_blank[filled])`
  truncates, so a filled `is_blank` of `0.7` is read as 0 and passes the 0-or-1 check. The help page
  says a filled flag that does not parse stops the read. Reproduced: `is_blank` `"0.7"` on a tapir
  row reads without a stop. Compare the text against `c("0", "1")`, or compare the number with
  `round()`, before coercing.
  - **Rule:** code-check.md "A guard that fails toward pass"
