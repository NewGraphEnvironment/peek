# Code-check round 1: `pk_records_wi()` (#25), branch against origin/main at d13a138

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check-r.md, by heading, 20 read: "Moving prose into a code chunk hides it", "A `data-raw/` script must
  load the source tree", "Tests that silently do not run", "Cross-function consistency for label/string
  normalization", "`$` on a list partial-matches", "as.POSIXct on a Date pins UTC midnight", "as.POSIXct on
  character infers ONE format", "`nzchar(NA)` is TRUE", "`paste()` with a zero-length argument", "Under
  `R CMD check`, tests run from a temp dir", "CSV whitespace: `trim_ws` and `strip.white`", "`sort()` and
  `order()` collate by `LC_COLLATE`", "`kable()` with no `format`", "`match()` treats NA as a matchable VALUE",
  "`data.frame()` recycles a scalar", "A `pkg::` call in a test", "Inside a dplyr verb", "`read.delim()` quotes
  by default", "`ifelse()` with an all-NA test", "knitr and pandoc rewrite a caption". About 78 not read (their
  tools are not in the diff).
- code-check-shell.md: 0 read, 74 not (the diff has no shell code; the only shell is a usage comment).
- code-check-spatial.md, by heading, 2 read: "An offset regex must be anchored to a time", "A reader that
  accepts a UTC offset may not be applying it" (for `wi_time()`; it refuses any offset by its whole-field
  regex, so neither applies). About 108 not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. The other sections judged
  from the index (none applies).

Probes were run in a clone (`<scratchpad>/clone/peek`), never in the repo tree.

## Findings

- **[bug]** R/records-wi.R:218 and :220-223, R/pk_records_wi.R:129-132 — trimming turns a whitespace-only
  label into `""`, not `NA`, and the mapping then takes it as a name. A `common_name` of `" "` (no class, no
  genus) gives a detection with taxon `""`; a `genus` and `species` of `" "` give taxon `" "` (`paste("", "")`).
  Both rows say `detected` 1, pass `pk_records_check()` (it tests `is.na(taxon)` only), and `rec_no_name`
  stays 0, though the help says an image that "names no taxon and no label" is dropped and counted. Probed:
  `read_wi()` with `common_name[7] <- " "; wi_taxon_id[7] <- NA` and `genus[1:2] <- species[1:2] <- " "`
  returns d1's taxa as `[ ]`, `[Odocoileus virginianus]`, `[]`, and `rec_no_name` n = 0. The bundles are known
  to pad these columns ("Batch Upload ", three common names with a trailing space), so a cell of spaces alone
  is the same shape. Setting `""` back to `NA` after each `trimws()` (labels and `placename`) closes it.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[bug]** R/records-wi-checks.R:59-60, :84, :96-98 (fed by R/records-wi.R:173-178 and :218) — the checks,
  documented as never stopping the read, abort with base R's `missing value where TRUE/FALSE needed` (from
  `seen(sum(design))`) in two cases:
  1. a deployment whose `placename` is spaces only: trimmed to `""`, it is a named place, and
     `table(n$placename)[places$placename]` indexes by `""`, which matches no name, so `deployments` is `NA`
     and `design` is `NA`. The same `""` is also the deployment's `site` in the table.
  2. a deployment whose `fuzzed` is empty: `wi_flag()` returns `NA` for it (only a filled value is
     refused), `named <- !dep$fuzzed & !is.na(dep$placename)` is `NA`, and `dep[named, ]` adds an all-`NA`
     row to `n`, which reaches `design` the same way (and `read_fuzzed` would read `NA`).
  Probed: `read_wi(function(x) { x$deployments$placename[2] <- "   "; x })`, the same with `fuzzed[2] <- NA`,
  and a fix setting a place name to `""` (`wi_fixes(c("d2", "placename", "P2", "", "r"))`) all stop there. The
  read stops with a message that names neither the bundle nor the deployment, after the table was built. Either
  stop on these by name in the read (the help's list of what stops it would then gain them) or make them
  rows (an empty `fuzzed` read as not fuzzed, or counted).
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[fragile]** R/records-wi.R:103-106 (and the fixes read at :259) — `utils::read.csv()` keeps its default
  `fill = TRUE`, so a line cut short (a truncated download or unzip) is padded with `NA` and returned as an
  image, with no stop and no check row. Probed: the last line of a written `images.csv` cut to its first 20 of
  32 fields reads silently (`read_rows` still 15 images). The reader's own contract is to stop where the table
  would be wrong; `fill = FALSE` makes such a line stop the read (`line N did not have M elements`), and a
  line with a field too many too.
  - **Rule:** code-check-r.md "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"

- **[fragile]** R/pk_records_wi.R:121-124 with R/records-wi-checks.R:227-228 — `rec_orphan` ("images of a
  deployment deployments.csv lacks, dropped") counts only images that are not blank, since blanks are removed
  before the orphan test. A bundle whose missing deployment took only blank pictures reports `0`, `pass`.
  Probed: one blank image of a deployment `dz` the bundle lacks, with the helper's other orphan moved to d1:
  `rec_orphan` value 0, verdict pass. No other row counts images of a missing deployment, so the bundle's
  inconsistency is reported as absent. Count the orphans over all images (and say "detections" where only
  those are meant), or add a row.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** R/records-wi-checks.R:100-107 — a named place with no coordinates (empty `longitude` and
  `latitude`, which `wi_num()` lets through as `NA`) makes `apply(dm, 1, min, na.rm = TRUE)` return `Inf`
  with the warning "no non-missing arguments to min" for every place when only two exist, and
  `wi_f0(round(q))` warns "NAs introduced by coercion to integer range"; `coord_spacing` then reads
  `NA / NA / NA` with `n` = `Inf`, and `coord_decimals` counts the empty text as "0 decimals". Probed with
  d2's coordinates emptied: three warnings reach the caller from a read whose checks are meant to be rows.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

Checked and found sound (not findings): the midnight-end rule and the outside drop agree with
`pk_records_check()`'s `time` in `[start, end]`; the per-second merge (sum within an image, max across) and its
image key; `wi_time()`'s anchored regex; radix ordering; the empty-image and all-blank paths; an all-fuzzed
bundle and a one-deployment bundle; the helper's `wi_tables()` does not mask the namespace's `wi_tables` under
`load_all()`; the vignette's `stopifnot()` arithmetic (`images - blank == detections + dropped + merged`)
holds because every count it uses is taken after the blank split; the mutation rows' edits match the source.
