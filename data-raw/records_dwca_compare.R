# pk_records_dwca() on the two published archives of baited video it was written for, against the
# camera-trap tables the first user reads now, built from the same archives by another script
# (peek#28). Where the two differ, the difference is counted under its cause here.
#
# Usage, from the package root, with the code committed:
#   DWCA_RAW=<holds aims_bruvs/dwca and sw_corner/dwca, the archives unzipped> \
#   DWCA_TABLES=<holds aims_bruvs and sw_corner, each the four tables> \
#   Rscript data-raw/records_dwca_compare.R 2>&1 |
#     tee data-raw/logs/records_dwca_compare/<yyyymmdd>_i28_records_dwca_compare_bruvs.txt
#
# The tables are compared row by row on a key, never by a total alone: two readings can share a
# total and disagree on every drop. What the key needs and the tables lack (the scientific name
# as written) is read from the archive by read.delim(), not by the reader, so a defect of the
# reader cannot move both sides together. These differences are expected, each counted:
#   - aims_bruvs: records of one taxon at one second of a drop, which the tables keep as rows and
#     the reader adds into one;
#   - sw_corner: an event row with no fish whose id another campaign's drop used. The tables' script
#     calls an event empty where its id is in no occurrence, so it misses these; the reader matches
#     the date too;
#   - sw_corner: the two drops named "failed", left out of both, here by `drop`.
# It ends with an error on a difference it has no cause for.

pkgload::load_all(quiet = TRUE)
raw <- Sys.getenv("DWCA_RAW")
tables <- Sys.getenv("DWCA_TABLES")
f <- c(
  aims_meta = file.path(raw, "aims_bruvs/dwca/meta.xml"),
  aims_occurrence = file.path(raw, "aims_bruvs/dwca/occurrence.txt"),
  swc_meta = file.path(raw, "sw_corner/dwca/meta.xml"), swc_event = file.path(raw, "sw_corner/dwca/event.txt"),
  swc_occurrence = file.path(raw, "sw_corner/dwca/occurrence.txt"),
  aims_deployments = file.path(tables, "aims_bruvs/deployments.csv"),
  aims_images = file.path(tables, "aims_bruvs/images.csv"),
  swc_deployments = file.path(tables, "sw_corner/deployments.csv"),
  swc_images = file.path(tables, "sw_corner/images.csv")
)
absent <- names(f)[!file.exists(f)]
if (length(absent)) stop("no file for: ", paste(absent, collapse = ", "), ". Set DWCA_RAW and DWCA_TABLES.")

cat("records_dwca_compare", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE), "; xml2", as.character(packageVersion("xml2")),
    "\n")
for (i in names(f)) cat(sprintf("%-17s sha256 %s\n", i, as.character(openssl::sha256(file(f[[i]])))))

delim <- function(p) {
  utils::read.delim(p, quote = "", na.strings = "", comment.char = "", colClasses = "character", encoding = "UTF-8")
}
csv <- function(p) utils::read.csv(p, colClasses = "character", na.strings = "", encoding = "UTF-8")
unexplained <- character()
miss <- function(what, n) if (n > 0) unexplained <<- c(unexplained, paste(n, what))
# rows of `a` and `b` that are not in the other, each row as often as it is there
apart <- function(a, b) {
  n <- function(v) ave(seq_along(v), v, FUN = seq_along)
  a <- paste(a, n(a), sep = "\r")
  b <- paste(b, n(b), sep = "\r")
  c(reader = sum(!a %in% b), tables = sum(!b %in% a))
}
same <- function(what, a, b) {
  d <- apart(a, b)
  cat(sprintf("%-62s reader %6d  tables %6d  only in one: %d / %d\n", what, length(a), length(b), d[[1]], d[[2]]))
  miss(paste(what, "in one and not the other"), sum(d))
}
number <- function(v) sprintf("%.10g", as.numeric(v))
key <- function(...) paste(..., sep = "\t")
# a time on the clock the archive wrote it on
local <- function(t, offset) format(t + ifelse(is.na(offset), 0, offset) * 3600, "%Y-%m-%d %H:%M:%S", tz = "UTC")
checks <- function(x) {
  ch <- attr(x, "checks")
  cat("the reader's checks:\n")
  cat(sprintf("  %-22s %-5s %6.0f  %s\n", ch$id, ch$verdict, ch$n, ch$value), sep = "")
}
# Instants worked out by hand from the archive's text, not by any code: each is a record of `taxon`
# in `visit` at `utc`.
typed <- function(x, visit, taxon, utc, column) {
  there <- key(visit, taxon, utc) %in% key(x$visit, x$taxon, format(x[[column]], "%Y-%m-%d %H:%M:%S", tz = "UTC"))
  cat("times worked out by hand:", sum(there), "of", length(there), "are in the table\n")
  miss("times worked out by hand that the table lacks", sum(!there))
}

cat("\n== 1. aims_bruvs: an archive of occurrences, each record its own instant\n")
x <- pk_records_dwca(dirname(f[["aims_meta"]]), "aims_bruvs", event = function(o) sub("_[^_]+$", "", o$occurrenceID),
                     dates = "record")
e <- attr(x, "events")
checks(x)
dep <- csv(f[["aims_deployments"]])
img <- csv(f[["aims_images"]])
o <- delim(f[["aims_occurrence"]])
img$name <- o$scientificName[match(img$image_id, o$occurrenceID)]
if (anyNA(img$name)) stop("a picture of the tables is no record of the archive")
same("drops, with their place and date",
     key(e$visit, number(e$longitude), number(e$latitude), substr(local(e$start, e$utc_offset), 1, 10)),
     key(dep$deployment_id, number(dep$longitude), number(dep$latitude), dep$start_date))
cat("sites:", length(unique(x$site)), "; places in the tables:", length(unique(key(dep$longitude, dep$latitude))), "\n")
miss("sites more or fewer than the tables' places",
     abs(length(unique(x$site)) - length(unique(key(dep$longitude, dep$latitude)))))
at <- key(img$deployment_id, img$name, img$timestamp)
twice <- length(at) - length(unique(at))
cat("records of a taxon at a second its drop already has:", twice, "; rows the reader added:",
    attr(x, "checks")$n[attr(x, "checks")$id == "rec_added"], "\n")
total <- tapply(as.numeric(img$number_of_objects), at, sum)
same("drop, taxon, clock time and count, those seconds added up",
     key(x$visit, x$taxon, local(x$time, x$utc_offset), number(x$count)), key(names(total), number(total)))
# the tables' rows are the archive's records, in the archive's words
blind <- !grepl("(Z|[+-][0-9:]+)$", substr(o$eventDate[match(img$image_id, o$occurrenceID)], 11, 99))
n_blind <- sum(blind & !duplicated(at))
cat("records with no offset in the archive:", sum(blind), "; less those added into another's row:", n_blind,
    "; rows whose `utc_offset` is NA:", sum(is.na(x$utc_offset)), "\n")
miss("records whose offset is missing on one side alone", abs(n_blind - sum(is.na(x$utc_offset))))
# 09:43:02+10:00 on 27 April 2004, 17:15:46+9:30, 09:24:32+9:30, and 09:36:23 with no offset
typed(x, c("2279_3", "TS_3_2", "DAR9_5", "WL1_1"),
      c("Echeneis naucrates Linnaeus, 1758", "Aprion virescens Valenciennes, 1830",
        "Cephalopholis boenak (Bloch, 1790)",
        "Chlorurus sordidus (Forssk\u00e5l, 1775)"),
      c("2004-04-26 23:43:02", "2002-05-27 07:45:46", "2003-08-20 23:54:32", "1999-12-03 09:36:23"), "time")

cat("\n== 2. sw_corner: an archive of events, its `Z` on a clock 8 hours ahead of UTC\n")
failed <- c("08 - failed:2020-06-02T11:36:36Z", "11 - failed:2020-06-02T11:55:55Z")
x <- pk_records_dwca(dirname(f[["swc_meta"]]), "sw_corner", event = c("eventID", "eventDate"), utc_offset = 8,
                     drop = failed)
e <- attr(x, "events")
checks(x)
dep <- csv(f[["swc_deployments"]])
img <- csv(f[["swc_images"]])
o <- delim(f[["swc_occurrence"]])
ev <- delim(f[["swc_event"]])
# the tables name a drop campaign:id:date; the archive's own name for it is its id and date
dep$id <- sub("^[^:]+:(.*):[0-9-]{10}$", "\\1", dep$deployment_id)
fish <- is.na(dep$zero_status)
e$date <- substr(local(e$start, e$utc_offset), 1, 10)
found <- e$n_records > 0
same("drops with fish, by id, place and date",
     key(e$eventID, number(e$longitude), number(e$latitude), e$date)[found],
     key(dep$id, number(dep$longitude), number(dep$latitude), dep$start_date)[fish])
img$id <- dep$id[match(img$deployment_id, dep$deployment_id)]
img$name <- substring(img$image_id, nchar(img$deployment_id) + 2L)
seen <- x[x$detected %in% 1L, ]
same("drop, clock time, taxon and count",
     key(e$eventID[match(seen$visit, e$visit)], local(seen$start, seen$utc_offset), seen$taxon, number(seen$count)),
     key(img$id, img$timestamp, img$name, number(img$number_of_objects)))
ours <- key(e$eventID, number(e$longitude), number(e$latitude), e$date)[!found]
theirs <- key(dep$id, number(dep$longitude), number(dep$latitude), dep$start_date)[!fish]
cat("empty drops: reader", length(ours), "; tables", length(theirs), "\n")
miss("empty drops of the tables the reader lacks", sum(!theirs %in% ours))
extra <- e[!found, ][!ours %in% theirs, ]
# the archive's own word on each: fish under its id, and none of them at its date
written <- key(o$eventID, sub("T", " ", sub("Z$", "", o$eventDate)))
reused <- extra$eventID %in% o$eventID & !key(extra$eventID, local(extra$start, extra$utc_offset)) %in% written
cat("empty drops the tables lack:", nrow(extra), "; of them, an id that another campaign's fish are under:",
    sum(reused), "\n")
cat(strwrap(paste(extra$visit, collapse = ", "), 110, prefix = "  "), sep = "\n")
miss("empty drops the tables lack for no known cause", sum(!reused))
miss("empty drops that are not rows of no taxon and 0", sum(!found) - sum(is.na(x$taxon) & x$detected %in% 0L))
cat("failed drops in the event file:", sum(grepl("fail", ev$eventID)), "; left out:", length(failed), "\n")
miss("failed drops not left out", sum(grepl("fail", ev$eventID)) - length(failed))
# 11:05:05 on 9 March 2021 on a clock 8 hours ahead
typed(x, "1:2021-03-09T11:05:05Z", "Ophthalmolepis lineolatus (Valenciennes, 1839)", "2021-03-09 03:05:05", "start")

cat("\n")
if (length(unexplained)) stop("differences with no cause: ", paste(unexplained, collapse = "; "))
cat("every difference has a cause\n")
