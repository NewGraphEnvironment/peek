# Units larger than a deployment, and short first and last visits, measured on a Wildlife
# Insights survey through the exported functions (peek#79): the survey read with
# pk_records_wi(), its deployments made units with pk_history_units(), and weekly histories built
# with pk_history_build() at min_share 0, 1/2 and 1, each fitted with pk_fit_occupancy().
#
# Usage, from the package root, with the code committed:
#   WI_BUNDLE=<the unzipped bundle> WI_FIXES=<the fixes CSV> WI_DATASET=<its `dataset` value> \
#   WI_REPORT=<the directory holding the first user's report tables, or empty> \
#   UNITS=<a column of the deployments, such as event_name, or cut days such as 04-01,10-01> \
#   TAXA=<two taxa, as the table writes them, comma separated> \
#   Rscript data-raw/history_units_measure.R 2>&1 |
#     tee data-raw/logs/history_units_measure/<yyyymmdd>_i79_history_units_measure_<name>.txt
#
# With UNITS a column, it is joined from attr(x, "deployments") by `visit`, as pk_records_wi()'s
# help shows. With WI_REPORT, the units are held to the report's own `deployments.csv`, one row
# per piece of a deployment: the same pieces, and each of our units the same pieces as one of
# its units. It stops on any difference, and unless the cut keeps every detection and every
# day out.

pkgload::load_all(quiet = TRUE)
options(width = 120)
dir_bundle <- Sys.getenv("WI_BUNDLE")
path_fixes <- Sys.getenv("WI_FIXES")
dataset <- Sys.getenv("WI_DATASET")
dir_report <- Sys.getenv("WI_REPORT")
units_spec <- Sys.getenv("UNITS")
taxa <- strsplit(Sys.getenv("TAXA"), ",", fixed = TRUE)[[1]]
if (!nzchar(dataset) || !nzchar(units_spec) || length(taxa) != 2L) stop("set WI_DATASET, UNITS and two TAXA")
cuts <- if (grepl("^[0-9]{2}-[0-9]{2}(,[0-9]{2}-[0-9]{2})*$", units_spec)) strsplit(units_spec, ",")[[1]] else NULL
f <- c(deployments = file.path(dir_bundle, "deployments.csv"), fixes = path_fixes)
if (nzchar(dir_report)) f <- c(f, report_deployments = file.path(dir_report, "deployments.csv"))
absent <- f[!file.exists(f)]
if (length(absent)) stop("no file at: ", paste(names(absent), collapse = ", "))

cat("history_units_measure", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "dataset", dataset, "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE), "on R", as.character(getRversion()), "\n")
sha <- function(p) as.character(openssl::sha256(file(p)))
for (i in seq_along(f)) cat(sprintf("%-19s sha256 %s  %s\n", names(f)[i], sha(f[[i]]), basename(f[[i]])))
for (p in peek:::wi_images_files(dir_bundle)) cat(sprintf("%-19s sha256 %s  %s\n", "images", sha(p), basename(p)))

fixes <- peek:::wi_csv_read(path_fixes)
if (!"dataset" %in% names(fixes)) stop("the fixes file has no `dataset` column")
fixes <- fixes[fixes$dataset %in% dataset, , drop = FALSE]
x <- pk_records_wi(dir_bundle, survey = dataset, fixes = fixes)
dep <- attr(x, "deployments")
x <- pk_records_check(x)
cat("\nread:", length(unique(x$visit)), "deployments at", length(unique(x$site)), "places;",
    sum(x$detected %in% 1L), "detections; event name on", sum(!is.na(dep$event_name)), "of", nrow(dep),
    "deployments; fixes given:", nrow(fixes), "\n")

if (is.null(cuts)) {
  if (!units_spec %in% names(dep)) stop("the deployments have no column ", units_spec)
  x[[units_spec]] <- dep[[units_spec]][match(x$visit, dep$deployment_id)]
  u <- pk_history_units(x, by = units_spec)
  cat("units by", units_spec, "\n")
} else {
  u <- pk_history_units(x, cuts = cuts)
  cat("units cut at", paste(cuts, collapse = ", "), "(midnight UTC)\n")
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

# weeks, and the short ones
weeks <- function(d, share) pk_history_build(d, taxon = taxa[1], visit = 7, min_share = share)
short_weeks <- function(d) {
  all <- weeks(d, 0)
  half <- weeks(d, 0.5)
  c(rows = nrow(all), columns = ncol(all), weeks = sum(!is.na(all)), under_half = sum(is.na(half) & !is.na(all)))
}
cat("\nweeks (visit = 7):\n")
print(rbind(places = short_weeks(x), units = short_weeks(u)))

# the fits, at each share
quiet_fit <- function(y) {
  said <- character()
  fit <- withCallingHandlers(pk_fit_occupancy(y, nsim = 0), warning = function(w) {
    said <<- c(said, conditionMessage(w))
    invokeRestart("muffleWarning")
  })
  list(fit = fit, said = said)
}
rows <- list()
for (tx in taxa) {
  y0 <- pk_history_build(u, taxon = tx, visit = 7)
  seen0 <- rowSums(y0 == 1L, na.rm = TRUE) > 0
  for (share in c(0, 0.5, 1)) {
    y <- pk_history_build(u, taxon = tx, visit = 7, min_share = share)
    r <- quiet_fit(y)
    est <- r$fit$estimates
    rows[[length(rows) + 1]] <- data.frame(
      taxon = tx, min_share = share, visits = sum(!is.na(y)), units_with_a_visit = sum(rowSums(!is.na(y)) > 0),
      units_losing_every_detection = sum(seen0 & !(rowSums(y == 1L, na.rm = TRUE) > 0)),
      occupancy = round(est$estimate[est$parameter == "psi"], 3),
      weekly_detection = round(est$estimate[est$parameter == "p"], 3),
      warnings = length(r$said)
    )
    for (w in unique(r$said)) cat("  ", tx, "at", share, "warned:", w, "\n")
  }
}
cat("\nfits (pk_fit_occupancy, no covariates):\n")
print(do.call(rbind, rows), row.names = FALSE)
cat("\ndone", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n")
