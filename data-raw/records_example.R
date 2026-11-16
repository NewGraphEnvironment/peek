# The small detection-record table the examples read (peek#2): a simulated camera survey,
# nothing measured anywhere. Twelve sites, one camera each for four weeks; two were swapped
# half way, so they hold two visits. Deer are at the sites `pk_sim_occupancy()` says, and a
# week that detects them gets one to four pictures; bears turn up at a few sites.
#
# Usage, from the package root:
#   Rscript data-raw/records_example.R
# Writes inst/extdata/records_example.rds. The seed is fixed, so a second run writes the same
# rows; saveRDS() adds no timestamp, so the file is the same bytes.

pkgload::load_all(".", quiet = TRUE)
set.seed(20261116)

n_site <- 12L
n_week <- 4L
origin <- as.POSIXct("2025-06-02 16:00:00", tz = "UTC")  # a Monday
y <- pk_sim_occupancy(n_site, n_week, psi = 0.6, p = 0.5)
sites <- sprintf("site%02d", seq_len(n_site))
swapped <- c(4L, 9L)

unit_rows <- function(i) {
  begin <- origin + (i %% 3) * 3600
  finish <- begin + n_week * 7 * 86400
  times <- as.POSIXct(character(), tz = "UTC")
  taxa <- character()
  for (j in which(y[i, ] == 1L)) {
    n <- sample.int(4L, 1L)
    # a burst of pictures minutes apart, somewhere in the week
    first <- begin + (j - 1) * 7 * 86400 + stats::runif(1, 0, 6.9 * 86400)
    times <- c(times, first + cumsum(c(0, stats::runif(n - 1L, 20, 600))))
    taxa <- c(taxa, rep("Odocoileus hemionus", n))
  }
  if (i %in% c(2L, 4L, 7L)) {
    times <- c(times, begin + stats::runif(1, 0, n_week * 7 * 86400))
    taxa <- c(taxa, "Ursus americanus")
  }
  # a swapped camera: two deployments that share the handover instant
  cut <- if (i %in% swapped) begin + 14 * 86400 else finish
  visits <- data.frame(
    visit = if (i %in% swapped) paste0(sites[i], c("-a", "-b")) else paste0(sites[i], "-a"),
    start = if (i %in% swapped) c(begin, cut) else begin,
    end = if (i %in% swapped) c(cut, finish) else finish
  )
  out <- lapply(seq_len(nrow(visits)), function(k) {
    v <- visits[k, ]
    mine <- times >= v$start & (times < v$end | (k == nrow(visits) & times <= v$end))
    base <- data.frame(
      survey = "example", site = sites[i], visit = v$visit, replicate = NA_character_,
      start = v$start, end = v$end, effort = as.numeric(difftime(v$end, v$start, units = "days")),
      effort_unit = "day", stringsAsFactors = FALSE
    )
    if (!any(mine)) {
      return(cbind(base, time = as.POSIXct(NA, tz = "UTC"), taxon = NA_character_, detected = 0L, count = NA_real_))
    }
    cbind(base[rep(1L, sum(mine)), ], time = times[mine], taxon = taxa[mine], detected = 1L,
          count = as.numeric(sample.int(3L, sum(mine), replace = TRUE)))
  })
  do.call(rbind, out)
}

x <- do.call(rbind, lapply(seq_len(n_site), unit_rows))
x <- x[order(x$site, x$visit, x$time, method = "radix"), ]
x$time <- round(x$time, "secs")
x$time <- as.POSIXct(x$time, tz = "UTC")
rownames(x) <- NULL
x <- pk_records_check(x)

fs::dir_create("inst/extdata")
saveRDS(x, "inst/extdata/records_example.rds", version = 2)
cat("wrote inst/extdata/records_example.rds:", nrow(x), "rows,", length(unique(x$site)), "sites,",
    nrow(unique(x[c("site", "visit")])), "visits,", sum(is.na(x$taxon)), "no-taxon rows\n")
print(table(x$taxon, useNA = "ifany"))
