#' Build a detection history
#'
#' Turns a table of detection records into the history a fit takes: one row per site, one
#' column per visit, 1 where the taxon was detected, 0 where the visit was made and it was
#' not, and `NA` where no visit was made or the visit cannot say. The result goes straight
#' into [pk_fit_occupancy()]. With `replicate = TRUE` each visit's replicates are kept apart,
#' as a third dimension, and the result goes straight into [pk_fit_multiscale()]. With
#' `count = TRUE` and `visit = "replicate"` each cell holds the number caught, from the table's
#' `count`, and the result goes straight into [pk_fit_removal()].
#'
#' @section What a visit is:
#' A fit needs the same site looked at more than once. What counts as one look is a choice,
#' made with `visit`:
#' \itemize{
#'   \item `"visit"`: rows are sites and columns are the table's visits, such as the water
#'     samples taken at a pond. A visit's replicates are read together.
#'   \item `"replicate"`: rows are a site on one visit and columns are that visit's
#'     replicates, such as the passes of one electrofishing visit or the PCR replicates of one
#'     water sample.
#'   \item A whole number of days: rows are sites and columns are consecutive periods of
#'     that length, such as weeks of camera days. Periods are counted from midnight on the
#'     survey's first day, the same for every site, and a column is named by the date it
#'     begins; or, with `from = "site"`, from each site's own first `start`: see "Where periods
#'     begin". Each detection goes to the period its `time` falls in, but for one on the
#'     instant its unit ended, where that instant also begins a period: it stays in the unit's
#'     last period.
#' }
#'
#' @section Whose days:
#' A day begins at midnight on the cameras' clock where the table says what that clock was: its
#' times are instants in UTC, and a column `utc_offset` holds the hours each row's clock was
#' ahead of UTC, as [pk_records_wi()] writes it. So a camera set to end at the last second of a
#' date ends there, however far it is from Greenwich. Cameras on different clocks share one
#' calendar of dates, each read on its own clock. Where `utc_offset` is `NA` the times are a
#' camera's clock already, and are cut as they are written. In a table with no such column a day
#' is a UTC day, so dropping a column of offsets gives UTC days. An offset that is not a
#' number, is outside -12 to 14 or differs within a survey unit is refused.
#'
#' @section Where periods begin:
#' With visits of a number of days, `from` says where the first period begins.
#'
#' `"survey"`, the default, counts from midnight on the survey's first day, one calendar for
#' every site. A column is the same dates at every site, and a site has a short visit in any
#' period it had a camera out for only part of, so often at both ends.
#'
#' `"site"` counts from each site's own first `start`, to the second, so its first period begins
#' as one of its cameras goes out. Columns are named `"1"`, `"2"` and so on: the site's first
#' period, its second, not a date, so a `visit` covariate holds in column 2 each site's value
#' for its own second period, which began `visit` days after the site's first `start`. The
#' history is as wide as the longest site, gaps between its units included. A place with cameras
#' out in several years is better made one unit a year first, with [pk_history_units()].
#'
#' @section Short visits:
#' With visits of a number of days, a site has a visit wherever a unit was out for any part of
#' the period, so a camera set two days before a week ends gives a visit of two days, which
#' detects less than a full week. `min_share` leaves such a visit out: a visit whose site was
#' out for less than that share of the period is `NA`, whether or not it detected the taxon,
#' since leaving out only the short visits that saw nothing would raise the detection rate.
#' The share is the time at least one of the site's units was out in the period, so cameras out
#' together count once, over the period's length. An `end` is counted to the end of its second,
#' so a camera taken down at 23:59:59 on a period's last day was out for all of it; this is
#' one second a unit more than [pk_effort_tally()] counts, whose `by = "day"` shows the days
#' out by date. A site left with no visit keeps its row, so a `site` covariate table stays in
#' step; [pk_fit_occupancy()] drops it with a warning. With `min_share = 0`, the default, every
#' visit is kept, and [pk_history_days()] gives each visit's days out, so a fit can keep the
#' short ones and let detection depend on them.
#'
#' @section What a cell holds:
#' Each survey unit says one of three things about the taxon: detected (a row for it with
#' `detected` 1), unknown (a row for it with `detected` `NA`, or no row for it in a unit whose
#' no-taxon row is `NA`), or not detected (anything else: the unit is in the table, so it was
#' surveyed). A cell that takes in more than one unit is 1 if any of them detected the
#' taxon, otherwise `NA` if any is unknown, otherwise 0. A cell with no unit is `NA`.
#'
#' So a zero is never read from silence. A species that an assay did not test for, or that a
#' catch code hides, needs an `NA` row in the table: see [pk_records_check()].
#'
#' @section Order:
#' Rows are in the text order of the site names, and that is the order a `site` covariate
#' table must be in; with `visit = "replicate"` a site's visits follow in the order below.
#' Visits are in time order where their units have a `start`; visits that share one, or have
#' none, are ordered by their label, as numbers where every label is a number and as text
#' otherwise. Replicates are ordered by their label alone, so with `visit = "replicate"` pass 2
#' is the second column at every site.
#'
#' With `replicate = TRUE` the same order is taken within each site for its visits, and within
#' each visit for its replicates: see "Replicates kept apart".
#'
#' @section Replicates kept apart:
#' With `replicate = TRUE` a column is a place, not a label: column 1 is each site's first visit
#' and slice 1 each visit's first replicate. So the array is as wide as the site with the most
#' visits and as deep as the visit with the most replicates, whether a laboratory numbers its
#' samples 1, 2, 3 at each site or gives every sample in the survey an id of its own.
#'
#' The labels come back as two attributes of the array: `visits`, a matrix of sites by visits,
#' and `replicates`, an array of the history's own shape. Each holds text, and `NA` where there
#' is no visit or replicate. Four things follow:
#' \itemize{
#'   \item **Gaps are closed.** A sample of which only PCRs 4, 5 and 6 were run fills slices 1 to
#'     3, so a slice is not the same well, or the same gear, in every sample. A covariate of the
#'     visits or the replicates is built from the two attributes, never from the column or slice
#'     number: see the examples.
#'   \item **A subset of the array loses its labels,** as any subset of an R array loses its
#'     attributes. A fit that leaves out a site with no sample subsets it too, so keep the
#'     history as it was built.
#'   \item **A closed gap stands at the end of its sample,** where [pk_fit_multiscale()] reads a
#'     replicate that was not run as one left when the laboratory stopped. It matters only where
#'     no sample had a replicate run after its first positive and a gap closed in a sample with a
#'     positive: the goodness-of-fit check is then not run, and its row says why.
#'   \item **A fit names a sample by its column.** The label of a row of `fit$states$sample` is
#'     read from `visits` at that row's `site` and `sample`.
#' }
#'
#' @param x A data frame of detection records from one survey: see [pk_records_check()],
#'   which is run first.
#' @param taxon The taxon to build the history for, as the table writes it. One string. A
#'   taxon the table never names gives a warning, since a misspelt name and a species never
#'   seen look the same. To read several as one species, such as two the survey could not always
#'   tell apart, pool them first with [pk_records_pool()]: asked for one name, a unit that
#'   detected only the other can read as a miss.
#' @param visit What one visit is: `"visit"`, `"replicate"`, or a whole number of days, 1 or
#'   more. Default `"visit"`.
#' @param replicate `TRUE` keeps the replicates of each visit apart, for a model with two
#'   levels of repeats, such as water samples (the table's visits) each run as several PCR
#'   replicates. It needs `visit = "visit"`, and a `replicate` for every survey unit. Default
#'   `FALSE`. Visits are numbered within their site and replicates within their visit, and the
#'   labels come back as attributes: see "Replicates kept apart". The matrices `visit` gives
#'   otherwise are named by label, so there an id unique to each sample gives a column for every
#'   sample in the survey, nearly all of it `NA`.
#' @param min_share With `visit` a number of days, the share of a period, from 0 to 1, a site
#'   must have been out for to have a visit in it: see "Short visits". Default 0, which keeps
#'   every visit. Only with `visit` a number of days.
#' @param from Where periods of a number of days begin: `"survey"`, one calendar from midnight on
#'   the survey's first day, or `"site"`, each site's own from its first `start`: see "Where
#'   periods begin". Default `"survey"`. `"site"` only with `visit` a number of days.
#' @param count `TRUE` gives the number caught in each cell, from the table's `count`, for a
#'   model of counts such as removal: the passes of an electrofishing visit as the columns. It
#'   needs `visit = "replicate"`. A cell is the sum of the taxon's counts in its rows, 0 where
#'   the pass was fished and caught none, and `NA` where it cannot say. A row that detected
#'   the taxon with no `count` is refused. Default `FALSE`.
#'
#' @return An integer matrix of 0, 1 and `NA`, with one row per site (or per site and visit,
#'   named `site / visit`, for `visit = "replicate"`) and one column per visit, named by the
#'   visit's label, by the date it begins or, with `from = "site"`, by its number. With
#'   `replicate = TRUE`, an integer array with one row per site, a column for each place a site's
#'   visits take and a slice for each place a visit's replicates take, both named `"1"`, `"2"` and
#'   so on, in the orders above; a site with fewer visits than the most, or a visit with fewer
#'   replicates, has `NA` in the rest. Its attributes `visits` and `replicates` hold the labels.
#'   With `count = TRUE`, the same matrix as `visit = "replicate"` gives,
#'   holding the number caught.
#'
#' @seealso [pk_history_matrix()] for several taxa at once, a site's visits read together,
#'   [pk_records_pool()] for several names read as one species, [pk_history_days()],
#'   [pk_history_units()], [pk_fit_occupancy()], [pk_fit_multiscale()], [pk_records_check()],
#'   [pk_effort_tally()]
#' @export
#' @examples
#' x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
#'
#' # weeks of camera days as the visits
#' y <- pk_history_build(x, taxon = "Odocoileus hemionus", visit = 7)
#' y
#'
#' # the same records, cut into fortnights
#' pk_history_build(x, taxon = "Odocoileus hemionus", visit = 14)
#'
#' # cameras set and taken down part way through a week: weeks a site was out for less than
#' # half of are left out, two of them with a detection
#' wi <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
#' every <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7)
#' half <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7, min_share = 0.5)
#' every[is.na(half) & !is.na(every)]
#'
#' # weeks counted from each site's own first start, and the day each site's third week began
#' own <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7, from = "site")
#' own[, 1:4]
#' began <- tapply(as.numeric(wi$start), wi$site, min)[rownames(own)]
#' as.Date((began + (3 - 1) * 7 * 86400) / 86400, origin = "1970-01-01")
#'
#' if (requireNamespace("unmarked", quietly = TRUE)) {
#'   fit <- pk_fit_occupancy(y, nsim = 0)
#'   fit$estimates
#' }
#'
#' # two water samples at each of two ponds, each run as two PCR replicates
#' no_time <- as.POSIXct(NA, tz = "UTC")
#' pcr <- data.frame(
#'   survey = "ponds", site = rep(c("a", "b"), each = 4),
#'   visit = rep(c("s1", "s2", "s1", "s2"), each = 2), replicate = rep(c("1", "2"), 4),
#'   start = no_time, end = no_time, effort = NA_real_, effort_unit = NA_character_,
#'   time = no_time, taxon = "goby", detected = c(1L, 0L, 0L, 0L, 0L, 0L, 0L, 0L),
#'   count = NA_real_
#' )
#' pk_history_build(pcr, taxon = "goby") # a sample's replicates read together
#' h <- pk_history_build(pcr, taxon = "goby", replicate = TRUE) # and kept apart
#' h[, , "1"]
#' attr(h, "visits") # which sample each column is, at each pond
#'
#' # a covariate of the samples, known by sample: each put in the column its label has at its site
#' litres <- data.frame(site = c("b", "b", "a", "a"), visit = c("s1", "s2", "s1", "s2"), litres = c(2, 1, 1.5, 2))
#' labels <- attr(h, "visits")
#' column <- mapply(function(site, visit) match(visit, labels[site, ]), litres$site, litres$visit)
#' volume <- array(NA_real_, dim(labels))
#' volume[cbind(match(litres$site, rownames(labels)), column)] <- litres$litres
#' volume
#'
#' # the same of the replicates, where a visit's two are a PCR and a seine haul and one visit had
#' # the haul alone: slice 1 is the haul there, so the gear is read from the labels
#' gear <- pcr
#' gear$replicate <- rep(c("pcr", "seine"), 4)
#' g <- pk_history_build(gear[-7, ], taxon = "goby", replicate = TRUE)
#' seine <- array(as.integer(attr(g, "replicates") == "seine"), dim(g))
#' seine["b" == rownames(g), , ]
#'
#' # the label of a sample a fit names by its column
#' sample <- data.frame(site = c(1, 2), sample = c(2, 1)) # two rows such as fit$states$sample holds
#' attr(h, "visits")[cbind(sample$site, sample$sample)]
#'
#' # three electrofishing passes at one reach: the catch on each
#' ef <- data.frame(
#'   survey = "creek", site = "reach 1", visit = "2024-08", replicate = c("1", "2", "3"),
#'   start = no_time, end = no_time, effort = 300, effort_unit = "s", time = no_time,
#'   taxon = "coho", detected = 1L, count = c(23, 9, 4)
#' )
#' pk_history_build(ef, taxon = "coho", visit = "replicate", count = TRUE)
pk_history_build <- function(x, taxon, visit = "visit", replicate = FALSE, count = FALSE, min_share = 0,
                             from = "survey") {
  chk::chk_string(taxon)
  chk::chk_number(min_share)
  chk::chk_range(min_share, c(0, 1))
  history_from(from)
  chk::chk_flag(replicate)
  chk::chk_flag(count)
  if (count && (replicate || !identical(visit, "replicate"))) {
    chk::abort_chk(
      "`count = TRUE` gives the number caught on each of a visit's replicates, such as its passes, so `visit` ",
      "must be \"replicate\" and `replicate` FALSE."
    )
  }
  if (replicate && !identical(visit, "visit")) {
    chk::abort_chk(
      "`replicate = TRUE` keeps the replicates of each of the table's visits apart, so `visit` must be \"visit\", ",
      "not ", if (is.character(visit)) paste0("\"", visit, "\"") else visit, "."
    )
  }
  if (is.character(visit)) {
    chk::chk_string(visit)
    chk::chk_subset(visit, c("visit", "replicate"))
    if (min_share != 0) {
      chk::abort_chk(
        "`min_share` leaves out short visits of a number of days, so `visit` must be a number of days, not \"",
        visit, "\"."
      )
    }
    if (from != "survey") {
      chk::abort_chk(
        "`from` says where periods of a number of days begin, so `visit` must be a number of days, not \"", visit, "\"."
      )
    }
  } else {
    visit <- history_days_length(visit)
  }
  x <- pk_records_check(x)
  if (!nrow(x)) {
    return(if (replicate) history_array_empty() else matrix(integer(), 0L, 0L))
  }
  history_one_survey(x)
  if (!taxon %in% x$taxon) {
    warning("No row of `x` names the taxon \"", taxon, "\", so the history holds no detection.", call. = FALSE)
  }

  ui <- records_unit_key(x)
  u <- x[!duplicated(ui), c("site", "visit", "replicate", "start", "end")]
  n_unit <- nrow(u)
  says <- history_state(x, ui, taxon)
  detected <- says$detected
  state <- says$state
  if (count) {
    if (anyNA(x$count[detected])) {
      chk::abort_chk(
        sum(is.na(x$count[detected])), " rows that detected \"", taxon, "\" have no `count`, so the number ",
        "caught there is not known."
      )
    }
    n_caught <- x$count[detected]
    if (any(n_caught < 0 | abs(n_caught - round(n_caught)) > 1e-8 | n_caught > .Machine$integer.max)) {
      chk::abort_chk("A `count` of \"", taxon, "\" is not a whole number of fish, 0 or more.")
    }
    caught <- rep(0, n_unit)
    sums <- tapply(x$count[detected], ui[detected], sum)
    if (any(sums > .Machine$integer.max)) {
      chk::abort_chk("A pass's `count` of \"", taxon, "\" sums past ", .Machine$integer.max, " fish.")
    }
    caught[as.integer(names(sums))] <- sums
    state <- ifelse(is.na(state), NA_real_, ifelse(state == 1L, caught, 0))
  }

  if (is.numeric(visit)) {
    return(history_by_days(x, ui, detected, says$rest, visit, taxon, min_share, from))
  }
  sites <- history_sorted(u$site)
  if (replicate) {
    if (anyNA(u$replicate)) {
      chk::abort_chk(
        sum(is.na(u$replicate)), " of ", n_unit, " survey units have no `replicate`, so there are no replicates ",
        "to keep apart. Leave `replicate` out for a sites x visits history."
      )
    }
    return(history_array(u, state, sites))
  }
  visits <- history_order(u$visit, u$start)
  # a row is keyed by the places of its site and visit among the labels, not by their text: a
  # name spelled in Latin-1 and in UTF-8 is one row in any locale, and a " / " inside a site or
  # visit joins nothing
  key <- function(site, visit) paste(match(site, sites), match(visit, visits))
  if (visit == "visit") {
    return(history_fill(u$site, u$visit, state, sites, visits))
  }
  if (anyNA(u$replicate)) {
    chk::abort_chk(
      sum(is.na(u$replicate)), " of ", n_unit, " survey units have no `replicate`, so a visit's replicates cannot be ",
      "its columns. Use `visit = \"visit\"` or a number of days."
    )
  }
  cell <- key(u$site, u$visit)
  pair <- u[!duplicated(cell), c("site", "visit")]
  pair <- pair[order(match(pair$site, sites), match(pair$visit, visits), method = "radix"), ]
  fill <- if (count) history_fill_count else history_fill
  out <- fill(cell, u$replicate, state, key(pair$site, pair$visit), history_order(u$replicate))
  # a row is named from its first row's own text, in UTF-8 where that is Latin-1
  rownames(out) <- paste(records_text(pair$site), records_text(pair$visit), sep = " / ")
  out
}

# What each survey unit says about a taxon, the one place it is read: `pk_history_build()` and
# `pk_history_matrix()` both take it from here. `ui` is each row's unit.
#   detected   for each row, whether it is a detection of the taxon
#   rest       for each unit, what it says where it did not detect the taxon: 0, or `NA` where
#              it cannot say
#   state      for each unit, 1 where it detected the taxon, else `rest`
history_state <- function(x, ui, taxon) {
  n_unit <- max(ui)
  mine <- x$taxon %in% taxon
  among <- function(rows) seq_len(n_unit) %in% ui[rows]
  detected <- mine & x$detected %in% 1L
  blank <- is.na(x$taxon)
  silent <- rep(0L, n_unit)
  silent[ui[blank]] <- x$detected[blank]
  # where the unit did not detect it: unknown if it says so, else what its silence means
  rest <- ifelse(among(mine & is.na(x$detected)), NA_integer_, ifelse(among(mine & x$detected %in% 0L), 0L, silent))
  list(detected = detected, rest = rest, state = ifelse(among(detected), 1L, rest))
}

# Where periods of a number of days begin, checked: one calendar for the survey, or each row's own.
history_from <- function(from) {
  chk::chk_string(from)
  chk::chk_subset(from, c("survey", "site"))
}

# The length of a visit in days, checked. The check lets a number through that is whole to eight
# figures; the periods are cut with the whole number it stands for.
history_days_length <- function(visit) {
  chk::chk_whole_number(visit)
  chk::chk_gte(visit, 1)
  chk::chk_lt(visit, Inf)
  round(visit)
}

history_one_survey <- function(x) {
  n <- length(unique(x$survey))
  if (n > 1L) chk::abort_chk("`x` holds ", n, " surveys. Build a history for one survey at a time.")
}

# The history with each visit's replicates kept apart, one cell to a unit (peek#27). A visit's
# column is its place among its own site's visits and a replicate's slice its place among its own
# visit's, so the array is as wide as the site with the most visits, whatever the labels are. The
# labels are kept beside it, `NA` where there is no unit, since a place is not a name: place 2 is
# one visit at one site and another at the next.
history_array <- function(u, state, sites) {
  site <- match(u$site, sites)
  visit <- history_places(u$visit, site, u$start)
  replicate <- history_places(u$replicate, paste(site, visit))
  size <- c(length(sites), max(visit), max(replicate))
  places <- list(sites, as.character(seq_len(size[2])), as.character(seq_len(size[3])))
  cell <- cbind(site, visit, replicate)
  out <- array(NA_integer_, size, places)
  out[cell] <- state
  visits <- array(NA_character_, size[1:2], places[1:2])
  visits[cell[, 1:2, drop = FALSE]] <- u$visit
  replicates <- array(NA_character_, size, places)
  replicates[cell] <- u$replicate
  structure(out, visits = visits, replicates = replicates)
}

# The same of a table with no rows.
history_array_empty <- function() {
  none <- c(0L, 0L, 0L)
  structure(array(integer(), none), visits = array(character(), none[1:2]), replicates = array(character(), none))
}

# The place of each label among the distinct labels of its own group, in `history_order()`.
history_places <- function(label, group, start = NULL) {
  place <- integer(length(label))
  for (i in split(seq_along(label), group)) place[i] <- match(label[i], history_order(label[i], start[i]))
  place
}

# The periods of `days` days each survey unit of `x` was out in, the one place they are cut: the
# history and its matrix of days out both read them here, so their cells are the same. Times are
# on the cameras' clock (`records_clock()`). `ui` is each row's unit.
#   first, last    each unit's first and last period, counted from 0 at its row's `origin`
#   unit, period   one element for each unit and period it was out in
#   row            that element's place in `rows`, the sites in text order
#   cols           every period to the last any unit reached, named as the columns are
history_periods <- function(x, ui, days, from) {
  clock <- records_clock(x)
  first_row <- !duplicated(ui)
  site <- x$site[first_row]
  begin <- as.numeric(x$start[first_row]) + clock[first_row]
  finish <- as.numeric(x$end[first_row]) + clock[first_row]
  if (anyNA(begin)) {
    chk::abort_chk(
      "Visits of ", days, " days are cut from `start` and `end`, and ", sum(is.na(begin)), " of ", length(begin),
      " survey units have none. Use `visit = \"visit\"` or `\"replicate\"`."
    )
  }
  rows <- history_sorted(site)
  in_row <- match(site, rows)
  origin <- if (from == "survey") {
    rep(floor(min(begin) / 86400) * 86400, length(begin))
  } else {
    stats::ave(begin, in_row, FUN = min)
  }
  # how many periods after its row's origin a time of unit `k` falls
  since <- function(t, k) (t - origin[k]) / 86400 / days
  k <- seq_along(begin)
  # the periods each unit was out in: from its first, to the last it reached before ending
  first <- floor(since(begin, k))
  last <- pmax(first, ceiling(since(finish, k)) - 1)
  n <- last - first + 1
  unit <- rep(k, n)
  period <- first[unit] + sequence(n) - 1
  cols <- seq(0, max(period))
  names(cols) <- if (from == "survey") {
    format(as.Date(origin[1] / 86400 + cols * days, origin = "1970-01-01"))
  } else {
    cols + 1
  }
  list(days = days, clock = clock, begin = begin, finish = finish, origin = origin, since = since, first = first,
       last = last, n = n, unit = unit, period = period, row = in_row[unit], site = site, rows = rows, cols = cols)
}

# The history with consecutive periods of `days` as its visits.
history_by_days <- function(x, ui, detected, rest, days, taxon, min_share, from) {
  w <- history_periods(x, ui, days, from)
  d <- which(detected)
  at <- floor(w$since(as.numeric(x$time[d]) + w$clock[d], ui[d]))
  untimed <- is.na(at)
  if (any(untimed & w$n[ui[d]] > 1)) {
    chk::abort_chk(
      sum(untimed & w$n[ui[d]] > 1), " detections of \"", taxon, "\" have no `time`, in survey units that span ",
      "more than one visit of ", days, " days, so they cannot be placed in one."
    )
  }
  at[untimed] <- w$first[ui[d]][untimed]
  # a detection on the instant its unit ended belongs to the unit's last period
  at <- pmin(at, w$last[ui[d]])
  state <- ifelse(paste(w$unit, w$period) %in% paste(ui[d], at), 1L, rest[w$unit])
  out <- history_fill(w$site[w$unit], w$period, state, w$rows, w$cols)
  colnames(out) <- names(w$cols)
  if (min_share > 0) {
    cell <- history_out(w)
    # in seconds and in one division: days over days, already divided once, puts a visit exactly
    # at some shares under them
    short <- cell$seconds / (days * 86400) < min_share
    out[cbind(cell$row, cell$period + 1)[short, , drop = FALSE]] <- NA_integer_
  }
  out
}

# How long each visit was out for, in seconds: a row for each cell of the history that had a unit
# out. It is the time at least one unit was out, overlapping units counted once and an end to the
# end of its second, so it is never 0. `w` is from `history_periods()`, on the cameras' clock,
# whose seconds are whole where an offset in parts of an hour leaves the UTC time's not.
history_out <- function(w) {
  opens <- w$origin[w$unit] + w$period * w$days * 86400
  b <- pmax(w$begin[w$unit], opens)
  e <- pmin(floor(w$finish[w$unit]) + 1, opens + w$days * 86400)
  key <- paste(w$row, w$period)
  cell <- match(key, unique(key))
  o <- order(cell, b, method = "radix")
  cell <- cell[o]
  b <- b[o]
  e <- e[o]
  # the latest end of the units before each, within its cell: the time it adds is past that
  reach <- stats::ave(e, cell, FUN = cummax)
  before <- c(-Inf, reach[-length(reach)])
  before[!duplicated(cell)] <- -Inf
  seconds <- as.numeric(tapply(pmax(0, e - pmax(b, before)), cell, sum))
  first <- match(seq_along(seconds), cell)
  data.frame(row = w$row[o][first], period = w$period[o][first], seconds = seconds)
}

# Distinct values in text order, the same in every locale.
history_sorted <- function(v) text_sorted(unique(v))

# The distinct labels of a visit or replicate, in order: by the earliest `start` of the units
# that carry them where `start` is given, then by the label, as numbers where every label is
# one and as text otherwise. The order does not depend on the order of the table's rows.
history_order <- function(label, start = NULL) {
  labels <- history_sorted(label)
  when <- if (is.null(start)) rep(NA_real_, length(label)) else as.numeric(start)
  earliest <- vapply(labels, function(l) {
    v <- when[label == l]
    if (all(is.na(v))) Inf else min(v, na.rm = TRUE)
  }, numeric(1))
  # a label with a byte beyond ASCII is text: as.numeric() errors on one it cannot read as
  # the session's encoding, such as Latin-1 in a UTF-8 session
  number <- rep(NA_real_, length(labels))
  ascii <- !is.na(labels) & !grepl("[^\001-\177]", labels, useBytes = TRUE)
  number[ascii] <- suppressWarnings(as.numeric(labels[ascii]))
  tie <- if (anyNA(number)) seq_along(labels) else rank(number, ties.method = "first")
  labels[order(earliest, tie)]
}

# The same from one count per unit. A unit is a site, visit and replicate, so with the
# replicates as columns each cell is one unit: its count, `NA` if it cannot say, and `NA`
# where the cell has no unit.
history_fill_count <- function(row, col, caught, rows, cols) {
  out <- matrix(NA_integer_, length(rows), length(cols), dimnames = list(rows, as.character(cols)))
  out[(match(col, cols) - 1L) * length(rows) + match(row, rows)] <- as.integer(round(caught))
  out
}

# A rows x cols matrix from one state per unit: 1 if any unit in the cell detected the taxon,
# otherwise NA if any is unknown, otherwise 0; NA where the cell has no unit.
history_fill <- function(row, col, state, rows, cols) {
  out <- matrix(NA_integer_, length(rows), length(cols), dimnames = list(rows, as.character(cols)))
  cell <- (match(col, cols) - 1L) * length(rows) + match(row, rows)
  hit <- tapply(state %in% 1L, cell, any)
  unknown <- tapply(is.na(state), cell, any)
  out[as.integer(names(hit))] <- ifelse(hit, 1L, ifelse(unknown, NA_integer_, 0L))
  out
}
