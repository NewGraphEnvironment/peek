#' Detection times of day, from records
#'
#' Turns a table of detection records into the times of day [pk_fit_overlap()] takes: for each
#' taxon, a numeric vector of the times of day its detections fell at, in radians, 0 at
#' midnight and up to but not including `2 * pi`. The table's `time` is an instant in UTC, and
#' an animal keeps time by the sun, so each instant is read against its site's position, given
#' in `sites`.
#'
#' @section What it needs from a reader:
#' Each `time` an instant in UTC. A camera writes its own clock, so a reader whose source does
#' not say the clock's offset from UTC marks its table with a column `utc_offset`, `NA` where
#' not known, as [pk_records_wi()] does when its `utc_offset` is not given. A timed detection
#' whose `utc_offset` is `NA` stops this step, since its time, read as UTC and moved by the
#' site's longitude, would be moved twice. A table with no `utc_offset` column is read as UTC.
#'
#' @section Which time of day:
#' \itemize{
#'   \item `"sun"` (the default): time anchored to sunrise and sunset, by average anchoring
#'     (Vazquez et al. 2019). A detection keeps its place between the day's sunrise and
#'     sunset, or between its sunset and sunrise, as a share of that interval, and the interval
#'     is laid on the survey's mean sunrise to its mean sunset. So a detection at sunrise comes
#'     back at the mean sunrise, whatever the season or the latitude. The means are taken over
#'     every timed detection in the survey, of every taxon, one for each event where `x`
#'     has events (see "Events"), so the taxa compared share one anchor and choosing a taxon
#'     changes none of its times.
#'   \item `"mean_solar"`: the instant moved by the site's longitude, 4 minutes a degree, so
#'     noon is when the mean sun crosses the site's meridian. Sites at different longitudes
#'     compare, but sunrise and sunset still move through the year.
#' }
#' Neither needs a time zone, and neither is clock time: an activity pattern read by the clock
#' moves with the season and the latitude, as Nouvellet et al. (2012) show. A detection's day
#' is its site's mean-solar date. Sunrise and sunset are computed with the horizon at 90.833
#' degrees, for refraction and the sun's disc. A camera whose own clock was wrong is not
#' corrected here: [pk_records_wi()] puts back one that reset, by a `timestamp` fix.
#'
#' @section What is left out:
#' A detection with no `time` has no time of day, and with `time = "sun"` neither has one on a
#' day its site has no sunrise or no sunset (polar day or night). Each is left out, never
#' guessed, and a warning gives how many, of the taxa asked for, and why.
#'
#' @section Events:
#' A camera that sees one animal can record it many times in a minute, and a burst counted as
#' ten detections weighs ten times in the pattern. Where `x` has an `event` column, as
#' [pk_events_group()] adds, each event of a taxon at a site gives one time: that of its
#' earliest detection. A detection whose `event` is `NA` is its own event. Without an `event`
#' column every detection gives one time, so group first.
#'
#' @param x A data frame of detection records from one survey: see [pk_records_check()],
#'   which is run first.
#' @param sites A data frame with one row per site: `site`, as `x` names it, and its
#'   `latitude` and `longitude` in decimal degrees (WGS84), positive north and east. Every site
#'   with a timed detection needs one, since the detections of every taxon set the means. A
#'   site given more
#'   than once must have one position. A site is a place, so take the times from the records
#'   before [pk_history_units()] names them by units, such as a place in one season, that have
#'   no position.
#' @param taxon The taxa to return, as the table writes them. `NULL` (the default) gives every
#'   taxon detected. A taxon the table never names gives a warning, since a misspelt name and
#'   a species never seen look the same.
#' @param time Which time of day: `"sun"` (the default) or `"mean_solar"`.
#'
#' @return A named list with one numeric vector per taxon, in radians from 0 to `2 * pi`, in
#'   the order of the instants: the shape [pk_fit_overlap()] takes as `a` and `b`. With
#'   `taxon = NULL` the taxa are in text order. A taxon with no time gives `numeric(0)`.
#'
#' @references
#' Nouvellet, P., Rasmussen, G. S. A., Macdonald, D. W. and Courchamp, F. (2012). Noisy clocks
#' and silent sunrises: measurement methods of daily activity pattern. *Journal of Zoology*
#' 286, 179-184. \doi{10.1111/j.1469-7998.2011.00864.x}
#'
#' Vazquez, C., Rowcliffe, J. M., Spoelstra, K. and Jansen, P. A. (2019). Comparing diel
#' activity patterns of wildlife across latitudes and seasons: time transformations using day
#' length. *Methods in Ecology and Evolution* 10, 2057-2066. \doi{10.1111/2041-210X.13290}
#'
#' @seealso [pk_fit_overlap()], [pk_events_group()], [pk_records_check()], [pk_records_wi()]
#' @export
#' @examples
#' # two species' activity, drawn by pk_sim_overlap() and written out as camera records at two
#' # sites in March and April
#' set.seed(1)
#' sim <- pk_sim_overlap(
#'   60, 60, a = list(mu = pi / 2, kappa = 2),
#'   b = list(mu = c(pi / 2, 3 * pi / 2), kappa = c(2, 2), weight = c(0.5, 0.5))
#' )
#' day <- as.POSIXct("2024-03-01", tz = "UTC") + 86400 * sample(0:60, 120, replace = TRUE)
#' site <- rep(c("north", "south"), 60)
#' longitude <- ifelse(site == "north", -127, -122)
#' # each time of day was drawn at the site, so back to the instant in UTC
#' instant <- day + (c(sim$a, sim$b) / (2 * pi) * 86400) - longitude * 240
#' x <- data.frame(
#'   survey = "valley", site = site, visit = site, replicate = NA_character_,
#'   start = as.POSIXct("2024-02-28", tz = "UTC"), end = as.POSIXct("2024-05-02", tz = "UTC"),
#'   effort = 64, effort_unit = "day", time = instant,
#'   taxon = rep(c("hare", "lynx"), each = 60), detected = 1L, count = 1
#' )
#' sites <- data.frame(site = c("north", "south"), latitude = c(55, 49), longitude = c(-127, -122))
#'
#' times <- pk_history_times(x, sites)
#' lengths(times)
#'
#' # by the mean sun alone
#' mean_solar <- pk_history_times(x, sites, time = "mean_solar")
#'
#' fit <- pk_fit_overlap(times$hare, times$lynx, nboot = 0)
#' fit$estimates
#'
#' # from a Wildlife Insights bundle, read with its cameras' offset from UTC (six hours behind)
#' dir <- system.file("extdata", "wi_example", package = "peek")
#' wi <- pk_records_wi(dir, survey = "example", utc_offset = -6)
#' # the sites come from its deployments: one row a site, where a site's deployments may carry
#' # several positions, and a fuzzed one is fuzzed
#' dep <- attr(wi, "deployments")
#' wi_sites <- dep[!duplicated(dep$site), c("site", "latitude", "longitude")]
#' deer <- pk_history_times(pk_events_group(wi), wi_sites, taxon = "Odocoileus virginianus")
#' # in hours of the day
#' head(deer[[1]] / (2 * pi) * 24)
pk_history_times <- function(x, sites, taxon = NULL, time = "sun") {
  chk::chk_string(time)
  chk::chk_subset(time, c("sun", "mean_solar"))
  if (!is.null(taxon)) {
    chk::chk_character(taxon)
    chk::chk_not_any_na(taxon)
    chk::chk_unique(taxon)
  }
  chk::chk_data(sites)
  x <- pk_records_check(x)
  if (length(unique(x$survey)) > 1L) {
    chk::abort_chk("`x` holds ", length(unique(x$survey)), " surveys. Take the times of one survey at a time.")
  }
  # a reader marks a table whose times are a camera's clock, not UTC, with `utc_offset` `NA`
  # (peek#121): read by longitude, each would be moved twice
  if ("utc_offset" %in% names(x)) {
    n <- sum(x$detected %in% 1L & !is.na(x$time) & is.na(x$utc_offset))
    if (n) {
      chk::abort_chk(
        "`x` has ", n, " timed detection", if (n > 1L) "s", " whose `utc_offset` is `NA`: ",
        if (n > 1L) "their times are" else "its time is", " a camera's clock, not UTC, so no time of day ",
        "can be read from ", if (n > 1L) "them" else "it", ". Read the bundle again with ",
        "`pk_records_wi(utc_offset = )`, the hours the cameras' clocks are ahead of UTC (negative west)."
      )
    }
  }
  unseen <- setdiff(taxon, x$taxon)
  if (length(unseen)) {
    warning(
      "No row of `x` names the taxon ", paste0("\"", unseen, "\"", collapse = ", "), ", so it has no time.",
      call. = FALSE
    )
  }

  # the detections, one per event: the earliest timed row of each, or one with no time. Events
  # are told apart by number, so no text is sorted and an event's value cannot meet a key made
  # for a detection with none
  d <- x[x$detected %in% 1L, , drop = FALSE]
  wanted <- if (is.null(taxon)) text_sorted(unique(d$taxon)) else taxon
  event <- if ("event" %in% names(d)) d$event else rep(NA, nrow(d))
  event_id <- match(event, unique(event))
  event_id[is.na(event)] <- -seq_len(sum(is.na(event)))
  where <- paste(match(d$taxon, unique(d$taxon)), match(d$site, unique(d$site)))
  key <- paste(match(where, unique(where)), event_id)
  group <- match(key, unique(key))
  o <- order(group, as.numeric(d$time), na.last = TRUE, method = "radix")
  d <- d[o, , drop = FALSE]
  first <- !duplicated(group[o])
  untimed <- d$taxon[first & is.na(d$time)]
  d <- d[first & !is.na(d$time), , drop = FALSE]

  pos <- times_positions(sites, unique(d$site))
  i <- match(d$site, pos$site)
  # seconds since the epoch on the site's mean-solar clock
  local <- as.numeric(d$time) + pos$longitude[i] * 240
  clock <- (local %% 86400) / 86400 * 2 * pi
  polar <- character(0)
  if (time == "sun" && nrow(d)) {
    sun <- sun_times(as.Date(floor(local / 86400), origin = "1970-01-01"), pos$latitude[i], pos$longitude[i])
    dark <- is.na(sun$sunrise) | is.na(sun$sunset)
    polar <- d$taxon[dark]
    anchor <- cbind(sun$sunrise, sun$sunset)[!dark, , drop = FALSE] / 1440 * 2 * pi
    d <- d[!dark, , drop = FALSE]
    clock <- if (nrow(d)) anchor_average(clock[!dark], anchor) else numeric(0)
  }

  n_untimed <- sum(untimed %in% wanted)
  n_polar <- sum(polar %in% wanted)
  if (n_untimed + n_polar > 0) {
    why <- c(
      if (n_untimed) paste(n_untimed, "with no `time`"),
      if (n_polar) paste(n_polar, "on a day with no sunrise or no sunset at their site")
    )
    total <- n_untimed + n_polar + sum(d$taxon %in% wanted)
    warning(n_untimed + n_polar, " of ", total, " detections are left out: ", paste(why, collapse = ", "), ".",
            call. = FALSE)
  }
  inst <- as.numeric(d$time)
  out <- lapply(wanted, function(tx) {
    mine <- which(d$taxon == tx)
    unname(clock[mine][order(inst[mine], method = "radix")])
  })
  stats::setNames(out, wanted)
}

# One position for each site in `needed`, from the caller's table, refusing what cannot be
# read as one.
times_positions <- function(sites, needed) {
  cols <- c("site", "latitude", "longitude")
  if (!all(cols %in% names(sites))) {
    chk::abort_chk("`sites` needs the columns `site`, `latitude` and `longitude`; it lacks ",
                   paste0("`", setdiff(cols, names(sites)), "`", collapse = ", "), ".")
  }
  # a site code read as a number keeps its digits: as.character(1e5) is "1e+05", not "100000"
  site <- if (is.numeric(sites$site)) format(sites$site, scientific = FALSE, trim = TRUE, digits = 15) else
    as.character(sites$site)
  s <- data.frame(site = site, latitude = sites$latitude, longitude = sites$longitude, stringsAsFactors = FALSE)
  missing <- text_sorted(setdiff(needed, s$site))
  if (length(missing)) {
    what <- if (length(missing) == 1L) " site with a detection has" else " sites with a detection have"
    chk::abort_chk(length(missing), what, " no row in `sites`: ", paste(missing, collapse = ", "), ".")
  }
  s <- unique(s[s$site %in% needed, , drop = FALSE])
  # a column a CSV reader found blank throughout is logical: it holds no position, said below
  number <- function(v) is.numeric(v) || all(is.na(v))
  if (!number(s$latitude) || !number(s$longitude)) {
    chk::abort_chk("`sites$latitude` and `sites$longitude` must be numbers, in decimal degrees.")
  }
  blank <- text_sorted(unique(s$site[is.na(s$latitude) | is.na(s$longitude)]))
  if (length(blank)) {
    chk::abort_chk(
      "A site with a detection has no `latitude` or `longitude` in `sites`: ", paste(blank, collapse = ", "), "."
    )
  }
  off <- text_sorted(unique(s$site[abs(s$latitude) > 90 | abs(s$longitude) > 180]))
  if (length(off)) {
    chk::abort_chk("A latitude must lie from -90 to 90 and a longitude from -180 to 180, and in `sites` ",
                   "they do not at: ", paste(off, collapse = ", "), ".")
  }
  twice <- unique(s$site[duplicated(s$site)])
  if (length(twice)) {
    chk::abort_chk("Site ", twice[1], " has ", sum(s$site == twice[1]), " positions in `sites`",
                   if (length(twice) > 1L) paste0(", and ", length(twice) - 1L, " more sites have more than one"),
                   ". Give each site one.")
  }
  s
}

# Sunrise and sunset on each date at each place, in minutes after midnight on the place's
# mean-solar clock, where they do not depend on longitude; `NA` both on a day with no sunrise
# or no sunset, which `day` names. The equations are those of NOAA's solar calculator, with the
# horizon at 90.833 degrees: the sun's declination and the equation of time are taken at the
# place's mean noon, then again at each event's first estimate, since near an equinox the
# declination moves enough in six hours to move sunrise by half a minute.
sun_times <- function(date, latitude, longitude) {
  rad <- pi / 180
  # minutes from the place's mean midnight to an event, from the sun at `at` (minutes after
  # that midnight) and the hour angle's sign
  event <- function(at, sign) {
    s <- sun_position(as.numeric(date) * 86400 + at * 60 - longitude * 240)
    cos_ha <- cos(90.833 * rad) / (cos(latitude * rad) * cos(s$decl)) - tan(latitude * rad) * tan(s$decl)
    list(time = 720 - s$eot + sign * 4 * suppressWarnings(acos(cos_ha)) / rad, cos_ha = cos_ha)
  }
  rise <- event(720, -1)
  set <- event(720, 1)
  day <- ifelse(rise$cos_ha < -1, "polar day", ifelse(rise$cos_ha > 1, "polar night", ""))
  first_rise <- ifelse(day == "", rise$time, 720)
  first_set <- ifelse(day == "", set$time, 720)
  rise <- event(first_rise, -1)$time
  set <- event(first_set, 1)$time
  # a day the first pass found the sun crosses the horizon is kept on the second pass's answer
  # only where that pass also finds a crossing
  day[day == "" & (is.na(rise) | is.na(set))] <- "polar day or night at the threshold"
  rise[day != ""] <- NA
  set[day != ""] <- NA
  data.frame(sunrise = rise, sunset = set, day = day, stringsAsFactors = FALSE)
}

# The sun's declination (radians) and the equation of time (minutes) at instants given in
# seconds since the epoch, by NOAA's solar calculator.
sun_position <- function(secs) {
  rad <- pi / 180
  t <- (secs / 86400 + 2440587.5 - 2451545) / 36525
  l0 <- (280.46646 + t * (36000.76983 + t * 0.0003032)) %% 360
  m <- 357.52911 + t * (35999.05029 - 0.0001537 * t)
  e <- 0.016708634 - t * (0.000042037 + 0.0000001267 * t)
  centre <- sin(m * rad) * (1.914602 - t * (0.004817 + 0.000014 * t)) + sin(2 * m * rad) * (0.019993 - 0.000101 * t) +
    sin(3 * m * rad) * 0.000289
  omega <- 125.04 - 1934.136 * t
  lambda <- l0 + centre - 0.00569 - 0.00478 * sin(omega * rad)
  eps <- 23 + (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60 + 0.00256 * cos(omega * rad)
  y <- tan(eps * rad / 2)^2
  eot <- y * sin(2 * l0 * rad) - 2 * e * sin(m * rad) + 4 * e * y * sin(m * rad) * cos(2 * l0 * rad) -
    0.5 * y^2 * sin(4 * l0 * rad) - 1.25 * e^2 * sin(2 * m * rad)
  eot <- 4 / rad * eot
  list(decl = asin(sin(eps * rad) * sin(lambda * rad)), eot = eot)
}

# Average anchoring (Vazquez et al. 2019, as activity's `transtime(type = "average")`): each
# time keeps its share of the interval between its day's anchors, sunrise to sunset or sunset
# to sunrise, and the interval is laid on the anchors' circular means. Radians throughout.
anchor_average <- function(dat, anchor, mean_anchor = apply(anchor, 2, circular_mean)) {
  wrap <- function(v) v %% (2 * pi)
  difs <- wrap(cbind(dat, dat) - anchor)
  flip <- difs[, 1] > difs[, 2]
  a1 <- ifelse(flip, anchor[, 2], anchor[, 1])
  a2 <- ifelse(flip, anchor[, 1], anchor[, 2])
  share <- wrap(dat - a1) / wrap(a2 - a1)
  interval <- ifelse(flip, wrap(mean_anchor[1] - mean_anchor[2]), wrap(mean_anchor[2] - mean_anchor[1]))
  base <- ifelse(flip, mean_anchor[2], mean_anchor[1])
  wrap(base + interval * share)
}

# The order of text as a radix sort gives it, taken from a copy with each string beyond ASCII
# marked "bytes": a radix sort refuses text of unknown encoding, as read.csv() returns it, and
# enc2utf8() would rewrite such text as escapes in a C locale. The original comes back as given.
# A string declared Latin-1 is sorted by its UTF-8 bytes, so which spelling of a name comes first
# in the table does not move the order. In a Latin-1 session (`native_latin1`) text of unknown
# encoding is Latin-1, as R itself reads it there, and is sorted as that: left as bytes it
# would sort among UTF-8 names by its own byte values, and a column that mixes the two would
# order by which spelling a name has.
text_order <- function(v, native_latin1 = l10n_info()[["Latin-1"]]) {
  k <- as.character(v)
  beyond <- !is.na(k) & grepl("[^\001-\177]", k, useBytes = TRUE)
  # Encoding<- takes no zero-length value, and the sorts of an empty set are everywhere
  if (native_latin1 && any(beyond)) Encoding(k)[beyond & Encoding(k) == "unknown"] <- "latin1"
  l <- !is.na(k) & Encoding(k) == "latin1"
  if (any(l)) k[l] <- enc2utf8(k[l])
  u <- !is.na(k) & grepl("[^\001-\177]", k, useBytes = TRUE)
  if (any(u)) Encoding(k)[u] <- "bytes"
  order(k, method = "radix")
}

# Text in that order.
text_sorted <- function(v) v[text_order(v)]

# The place of each string in the sorted distinct strings, to sort a table by several text keys:
# strings `match()` holds equal share a place, so one name spelled in Latin-1 in some rows and
# in UTF-8 in others is one place, where a bytes-marked copy of the column would give it two.
text_rank <- function(v) match(v, text_sorted(unique(v)))

# The circular mean of angles in radians, from 0 to 2 pi.
circular_mean <- function(a) atan2(mean(sin(a)), mean(cos(a))) %% (2 * pi)
