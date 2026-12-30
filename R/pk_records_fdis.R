#' Read electrofishing passes into detection records
#'
#' Reads the per-pass electrofishing tables the knowledge package writes from the provincial
#' FDIS export, and returns the detection-record table: one survey unit per pass, a replicate
#' of its site visit. knowledge parses the export once and keeps the passes of the visits it
#' keeps; peek reads what it wrote, so the rules for which code counts as which species stay
#' in one place.
#'
#' @section What a row is:
#' A pass is a replicate of its site visit, numbered by method and then haul, as knowledge
#' numbers it (`pass_index`). The site is the visit's UTM point, written as
#' `zone_easting_northing`, so two visits at one point are one site; a visit knowledge flags
#' as having no usable point (`flag_no_utm`) is its own site, named by its site visit. `start`
#' and `end` are both the pass's date, at midnight UTC, and are missing where knowledge flags
#' the date as junk (`flag_junk_date`). `effort` is the fishing time, in seconds (`s`).
#'
#' Each species code caught on a pass is a row with `detected` 1 and the number caught as
#' `count`, which is `NA` where the count was a sentinel (caught, number unknown). A pass where
#' only "no fish caught" was recorded is one row with no taxon and `detected` 0. A pass with no
#' catch record is one row with no taxon and `detected` `NA`: it was fished, and what it caught
#' is not known.
#'
#' @section A species a code hid:
#' Where a code caught on a pass could be a species (an unidentified fish, cutthroat trout not
#' given to species, a char code that could be bull trout), that species was not assessed on
#' that pass, and the reader writes a row for it with `detected` `NA`. Which codes hide which
#' species is decided by `knowledge::knw_fdis_species()` from the code table given in `codes`,
#' run on each pass as its own unit, with no pooling of Dolly Varden into bull trout: a Dolly
#' Varden caught alone counts as a bull trout absence, as knowledge counts it where it does not
#' pool. Only a pass that caught a fish is asked, and as one whose catch is known.
#'
#' Three consequences of those rules are worth knowing before a history is read. They hold from
#' knowledge 0.22.0, with the code table of that version; before it, fewer species were hidden.
#'
#' * A fish nobody identified (`SP`, `AF`) hides every species: with `taxa` left at its default,
#'   its pass has a row for every fish code in the table.
#' * Any other code outside the chars hides only what its list in the table names. A whitefish
#'   not given to species (`WF`) hides mountain whitefish and no other whitefish, and a sculpin
#'   or a sucker not given to species (`CC`, `SU`) hides nothing, so the species it may have been
#'   reads as absent there.
#' * A char given as either of two species, as a hybrid or with no species (`BT/DV`, `DV/BT`,
#'   `DVxBT`, `SLV`) hides both bull trout and Dolly Varden. A bull trout caught alone counts as
#'   a Dolly Varden absence, as a Dolly Varden caught alone counts as a bull trout one.
#'
#' Species codes are kept as the source wrote them. A names file is joined by the caller.
#' [pk_records_pool()] reads several codes as one species, such as bull trout, Dolly Varden and
#' the codes that could be either. Name those codes too: a pass that caught only a code left out is
#' not a detection of the pool.
#'
#' @section The columns kept:
#' Beyond the table's columns, each row keeps its pass's `KEY` (the export's identifier),
#' `method_number`, `haul_or_pass`, `fished_length_m`, `fished_width_m`, `area_m2` and
#' `flag_effort_sentinel`. A visit fished by more than one method keeps all its passes, and
#' `method_number` says which is which: which passes form one closed population, for a removal
#' estimate, is the caller's choice.
#'
#' @section From the table to a removal fit:
#' `pk_history_build(x, taxon, visit = "replicate", count = TRUE)` gives each site visit's
#' catch on each pass. It refuses a taxon with any detection whose count is not known, so a
#' catch of that taxon of unknown size anywhere in the table is settled first. [pk_fit_removal()] needs a
#' catch on every pass of every site, so the passes that form one closed population are
#' chosen first, by `replicate` and `method_number`, and a visit with fewer of them than the
#' others is left out. `replicate` numbers a visit's passes across all its methods, and some
#' visits give each pass its own method number, so keeping only the first method can leave
#' such a visit with one pass.
#'
#' @param passes Path to knowledge's `fdis_passes.csv`: one row per pass of a kept site visit.
#' @param pass_catch Path to knowledge's `fdis_pass_catch.csv`: one row per pass and species
#'   code caught.
#' @param sites Path to knowledge's `fdis_sites.csv`: one row per kept site visit, with its UTM
#'   point, watershed group and year.
#' @param codes Path to knowledge's species-code table, `fdis_species_codes.csv`.
#' @param survey The name of the dataset, written in `survey`. One string.
#' @param taxa The species codes to write a row for where a code hid them. `NULL`, the
#'   default, is every code the code table classes as a fish. Each must be one of those. Codes
#'   caught are written whatever `taxa` says.
#'
#' @return A detection-record table (see [pk_records_check()], which it passes), with the
#'   columns above after the table's own.
#'
#' @seealso [pk_records_check()], [pk_records_pool()], [pk_history_build()], [pk_fit_removal()]
#' @export
#' @examples
#' if (requireNamespace("knowledge", quietly = TRUE)) {
#'   # two passes at one site visit, written as knowledge writes its files
#'   dir <- tempfile("fdis")
#'   dir.create(dir)
#'   path <- function(f) file.path(dir, f)
#'   write <- function(x, f) utils::write.csv(x, path(f), row.names = FALSE, na = "")
#'   write(data.frame(
#'     KEY = c("1_1_1_1_1", "1_1_1_1_2"), site_visit = "1_1_1", pass_index = 1:2, n_pass = 2L,
#'     method_number = 1L, haul_or_pass = 1:2, date = "2010-08-01", fishing_time_s = c(600, 550),
#'     fished_length_m = 100, fished_width_m = 5, area_m2 = 500, flag_effort_sentinel = FALSE,
#'     pass_status = "fish", flag_nfc_conflict = FALSE
#'   ), "fdis_passes.csv")
#'   write(data.frame(
#'     KEY = c("1_1_1_1_1", "1_1_1_1_1", "1_1_1_1_2"), site_visit = "1_1_1",
#'     species_code = c("BT", "CT", "BT"), n_counted = c(10, 1, 4), n_measured = 0L,
#'     n_caught = c(10, 1, 4), flag_count_sentinel = FALSE, flag_counts_lt_measured = FALSE
#'   ), "fdis_pass_catch.csv")
#'   write(data.frame(
#'     site_visit = "1_1_1", watershed_group_code = "ELKR", utm_zone = 11, utm_easting = 600000,
#'     utm_northing = 5500000, year = 2010L, flag_no_utm = FALSE, flag_junk_date = FALSE
#'   ), "fdis_sites.csv")
#'   write(data.frame(
#'     code = c("BT", "CT", "WCT"), catch_class = "fish", species_group = c("char", NA, NA),
#'     blocks_absence_of = c(NA, "WCT", NA)
#'   ), "fdis_species_codes.csv")
#'
#'   x <- pk_records_fdis(
#'     path("fdis_passes.csv"), path("fdis_pass_catch.csv"), path("fdis_sites.csv"),
#'     path("fdis_species_codes.csv"), survey = "example"
#'   )
#'   # cutthroat on the first pass could be westslope cutthroat, so WCT is unknown there
#'   x[c("site", "visit", "replicate", "taxon", "detected", "count")]
#'
#'   # the catches on each pass, as a removal fit takes them
#'   pk_history_build(x, taxon = "BT", visit = "replicate", count = TRUE)
#' }
pk_records_fdis <- function(passes, pass_catch, sites, codes, survey, taxa = NULL) {
  for (arg in c("passes", "pass_catch", "sites", "codes")) {
    path <- get(arg)
    chk::chk_string(path, x_name = paste0("`", arg, "`"))
    if (!file.exists(path)) chk::abort_chk("`", arg, "` names no file: ", path, ".")
  }
  chk::chk_string(survey)
  if (!is.null(taxa)) {
    chk::chk_character(taxa)
    chk::chk_not_any_na(taxa)
  }
  if (!fdis_knowledge_installed()) {
    chk::abort_chk(
      "`pk_records_fdis()` needs the knowledge package, for the rules on which codes hide which species: ",
      "pak::pak(\"NewGraphEnvironment/knowledge\")."
    )
  }

  p <- fdis_read(passes, "passes", c(
    "KEY", "site_visit", "pass_index", "method_number", "haul_or_pass", "date", "fishing_time_s",
    "fished_length_m", "fished_width_m", "area_m2", "flag_effort_sentinel", "pass_status"
  ))
  pc <- fdis_read(pass_catch, "pass_catch", c("KEY", "site_visit", "species_code", "n_caught", "n_measured"))
  s <- fdis_read(sites, "sites", c(
    "site_visit", "watershed_group_code", "year", "utm_zone", "utm_easting", "utm_northing", "flag_no_utm",
    "flag_junk_date"
  ))
  cd <- fdis_read(codes, "codes", c("code", "catch_class", "species_group", "blocks_absence_of"))

  p <- fdis_typed(p, "passes", integer = c("pass_index", "method_number", "haul_or_pass"),
                  number = c("fishing_time_s", "fished_length_m", "fished_width_m", "area_m2"),
                  flag = "flag_effort_sentinel")
  pc <- fdis_typed(pc, "pass_catch", number = c("n_caught", "n_measured"))
  s <- fdis_typed(s, "sites", integer = "year", number = c("utm_zone", "utm_easting", "utm_northing"),
                  flag = c("flag_no_utm", "flag_junk_date"))
  fdis_refuse(p, pc, s, cd)

  fish_codes <- cd$code[cd$catch_class %in% "fish"]
  taxa <- if (is.null(taxa)) fish_codes else unique(taxa)
  not_fish <- setdiff(taxa, fish_codes)
  if (length(not_fish)) {
    chk::abort_chk(
      "`taxa` must be codes the code table classes as a fish; these are not: ", paste(not_fish, collapse = ", "), "."
    )
  }

  # one row of unit columns per pass
  sv <- s[match(p$site_visit, s$site_visit), ]
  point <- !sv$flag_no_utm & !is.na(sv$utm_zone) & !is.na(sv$utm_easting) & !is.na(sv$utm_northing)
  day <- as.POSIXct(p$date, tz = "UTC", format = "%Y-%m-%d")
  day[sv$flag_junk_date] <- NA
  # written in full, so a point a CSV writer shortened ("6e5") is the same site as one it did not
  at_point <- paste(fdis_number(sv$utm_zone), fdis_number(sv$utm_easting), fdis_number(sv$utm_northing), sep = "_")
  unit <- data.frame(
    survey = rep(survey, nrow(p)),
    site = as.character(ifelse(point, at_point, p$site_visit)),
    visit = p$site_visit, replicate = as.character(p$pass_index), start = day, end = day,
    effort = p$fishing_time_s, effort_unit = as.character(ifelse(is.na(p$fishing_time_s), NA_character_, "s")),
    stringsAsFactors = FALSE
  )
  extra <- p[c("KEY", "method_number", "haul_or_pass", "fished_length_m", "fished_width_m", "area_m2",
               "flag_effort_sentinel")]

  # what each pass caught
  at <- match(pc$KEY, p$KEY)
  caught <- data.frame(row = at, taxon = pc$species_code, detected = rep(1L, length(at)), count = pc$n_caught,
                       stringsAsFactors = FALSE)
  # a pass with no fish: "no fish caught" says 0, no record says unknown
  empty <- which(p$pass_status != "fish")
  nothing <- data.frame(row = empty, taxon = rep(NA_character_, length(empty)),
                        detected = as.integer(ifelse(p$pass_status[empty] == "nfc", 0L, NA_integer_)),
                        count = rep(NA_real_, length(empty)), stringsAsFactors = FALSE)
  hidden <- fdis_hidden(p, pc, sv, cd, taxa)

  rows <- rbind(caught, nothing, hidden)
  rows <- rows[order(rows$row, rows$taxon, method = "radix", na.last = FALSE), ]
  no_time <- rep(as.POSIXct(NA_real_, tz = "UTC"), nrow(rows))
  x <- cbind(unit[rows$row, ], time = no_time, rows[c("taxon", "detected", "count")], extra[rows$row, ])
  rownames(x) <- NULL
  pk_records_check(x)
}

# Whether knowledge can be called: a function of its own, so a test can say it cannot.
fdis_knowledge_installed <- function() requireNamespace("knowledge", quietly = TRUE)

# A number as text in full, never in scientific notation: 600000, not 6e+05.
fdis_number <- function(v) sprintf("%.15g", v)

# One of knowledge's CSVs, every column as text and an empty field as missing, refused when it
# lacks a column the reader needs.
fdis_read <- function(path, arg, needs) {
  x <- utils::read.csv(path, colClasses = "character", na.strings = "", check.names = FALSE)
  lacks <- setdiff(needs, names(x))
  if (length(lacks)) {
    chk::abort_chk("`", arg, "` (", basename(path), ") lacks ", paste0("`", lacks, "`", collapse = ", "), ".")
  }
  x
}

# Columns made whole numbers, numbers and TRUE/FALSE, refusing a value that is not one.
fdis_typed <- function(x, arg, integer = character(), number = character(), flag = character()) {
  wrong <- function(col, ok) {
    if (any(!ok)) {
      chk::abort_chk(
        "`", arg, "` holds a `", col, "` that is not ", c(integer = "a whole number", number = "a number",
                                                          flag = "TRUE or FALSE")[[names(ok)[1]]],
        ", for example \"", x[[col]][!ok][1], "\"."
      )
    }
  }
  for (col in c(integer, number)) {
    v <- suppressWarnings(as.numeric(x[[col]]))
    ok <- is.na(x[[col]]) | !is.na(v)
    if (col %in% integer) ok <- ok & (is.na(v) | v == round(v))
    wrong(col, stats::setNames(ok, rep(if (col %in% integer) "integer" else "number", length(ok))))
    x[[col]] <- if (col %in% integer) as.integer(v) else v
  }
  for (col in flag) {
    # in any case: arrow writes `true` where readr writes `TRUE`
    ok <- toupper(x[[col]]) %in% c("TRUE", "FALSE")
    wrong(col, stats::setNames(ok, rep("flag", length(ok))))
    x[[col]] <- toupper(x[[col]]) == "TRUE"
  }
  x
}

# What would make the table wrong if read as it is: the reader stops, with every problem.
fdis_refuse <- function(p, pc, s, cd) {
  bad <- character()
  add <- function(n, ...) if (n > 0) bad <<- c(bad, paste0(...))
  add(anyDuplicated(p$KEY), "`passes` repeats a `KEY`, for example ", p$KEY[anyDuplicated(p$KEY)], ".")
  negative <- p$fishing_time_s < 0 & !is.na(p$fishing_time_s)
  add(sum(negative), sum(negative), " passes with a negative `fishing_time_s`, for example ", p$KEY[negative][1], ".")
  add(anyDuplicated(s$site_visit), "`sites` repeats a `site_visit`, for example ",
      s$site_visit[anyDuplicated(s$site_visit)], ".")
  add(anyNA(p$KEY) + anyNA(p$site_visit) + anyNA(p$pass_index), "`passes` has a pass with no `KEY`, ",
      "`site_visit` or `pass_index`.")
  status <- !p$pass_status %in% c("fish", "nfc", "no_record")
  add(sum(status), "`passes` has a `pass_status` other than fish, nfc or no_record, for example \"",
      p$pass_status[status][1], "\".")
  # the whole field, since strptime() reads "2010-08-01junk" as 2010-08-01; a date knowledge flags
  # as junk ("200-07-17") is read as no date, so it is not held to the shape
  junk <- s$flag_junk_date[match(p$site_visit, s$site_visit)] %in% TRUE
  odd <- !is.na(p$date) & !junk &
    (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", p$date) | is.na(as.POSIXct(p$date, tz = "UTC", format = "%Y-%m-%d")))
  add(sum(odd), sum(odd), " passes with a `date` that is not a date, for example \"", p$date[odd][1], "\".")
  lost <- setdiff(p$site_visit, s$site_visit)
  add(length(lost), length(lost), " site visits with passes and no row in `sites`, for example ", lost[1], ".")
  # passes numbered by method, then haul, within each visit
  o <- order(p$site_visit, p$method_number, p$haul_or_pass, method = "radix")
  want <- stats::ave(seq_along(o), p$site_visit[o], FUN = seq_along)
  off <- unique(p$site_visit[o][p$pass_index[o] != want])
  add(length(off), length(off), " site visits whose `pass_index` does not number the passes by method, then haul, ",
      "for example ", off[1], ".")
  # the catch and the pass status say the same thing
  fish <- p$KEY[p$pass_status %in% "fish"]
  add(length(setdiff(fish, pc$KEY)), length(setdiff(fish, pc$KEY)),
      " passes say they caught a fish and have no catch row, for example ", setdiff(fish, pc$KEY)[1], ".")
  stray <- setdiff(pc$KEY, fish)
  add(length(stray), length(stray), " catch rows are on a pass that does not say it caught a fish, for example ",
      stray[1], ".")
  add(sum(duplicated(pc[c("KEY", "species_code")])), "`pass_catch` repeats a pass and species code.")
  unknown <- setdiff(pc$species_code, cd$code)
  add(length(unknown), "`pass_catch` holds codes the code table lacks: ", paste(unknown, collapse = ", "), ".")
  add(anyDuplicated(cd$code), "`codes` repeats a `code`, for example ", cd$code[anyDuplicated(cd$code)], ".")
  if (length(bad)) {
    chk::abort_chk("These files are not knowledge's per-pass tables:\n", paste0("* ", bad, collapse = "\n"),
                   tidy = FALSE)
  }
}

# The rows for a species a code hid on a pass: knowledge's own rules, run with each pass that
# caught a fish as its own unit. A species knowledge calls present must have been caught on
# that pass, under its own code; anything else means the two disagree, and the reader stops.
fdis_hidden <- function(p, pc, sv, cd, taxa) {
  fish <- which(p$pass_status == "fish")
  none <- data.frame(row = integer(), taxon = character(), detected = integer(), count = numeric(),
                     stringsAsFactors = FALSE)
  if (!length(fish) || !length(taxa)) return(none)
  units <- data.frame(site_visit = p$KEY[fish], watershed_group_code = sv$watershed_group_code[fish],
                      year = sv$year[fish], catch_status = "fish", stringsAsFactors = FALSE)
  catch <- data.frame(site_visit = pc$KEY, species_code = pc$species_code, n_caught = pc$n_caught,
                      n_measured = pc$n_measured, stringsAsFactors = FALSE)
  fish_rows <- data.frame(site_visit = character(), species_code = character(), length_mm = numeric())
  breaks <- data.frame(species_group = character(), size_class = character(), length_min_mm = numeric(),
                       length_max_mm = numeric())
  d <- as.data.frame(knowledge::knw_fdis_species(units, catch, fish_rows, cd, breaks, species = taxa))
  said <- paste(d$site_visit, d$species_code, sep = "\002")
  seen <- paste(pc$KEY, pc$species_code, sep = "\002")
  claimed <- said[d$status %in% "present" & !said %in% seen]
  if (length(claimed)) {
    chk::abort_chk(
      "knowledge says a species was caught on a pass where its code was not: ",
      sub("\002", " ", claimed[1]), ", and ", length(claimed) - 1, " more."
    )
  }
  hid <- d[d$status %in% "blocked", ]
  if (!nrow(hid)) return(none)
  data.frame(row = match(hid$site_visit, p$KEY), taxon = hid$species_code, detected = NA_integer_,
             count = NA_real_, stringsAsFactors = FALSE)
}
