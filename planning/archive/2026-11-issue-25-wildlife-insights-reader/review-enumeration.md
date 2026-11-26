# Code-check for #25: the enumeration that ended the loop (2026-11-25, at 2eff22f)

Round 2 found a defect inside round 1's fix (`fill = FALSE` missed a file cut inside a quoted
field and a stray quote), so only an enumeration could end the loop. Round 3 named the
mechanism: each guard tested one representation of "missing" or "malformed" rather than the
property. Rounds 3, 4 and 5 enumerated the places that mechanism reaches (41, 60 and 75 places;
tables in review-round3.md to review-round5.md) and found 7, 6 and 3 unhandled. Round 5's
three were one class: round 4's no-break-space fix reached `wi_trim()` and not the other
tests of white space alone.

After round 5's fix, the candidate set for that class is every test of white space or
emptiness in the reader's files:

    grep -n 'trimws\|nzchar\|wi_strip\|wi_trim\|%in% ""\|== ""\|whitespace' \
      R/records-wi.R R/records-wi-checks.R R/pk_records_wi.R data-raw/records_wi_compare.R

15 lines. The source of truth is `wi_space` ("[\\h\\v]"), through `wi_strip()` and `wi_trim()`:

| line | test | on the shared pattern? |
|---|---|---|
| R/records-wi.R:175 | `wi_strip()` definition | is it |
| R/records-wi.R:179-181 | `wi_trim()`: strip, then "" to NA | yes |
| R/records-wi.R:290 | padded place names counted | yes |
| R/records-wi.R:291 | place names trimmed | yes |
| R/records-wi.R:294 | padded labels counted | yes |
| R/records-wi.R:296 | labels trimmed | yes |
| R/records-wi.R:306 | a count written in digits | yes |
| R/records-wi.R:354 | a fix with no reason | yes |
| R/records-wi.R:374 | a drop with a from or a to | yes |
| R/records-wi.R:388 | a fix's empty to | yes |
| R/records-wi.R:393 | a place name fixed to nothing | yes |
| R/pk_records_wi.R:188 | an image id that is no id | yes |
| data-raw/records_wi_compare.R:35 | WI_DATASET set | not data: an environment variable |
| data-raw/records_wi_compare.R:114-115 | the report's labels trimmed | the same pattern, restated on purpose so the comparison does not read through the reader |

Nothing sits outside the shared pattern. The mutation row `wi-space-shared` sets `wi_space` to
ASCII white space and the tests notice it. Every other place in round 5's 75-row table is
handled. The loop ends on this enumeration.

## Kept with no input known to reach them, both toward stopping

- the read.csv warning stop in `wi_csv_read()`: the record grammar, the field counts and the
  supplied final newline leave nothing known to warn;
- the rows-read against records-counted check: round 5 found that carriage-return line ends
  reached it, and those are now refused by name before it.
