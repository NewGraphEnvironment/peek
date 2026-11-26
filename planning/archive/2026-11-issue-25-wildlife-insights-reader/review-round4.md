# Code-check round 4: peek#25, `pk_records_wi()`

Branch `25-read-wildlife-insights-bundles-into-dete` at 1787543, against origin/main d13a138.
Probes ran from scratch scripts against a clone under the session scratchpad
(`pkgload::load_all()` of the clone). Nothing in the repo was edited except this file. R 4.5.2,
macOS, `en_US.UTF-8` unless a row says `LC_ALL=C`.

## Checklist read

- code-check-python.md: read in full. There is no Python in the diff, so nothing applies.
- code-check-r.md, by heading, 14 sections read in full: "`read.delim()` quotes by default, so a `"`
  in a field silently swallows rows"; "CSV whitespace: `trim_ws` and `strip.white`..."; "readr
  crashes R on a byte its declared encoding does not define" (for the encoding question; readr
  is not used); "`tryCatch(warning = )` DISCARDS the value..."; "Do not abort inside a handler for a
  warning raised from C++..." (read.csv's warnings come from C, not C++, and the connection is
  closed by read.table's own `on.exit`, so it does not apply); "`strsplit()` drops a trailing
  empty field..."; "`nzchar(NA)` is TRUE..."; "`match()` treats NA as a matchable VALUE...";
  "as.POSIXct on character infers ONE format..."; "`sort()` and `order()` collate by
  `LC_COLLATE`..."; "`tempfile()` lives in the session tempdir..."; "`paste()` with a zero-length
  argument..."; "`identical()` on two reader results..."; "`ifelse()` with an all-NA test...".
- code-check-shell.md, code-check-spatial.md: no headings read, since the diff has no shell or
  spatial code.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, skipping table rows and
  evidence blocks. The most relevant were "A proxy is not the property", "One fact derived
  twice" (the rows-against-records count) and "Zero-length, empty, and unset are three
  different things".

## Round 3's fixes, verified

| round 3 | now | verified by |
|---|---|---|
| F1/F2 muffle keyed on English text | the final newline is supplied on a temp copy, and every warning stops | probe: CRLF and LF files with no final newline read the right row counts; the mutation rows and the test at test-pk_records_wi.R:631 |
| F3 balanced stray quotes | the byte grammar per record | probe: one stray quote, two stray quotes and an unclosed quote at EOF all stop; a 20,000-field record with a stray quote is refused in 0 s (no backtracking blow-up) |
| F4 image key | `usable()`: NA, `""`, spaces and `"NA"` are no id | code read; the test at :677; mutation row `wi-key-usable` |
| F5 fixes file reader | `wi_fixes_read()` calls `wi_csv_read()` | code read; the test at :671 |
| F6 empty `to` | NA, by `nzchar(trimws(to))` | code read; the test at :697 |
| F7 comparison script fixes | `wi_csv_read()`, with `dataset` required | code read (data-raw/records_wi_compare.R:50-51) |

## Enumeration (place, handled? by what)

Every value read from text and then coerced, trimmed, compared or used as a key, and every guard
that decides on a representation. Line numbers are at 1787543.

| # | place | handled? | by what / why not |
|---|---|---|---|
| 1 | `wi_csv_read` R/records-wi.R:107 file exists | yes | |
| 2 | :112-117 final newline | yes | a property of the bytes; a temp copy, unlinked `on.exit` |
| 3 | :118 NUL | yes | checked on the bytes |
| 4 | :120-122 empty file | yes | 0 bytes stops "it is empty"; a lone `\n` stops in read.csv ("no lines available") |
| 5 | :119-120 `rawToChar` then `strsplit` without `useBytes`: the encoding of the text | **no** | not tested as a property, and the outcome depends on the locale (F1) |
| 6 | :121 `\r` stripped | yes | CRLF, CRLF with no final newline, and CRLF inside a quoted field all read right. Lone-`\r` line ends are refused by the count (:150) |
| 7 | :123-128 records cut where quote parity is even | yes | this matches the true record split exactly when every record passes the grammar, since quotes then sit only at a field's edges or doubled. Embedded LF, embedded CRLF and an embedded blank line all read right |
| 8 | :131-135 RFC 4180 field grammar | yes | quotes. A space before an opening quote is refused (RFC-invalid, conservative) |
| 9 | field count of each record against the header | **no** | the grammar does not count fields. `fill = FALSE` stops a line short or long by one, except where every data row has one field more than the header: read.table then takes column 1 as row names and shifts every column left, with no condition (F2) |
| 10 | :137-148 any read.csv warning stops | yes | accepted, a guard that no known input reaches |
| 11 | :149-150 rows read against records counted | yes | a lone `\r` inside an unquoted field (2 rows from 1 record) stops. A trailing blank line (`\n\n` or `\r\n\r\n`) or a blank line in the middle also stops, as "1 rows read from 2 records": read.csv skips blank lines and the byte count keeps them. That refuses a near-valid file and never passes a wrong one; no bundle measured has one. Not reported |
| 12 | :140 `na.strings = ""` | yes | a quoted `""` is NA too; the literal `"NA"`, quoted or not, stays text (owner decision, `wi-csv-literal-na`) |
| 13 | UTF-8 byte-order mark | yes | R drops it in a UTF-8 locale (probe: names `a`, `b`). Under C it would stay on the first name: for a bundle that is `project_id`, which is not read, and a fixes file stops on its columns |
| 14 | :140 `check.names = FALSE`: header names used as keys | **no** | a repeated column name is not refused, and `$` and `[[` take the first copy. No export measured writes one (F3, low) |
| 15 | time and memory on a large file | yes | synthetic 174 MB images.csv (500,000 rows, quoted, JSON `bounding_boxes`, no final newline): `wi_csv_read()` 8.7 s against 1.9 s for a bare read.csv, with a peak RSS of 2.0 GB for the process. The grammar's regex is linear: 0.1 s on a 2-million-character quoted field, where read.csv itself takes 124 s (read.csv's own scan is quadratic in a field's length, and it is not new code). Not reported |
| 16 | `wi_trim` :156-160 | yes | `trimws` then `""` to NA. Only ASCII whitespace counts (see #27) |
| 17 | `wi_images_files` :166-177 `as.integer(sub())` | yes | gaps, repeats and overflow all stop on the sequence test |
| 18 | `wi_images_read` :183 header compared as text | yes | conservative |
| 19 | `wi_parse` :194-199 | yes | a filled value that does not parse stops |
| 20 | `wi_time` :203-210 | partly | the whole-field regex, then strptime. strptime reads `HH` = 24 as midnight of the next date, so an end written `2021-04-15 24:00:00` becomes 04-16 00:00:00, which the midnight rule then widens to 04-16 23:59:59, one day too far (F4, unreached) |
| 21 | `wi_num` :213-219 `as.numeric` | partly | non-finite values stop; a negative count stops in `pk_records_check()`. A non-whole `number_of_objects` (`2.5`) and hexadecimal (`0x10` is 16) pass into `count` (F5, unreached) |
| 22 | `wi_flag` :222-227 | yes | anything but true or false, in either case, stops |
| 23 | `wi_is_blank` :230-244 | yes | exactly `"0"` or `"1"` before `as.integer` |
| 24 | `deployment_id` as a key (deployments, images, fixes) | yes | a repeat stops; an NA id stops in `pk_records_check()`; a padded image id is an orphan, counted |
| 25 | `placename` :266-267 | yes | padded count, then `wi_trim` |
| 26 | `fuzzed` :268 | yes | `wi_flag` |
| 27 | label columns :269-272 trimmed | partly | ASCII whitespace only. A `common_name` of `Blank` followed by a no-break space (U+00A0) is not a blank label: with `is_blank` empty, as most bundles leave it, the image becomes a silent detection of the taxon "Blank ". Its `wi_taxon_id` is known, so `labels_new` does not report it either (F6, unreached) |
| 28 | genus initial :275-276 | yes | on trimmed text |
| 29 | `timestamp`, `number_of_objects` :277-278 | see #20, #21 | |
| 30 | `class` :279-283 | yes | trimmed, then the regex or the blank codes |
| 31 | `wi_taxon_id` and `labels_new` :286-288 | yes | reported, not read differently; radix sort |
| 32 | `wi_fixes_read` :305-309 CSV path | yes | `wi_csv_read` (round 3's fix) |
| 33 | :317-321 NA to `""`, `enc2utf8` | yes | |
| 34 | :322 `reason` | yes | after NA is folded, so `nzchar(NA)` cannot pass |
| 35 | :323-326 `field` set, the duplicate key | yes | a field holds no space, so the paste is unambiguous |
| 36 | `wi_fixes_apply` :339-340 `match` | yes | `""` matches no id, because a bundle's empty id is NA |
| 37 | :345-352 `from` against `now` | yes | one representation of empty on both sides. A numeric `from` in a data frame (`-120.5` against `-120.50`) stops, the safe direction |
| 38 | :342 `drop` with a `from` or a `to` | yes | |
| 39 | :354 an empty `to` clears the value | yes | round 3's fix. A `to` of the literal text `"NA"` is text, by the owner's literal-NA rule |
| 40 | :355 `wi_num` on a coordinate `to` | yes | |
| 41 | :359 place name re-trimmed | yes | |
| 42 | `wi_deployments_type` :372-396 | yes, except #20 | missing start or end stops; the midnight rule reads the parsed value |
| 43 | `wi_dms_res`, `dec()` on the coordinate text | partly | accepted: a trailing space counts as a decimal (checks only) |
| 44 | checks: `fuzzed %in%`, coordinate key `format(digits = 15)` | yes | one `format()` call per vector, so equal values give equal strings |
| 45 | checks: `table()` and `tapply()` indexed by place name | yes | `[` by name is exact; NA places are excluded |
| 46 | checks: `camera_id`, `model` untrimmed | partly | accepted: spaces count as a value (checks only) |
| 47 | checks: `identified_by %in%`, `species %in% "sapiens"` | yes | trimmed first |
| 48 | `pk_records_wi` site and clash R/pk_records_wi.R:112-119 | yes | |
| 49 | :125 orphans, `%in%` | yes | |
| 50 | :127 `is_blank == 0L` | yes | the integer rule is never NA |
| 51 | :131 taxon `paste(genus, species)` | yes | both trimmed |
| 52 | :136 outside | yes | on parsed times, never NA |
| 53 | `wi_second_merge` :185 second key `format(t, scientific = FALSE)` | yes | one call, so the padding is consistent; whole seconds |
| 54 | :188-190 image key | yes | round 3's fix (`usable()`) |
| 55 | :192-200 `tapply` names, `match`, `[` by name | yes | exact |
| 56 | compare script :50-52 fixes | partly | `wi_csv_read`, `dataset` required. A `dataset` cell that differs from `WI_DATASET` by a space selects zero fixes, shown only as "fixes given: 0". A date fix missed this way then surfaces as a difference with no cause, so the script still errors. Not reported |
| 57 | compare script :61-62 report tables | yes | now through the new `wi_csv_read` |
| 58 | compare script :113-117 trim, blank labels written independently | yes | |
| 59 | compare script :118-120 `is_blank == "1"` with NA | yes | NA reaches `miss()`'s `if`, which errors loudly |
| 60 | compare script :88-96 dates by `tapply(min, max)` on text | yes | a format difference is counted unexplained, and the script errors |

## Findings

- **[low]** R/records-wi.R:119-120: **the text's encoding is not tested, so a file that is not
  UTF-8 gives a different outcome in each locale.** In a UTF-8 locale, `strsplit()` without
  `useBytes` turns the whole text into one `NA`, with the warning "input string 1 is invalid in
  this locale". The grammar then fails, and the read stops as "1 records hold a quote that is
  neither around a field nor doubled inside one". Measured on a 3-line file with the latin-1 byte
  0xE9: the reader sends the user looking for a stray quote that is not there. A fixes CSV saved
  by Excel as "CSV (Comma delimited)" is windows-1252, so an accented place name in it gets this
  message. Under `LC_ALL=C` the same bytes are split, pass the grammar, and are read with
  `encoding = "UTF-8"`. Measured: the example bundle with 0xE9 in a `deployment_id` reads to a
  full table. No wrong count follows, but the table carries invalid UTF-8. The test that
  separates the cases is `validUTF8(text)` before the split (or `useBytes = TRUE` on the split),
  with a message naming the encoding.
  - **Rule:** code-check.md "A proxy is not the property"
- **[low]** R/records-wi.R:131-150: **the field count of each record is not held to the header,
  and read.table's row-names rule lets a header one field short through with every column
  shifted.** Where every data row has one field more than the header (for instance, a trailing
  comma on each data row and not on the header), read.csv takes the first column as row names
  with no condition. The rows equal the records, so `wi_csv_read()` returns the shifted frame.
  Measured: `p,deployment_id,x` over `P,D1,v,` returns p = `D1`, deployment_id = `v`. A fixes
  file the same way returns deployment_id = `feature_type`, field = `Trail game`. On every path
  traced, the shift is stopped later only because of where the columns happen to sit:
  - with one deployment, `latitude` receives a date ("does not parse");
  - with one image, `is_blank` receives `identified_by`;
  - in a fixes file, `reason` comes back NA, or the deployment named is unknown;
  - with more than one row, the repeated `project_id` makes read.csv stop ("duplicate
    'row.names'").

  One path reaches output: a one-camera `cameras.csv` reads, and `equip_model` reports `0 of 1`
  with the model shifted out (a checks row only). The property the comment states, "every line
  of the file is accounted for as a record", holds; "each record's fields are its columns" is
  not tested. Counting the fields outside quotes per record on the bytes, against the header's
  count, would close it.
  - **Rule:** code-check-r.md "`read.delim()` quotes by default, so a `"` in a field silently
    swallows rows" (its `fill` paragraph on the field count), and code-check.md "A proxy is not
    the property"
- **[low, unreached]** R/records-wi.R:140 (`check.names = FALSE`) and :252: **a repeated column
  name in a header is not refused.** `$` and `[[` read the first copy and `%in%` reports the
  column present. No export measured writes one; one that did would read whichever copy comes
  first, with no word.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" (one name
    for two columns is "only nominally the same")
- **[low, unreached]** R/records-wi.R:203-210 together with :386-387: **`24:00:00` is a second way
  to write the end of a date, and it is read one day late.** strptime accepts hour 24
  (measured: `2020-01-01 24:00:00` becomes `2020-01-02 00:00:00`). That passes the whole-field
  regex, the midnight rule then sees `00:00:00`, and the end becomes 2020-01-02 23:59:59, adding a
  day of effort. No bundle measured writes it. Refusing an hour of 24 in `wi_time`'s regex
  (`[01][0-9]|2[0-3]`) closes it.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Ask what the producer writes for
    'missing'"): here, one end-of-date written two ways
- **[low, unreached]** R/records-wi.R:213-219 (`number_of_objects`): **`wi_num` tests "a finite
  number", where the property is "a count".** `2.5` reaches `count` as 2.5, and `0x10` as 16.
  `pk_records_check()` refuses only a negative value. No bundle measured writes either.
  - **Rule:** code-check.md "A proxy is not the property"
- **[low, unreached]** R/records-wi.R:156-160 and :272: **only ASCII whitespace is trimmed.** A
  label padded with a no-break space (U+00A0) keeps it. For `Blank` or `No CV Result` with
  `is_blank` empty, the image becomes a detection of the taxon `Blank `, and nothing reports
  it: the label's `wi_taxon_id` is known, so it is not in `labels_new`. The padded labels round 1
  measured were ASCII spaces. `trimws(x, whitespace = "[\\h\\v]")` covers both.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

No finding blocks round 3's fixes. Each one verified, and the new grammar is sound for what it
checks: it matches RFC 4180 quoting, it is linear on long and failing records, and it handles
CRLF and embedded newlines. The two findings in the new code are the two properties it does not
check: the text's encoding and each record's field count.
