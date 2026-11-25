# Code-check round 5: peek#25, `pk_records_wi()`

Branch `25-read-wildlife-insights-bundles-into-dete` at e3c8d21, against origin/main d13a138.
I ran the probes from scratch scripts against a clone in the session scratchpad
(`pkgload::load_all()` of the clone), in `en_US.UTF-8` and again under `LC_ALL=C`. I also ran the
reader read-only over the four real bundles on this machine. Nothing in the repo was edited
except this file. R 4.5.2, macOS.

## Checklist read

- code-check-python.md: read in full. The diff has no Python, so nothing in it applies.
- code-check-r.md, by heading, 15 sections read in full:
  - "`read.delim()` quotes by default..." (its `fill` and field-count paragraphs);
  - "CSV whitespace: `trim_ws` and `strip.white`...";
  - "readr crashes R on a byte its declared encoding does not define";
  - "`tryCatch(warning = )` DISCARDS the value...";
  - "`strsplit()` drops a trailing empty field...";
  - "`nzchar(NA)` is TRUE...";
  - "`match()` treats NA as a matchable VALUE...";
  - "as.POSIXct on character infers ONE format...";
  - "`sort()` and `order()` collate by `LC_COLLATE`...";
  - "`tempfile()` lives in the session tempdir...";
  - "`$` on a list partial-matches..." (data frames: every `$` the reader uses names a column
    the read requires, so `[[`'s exact match answers first);
  - "`as.integer("NaN")` is `0`...";
  - "`ifelse()` with an all-NA test...";
  - "Rscript reads a script as it runs...";
  - "A `data-raw/` script must load the source tree...".
- code-check-shell.md, code-check-spatial.md: no headings read. The diff has no shell or
  spatial code.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, skipping table rows and
  evidence blocks. The ones applied below are:
  - "Verification that reads its own output" (the detect step and the explain step must use
    the same predicate);
  - "A fix lands in one of two callers that share a harness";
  - "A guard that fails toward pass" (a comment stating a property is an unexecuted claim);
  - "Zero-length, empty, and unset are three different things".

## Round 4's fixes, verified

| round 4 | now | verified by |
|---|---|---|
| F1 encoding | `validUTF8(lines)` on the bytes, before the grammar | probe: a latin-1 byte stops with "lines are not UTF-8 text". A UTF-8 BOM is valid UTF-8 and passes. In a UTF-8 locale read.csv drops it (names `a`, `b`). Under C it stays on the first name: for a bundle that is `project_id`, which is not read, and a fixes file stops on its columns. A BOM before a *quoted* first header name stops as "a stray quote" (misleading, but it stops) |
| F2 field count | `fields()`: commas outside quotes, plus 1, for each record against the header | probes, all right: a quoted field holding commas; a multi-line quoted field holding commas, with LF and with CRLF; doubled quotes around commas; empty quoted fields; a multi-line quoted header name with a comma. A record one field short or long stops, a multi-line one included. This is sound once the grammar holds: quotes then sit only at a field's edges or doubled, and the regex removes exactly the quoted spans. A 1.6-million-character quoted field takes 123 s, which is read.csv's own quadratic scan (round 4 #15), not `fields()` |
| F3 repeated column | `anyDuplicated(names(out))` | test :734; mutation row `wi-csv-dup-name` NOTICED |
| F4 hour 24 | `([01][0-9]\|2[0-3]):[0-5][0-9]:[0-5][0-9]` | test :743. Also probed: impossible dates (`2021-02-30`, `2021-04-31`, month 00) parse to NA and stop |
| F5 count | `^[0-9]+$` on the trimmed text, after `wi_num` | test :750. Measured on the four real bundles: every filled `number_of_objects` is digits (ranges 1-15, 1-50, 1-14, 1-13), so the rule refuses nothing they write |
| F6 no-break space | `trimws(whitespace = "[\\h\\v]")` | probe: a label or place name padded with U+00A0 is trimmed. Labels whose last UTF-8 byte is 0xA0 (U+00E0, `c3 a0`) come back intact and valid in both locales, because read.csv marks them UTF-8 and PCRE runs in UTF mode. The four real bundles read to the same tables (33,199 / 597,681 / 40,032 / 12,228 rows). Their ASCII-padded and `[\h\v]`-padded label counts are equal (3/3, 52/52, 17,279/17,279, 0/0) |

The round 4 mutation log (`data-raw/logs/recovery_run/20261125_i25_recovery_mutate_wi.txt`)
records all seven new rows as NOTICED.

## Enumeration (place, handled? by what)

Line numbers are at e3c8d21. Rows 1-60 are round 4's places, re-checked. Rows 61-75 are new:
places round 4's fixes created, and places found this round.

| # | place | handled? | by what / why not |
|---|---|---|---|
| 1 | `wi_csv_read` R/records-wi.R:107 file exists | yes | |
| 2 | :112-117 final newline | yes | a property of the bytes; temp copy |
| 3 | :118 NUL | yes | on the bytes |
| 4 | :122 empty file | yes | 0 bytes stops "it is empty"; a lone `\n` stops in read.csv |
| 5 | :119-123 encoding of the text | yes | `validUTF8` per line (round 4 F1 fixed) |
| 6 | :121 `\r` stripped for counting | yes | CRLF, CRLF in a quoted field, CRLF with no final newline |
| 7 | :124-131 records cut where quote parity is even | yes | |
| 8 | :132-136 RFC 4180 grammar | yes | |
| 9 | field count against the header | yes | `fields()` :139-147 (round 4 F2 fixed); see 61-62 |
| 10 | :149-160 any read.csv warning stops | yes | accepted |
| 11 | :163-164 rows read against records | yes | stops; see 72 for the comment above it |
| 12 | `na.strings = ""` | yes | owner's literal-NA rule |
| 13 | UTF-8 BOM | yes | see the verification table |
| 14 | `check.names = FALSE` header names as keys | yes | :161 refuses a repeat (round 4 F3 fixed) |
| 15 | time and memory | yes | unchanged; `fields()` adds a linear pass |
| 16 | `wi_trim` :170-174 | yes | `[\h\v]` (round 4 F6 fixed) |
| 17 | `wi_images_files` :178-192 | yes | |
| 18 | `wi_images_read` :197 header as text | yes | conservative |
| 19 | `wi_parse` :208-213 | yes | |
| 20 | `wi_time` :217-225 | yes | hours to 23, minutes and seconds to 59 (round 4 F4 fixed); impossible dates NA |
| 21 | `wi_num` :228-234, `number_of_objects` :295-301 | yes | finite, then digits only (round 4 F5 fixed). Leading/trailing ASCII space or tab passes both; `\f`, `+2`, `1e2`, `2.0` stop |
| 22 | `wi_flag` :237-242 | yes | |
| 23 | `wi_is_blank` :245-259 | yes | |
| 24 | `deployment_id` as a key | yes | |
| 25 | `placename` trimmed :282 | yes | `wi_trim` |
| 26 | `fuzzed` :283 | yes | |
| 27 | label columns trimmed :287 | yes | `wi_trim`, `[\h\v]` |
| 28 | genus initial :290-291 | yes | on trimmed text |
| 29 | `timestamp`, `number_of_objects` | yes | rows 20, 21 |
| 30 | `class` :302-306 | yes | |
| 31 | `wi_taxon_id`, `labels_new` :309-311 | yes | |
| 32 | `wi_fixes_read` CSV path :328-332 | yes | `wi_csv_read`, so UTF-8, field count and repeated names hold |
| 33 | :340-344 NA to `""`, `enc2utf8` | yes | |
| 34 | :345 `reason` | **partly** | `trimws()` default: a reason that is a no-break space passes (F2) |
| 35 | :346-349 `field` set, duplicate key | yes | |
| 36 | `wi_fixes_apply` :362-363 `match` | yes | |
| 37 | :368-375 `from` against `now` | yes | |
| 38 | :364-366 `drop` with a from or to | yes | |
| 39 | :377 an empty `to` clears the value | **partly** | `nzchar(trimws(to))` with ASCII white space. A no-break-space `to` is kept as text: for `feature_type`, measured as `" "`. Place names are re-trimmed at :382, and dates and coordinates stop on parse (F2) |
| 40 | :378 `wi_num` on a coordinate `to` | yes | |
| 41 | :382 place name re-trimmed | yes | `wi_trim` |
| 42 | `wi_deployments_type` :395-419 | yes | |
| 43 | `wi_dms_res`, `dec()` | partly | accepted (checks only) |
| 44 | checks: coordinate key `format(digits = 15)` | yes | |
| 45 | checks: `table()`/`tapply()` by place name | yes | |
| 46 | checks: `camera_id`, `model` untrimmed | partly | accepted (checks only) |
| 47 | checks: `identified_by %in%`, `species %in%` | yes | trimmed first |
| 48 | site and clash R/pk_records_wi.R:112-119 | yes | |
| 49 | :125 orphans | yes | |
| 50 | :127 `is_blank == 0L` | yes | |
| 51 | :131 taxon | yes | |
| 52 | :136 outside | yes | |
| 53 | `wi_second_merge` :185 second key | yes | |
| 54 | :188-190 image key `usable()` | **partly** | `trimws()` default: an `image_id` of a no-break space is an id, so two images of one second share it and their counts are summed. Measured: count 3 where it is 2 (F2) |
| 55 | :192-200 `tapply` names, `match`, `[` by name | yes | |
| 56 | compare script :50-52 fixes | partly | accepted |
| 57 | compare script :61-62 report tables | yes | `wi_csv_read` |
| 58 | compare script :113-117 trim and blank labels written independently | yes | ASCII `trimws` where the reader trims `[\h\v]`. A no-break space in the report gives a difference that stops the script (a pair count or an NA in `miss()`), never a silent agreement |
| 59 | compare script :118-120 `is_blank == "1"` | yes | |
| 60 | compare script :88-96 dates on text | yes | |
| 61 | `fields()` :139-142, a quoted field with commas, a multi-line record | yes | probes above |
| 62 | :143 `head_text` for a multi-line header | yes | probe |
| 63 | :161 repeated column, the fixes **data frame** path | partly | `fixes[need]` takes the first of two columns of one name. base `data.frame()` and `read.csv()` make names unique by default, and tibble refuses repeats, so only a caller's `check.names = FALSE` reaches it. Not reported |
| 64 | :123 `validUTF8` and the BOM | yes | verification table |
| 65 | :220 `wi_time` regex | yes | |
| 66 | :297 digits-only count, against the real bundles | yes | all four bundles are digits only |
| 67 | :171 `[\h\v]` on non-ASCII text, both locales | yes | probe: `c3 a0` survives under C and UTF-8 |
| 68 | :281 `padded_placename` and :284-286 `padded`, counted with `trimws()` default | **no** | the count and the trim now use different white space, so a no-break space is trimmed and not counted (F1, made by round 4's fix) |
| 69 | :163-164 the rows-against-records guard and its comment at :162 | yes, comment wrong | a file with CR-only line ends reaches it ("2 rows read from 0 records"). Measured. It stops, but the comment says no input reaches it (F3) |
| 70 | read.csv turns a lone `\r` inside a quoted field into `\n` | yes | free text only; edges are trimmed by `[\h\v]`, which includes both |
| 71 | a blank line in the middle | yes | now stops in the field count (test :707) |
| 72 | a lone `\r` in an unquoted field | yes | the field count stops a multi-column file. A single-column file would reach row 69; no bundle table has one column |
| 73 | `$` on the bundle's data frames | yes | every `$` names a column the read requires (`wi_columns_read`), so the exact match answers |
| 74 | the BOM before a quoted first header name | yes | stops, as "a stray quote" (misleading, but toward stopping) |
| 75 | compare script :132 its own time parse of the report | yes | an unparsed time gives NA in `miss()`, which stops the script |

## Findings

- **[low]** R/records-wi.R:281 and :284-286: **round 4's no-break-space fix reached the trim but not
  the count of what was trimmed.** `padded_placename` and `padded` still compare against
  `trimws()` with its default `[ \t\r\n]`. `wi_trim()` (:171) now trims `[\h\v]`. So a label or
  place name padded with U+00A0 is trimmed silently: `read_padded_label` and
  `read_padded_placename` report 0. Measured: `common_name` `"Blank "` and placename
  `"P2 "` give 0 and 0, where the ASCII-space versions give 1 and 1. Checks rows only. None
  of the four real bundles reaches it: their two counts agree. Count with the trim's own
  predicate, for example `sum(!is.na(v) & !v %in% wi_trim(v))`, or hold the white-space pattern
  in one constant.
  - **Rule:** code-check.md "Verification that reads its own output" ("A check's detect step and
    its explain step must use the same predicate"), and "A fix lands in one of two callers that
    share a harness"
- **[low, unreached]** R/pk_records_wi.R:188, R/records-wi.R:345 and :377: **three other tests of
  "white space alone means nothing" still use ASCII white space**, where the round-4 rule
  (`wi_trim`'s comment: "a cell of spaces alone says no more than an empty one") now counts a
  no-break space as space. Measured:
  - `usable()`: an `image_id` of `" "` is taken as an id. Two images in one second that
    share it are one image, so their counts are summed. The tapir second's `count` is 3, where
    an id of `" "` gives 2. This one reaches the detection table.
  - `wi_fixes_read`: a `reason` of `" "` is accepted as a reason.
  - `wi_fixes_apply`: a `to` of `" "` does not clear the value. `feature_type` comes back as
    `" "` in `attr(x, "deployments")`. A place name is re-trimmed at :382, and dates and
    coordinates stop on parse.

  No bundle measured has such a value. One white-space pattern shared by all five places closes
  this and F1 together.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness", and "Zero-length,
    empty, and unset are three different things"
- **[low]** R/records-wi.R:162: **the comment says no input is known to reach the
  rows-against-records guard, and a file with CR-only line ends reaches it.** Measured:
  `"a,b\r1,2\r3,4"` stops with "2 rows read from 0 records". The whole file is one physical line,
  so it is one record that passes the grammar and the field count, while read.csv takes `\r` as a
  line end. The guard does its job: it stops rather than read a file it has not checked. But no
  test or mutation row holds it, the message ("0 records") does not tell the user what is wrong,
  and the comment invites deleting it as dead code. With the guard deleted, a CR-only file would
  read correctly, so the cost of the wrong comment is small. The only harmful input found is a
  single-column file with a lone `\r` in a field (an extra row), and no table here has one column.
  Reported because the accepted item ("two guards no known input reaches") rests on this claim.
  For the other guard (the read.csv warning stop), no input reaching it was found.
  - **Rule:** code-check.md "A guard that fails toward pass" ("A comment stating a property is an
    unexecuted claim... execute it over the population it quantifies over")

Round 4's six fixes are sound, and none introduced a wrong table:
- the field count is right on quoted commas and on multi-line records;
- the UTF-8 check passes a BOM, which is valid UTF-8;
- the `[\h\v]` trim leaves non-ASCII labels intact in both locales;
- the digits-only count refuses nothing the four real bundles write.

The one defect the fixes introduced is F1 (a checks count). F2 is the same widening not carried
to three sibling tests.
