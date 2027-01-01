# The survey Get started (vignettes/peek.Rmd) is built on (#47): a simulated camera survey,
# nothing measured anywhere. Its sites, weeks, occupancy and detection are those of
# occupancy's `long_weak` design (R/recovery-occupancy.R), read from it and never typed here:
# a survey long enough to be inside the range occupancy is tested on, with detection weak
# enough that it misses deer at some sites that hold them.
#
# One camera a site. Deer are at the sites `pk_sim_occupancy()` says, and a week that detects
# them gets one to five pictures in a burst. Three cameras came in after week 10 and one failed
# after week 10, so a site keeps at least 10 weeks and its last visit is a whole fortnight too.
#
# The seed is the date it was chosen, fixed before it was run and kept whatever it showed: the
# article says what this survey gave.
#
# Usage, from the package root:
#   Rscript data-raw/records_start.R
# Writes inst/extdata/records_start.rds: a detection-record table with a `truth` attribute, a
# list of `psi` and `p` (the values drawn from) and `z` (one value a site, named, 1 where it
# held deer). It stops unless the history built from the records is, cell for cell, the one
# drawn. saveRDS() adds no timestamp, so a second run writes the same bytes.

pkgload::load_all(".", quiet = TRUE)
set.seed(20261231)

facts <- recovery_designs_occupancy()$long_weak$facts
n_site <- facts$sites
n_week <- facts$visits
weeks_cut <- 10L
short <- c(7L, 21L, 44L)
failed <- 12L
stopifnot(length(facts$psi) == 1, length(facts$p) == 1, facts$turnover == 0, n_site >= 44, n_week > weeks_cut)

origin <- as.POSIXct("2025-06-02 00:00:00", tz = "UTC")  # a Monday
week <- 7 * 86400
taxon <- "Odocoileus hemionus"
sites <- sprintf("site%02d", seq_len(n_site))

y <- pk_sim_occupancy(n_site, n_week, psi = facts$psi, p = facts$p)
truth <- list(psi = facts$psi, p = facts$p, z = stats::setNames(attr(y, "truth")$z[, 1], sites))
attr(y, "truth") <- NULL
y[c(short, failed), (weeks_cut + 1L):n_week] <- NA

unit_rows <- function(i) {
  weeks <- if (i %in% c(short, failed)) weeks_cut else n_week
  unit <- data.frame(
    survey = "simulated", site = sites[i], visit = paste0(sites[i], "-a"), replicate = NA_character_,
    start = origin, end = origin + weeks * week, effort = weeks * 7, effort_unit = "day",
    stringsAsFactors = FALSE
  )
  blank <- function(unit, detected) {
    cbind(unit, time = as.POSIXct(NA, tz = "UTC"), taxon = NA_character_, detected = detected, count = NA_real_)
  }
  times <- as.POSIXct(character(), tz = "UTC")
  for (j in which(y[i, ] == 1L)) {
    n <- sample.int(5L, 1L)
    # a burst of pictures minutes apart, somewhere in the week
    first <- origin + (j - 1) * week + stats::runif(1, 0, 6.9 * 86400)
    times <- c(times, as.POSIXct(round(first + cumsum(c(0, stats::runif(n - 1L, 20, 900))), "secs")))
  }
  out <- if (length(times)) {
    cbind(unit[rep(1L, length(times)), ], time = times, taxon = taxon, detected = 1L, count = 1)
  } else {
    blank(unit, 0L)
  }
  if (i == failed) {
    # the camera stayed out but recorded nothing it can vouch for: a second unit that cannot say
    lost <- unit
    lost$visit <- paste0(sites[i], "-b")
    lost$start <- unit$end
    lost$end <- origin + n_week * week
    lost$effort <- (n_week - weeks) * 7
    out <- rbind(out, blank(lost, NA_integer_))
  }
  out
}

records <- do.call(rbind, lapply(seq_len(n_site), unit_rows))
rownames(records) <- NULL
records <- pk_records_check(records)
history <- pk_history_build(records, taxon = taxon, visit = 7)
if (!identical(unname(history), y) || !identical(rownames(history), sites)) {
  stop("the history built from the records is not the one drawn, so nothing is written")
}
attr(records, "truth") <- truth

fs::dir_create("inst/extdata")
saveRDS(records, "inst/extdata/records_start.rds", version = 2)
cat("wrote inst/extdata/records_start.rds:", nrow(records), "rows,", n_site, "sites,",
    sum(records$detected %in% 1L), "pictures of deer,", sum(is.na(records$taxon)), "no-taxon rows\n")
cat("seen at", sum(rowSums(y, na.rm = TRUE) > 0), "sites, held by", sum(truth$z), "\n")
