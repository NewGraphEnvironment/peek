# Review round 3, branch 129 (reviewed at 74b4125)

## Checklist read

- code-check.md: in full for the prose of "One fact derived twice", "A fixture that cannot reach the failure mode", "Restore the bug and prove the guard fires" and "A guard's scope, escape hatches, and remedies"; the other H3 under `## Mechanisms` by index line only (10 of 14 not read in full).
- code-check-r.md: by index; the headings on `Encoding`, `sort()`/`order()` collation, `match()` on NA, `paste()` with a zero-length argument, `identical()`/`==` on strings were checked against probes, not re-read in full (about 150 headings not read in full).
- code-check-shell.md, code-check-spatial.md, code-check-python.md: index only; nothing in the diff touches them (all of their headings not read).
- Probes ran in a scratch `git worktree` of HEAD (removed after), `load_all()` + probe scripts, with `LC_ALL` set to en_US.UTF-8, C and en_US.ISO8859-1. The five test files (`pk_history_times`, `pk_history_build`, `pk_events_group`, `pk_effort_tally`, `pk_history_units`) pass in the session locale (87, 183, 44, 89, 93 passes) and the first four under `LC_ALL=C` and `LC_ALL=en_US.UTF-8`.

## Findings

- **[severity: fragile]** R/pk_history_times.R:291-295 (`text_order()`), reached by `text_rank()` and `history_sorted()` — the mechanism of rounds 1 and 2 is still present in one locale. `match()`/`unique()`/`==` hold two strings equal when they translate to the same UTF-8 text, and `unique()` keeps the first spelling as the class's representative; the sort key is then built from that representative's bytes. The round 2 fix made the key canonical for a string *declared* Latin-1 (converted to UTF-8), but a string of *unknown* encoding in a session whose native encoding is Latin-1 is equal to the Latin-1-declared and the UTF-8 spellings of the same name and keeps its own Latin-1 bytes as the key. In `LC_ALL=en_US.ISO8859-1`, `text_rank(c(unk, lat, "\u0142x"))` gives `2 2 1` and `text_rank(c("\u0142x", lat, unk))` gives `2 1 1` (`unk` = bytes E9 78 unmarked, `lat` the same marked latin1): the name's place against a UTF-8 name beyond Latin-1 depends on which spelling the table meets first. `pk_history_build(visit = 7)` on three one-camera sites in the two row orders returns its rows as `"<U+0142>x", "\u00e9x"` and `"\u00e9x", "<U+0142>x"`. Narrow: it needs a Latin-1 native session (an older Windows R, a Latin-1 Linux session) and a column mixing unmarked native text with UTF-8-marked text beyond Latin-1, and within Latin-1 itself the two byte orders agree. The new `in_both_locales()` runs the session's locale and C only, so nothing exercises it. Remedy: where the session's native encoding is Latin-1 (`l10n_info()[["Latin-1"]]`), treat unknown non-ASCII strings as `latin1` before converting (`enc2utf8()` is correct there, unlike in C); or say in NEWS that the claim is for a UTF-8 or C session.
  - **Rule:** code-check.md "One fact derived twice"

## Mechanism

Three rounds have found one defect, in three places. A text key has two definitions in this code: **equality** (what R's `match()`, `unique()`, `duplicated()` and `==` hold the same, by translating both strings to UTF-8) and **order or group identity** (a key built from the bytes or text of one spelling, the representative `unique()` kept). Wherever the two do not coincide, the result depends on which spelling of a name the table meets first. Round 1: the representative's bytes were the sort key (`text_rank()`). Round 2: the same in `history_sorted()`, and the group key was the text, not the rank (`pk_events_group()`). Round 3: the canonical byte form covers a Latin-1 string by its declared mark but not an unknown-encoding string in a Latin-1-native session, which equality also holds equal to it. The fix that closes the family is one canonical form in `text_order()` for every string `==` can hold equal, and every consumer taking its place from `match()` against that, which is now the structure; the leftover is the Latin-1 native case above. The other half of the family is the pasted keys, where equality is a text the pasting function builds per locale; in a C locale they keep two spellings apart: that is #135.

## Enumeration

Every place in the five files (and `records_unit_key()`, which each of the first four calls) where a text key is sorted, ranked, matched, compared, grouped or pasted. "UTF-8 / C" says what a name spelled Latin-1 and UTF-8 does in each locale, measured by probe where marked P.

| # | file:line | operation | one name held as one, order independent of row order? |
|---|---|---|---|
| 1 | pk_history_times.R:291-295 `text_order()` | the sort key: Latin-1 -> UTF-8, then non-ASCII marked bytes, radix | UTF-8 / C: yes (P). Latin-1 native session, unknown vs UTF-8 text beyond Latin-1: **no, the finding** |
| 2 | pk_history_times.R:304 `text_rank()` | `match()` against sorted distinct | UTF-8 / C: yes for Latin-1 vs UTF-8 (P, tests). Unknown vs UTF-8-marked same bytes in C: two places, #135 |
| 3 | pk_events_group.R:60-63 | sort by ranks of survey, site, taxon | yes (P), UTF-8 and C |
| 4 | pk_events_group.R:66-68 | group key is the pasted ranks, compared `!=` | yes (P), UTF-8 and C; an NA site no longer meets a site named "NA" |
| 5 | pk_effort_tally.R:56-57 | by visit: sort by ranks of survey, site, visit, replicate | yes (P) |
| 6 | pk_effort_tally.R:50 `duplicated(records_unit_key(x))` | which rows are one unit | UTF-8: yes (P). C: a unit whose rows spell the site both ways is two rows (P: `by = "visit"` returned 2 rows for 1 unit). #135 family, but #135 names the day/week keys and `key()`, not `records_unit_key()`, which sits in R/records-columns.R:52 and is also read by `pk_records_check()`, `pk_history_build()` and `pk_history_units()`: add it to #135 |
| 7 | pk_effort_tally.R:80-81 | day/week key pasted and `duplicated()` | UTF-8: yes (P). C: two (P, 14 rows for 7 days). #135 |
| 8 | pk_effort_tally.R:89 | by day/week: sort by ranks | yes (P) |
| 9 | pk_history_build.R:175, 178, 187 | `unique(x$survey)`, `%in%` on taxon | equality only, no order; UTF-8 yes; C unknown vs UTF-8: #135 |
| 10 | pk_history_build.R:183-185 | unit key `records_unit_key()`, `match`, `duplicated` | as row 6; in C the history still came out as one site (P) because the cell is placed by `match()` on the site, not the key |
| 11 | pk_history_build.R:220, 236, 253 | `key()` pasted, then `match()` against pasted rows | UTF-8: yes (P, 1 x 1 x 1). C: #135 |
| 12 | pk_history_build.R:250 | `pair` sorted by `text_rank(site)`, then `match(visit, visits)` | yes (P, test) |
| 13 | pk_history_build.R:240, 294 | `history_fill(...)`, `match(row, rows)` with `rows` from `history_sorted()` | yes: `match()` is the equality, `rows` order comes from row 1 |
| 14 | pk_history_build.R:310-311 `history_short()` | `paste(site, period)` then `match(key, unique(key))` (only with `min_share`) | UTF-8: yes (P). C: not probed to differ in `history_short`, pasted key, same class as #135, not named there |
| 15 | pk_history_build.R:327 `history_sorted()` | `text_sorted(unique(v))` | as row 1 |
| 16 | pk_history_build.R:333-341 `history_order()` | `history_sorted(label)`, `label == l`, `as.numeric(labels)`, `order(earliest, tie)` | order from row 1; `==` is the equality; a Latin-1 label stops at `as.numeric` or not: #135 |
| 17 | pk_history_build.R:255, 236 | row and dimnames written from the first spelling | a label, not a key; not an ordering |
| 18 | pk_history_times.R:129 | `wanted <- text_sorted(unique(d$taxon))` | as row 1 |
| 19 | pk_history_times.R:133-135 | `paste(taxon, site)` then `match(where, unique(where))` | UTF-8: yes. C: two events for one name: #135 family (pasted key), not named there |
| 20 | pk_history_times.R:117, 143, 170, 188-212 | `setdiff`, `match(d$site, pos$site)`, `%in%`, `==`, `duplicated` on site and taxon | equality only: UTF-8 yes; C unknown vs UTF-8: #135 |
| 21 | pk_history_times.R:188, 199, 205 | `text_sorted(...)` to list sites in a message | as row 1 |
| 22 | pk_history_units.R:139-140, 154-156 | `unique(data.frame(...))`, `duplicated` on pasted unit and label | UTF-8: yes. C: `unique.data.frame` pastes its columns: #135 family |
| 23 | pk_history_units.R:174-175, 214, 245, 254 | `match(unit, unique(unit))`, `paste(site, format(period))`, `match(v, unique(v))` | UTF-8 yes; C: #135 family; the label it writes is later sorted by row 1 |
| 24 | pk_history_units.R:188, 247 | `sort()` of numbers, `order(row, piece_start)` | numeric, no text key |
| 25 | records-columns.R:52 `records_unit_key()` | paste of survey, site, visit, replicate | as row 6 |

Nothing in the five files sorts a text key outside rows 1-5, 8, 12, 15, 18 and 21, and all of them go through `text_order()`. Every other row is an equality (`match`, `unique`, `duplicated`, `%in%`, `==`), which is the one definition the fix relies on, or a pasted key (#135 and its family: rows 6, 7, 11, 14, 19, 22, 23, 25 are the same defect in a C locale and none of them differs in a UTF-8 locale by probe). The one place the sort key and the equality can disagree in a UTF-8 or C session is none; in a Latin-1 native session it is row 1.

Checked and fine: `text_rank()` on a zero-length vector, all-NA, NA among strings (NA ranks last, as the old `order()` put it, and now an NA key no longer meets the text "NA" in `pk_events_group()`); the aligned `survey[o]`, `site[o]`, `taxon[o]` in the events' group; `u <- u[o, ]` and `tally[o, ]` with the ranks computed before the dedup row subset (ranks of the dedup'd columns, so equal); the eight re-pointed and ten added mutation edit strings exist once in the file they name (`effort-visit-survey-plain`, `effort-visit-site-plain`, `events-group-pasted`, `rank-marks-column`'s replacement text); `in_both_locales()` restores LC_CTYPE on exit and its second run is the same as the first if `Sys.setlocale()` fails (a vacuous pass, not a false fail); NEWS and the lessons entry say what the code does and limit the claim to a UTF-8 locale.

index, diff and changed files read from file
