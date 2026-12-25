# Units larger than a deployment, and a history's calendar, measured on a Wildlife Insights survey
# through the exported functions (peek#79, peek#130): the survey read with pk_records_wi(), its
# deployments made units with pk_history_units(), and weekly histories built with
# pk_history_build() on three calendars, each fitted with pk_fit_occupancy() with every week kept,
# with weeks out at least half kept, and with log days out (pk_history_days()) on detection:
#   UTC days         `utc_offset` dropped before the units are made, so days and cuts are UTC's
#   cameras' days    the table as read
#   from each site   the cameras' days, with from = "site"
#
# Usage, from the package root, with the code committed:
#   WI_BUNDLE=<the unzipped bundle> WI_DATASET=<a name for the survey; its `dataset` in the fixes> \
#   WI_OFFSET=<hours the cameras' clock was ahead of UTC; empty reads the clock as written> \
#   WI_FIXES=<the fixes CSV, or empty> \
#   WI_REPORT=<the directory holding the first user's report tables, or empty> \
#   UNITS=<a column of the deployments, such as event_name, cut days such as 04-01,10-01, or empty> \
#   TAXA=<one taxon or more, as the table writes them, comma separated> \
#   Rscript data-raw/history_units_measure.R 2>&1 |
#     tee data-raw/logs/history_units_measure/<yyyymmdd>_i<N>_history_units_measure_<name>.txt
#
# With UNITS a column, it is joined from attr(x, "deployments") by `visit`, as pk_records_wi()'s
# help shows. With WI_REPORT, the units on the cameras' days are held to the report's own
# `deployments.csv`, one row per piece of a deployment: the same pieces, and each of our units the
# same pieces as one of its units. It stops on any difference, unless the cut keeps every
# detection and every day out, and unless the matrix of days agrees with each history: the same
# cells, and under half a week where min_share = 0.5 leaves a week out.

pkgload::load_all(quiet = TRUE)
options(width = 180)
dir_bundle <- Sys.getenv("WI_BUNDLE")
path_fixes <- Sys.getenv("WI_FIXES")
dataset <- Sys.getenv("WI_DATASET")
dir_report <- Sys.getenv("WI_REPORT")
units_spec <- Sys.getenv("UNITS")
taxa <- strsplit(Sys.getenv("TAXA"), ",", fixed = TRUE)[[1]]
offset <- if (nzchar(Sys.getenv("WI_OFFSET"))) as.numeric(Sys.getenv("WI_OFFSET")) else NULL
if (!nzchar(dataset) || !length(taxa)) stop("set WI_DATASET and TAXA")
cuts <- if (grepl("^[0-9]{2}-[0-9]{2}(,[0-9]{2}-[0-9]{2})*$", units_spec)) strsplit(units_spec, ",")[[1]] else NULL
f <- c(deployments = file.path(dir_bundle, "deployments.csv"))
if (nzchar(path_fixes)) f <- c(f, fixes = path_fixes)
if (nzchar(dir_report)) f <- c(f, report_deployments = file.path(dir_report, "deployments.csv"))
absent <- f[!file.exists(f)]
if (length(absent)) stop("no file at: ", paste(names(absent), collapse = ", "))

cat("history_units_measure", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "dataset", dataset, "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE), "on R", as.character(getRversion()), "\n")
sha <- function(p) as.character(openssl::sha256(file(p)))
for (i in seq_along(f)) cat(sprintf("%-19s sha256 %s  %s\n", names(f)[i], sha(f[[i]]), basename(f[[i]])))
for (p in peek:::wi_images_files(dir_bundle)) cat(sprintf("%-19s sha256 %s  %s\n", "images", sha(p), basename(p)))

fixes <- NULL
if (nzchar(path_fixes)) {
  fixes <- peek:::wi_csv_read(path_fixes)
  if (!"dataset" %in% names(fixes)) stop("the fixes file has no `dataset` column")
  fixes <- fixes[fixes$dataset %in% dataset, , drop = FALSE]
}
x <- pk_records_wi(dir_bundle, survey = dataset, fixes = fixes, utc_offset = offset)
dep <- attr(x, "deployments")
x <- pk_records_check(x)
cat("\nread:", length(unique(x$visit)), "deployments at", length(unique(x$site)), "places;",
    sum(x$detected %in% 1L), "detections; event name on", sum(!is.na(dep$event_name)), "of", nrow(dep),
    "deployments; fixes given:", NROW(fixes), "; offset given:", if (is.null(offset)) "none" else offset, "\n")

by_column <- nzchar(units_spec) && is.null(cuts)
if (by_column) {
  if (!units_spec %in% names(dep)) stop("the deployments have no column ", units_spec)
  x[[units_spec]] <- dep[[units_spec]][match(x$visit, dep$deployment_id)]
}
make_units <- function(d) {
  if (!nzchar(units_spec)) return(d)
  if (by_column) pk_history_units(d, by = units_spec) else pk_history_units(d, cuts = cuts)
}
u <- make_units(x)
if (by_column) {
  cat("units by", units_spec, "\n")
} else if (nzchar(units_spec)) {
  cat("units cut at", paste(cuts, collapse = ", "), "(the cameras' midnight)\n")
} else {
  cat("units: each place, as read\n")
}
piece <- unique(u[c("visit", "site")])
cat("units:", length(unique(u$site)), "from", nrow(piece), "pieces of deployments\n")

# the cut keeps every detection, once, and every day out
seen <- function(d) {
  d <- d[d$detected %in% 1L, , drop = FALSE]
  sort(paste(d$visit, format(as.numeric(d$time), digits = 15), d$taxon, d$count, sep = "|"), method = "radix")
}
if (!identical(seen(x), seen(u))) stop("the units do not hold the detections the deployments do")
days_x <- sum(pk_effort_tally(x)$days)
days_u <- sum(pk_effort_tally(u)$days)
if (abs(days_x - days_u) > 1e-6) stop("the units hold ", days_u, " days out where the deployments hold ", days_x)
cat("detections kept:", sum(u$detected %in% 1L), "of", sum(x$detected %in% 1L), "; days out",
    round(days_u, 2), "of", round(days_x, 2), "\n")

# held to the report's own units: one row a piece of a deployment
if (nzchar(dir_report)) {
  rd <- peek:::wi_csv_read(f[["report_deployments"]])
  own <- if ("wi_deployment_id" %in% names(rd)) rd$wi_deployment_id else rd$deployment_id
  if (is.null(cuts)) {
    report_piece <- own
    our_piece <- piece$visit
  } else {
    # each report row's period: the last cut on or before its first date
    start <- as.Date(rd$start_date)
    years <- seq(as.integer(format(min(start), "%Y")) - 1L, as.integer(format(max(start), "%Y")))
    at <- sort(as.Date(paste0(rep(years, each = length(cuts)), "-", cuts)))
    report_piece <- paste(own, at[findInterval(as.numeric(start), as.numeric(at))])
    our_piece <- paste(piece$visit, u$period[match(piece$site, u$site)])
  }
  cat("the report:", length(unique(rd$placename)), "units from", nrow(rd), "pieces\n")
  only_ours <- setdiff(our_piece, report_piece)
  only_report <- setdiff(report_piece, our_piece)
  cat("pieces only here:", length(only_ours), "; only in the report:", length(only_report), "\n")
  if (length(only_ours) || length(only_report)) {
    print(utils::head(only_ours))
    print(utils::head(only_report))
    stop("the pieces differ from the report's")
  }
  if (anyDuplicated(report_piece)) stop("the report repeats a piece")
  pair <- unique(data.frame(ours = piece$site, report = rd$placename[match(our_piece, report_piece)]))
  split_ours <- sum(duplicated(pair$ours))
  split_report <- sum(duplicated(pair$report))
  cat("units here in more than one report unit:", split_ours, "; report units in more than one here:",
      split_report, "\n")
  if (split_ours || split_report) stop("the units are not the report's")
  cat("the units are the report's, piece for piece\n")
}

unnamed <- setdiff(taxa, x$taxon)
if (length(unnamed)) stop("the table never names ", paste(unnamed, collapse = ", "))

# the calendars: the records each history is built from, and where its weeks begin
calendars <- list("cameras' days" = list(d = u, from = "survey"), "from each site" = list(d = u, from = "site"))
if (!is.null(offset)) {
  utc <- make_units(x[setdiff(names(x), "utc_offset")])
  calendars <- c(list("UTC days" = list(d = utc, from = "survey")), calendars)
}
weeks <- function(k, taxon, share) {
  pk_history_build(k$d, taxon = taxon, visit = 7, from = k$from, min_share = share)
}

# weeks, the short ones, and the matrix of days held to both
short_weeks <- function(k) {
  all <- weeks(k, taxa[1], 0)
  half <- weeks(k, taxa[1], 0.5)
  whole <- weeks(k, taxa[1], 1)
  days <- pk_history_days(k$d, visit = 7, from = k$from)
  if (!identical(dimnames(days), dimnames(all)) || !identical(is.na(days), is.na(all))) {
    stop("the matrix of days has not the history's cells")
  }
  if (!identical(which(is.na(half) & !is.na(all)), which(days < 3.5))) {
    stop("the weeks under half are not the ones min_share leaves out")
  }
  data.frame(rows = nrow(all), columns = ncol(all), weeks = sum(!is.na(all)),
             under_half = sum(days < 3.5, na.rm = TRUE), not_whole = sum(is.na(whole) & !is.na(all)),
             shortest_seconds = round(min(days, na.rm = TRUE) * 86400))
}
cat("\nweeks (visit = 7), by place on the cameras' days, then by unit on each calendar:\n")
print(do.call(rbind, c(list("places, cameras' days" = short_weeks(list(d = x, from = "survey"))),
                       lapply(calendars, short_weeks))))

# the fits
quiet_fit <- function(...) {
  said <- character()
  fit <- withCallingHandlers(pk_fit_occupancy(..., nsim = 0), warning = function(w) {
    said <<- c(said, conditionMessage(w))
    invokeRestart("muffleWarning")
  })
  list(fit = fit, said = said)
}
rows <- list()
for (tx in taxa) {
  for (nm in names(calendars)) {
    k <- calendars[[nm]]
    y0 <- weeks(k, tx, 0)
    seen0 <- rowSums(y0 == 1L, na.rm = TRUE) > 0
    days <- pk_history_days(k$d, visit = 7, from = k$from)
    for (keep in c("every week", "half or more", "log days")) {
      y <- if (keep == "half or more") weeks(k, tx, 0.5) else y0
      r <- if (keep == "log days") quiet_fit(y, p = ~ log(days), visit = list(days = days)) else quiet_fit(y)
      est <- r$fit$estimates
      co <- r$fit$coefficients
      rows[[length(rows) + 1]] <- data.frame(
        taxon = tx, calendar = nm, fit = keep, visits = sum(!is.na(y)), units = sum(rowSums(!is.na(y)) > 0),
        units_losing_every_detection = sum(seen0 & !(rowSums(y == 1L, na.rm = TRUE) > 0)),
        occupancy = round(est$estimate[est$parameter == "psi"], 3),
        weekly_detection = round(est$estimate[est$parameter == "p"], 3),
        slope = if (keep == "log days") round(co$estimate[co$term == "log(days)"], 2) else NA_real_,
        warnings = length(r$said)
      )
      for (w in unique(r$said)) cat("  ", tx, "on", nm, "with", keep, "warned:", w, "\n")
    }
  }
}
cat("\nfits (pk_fit_occupancy; no covariates but log days out on detection, where `fit` says so):\n")
print(do.call(rbind, rows), row.names = FALSE)
cat("\ndone", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n")
