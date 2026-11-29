# Code-check round 5 (#26)

Reviewed `branch.diff` (merge-base 101d1b7 to c266985) with the full changed files, knowledge's
`R/fdis_passes.R` and `R/fdis_species.R` at `origin/main` (f0a6cbd0), the first-user repo's `fdis_detect()` at
9f3efd3, the code table and knowledge's files in the scratchpad, and the first-user repo's parquet. Probes were
read-only scripts in the scratchpad (`r5/`); nothing in the checkout was touched but this file.

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Of
  `## Rules that stand alone`, "Documentation Staleness" and "An assertion that matches an
  interpolated value cannot see the claim around it"; 19 other headings not read (security,
  spreadsheets, YAML, URLs, config: not in this diff).
- code-check-r.md, by heading, 16 read: "Read-back shape must match write-back shape";
  "A `data-raw/` script must load the source tree, not the installed package"; "`on.exit()` at a
  script's top level never fires"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the
  name suggests"; "`read.delim()` quotes by default…"; "as.POSIXct on character infers ONE format…";
  "`sort()` and `order()` collate by `LC_COLLATE`…"; "`match()` treats NA as a matchable VALUE…";
  "`ifelse()` with an all-NA test returns a logical vector…"; "`data.frame()` recycles a scalar
  against a zero-length column"; "`paste()` with a zero-length argument returns length ONE…";
  "`nzchar(NA)` is TRUE…"; "`[[` on a named ATOMIC vector with an absent key is an error…";
  "Verify a float-formatting fix in its consumer, not through `as.numeric()`"; "Under `R CMD
  check`, tests run from a temp dir against the INSTALLED package"; "Rscript reads a script as it
  runs…". About 150 headings not read (no tool or shape of theirs in the diff).
- code-check-shell.md: 0 headings read (the diff has no shell beyond a usage comment).
- code-check-spatial.md: 0 headings read (UTM numbers are joined as text; no spatial library).

## Findings

- **[severity: fragile]** data-raw/records_fdis_compare.R:22-23, :141, :143 (and the log line
  "of them in the last binary digit: 143") — the 143 area differences are not "knowledge and
  the first-user repo multiply the same length and width, in two programs". Both programs agree: knowledge
  wrote each area as the correct 17-digit spelling of the same double the first-user repo holds, and R's own
  parser reads that text one unit in the last place off. The difference is made by the reader's
  `utils::read.csv()` / `as.numeric()` (R_strtod), so `pk_records_fdis()` returns `area_m2` one
  ulp from the value knowledge wrote, on 143 of the group's 2,930 passes.
  Measured: on all 143 rows the first-user repo's `area_m2 == fished_length_m * fished_width_m` (143/143); the
  CSV text read with `jsonlite::parse_json()` (C `strtod`, correctly rounded) equals the first-user repo's value
  143/143; read with `as.numeric()` it differs, by exactly 1 ulp, 143/143. Minimal case:
  `as.numeric(sprintf("%.17g", 192 * 2.1)) == 192 * 2.1` is `FALSE` on R 4.5.2.
  Second half, the round 3/4 mechanism again: the excuse `last_digit` is
  `abs(a - b) <= 1e-12 * pmax(1, abs(b))`, a relative tolerance of about 4,500 ulps, and its count
  is printed as "in the last binary digit". The sentence in research/records.md ("143 areas that
  differ in their last binary digit") holds in this run only because I measured every one at 1
  ulp; the script never measures that, and would excuse and label as "last binary digit" a real
  difference in how two programs compute an area, up to 1e-12 relative. The numbers moved by it
  are negligible (1 ulp of a fished area), so nothing downstream is wrong; what is wrong is the
  named cause in the evidence script, and a tolerance standing in for the property it is named
  for. Fixing it means either naming the cause as R's parse (and testing ulp distance, e.g. via
  `writeBin`/bit comparison or a `parse_json` re-read), or reading numeric fields so they round
  correctly.
  - **Rule:** code-check-r.md "Verify a float-formatting fix in its consumer, not through `as.numeric()`" ; code-check.md "A proxy is not the property"

## The mechanism behind rounds 3 and 4

One mechanism: **a test written over a stand-in that coincides with the property only on the
cases the author pictured**. Round 3: `a == b` stands in for "the two agree", which equals it only
when every element has one known value (no NA). Round 4: "holds a pass numbered 3" stands in for
"three passes of method 1", which equals it only when every visit is fished by one method. Round 5's
finding is the same shape: a 1e-12 relative tolerance stands in for "differs in its last binary
digit", and "two programs multiply" stands in for a cause that was never measured. The checklist
names it code-check.md "A proxy is not the property" (and writing.md "State each claim by the
code's definition" for the prose side).

## Every selection, count or claim that stands in for a property, and whether it holds

R/pk_records_fdis.R and its help page:

1. `site` is the UTM point as `%.15g` text, standing for "same point" — holds (UTM parts are whole
   numbers, which parse exactly; 0 of 2,930 sites differ from the first-user repo's).
2. `point` = not `flag_no_utm` and no part missing; help says a flagged visit is its own site —
   holds (the code also makes an unflagged visit with a missing part its own site; the help is
   silent on that, not wrong).
3. `day[sv$flag_junk_date] <- NA`: a visit-level flag standing for "the pass's date is junk" — holds
   (knowledge flags dates per visit; help says "where knowledge flags the date as junk").
4. Every catch row written `detected` 1, standing for "caught" — holds for knowledge's writer, which
   keeps only fish codes with `n_caught > 0` or `NA` (`R/fdis_passes.R`, the `filter(is.na(n_caught)
   | n_caught > 0)`); measured 0 zero-count and 0 non-fish rows in the province file. The reader does
   not refuse either itself; not a defect while knowledge is the only writer.
5. `pass_status != "fish"` gives the no-taxon row, `nfc` 0 and `no_record` `NA` — holds.
6. `fdis_hidden` asks only fish passes, with `catch_status = "fish"` standing for "catch known" —
   holds; help says so ("Only a pass that caught a fish is asked, and as one whose catch is known").
7. The `claimed` guard (present must be caught under its own code) — holds, since `pooled = NULL`
   makes `counts_as` the species alone.
8. Help: "a Dolly Varden caught alone counts as a bull trout absence" — holds (DV's list is empty and
   the BT rule excludes DV when not pooled).
9. Help: an unidentified fish "hides nothing outside them (brook trout, mountain whitefish, the
   suckers)" — holds on knowledge's table: SP and AF do not name EB, MW, CSU, LSU or SU, and none has
   a species group.
10. Help: Dolly Varden and the other char codes "hidden only by a code whose list names `char` (all
    fish, an unidentified fish, trout fry)" — holds: no list names DV, SLV, BT/DV, DV/BT or DVxBT
    directly; AF, SP and TR name `char`.
11. Help: `BT/DV`, `DV/BT` alone read as a Dolly Varden absence — holds (both lists empty).
12. Help, removal paragraph: "`replicate` numbers a visit's passes across all its methods" (held by
    the numbering refusal), "some visits give each pass its own method number" (12 in the group), and
    "keeping only the first method can leave such a visit with one pass" — holds.
13. Help: "It refuses a taxon with any detection whose count is not known, so a catch of unknown size
    anywhere in the table is settled first" — holds for the taxon built; "anywhere in the table"
    reads wider than the code (`pk_history_build()` checks only that taxon's detections). Harmless
    wording, not a finding.
14. Help: "a visit with fewer of them than the others is left out" — holds (`pk_fit_removal()` needs
    every pass of every site).

data-raw/records_fdis_compare.R and its log:

15. `moved %in% sites & !placed %in% group` as "newer placement puts outside" — the one visit has no
    group (`NA`); accepted by design.
16. `last_digit` as "last binary digit", and the header's "two programs" cause — **does not hold as
    a test or as a cause** (finding above); the count 143 happens to be right.
17. `zero_width` as the "width of 0" cause — holds (0 cases); width itself is not compared, and
    nothing claims it is.
18. Section 2 excuses any reader `no_record` against the first-user repo `unknown`, standing for "a pass in a
    visit whose catch is unknown" without reading the visit — holds in this run: both passes
    (87179_3_1_1_1, 89755_1_1_1_1) are in visits knowledge calls `unknown`, and the pairing says the
    same thing either way.
19. Section 3's "only in the first-user repo" excused on a pass only the first-user repo holds — holds.
20. Section 4: the first-user repo's side is `knw_fdis_species()` on the first-user repo's tables, standing for
    `fdis_detect()` — holds: `fdis_detect()` at 9f3efd3 makes that call with the pass KEY as unit and
    the same `catch_status` rule.
21. Section 5: `third` (three or more method-1 passes) and `h[, 1:3]` as "its first three" — holds:
    in the group a visit's lowest method is 1, 2, 3 or 6, a visit with no method 1 is dropped, so
    method-1 passes are replicates 1 to k by the numbering refusal; `spread` holds by its definition.
    `nrow(h)` equals the visits kept, since a visit has one site.

research/records.md, electrofishing section:

22. "every pass of a visit whose catch is unknown already has no catch record" — holds (394 passes in
    unknown visits, all `no_record`).
23. "agrees on every pass's replicate, site, date, fishing time and length … status … every catch …
    every row for WCT, BT, EB and MW" — holds per the log at 76f56f9 (only the log changed since).
24. "143 areas that differ in their last binary digit" — holds as measured here (1 ulp each), not as
    the script measures it; the cause is the reader's parse (finding).
25. "two passes the first-user repo calls `unknown` where the reader writes no record" — holds (item 18).
26. "one visit knowledge's newer placement leaves outside the group" — accepted (no group).
27. "15 rows for EB and MW that the first-user repo writes and the reader does not" — holds (7 EB, 8 MW).
28. "The whole province reads with no refusal: 61,388 passes in 51,587 visits at 41,691 sites" —
    holds per the log.

NEWS.md: "a pass is a repeat … its catch the count a removal fit reads", "A pass with no catch
record is unknown, never zero", "a species a code on the pass could hide gets a row that says
unknown, by knowledge's own rules" — each holds (items 4 to 7).

vignettes/peek.Rmd: "It reads one source so far" and "A camera-trap platform and eDNA results have
no reader yet" — hold. "Two history shapes … (or the catch on each pass, with `count = TRUE`, for a
removal fit)" — holds loosely (that matrix is site-visits by passes, a variant of the first shape);
no failure.

## Triage (session, 2026-11-25)

Reproduced: `as.numeric(sprintf("%.17g", 192 * 2.1)) == 192 * 2.1` is FALSE on R 4.5.2;
province-wide `as.numeric()` reads 1,323 of knowledge's 52,672 area values one unit off, and all
52,672 read correctly rounded (`jsonlite::parse_json()`) equal length times width. Fixed: the
comparison names the cause (R's reading of knowledge's 17-digit text) and measures one unit in
the last place exactly instead of a 1e-12 tolerance; all 143 Elk River differences are exactly
one unit. Shown red: an area planted two units off ends the run with "1 passes whose area
differs". research/records.md states the cause and that the reader's area can land one unit off;
the reader keeps R's reading (base R has no correctly rounded reader, and one unit moves no
result). The help page's "a catch of unknown size anywhere in the table" now says "of that
taxon", as `pk_history_build()` checks only the taxon built. The vignette's "Two history shapes"
bullet stands: a catch per pass is the sites-by-visits shape with counts. Not inside a previous
fix.

The round's enumeration (28 selections, counts and claims, each with a verdict, above) is the
candidate set of the mechanism rounds 3 to 5 share: a test or claim written over a stand-in that
matches the property only on the cases its author pictured. One failed (the area, fixed here),
two held loosely (one fixed, one stands as said), the rest held. With round 3's walk of all 16
equality comparisons, that set ends the loop.
