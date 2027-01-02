# The weir's reader on the published file of hourly video counts at the Andreafsky River weir, Alaska
# (U.S. Fish and Wildlife Service, ServCat 179677), against the tables made from the same file without
# peek, and with the help page's correction of its seven dates run on it (peek#193).
#
# Usage, from the package root, with the code committed:
#   WEIR=<andreafsky_weir_video_counts.csv> WEIR_IMAGES=<images.csv of the converted tables> \
#   Rscript data-raw/records_weir_compare.R 2>&1 |
#     tee data-raw/logs/records_weir_compare/<yyyymmdd>_i193_records_weir_compare_andreafsky.txt
#
# The tables are the camera-trap tables the first-user repo's `andreafsky_to_wi.R` writes: a row of
# `images.csv` for each hour and code with a count above zero, the seven dates left out there too. It
# stops on an input it cannot read, and ends with an error on any difference: none has a cause it knows.

pkgload::load_all(quiet = TRUE)
f <- c(weir = Sys.getenv("WEIR"), images = Sys.getenv("WEIR_IMAGES"))
absent <- f[!nzchar(f) | !file.exists(f)]
if (length(absent)) stop("no file at: ", paste(names(absent), absent, sep = " = ", collapse = "; "))

cat("records_weir_compare", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE),
    if (length(system("git status --porcelain --untracked-files=no", intern = TRUE))) "(uncommitted changes)", "\n\n")
for (k in names(f)) {
  cat(sprintf("%-6s sha256 %s  %s\n", k, as.character(openssl::sha256(file(f[[k]]))), basename(f[[k]])))
}

wrong <- character()
held <- function(what, got, want) {
  same <- isTRUE(all.equal(got, want, tolerance = 0))
  cat(sprintf("  %-66s %s%s\n", what, paste(format(got), collapse = " "),
              if (same) "" else paste0("  NOT ", paste(format(want), collapse = " "))))
  if (!same) wrong <<- c(wrong, what)
}
same <- function(what, ok) {
  cat(sprintf("  %-66s %s\n", what, if (isTRUE(ok)) "identical" else "DIFFERENT"))
  if (!isTRUE(ok)) wrong <<- c(wrong, what)
}
n_of <- function(x, id) {
  checks <- attr(x, "checks")
  checks$n[checks$id == id]
}
units <- function(x) nrow(unique(x[c("visit", "replicate")]))
read <- function(path) pk_records_weir(path, survey = "andreafsky", site = "Andreafsky River weir")

cat("\n== the file as published\n")
t0 <- Sys.time()
x <- read(f[["weir"]])
cat("read in", round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), "s\n")
print(attr(x, "checks")[c("id", "value", "verdict", "n")], row.names = FALSE, right = FALSE)
cat("\n")
held("rows of the file", n_of(x, "read_rows"), 89280)
held("rows left out for their date", n_of(x, "time_out_of_season"), 2520)
held("hours with nothing counted, no row", n_of(x, "effort_no_count"), 116)
held("hours, a unit each", units(x), 5668L)
held("rows", nrow(x), 85020L)
held("rows not counted, unknown", sum(is.na(x$detected)), 11545L)
held("species and seasons not counted at all", n_of(x, "id_not_counted"), 17)
held("hours others were counted and a species was not, of a season it was", n_of(x, "id_part_counted"), 9)
part <- x[x$taxon == "Chinook_Count" & x$visit == "2021" & is.na(x$detected), ]
same("those are Chinook's, 2021-07-16 09:00 to 17:59",
     identical(part$replicate, sprintf("07-16 %02d:00", 9:17)))
held("detections", sum(x$detected, na.rm = TRUE), 14716L)
held("fish", sum(x$count, na.rm = TRUE), 674623)

# the file read without peek: its dates, its hours and its fish
raw <- utils::read.csv(f[["weir"]], colClasses = "character")
feb <- substr(raw$Date, 1, 7) == "2021-02"
held("hours listed on other dates, read without peek", nrow(unique(raw[!feb, c("Date", "Hour")])), 5784L)
held("days they are on", length(unique(raw$Date[!feb])), 241L)
held("fish on them", sum(as.numeric(raw$Count[!feb]), na.rm = TRUE), 674623)

# a detection of the table and a row of the converted images, each as its hour, code and count; the
# image's id ends in the code, and its time is on the weir's clock
img <- utils::read.csv(f[["images"]], colClasses = "character")
theirs <- paste(img$timestamp, sub("^.* ", "", img$image_id), img$number_of_objects)
found <- x[x$detected %in% 1L, ]
ours <- paste(format(found$start + found$utc_offset * 3600, "%Y-%m-%d %H:%M:%S"), found$taxon, found$count)
held("rows of the converted images", length(theirs), 14716L)
same("detections against the images: hour, code and count", identical(sort(ours), sort(theirs)))

cat("\n== its seven dates corrected by the help page's lines\n")
# the help page's lines: change them here, there and in tests/testthat/helper-records.R together
file <- f[["weir"]]
raw <- read.csv(file, colClasses = "character", na.strings = "")
raw$Date <- sub("^2021-02-(2[1-7])$", "2021-07-\\1", raw$Date)
corrected <- tempfile(fileext = ".csv")
write.csv(raw, corrected, row.names = FALSE, na = "")
y <- read(corrected)
held("rows left out for their date", n_of(y, "time_out_of_season"), 0)
held("hours with nothing counted, no row", n_of(y, "effort_no_count"), 116)
held("hours, a unit each", units(y), 5836L)
held("rows", nrow(y), 87540L)
held("rows not counted, unknown", sum(is.na(y$detected)), 12217L)
held("detections", sum(y$detected, na.rm = TRUE), 14885L)
held("fish", sum(y$count, na.rm = TRUE), 676123)
# the hours put back have the season's own four codes not counted in every one, which fits the dates
back <- y[y$visit == "2021" & substr(y$replicate, 1, 5) %in% sprintf("07-%d", 21:27), ]
held("hours put back", units(back), 168L)
none <- tapply(is.na(back$detected), back$taxon, sum)
same("the four codes not counted in 2021 are the ones not counted in them",
     identical(sort(names(none)[none == 168]), c("Burbot_Count", "DV_Count", "LNS_Count", "Round_Count")) &&
       all(none %in% c(0, 168)))
rest <- y[!paste(y$visit, y$replicate) %in% paste(back$visit, back$replicate), ]
same("every other row is as it was", all(mapply(identical, rest, x)) && identical(names(rest), names(x)))

cat("\n== differences:", if (length(wrong)) "" else "none", "\n")
if (length(wrong)) {
  cat(paste0("  ", wrong, "\n"), sep = "")
  stop("differences; see above")
}
