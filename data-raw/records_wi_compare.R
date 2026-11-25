# pk_records_wi() on a Wildlife Insights bundle, against the four tables the first user's
# camera report reads now, built from the same bundle by an earlier, untested reader (peek#25).
# The two describe the same deployments and the same pictures in different shapes, and where
# they differ, the difference is counted under its cause here.
#
# Usage, from the package root, with the code committed:
#   WI_BUNDLE=<the unzipped bundle> WI_REPORT=<the directory holding the report's four tables> \
#   WI_FIXES=<the fixes CSV> WI_DATASET=<its `dataset` value, and the survey's name> \
#   Rscript data-raw/records_wi_compare.R 2>&1 |
#     tee data-raw/logs/records_wi_compare/<yyyymmdd>_i25_records_wi_compare_<name>.txt
#
# The report's tables cut each deployment into units of their own (a site-year, or a camera
# position in one season, whose rows name the bundle's deployment in `wi_deployment_id`), keep
# dates and not times, keep blank pictures and pictures outside their deployment, and keep one
# row per picture and identification. So the comparison is made by the bundle's deployment, and
# these differences are expected, each counted where it is found:
#   - a unit's place: the report writes `<place>_<event or season>`; its physical place is its
#     `point`, and a fuzzed deployment's unit is its own id, as the reader's site is;
#   - effort: the report counts whole dates, start to end inclusive; the reader counts the
#     instants between start and end, an end at midnight read as the last second of its date,
#     so the reader's is between 0 and 2 days less;
#   - a picture outside its deployment's start and end: the report keeps it, the reader drops it;
#   - a picture that names no taxon and no label, or whose deployment the bundle lacks: the
#     report keeps it, the reader drops it;
#   - pictures of one taxon in one second of a deployment: the report keeps each row, the reader
#     merges them into one.
# It stops, writing nothing more, on an input it cannot read, and ends with an error on a
# difference it has no cause for.

pkgload::load_all(quiet = TRUE)
dir_bundle <- Sys.getenv("WI_BUNDLE")
dir_report <- Sys.getenv("WI_REPORT")
path_fixes <- Sys.getenv("WI_FIXES")
dataset <- Sys.getenv("WI_DATASET")
if (!nzchar(dataset)) stop("set WI_DATASET")
f <- c(
  deployments = file.path(dir_bundle, "deployments.csv"), fixes = path_fixes,
  report_deployments = file.path(dir_report, "deployments.csv"), report_images = file.path(dir_report, "images.csv")
)
absent <- f[!file.exists(f)]
if (length(absent)) stop("no file at: ", paste(names(absent), collapse = ", "))
images_files <- peek:::wi_images_files(dir_bundle)

cat("records_wi_compare", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "dataset", dataset, "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE), "\n")
sha <- function(p) as.character(openssl::sha256(file(p)))
for (i in seq_along(f)) cat(sprintf("%-19s sha256 %s  %s\n", names(f)[i], sha(f[[i]]), basename(f[[i]])))
for (p in images_files) cat(sprintf("%-19s sha256 %s  %s\n", "images", sha(p), basename(p)))

fixes <- peek:::wi_csv_read(path_fixes)
if (!"dataset" %in% names(fixes)) stop("the fixes file has no `dataset` column")
fixes <- fixes[fixes$dataset %in% dataset, , drop = FALSE]
t0 <- Sys.time()
x <- pk_records_wi(dir_bundle, survey = dataset, fixes = fixes)
cat("\nreader:", nrow(x), "rows,", sum(x$detected == 1), "detections,", length(unique(x$visit)), "deployments at",
    length(unique(x$site)), "sites, in", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), "s;",
    "fixes given:", nrow(fixes), "\n")
dep <- attr(x, "deployments")
ch <- attr(x, "checks")

cd <- peek:::wi_csv_read(f[["report_deployments"]])
ci <- peek:::wi_csv_read(f[["report_images"]])
own <- if ("wi_deployment_id" %in% names(cd)) cd$wi_deployment_id else cd$deployment_id
cat("report: ", nrow(cd), "units from", length(unique(own)), "deployments;", nrow(ci), "pictures\n")
unexplained <- character()
miss <- function(what, n) if (n > 0) unexplained <<- c(unexplained, paste(n, what))

cat("\n== 1. deployments\n")
only_reader <- setdiff(dep$deployment_id, own)
only_report <- setdiff(own, dep$deployment_id)
cat("only in the reader:", length(only_reader), " only in the report:", length(only_report), "\n")
miss("deployments in one and not the other", length(only_reader) + length(only_report))

cat("\n== 2. place\n")
point <- if ("point" %in% names(cd)) cd$point else rep(NA_character_, nrow(cd))
report_site <- ifelse(is.na(point), own, point)
site_of <- tapply(report_site, own, function(v) paste(sort(unique(v), method = "radix"), collapse = " | "))
k <- match(dep$deployment_id, names(site_of))
d_site <- !is.na(k) & dep$site != site_of[k]
cat("deployments whose site differs from the report's place:", sum(d_site), "of", sum(!is.na(k)), "\n")
if (any(d_site)) print(utils::head(data.frame(deployment = dep$deployment_id[d_site], reader = dep$site[d_site],
                                              report = site_of[k][d_site]), 10), row.names = FALSE)
miss("sites that differ from the report's place", sum(d_site))
cat("the report's units: ", length(unique(cd$placename)), " (its place by event or season); the reader's sites: ",
    length(unique(dep$site)), "\n", sep = "")

cat("\n== 3. dates and effort\n")
first <- tapply(cd$start_date, own, min)
last <- tapply(cd$end_date, own, max)
k <- match(dep$deployment_id, names(first))
s_date <- format(dep$start, "%Y-%m-%d", tz = "UTC")
e_date <- format(dep$end, "%Y-%m-%d", tz = "UTC")
d_date <- !is.na(k) & (s_date != first[k] | e_date != last[k])
cat("deployments whose first or last date differs:", sum(d_date), "of", sum(!is.na(k)), "\n")
miss("deployments whose dates differ", sum(d_date))
whole <- as.numeric(as.Date(last[k]) - as.Date(first[k])) + 1
ours <- as.numeric(difftime(dep$end, dep$start, units = "days"))
gap <- whole - ours
cat("report's whole dates minus the reader's effort, in days (fewest / median / most):",
    paste(signif(stats::quantile(gap, c(0, 0.5, 1), names = FALSE, na.rm = TRUE), 6), collapse = " / "), "\n")
cat("  of them exactly one second (an end read as the last second of its date):",
    sum(abs(gap * 86400 - 1) < 1e-3, na.rm = TRUE), "\n")
odd_gap <- !is.na(gap) & !(gap >= 0 & gap < 2)
cat("  outside 0 to 2 days:", sum(odd_gap), "\n")
miss("deployments whose effort is not 0 to 2 days under the report's whole dates", sum(odd_gap))
cat("total effort: report", sum(whole, na.rm = TRUE), "camera dates; reader", round(sum(ours), 2), "camera days\n")

cat("\n== 4. detections\n")
# the report's pictures as the reader reads them, step by step, each step a cause
ci$deployment <- own[match(ci$deployment_id, cd$deployment_id)]
# written here, not taken from the reader, so a defect in the reader's trim or its blank labels
# cannot move both sides of the comparison together
for (k2 in c("genus", "species", "common_name")) {
  ci[[k2]] <- trimws(ci[[k2]], whitespace = "[\\h\\v]")
  ci[[k2]][ci[[k2]] %in% ""] <- NA
}
blank <- ci$common_name %in% c("Blank", "No CV Result", "CV Failed")
cat("report pictures:", nrow(ci), "; blank:", sum(blank), "; given as blank (is_blank 1):", sum(ci$is_blank == "1"),
    "\n")
miss("pictures blank by one reading and not the other", sum(blank != (ci$is_blank == "1")))
orphan <- is.na(ci$deployment)
cat("pictures of a deployment the bundle lacks:", sum(orphan), "; the reader's count:",
    ch$n[ch$id == "rec_orphan"], "\n")
miss("pictures of a missing deployment, counted differently", sum(orphan) - ch$n[ch$id == "rec_orphan"])
det <- ci[!blank & !orphan, ]
det$taxon <- ifelse(!is.na(det$genus) & !is.na(det$species), paste(det$genus, det$species), det$common_name)
no_name <- is.na(det$taxon)
cat("pictures not blank:", nrow(det), "; naming no taxon and no label:", sum(no_name),
    "; the reader's count of those:", ch$n[ch$id == "rec_no_name"], "\n")
miss("pictures naming nothing, counted differently", sum(no_name) - ch$n[ch$id == "rec_no_name"])
det <- det[!no_name, ]
det$time <- as.POSIXct(det$timestamp, format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
k <- match(det$deployment, dep$deployment_id)
outside <- det$time < dep$start[k] | det$time > dep$end[k]
cat("outside their deployment's start and end:", sum(outside), "; the reader's count:", ch$n[ch$id == "rec_outside"],
    "\n")
miss("pictures outside their deployment, counted differently", sum(outside) - ch$n[ch$id == "rec_outside"])
det <- det[!outside, ]
key <- paste(det$deployment, det$taxon, as.numeric(det$time), sep = "\002")
dup <- duplicated(key)
cat("rows repeating a taxon in a second of their deployment:", sum(dup), "; the reader's count:",
    ch$n[ch$id == "rec_merged"], "\n")
miss("rows merged, counted differently", sum(dup) - ch$n[ch$id == "rec_merged"])
want <- table(paste(det$deployment, det$taxon, sep = "\002")[!dup])
got_x <- x[x$detected == 1, ]
got <- table(paste(got_x$visit, got_x$taxon, sep = "\002"))
keys <- union(names(want), names(got))
d_rows <- as.integer(want[keys]) - as.integer(got[keys])
d_rows[is.na(d_rows)] <- ifelse(is.na(want[keys]), -1L, 1L)[is.na(d_rows)]
cat("deployment and taxon pairs:", length(keys), "; whose detections differ in number:", sum(d_rows != 0), "\n")
miss("deployment and taxon pairs whose detections differ", sum(d_rows != 0))
# a second with one report row: its count is that row's number_of_objects
single <- !(key %in% key[dup])
sk <- paste(det$deployment, det$taxon, format(det$time, "%Y-%m-%d %H:%M:%S", tz = "UTC"), sep = "\002")[single]
xk <- paste(got_x$visit, got_x$taxon, format(got_x$time, "%Y-%m-%d %H:%M:%S", tz = "UTC"), sep = "\002")
theirs <- suppressWarnings(as.numeric(det$number_of_objects[single]))
mine <- got_x$count[match(sk, xk)]
cat("seconds with one picture row:", length(sk), "; whose count differs:",
    sum(xor(is.na(theirs), is.na(mine)) | (theirs != mine) %in% TRUE), "\n")
miss("single-row seconds whose count differs", sum(xor(is.na(theirs), is.na(mine)) | (theirs != mine) %in% TRUE))

cat("\n== 5. deployments with no detection\n")
quiet <- x$visit[x$detected == 0]
loud <- unique(det$deployment)
cat("the reader's no-taxon rows:", length(quiet), "; of them with a report detection inside their dates:",
    sum(quiet %in% loud), "\n")
miss("no-taxon deployments the report has a detection for", sum(quiet %in% loud))

cat("\n== the reader's checks that found something\n")
found <- ch[ch$verdict == "found", c("id", "value")]
for (i in seq_len(nrow(found))) cat(sprintf("  %-22s %s\n", found$id[i], strtrim(found$value[i], 110)))

cat("\n== differences with no cause:", if (length(unexplained)) "" else "none", "\n")
if (length(unexplained)) {
  cat(paste0("  ", unexplained, "\n"), sep = "")
  stop("differences with no cause; see above")
}
